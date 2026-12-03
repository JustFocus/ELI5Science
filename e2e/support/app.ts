export const APP_NAME = 'ELI5Science';

/** The home page's h1. */
export const HERO_HEADING = "Hard science, explained like you're five.";

/**
 * Matches the improvements heading for `count`, so "1 suggested improvement"
 * does not also match "1 suggested improvements" or "11 suggested ...". The
 * noun is singular for exactly one. Not `\b`: toContainText joins adjacent
 * elements' text without spaces ("2 minutes ago3 suggested improvements").
 */
export function improvementsHeading(count: number): RegExp {
  const noun = count === 1 ? 'improvement' : 'improvements';
  return new RegExp(`(?<!\\d)${count} suggested ${noun}(?!s)`);
}

/** Matches API paths for `resource`: `/api/v1/<resource>/id` or nested `/api/v1/<parent>/<id>/<resource>`. */
export function isApiPath(url: string, resource: string): boolean {
  return new RegExp(`^/api/v1/([a-z_]+/\\d+/)?${resource}(/\\d+)?$`).test(new URL(url).pathname);
}
