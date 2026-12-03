import { expect } from '@playwright/test';

export const IS_LEGACY = (process.env.APP_ENV ?? 'legacy') === 'legacy';

/** The 2016 app was named ELI5ience; the rebuilt app is ELI5Science. */
export const APP_NAME = IS_LEGACY ? 'ELI5ience' : 'ELI5Science';

/**
 * Matches the improvements heading for `count`, so "1 Annotation Improvement"
 * does not also match "1 Annotation Improvements" or "11 Annotation ...".
 * Legacy always says "Improvements"; the rebuilt app uses the singular for
 * exactly one. Not `\b`: toContainText joins adjacent elements' text without
 * spaces ("Rocket Science3 Annotation ImprovementsPost").
 */
export function improvementsHeading(count: number): RegExp {
  const noun = count === 1 && !IS_LEGACY ? 'Improvement' : 'Improvements';
  return new RegExp(`(?<!\\d)${count} Annotation ${noun}(?!s)`);
}

/**
 * Run `action`, retrying until it passes ONLY against the legacy app, whose
 * store/refetch races are documented in the specs that use this. The rebuilt
 * app must pass on the first attempt, so there `action` runs exactly once and
 * any failure is a real bug. `attempt` is 0 on the first run.
 */
export async function legacyRetry(action: (attempt: number) => Promise<void>): Promise<void> {
  if (!IS_LEGACY) {
    await action(0);
    return;
  }
  let attempt = 0;
  await expect(async () => {
    await action(attempt++);
  }).toPass();
}

/**
 * Matches API paths for `resource` in both apps: legacy `/api/<resource>[/id]`
 * and rebuilt `/api/v1/<resource>/id` or nested `/api/v1/<parent>/<id>/<resource>`.
 */
export function isApiPath(url: string, resource: string): boolean {
  return new RegExp(`^/api/(v1/)?([a-z_]+/\\d+/)?${resource}(/\\d+)?$`).test(new URL(url).pathname);
}
