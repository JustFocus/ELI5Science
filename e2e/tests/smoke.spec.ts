import { expect, test } from '@playwright/test';
import { APP_NAME, HERO_HEADING } from '../support/app';
import { routes } from '../support/routes';

test('home page loads @smoke', async ({ page }) => {
  await page.goto(routes.home());
  await expect(page).toHaveTitle(APP_NAME);
  await expect(page.getByRole('heading', { level: 1, name: HERO_HEADING })).toBeVisible();
});
