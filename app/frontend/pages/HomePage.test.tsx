import { fireEvent, screen, within } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { anArticleSummary, jsonResponse, renderWithProviders } from "~/test/render";
import { HomePage } from "./HomePage";

const fetchMock = vi.fn<typeof fetch>();

beforeEach(() => {
  vi.stubGlobal("fetch", fetchMock);
});

afterEach(() => {
  fetchMock.mockReset();
  vi.unstubAllGlobals();
});

describe("HomePage", () => {
  it("shows the hero with a link to write an article", () => {
    fetchMock.mockReturnValue(new Promise(() => undefined));

    renderWithProviders(<HomePage />);

    expect(
      screen.getByRole("heading", { level: 1, name: "Hard science, explained like you're five." }),
    ).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Write an article" })).toHaveAttribute("href", "/articles/new");
    expect(screen.getByRole("status")).toHaveTextContent("Loading articles...");
  });

  it("features the newest article and renders a card per article with author, reading time, excerpt, counts and a link", async () => {
    fetchMock.mockResolvedValue(
      jsonResponse({
        articles: [
          anArticleSummary({ id: 3, title: "Rocket Engines", excerpt: "A rocket engine...", comments_count: 3,
            annotations_count: 4, word_count: 950 }),
          anArticleSummary({ id: 4, title: "JavaScript", excerpt: "A language.", comments_count: 1, annotations_count: 0 }),
        ],
      }),
    );

    renderWithProviders(<HomePage />);

    const featured = await screen.findByRole("article", { name: "Rocket Engines" });
    expect(featured).toHaveClass("article-card-featured");
    const card = within(featured);
    expect(card.getByText("A rocket engine...")).toBeInTheDocument();
    expect(card.getByText("3 comments")).toBeInTheDocument();
    expect(card.getByText("4 annotations")).toBeInTheDocument();
    expect(featured).toHaveTextContent("Astrophysicist · carl_s · 4 min read");
    expect(card.getByRole("link")).toHaveAttribute("href", "/articles/3");
    expect(card.getByRole("link")).toHaveAccessibleName("Rocket Engines");

    expect(screen.getByRole("article", { name: "JavaScript" })).toHaveClass("article-card-compact");
    expect(screen.getByText("1 comment")).toBeInTheDocument();
    expect(screen.getByText("0 annotations")).toBeInTheDocument();
    expect(fetchMock.mock.lastCall?.[0]).toBe("/api/v1/articles");
  });

  it("shows each card's like/dislike breakdown, read-only", async () => {
    fetchMock.mockResolvedValue(
      jsonResponse({
        articles: [anArticleSummary({ title: "Rocket Engines", votes: { likes: 7, dislikes: 1, mine: "like" } })],
      }),
    );

    renderWithProviders(<HomePage />);

    const card = within(await screen.findByRole("article", { name: "Rocket Engines" }));
    const votes = card.getByRole("group", { name: "Votes on this article" });
    expect(votes).toHaveTextContent("7 likes");
    expect(votes).toHaveTextContent("1 dislike");
    expect(within(votes).queryAllByRole("button")).toHaveLength(0);
  });

  it("shows cover images, and a placeholder when a card has no image or its image fails to load", async () => {
    fetchMock.mockResolvedValue(
      jsonResponse({
        articles: [
          anArticleSummary({ id: 1, title: "Featured", image_link: "https://example.com/f.jpg" }),
          anArticleSummary({ id: 2, title: "With image", image_link: "https://example.com/a.jpg" }),
          anArticleSummary({ id: 3, title: "Without image", image_link: null }),
        ],
      }),
    );

    const { container } = renderWithProviders(<HomePage />);

    const featured = await screen.findByRole("article", { name: "Featured" });
    expect(featured.querySelector("img")).toHaveAttribute("src", "https://example.com/f.jpg");
    const withImage = screen.getByRole("article", { name: "With image" });
    const thumb = withImage.querySelector("img.article-card-thumb");
    if (!thumb) throw new Error("no thumbnail");
    expect(thumb).toHaveAttribute("src", "https://example.com/a.jpg");
    expect(screen.getByRole("article", { name: "Without image" }).querySelector(".article-card-thumb-empty")).not.toBeNull();

    fireEvent.error(thumb);
    expect(withImage.querySelector('img[src="https://example.com/a.jpg"]')).toBeNull();
    expect(withImage.querySelector(".article-card-thumb-empty")).not.toBeNull();
    expect(container.querySelectorAll(".article-card-thumb-empty")).toHaveLength(2);
  });

  it("shows an empty state when there are no articles", async () => {
    fetchMock.mockResolvedValue(jsonResponse({ articles: [] }));

    renderWithProviders(<HomePage />);

    expect(await screen.findByText(/No articles yet/)).toBeInTheDocument();
  });

  it("shows the server error message and retries on request", async () => {
    fetchMock.mockResolvedValueOnce(
      jsonResponse({ error: { code: "unknown", message: "Boom", details: {} } }, 404),
    );

    renderWithProviders(<HomePage />);

    const alert = await screen.findByRole("alert");
    expect(alert).toHaveTextContent("Could not load articles");
    expect(alert).toHaveTextContent("Boom");
    expect(screen.queryByRole("article")).not.toBeInTheDocument();

    fetchMock.mockResolvedValueOnce(jsonResponse({ articles: [anArticleSummary({ title: "Recovered" })] }));
    screen.getByRole("button", { name: "Try again" }).click();

    expect(await screen.findByRole("heading", { name: "Recovered" })).toBeInTheDocument();
  });
});
