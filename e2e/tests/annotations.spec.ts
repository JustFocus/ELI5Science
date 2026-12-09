import { expect, test, type Browser, type Locator, type Page } from '@playwright/test';
import { loginAsGuest, signOutControl } from '../support/auth';
import { improvementsHeading } from '../support/app';
import { routes } from '../support/routes';
import { selectText } from '../support/selection';

// Body of the article each test creates for itself. "Since they" occurs twice
// and the two occurrences are not adjacent to anything else.
const BODY =
  'Alpha beta gamma delta. Since they fly, birds sing. ' +
  'Epsilon zeta eta theta. Since they swim, fish glide. Iota kappa lambda.';

// Seed article 1 ("Rocket Engines"): annotation 1 anchors "Oberth effect" and
// annotation 3 anchors "such as cold gas thrusters".
const SEED_ARTICLE_ID = 1;
const OBERTH_BODY =
  'A maneuver in which a rocket falls into a gravitational well, and then accelerates when its fall reaches maximum speed.';

function articleBody(page: Page): Locator {
  return page.getByTestId('article-body');
}

function annotationPanel(page: Page): Locator {
  return page.getByTestId('annotation-panel');
}

/** Click a highlighted passage and wait for its annotation to show. */
async function openAnnotation(page: Page, passage: string, bodyText: string | RegExp) {
  await page.getByRole('link', { name: passage, exact: true }).click();
  await expect(annotationPanel(page)).toContainText(bodyText);
}

function uniqueName(prefix: string): string {
  return `${prefix}${Date.now().toString(36)}${Math.random().toString(36).slice(2, 6)}`;
}

async function signUp(page: Page, username: string, expertise: string): Promise<void> {
  await page.goto(routes.signup());
  await page.getByLabel('Username', { exact: true }).fill(username);
  await page.getByLabel('Expertise', { exact: true }).fill(expertise);
  await page.getByLabel('Password', { exact: true }).fill('password123');
  // Wait for the POST to finish, then confirm the session on the home page.
  await Promise.all([
    page.waitForResponse((r) => r.request().method() === 'POST' && new URL(r.url()).pathname === '/users'),
    page.getByRole('button', { name: 'Create account', exact: true }).click(),
  ]);
  await page.goto(routes.home());
  await expect(signOutControl(page)).toBeVisible();
}

/** Sign up a fresh user and create an article owned by them. Returns its id. */
async function createOwnArticle(page: Page, username: string, expertise: string) {
  await signUp(page, username, expertise);
  await page.goto(routes.newArticle());
  await page.getByLabel('Title', { exact: true }).fill(uniqueName('Article '));
  await page.getByLabel('Body', { exact: true }).fill(BODY);
  await page.getByRole('button', { name: 'Publish article' }).click();
  await expect(page).toHaveURL(/articles\/\d+(\?.*)?$/);
  const articleId = Number(/articles\/(\d+)(\?.*)?$/.exec(page.url())![1]);
  await expect(articleBody(page)).toContainText('Alpha beta gamma delta.');
  return articleId;
}

async function annotate(page: Page, phrase: string, body: string, occurrence = 0) {
  await selectText(articleBody(page), phrase, occurrence);
  await expect(page.getByText('New annotation')).toBeVisible();
  await page.getByPlaceholder("Explain it like I'm five...").fill(body);
  await page.getByRole('button', { name: 'Create annotation' }).click();
}

async function otherSession(browser: Browser, baseURL: string | undefined) {
  const context = await browser.newContext({ baseURL });
  const page = await context.newPage();
  return { context, page };
}

// The first page load after an app restart can be slow (cold asset pipeline).
// Absorb that once here instead of inside the first test's expectations.
test.beforeAll(async ({ browser, baseURL }) => {
  test.setTimeout(120_000);
  const context = await browser.newContext({ baseURL });
  try {
    const page = await context.newPage();
    await page.goto(routes.article(1));
    await expect(page.getByRole('link', { name: 'Oberth effect' })).toBeVisible({ timeout: 90_000 });
  } finally {
    await context.close();
  }
});

