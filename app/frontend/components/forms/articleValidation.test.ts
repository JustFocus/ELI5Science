import { describe, expect, it } from "vitest";
import { isSitePath, validateArticle } from "./articleValidation";

describe("isSitePath", () => {
  it.each(["/seed-images/rocket-engines.jpg", "/a.png?v=2", "/"])("accepts %s", (path) => {
    expect(isSitePath(path)).toBe(true);
  });

  it.each(["//example.com/a.png", "/\\example.com/a.png", "/a b.png", "a.png", "https://example.com/a.png", ""])(
    "rejects %s",
    (path) => {
      expect(isSitePath(path)).toBe(false);
    },
  );
});

describe("validateArticle image link", () => {
  const base = { title: "Title", body: "Body" };

  it("accepts an http(s) URL or a path on this site", () => {
    expect(validateArticle({ ...base, imageLink: "https://example.com/a.png" })).toEqual({});
    expect(validateArticle({ ...base, imageLink: "/seed-images/javascript.png" })).toEqual({});
  });

  it("rejects a protocol-relative link", () => {
    expect(validateArticle({ ...base, imageLink: "//example.com/a.png" }).image_link).toBe(
      "Image link must be an http or https URL.",
    );
  });
});
