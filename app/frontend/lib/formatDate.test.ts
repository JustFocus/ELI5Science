import { describe, expect, it } from "vitest";
import { formatRelative, formatTimestamp } from "./formatDate";

describe("formatTimestamp", () => {
  it("formats date and time in the given locale", () => {
    const out = formatTimestamp("2026-03-02T18:47:44.123Z", "en-US");
    expect(out).toMatch(/Mar (2|3), 2026/);
    expect(out).toMatch(/\d{1,2}:\d{2}/);
  });

  it("works without an explicit locale", () => {
    expect(formatTimestamp("2026-03-02T18:47:44.123Z")).not.toBe("");
  });
});

describe("formatRelative", () => {
  const now = Date.parse("2026-03-10T12:00:00Z");
  const ago = (seconds: number) => new Date(now - seconds * 1000).toISOString();
  const MINUTE = 60;
  const HOUR = 60 * MINUTE;
  const DAY = 24 * HOUR;

  it.each([
    [0, "now"],
    [59, "now"],
    [MINUTE, "1 minute ago"],
    [5 * MINUTE + 30, "5 minutes ago"],
    [HOUR, "1 hour ago"],
    [23 * HOUR, "23 hours ago"],
    [DAY, "yesterday"],
    [36 * HOUR, "yesterday"],
    [2 * DAY, "2 days ago"],
    [7 * DAY, "last week"],
    [20 * DAY, "2 weeks ago"],
    [30 * DAY, "last month"],
    [200 * DAY, "6 months ago"],
    [365 * DAY, "last year"],
    [3 * 365 * DAY, "3 years ago"],
  ])("formats %i seconds ago as %s", (seconds, expected) => {
    expect(formatRelative(ago(seconds), now, "en-US")).toBe(expected);
  });

  it("formats future times (clock skew) in the same units", () => {
    expect(formatRelative(ago(-2 * HOUR), now, "en-US")).toBe("in 2 hours");
  });

  it("defaults to the current time and locale", () => {
    expect(formatRelative(new Date().toISOString())).not.toBe("");
  });
});