test.describe('seed annotations (read only)', () => {
  test('highlighted passages render as links with the right text', async ({ page }) => {
    await page.goto(routes.article(SEED_ARTICLE_ID));
    await expect(articleBody(page)).toContainText('A rocket engine is a type of jet engine');
    await expect(page.getByRole('link', { name: 'Oberth effect', exact: true })).toBeVisible();
    await expect(
      page.getByRole('link', { name: 'such as cold gas thrusters', exact: true }),
    ).toBeVisible();
    // Annotation 2 highlights the whole first two sentences.
    await expect(
      page.getByRole('link', { name: /^A rocket engine is a type of jet engine .* Newton's third law\.\s*$/ }),
    ).toBeVisible();
  });

  test('clicking a highlighted passage shows its body, author and expertise', async ({ page }) => {
    await page.goto(routes.article(SEED_ARTICLE_ID));
    await openAnnotation(page, 'Oberth effect', OBERTH_BODY);
    const panel = annotationPanel(page);
    await expect(panel.getByRole('link', { name: 'TheRocketeer' })).toBeVisible();
    await expect(panel).toContainText('Rocket Science');
    await expect(panel).toContainText(improvementsHeading(3));
  });

  test('a logged-in user selecting text that overlaps an annotation gets no form', async ({ page }) => {
    await loginAsGuest(page);
    await page.goto(routes.article(SEED_ARTICLE_ID));
    await expect(page.getByRole('link', { name: 'Oberth effect', exact: true })).toBeVisible();
    // Starts in plain text and ends inside the "Oberth effect" highlight.
    await selectText(articleBody(page), 'efficiency and Oberth');
    await expect(page.getByText('Select any passage to annotate it')).toBeVisible();
    await expect(page.getByText('New annotation')).toHaveCount(0);
  });

  test('a logged-out user selecting text sees a login prompt, not a submit button', async ({ page }) => {
    await page.goto(routes.article(SEED_ARTICLE_ID));
    await expect(articleBody(page)).toContainText('The ideal exhaust');
    await selectText(articleBody(page), 'hydrogen, the lightest');
    await expect(page.getByText('New annotation')).toBeVisible();
    await expect(page.getByText('\u201chydrogen, the lightest\u201d')).toBeVisible();
    await expect(page.getByRole('link', { name: 'Log in to annotate this passage' })).toBeVisible();
    await expect(page.getByRole('button', { name: 'Create annotation' })).toHaveCount(0);
  });

  test('deep link to an annotation URL shows the annotation', async ({ page }) => {
    await page.goto(routes.annotation(SEED_ARTICLE_ID, 1));
    await expect(articleBody(page)).toContainText('A rocket engine is a type of jet engine');
    await expect(annotationPanel(page)).toContainText(OBERTH_BODY);
  });
});

test.describe('creating and deleting annotations', () => {
  test('the article header and the profile card count annotations and credit their authors', async ({ page }) => {
    const username = uniqueName('ann');
    await createOwnArticle(page, username, 'Ornithologist');
    const header = page.locator('header').filter({ has: page.getByRole('heading', { level: 1 }) });
    await expect(header).toContainText('1 min read');
    await expect(header.getByText('No annotations yet')).toBeVisible();

    await annotate(page, 'Alpha beta', 'First two letters.');
    await expect(page.getByRole('link', { name: 'Alpha beta', exact: true })).toBeVisible();
    await expect(header.getByText('1 annotation by')).toHaveText(`1 annotation by ${username}`);

    // In-app navigation to the author's profile: the card shows the new count.
    await header.getByText(/^By /).getByRole('link', { name: username, exact: true }).click();
    const card = page.getByRole('article');
    await expect(card).toHaveCount(1);
    await expect(card).toContainText('1 annotation');
    await expect(card).toContainText(`Ornithologist · ${username} · 1 min read`);

    await card.getByRole('link').click();
    await openAnnotation(page, 'Alpha beta', 'First two letters.');
    page.once('dialog', (dialog) => void dialog.accept());
    await annotationPanel(page).getByRole('button', { name: 'Delete' }).click();
    await expect(header.getByText('No annotations yet')).toBeVisible();

    await header.getByText(/^By /).getByRole('link', { name: username, exact: true }).click();
    await expect(page.getByRole('article')).toContainText('0 annotations');
  });

  test('select a phrase, create an annotation, see it highlighted and persisted', async ({ page }) => {
    const username = uniqueName('ann');
    await createOwnArticle(page, username, 'Ornithologist');

    await selectText(articleBody(page), 'Epsilon zeta');
    await expect(page.getByText('New annotation')).toBeVisible();
    await expect(page.getByText('\u201cEpsilon zeta\u201d')).toBeVisible();
    await page.getByPlaceholder("Explain it like I'm five...").fill('Two greek letters.');
    await page.getByRole('button', { name: 'Create annotation' }).click();

    const link = page.getByRole('link', { name: 'Epsilon zeta', exact: true });
    await expect(link).toBeVisible();

    await page.reload();
    await expect(link).toBeVisible();
    await openAnnotation(page, 'Epsilon zeta', 'Two greek letters.');
    const panel = annotationPanel(page);
    await expect(panel.getByRole('link', { name: username })).toBeVisible();
    await expect(panel).toContainText('Ornithologist');
  });

  test('selecting text overlapping the new annotation does not open the form', async ({ page }) => {
    await createOwnArticle(page, uniqueName('ann'), 'Ornithologist');
    await annotate(page, 'beta gamma', 'Middle bit.');
    await expect(page.getByRole('link', { name: 'beta gamma', exact: true })).toBeVisible();

    await selectText(articleBody(page), 'gamma delta');
    await expect(page.getByText('New annotation')).toHaveCount(0);
    await selectText(articleBody(page), 'Alpha beta gamma delta');
    await expect(page.getByText('New annotation')).toHaveCount(0);
  });

  test('owner sees Delete on their annotation and deleting removes it', async ({ page }) => {
    await createOwnArticle(page, uniqueName('ann'), 'Ornithologist');
    await annotate(page, 'Iota kappa', 'Greek again.');
    const link = page.getByRole('link', { name: 'Iota kappa', exact: true });
    await expect(link).toBeVisible();
    await openAnnotation(page, 'Iota kappa', 'Greek again.');

    page.once('dialog', (dialog) => void dialog.accept());
    await annotationPanel(page).getByRole('button', { name: 'Delete' }).click();
    await expect(link).toHaveCount(0);

    await page.reload();
    await expect(articleBody(page)).toContainText('Iota kappa lambda.');
    await expect(page.getByRole('link', { name: 'Iota kappa', exact: true })).toHaveCount(0);
  });

  test('a non-owner sees no Delete on someone else\'s annotation', async ({ page, browser, baseURL }) => {
    const articleId = await createOwnArticle(page, uniqueName('ann'), 'Ornithologist');
    await annotate(page, 'Alpha beta', 'First two letters.');
    await expect(page.getByRole('link', { name: 'Alpha beta', exact: true })).toBeVisible();

    const guest = await otherSession(browser, baseURL);
    try {
      await loginAsGuest(guest.page);
      await guest.page.goto(routes.article(articleId));
      await openAnnotation(guest.page, 'Alpha beta', 'First two letters.');
      const panel = annotationPanel(guest.page);
      await expect(panel.getByRole('button', { name: 'Delete' })).toHaveCount(0);
    } finally {
      await guest.context.close();
    }

    // Logged-out visitors see no Delete either.
    const anon = await otherSession(browser, baseURL);
    try {
      await anon.page.goto(routes.article(articleId));
      await openAnnotation(anon.page, 'Alpha beta', 'First two letters.');
      const panel = annotationPanel(anon.page);
      await expect(panel.getByRole('button', { name: 'Delete' })).toHaveCount(0);
    } finally {
      await anon.context.close();
    }
  });

  // Offsets come from the DOM Range, so a repeated phrase anchors to the
  // occurrence the user selected, not the first one.
  test('annotating the second occurrence of a repeated phrase anchors to it', async ({ page }) => {
    await createOwnArticle(page, uniqueName('ann'), 'Ornithologist');
    await annotate(page, 'Since they', 'Second one only.', 1);
    const link = page.getByRole('link', { name: 'Since they', exact: true });
    await expect(link).toHaveCount(1);

    const textBefore = await articleBody(page).evaluate((root) => {
      const a = Array.from(root.querySelectorAll('a')).find((el) => el.textContent === 'Since they')!;
      const range = document.createRange();
      range.setStart(root, 0);
      range.setEndBefore(a);
      return range.toString().length;
    });
    const secondIndex = BODY.indexOf('Since they', BODY.indexOf('Since they') + 1);
    expect(textBefore).toBe(secondIndex);
  });

  // docs/api.md "Touching ranges are allowed".
  test('an annotation touching an existing one is allowed', async ({ page }) => {
    await createOwnArticle(page, uniqueName('ann'), 'Ornithologist');
    await annotate(page, 'Alpha beta', 'First.');
    await expect(page.getByRole('link', { name: 'Alpha beta', exact: true })).toBeVisible();

    // " gamma" starts exactly where "Alpha beta" ends.
    await selectText(articleBody(page), ' gamma');
    await expect(page.getByText('New annotation')).toBeVisible();
  });
});
