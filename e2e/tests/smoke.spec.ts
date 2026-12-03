import { expect, test } from '@playwright/test';
import { APP_NAME } from '../support/legacy';
import { routes } from '../support/routes';

test('home page loads @smoke', async ({ page }) => {
  await page.goto(routes.home());
  await expect(page).toHaveTitle(APP_NAME);
  await expect(page.getByRole('heading', { name: `Welcome to ${APP_NAME}!` })).toBeVisible();
});
