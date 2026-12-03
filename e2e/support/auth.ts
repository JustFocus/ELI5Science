import { expect, type Locator, type Page } from '@playwright/test';
import { routes } from './routes';

// Auth helpers. Locators follow the accessible names used by the login form
// (app/views/sessions/new.html.erb): labelled text inputs and submit buttons.

// Sign out is a button (form POST to /session) in the navbar.
export function signOutControl(page: Page): Locator {
  return page.getByRole('button', { name: 'Sign out', exact: true });
}

/** The navbar link to the logged-in user's profile, named by their username. */
export function userMenuLink(page: Page, username: string): Locator {
  return page.getByRole('navigation', { name: 'Main' }).getByRole('link', { name: username, exact: true });
}

export async function loginAsGuest(page: Page): Promise<void> {
  await page.goto(routes.login());
  await page.getByRole('button', { name: 'Log in as guest', exact: true }).click();
  await expect(signOutControl(page)).toBeVisible();
}

export async function login(page: Page, username: string, password: string): Promise<void> {
  await page.goto(routes.login());
  await page.getByLabel('Username', { exact: true }).fill(username);
  await page.getByLabel('Password', { exact: true }).fill(password);
  await page.getByRole('button', { name: 'Log in', exact: true }).click();
}

export async function logout(page: Page): Promise<void> {
  await signOutControl(page).click();
}
