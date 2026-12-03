import type { Locator, Page } from '@playwright/test';

// Home page controls: real links styled as buttons.

export function viewArticleControl(page: Page, title: string): Locator {
  const card = page.getByRole('heading', { name: title, exact: true }).locator('xpath=..');
  return card.getByRole('link', { name: 'View article' });
}

export function createArticleControl(page: Page): Locator {
  return page.getByRole('link', { name: /Create article/ });
}
