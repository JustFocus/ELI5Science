/**
 * "1 Comment", "0 Comments", "2 Article Comments": the count followed by the
 * singular noun only when the count is exactly 1. `plural` defaults to
 * `singular` plus "s".
 */
export function countLabel(count: number, singular: string, plural = `${singular}s`): string {
  return `${count} ${count === 1 ? singular : plural}`;
}
