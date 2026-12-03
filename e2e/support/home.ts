import type { Locator, Page } from '@playwright/test';

// Home page controls: real links (the card's title link covers the whole card).

export function articleCardLink(page: Page, title: string): Locator {
  return page.getByRole('article', { name: title, exact: true }).getByRole('link', { name: title, exact: true });
}

/** The hero's "Write an article" link (the navbar has one too when logged in). */
export function createArticleControl(page: Page): Locator {
  return page.getByRole('main').getByRole('link', { name: 'Write an article', exact: true });
}
