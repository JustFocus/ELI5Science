/** Average adult silent-reading speed for non-fiction, in words per minute. */
export const WORDS_PER_MINUTE = 230;

/** Whole minutes to read `wordCount` words, rounded, and never less than 1. */
export function readingMinutes(wordCount: number): number {
  return Math.max(1, Math.round(wordCount / WORDS_PER_MINUTE));
}

/** "4 min read". */
export function readingTimeLabel(wordCount: number): string {
  return `${readingMinutes(wordCount)} min read`;
}
