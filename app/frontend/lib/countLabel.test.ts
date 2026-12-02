import { describe, expect, it } from "vitest";
import { countLabel } from "./countLabel";

describe("countLabel", () => {
  it("uses the singular only for exactly one", () => {
    expect(countLabel(1, "Comment")).toBe("1 Comment");
  });

  it("uses the plural for zero and for more than one", () => {
    expect(countLabel(0, "Comment")).toBe("0 Comments");
    expect(countLabel(2, "Article Comment")).toBe("2 Article Comments");
  });

  it("accepts an irregular plural", () => {
    expect(countLabel(1, "Reply", "Replies")).toBe("1 Reply");
    expect(countLabel(3, "Reply", "Replies")).toBe("3 Replies");
  });
});
