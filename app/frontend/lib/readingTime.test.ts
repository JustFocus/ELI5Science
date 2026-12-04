import { describe, expect, it } from "vitest";
import { readingMinutes, readingTimeLabel, WORDS_PER_MINUTE } from "./readingTime";

describe("readingMinutes", () => {
  it.each([
    [0, 1],
    [1, 1],
    [WORDS_PER_MINUTE * 1.5 - 1, 1],
    [WORDS_PER_MINUTE * 1.5, 2],
    [WORDS_PER_MINUTE * 2, 2],
    [WORDS_PER_MINUTE * 10 + 100, 10],
  ])("%i words take %i min", (words, minutes) => {
    expect(readingMinutes(words)).toBe(minutes);
  });
});

describe("readingTimeLabel", () => {
  it("formats as 'N min read'", () => {
    expect(readingTimeLabel(10)).toBe("1 min read");
    expect(readingTimeLabel(WORDS_PER_MINUTE * 4)).toBe("4 min read");
  });
});
