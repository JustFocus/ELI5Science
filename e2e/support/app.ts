export const APP_NAME = 'ELI5Science';

/**
 * Matches the improvements heading for `count`, so "1 Annotation Improvement"
 * does not also match "1 Annotation Improvements" or "11 Annotation ...". The
 * noun is singular for exactly one. Not `\b`: toContainText joins adjacent
 * elements' text without spaces ("Rocket Science3 Annotation ImprovementsPost").
 */
export function improvementsHeading(count: number): RegExp {
  const noun = count === 1 ? 'Improvement' : 'Improvements';
  return new RegExp(`(?<!\\d)${count} Annotation ${noun}(?!s)`);
}

/** Matches API paths for `resource`: `/api/v1/<resource>/id` or nested `/api/v1/<parent>/<id>/<resource>`. */
export function isApiPath(url: string, resource: string): boolean {
  return new RegExp(`^/api/v1/([a-z_]+/\\d+/)?${resource}(/\\d+)?$`).test(new URL(url).pathname);
}
