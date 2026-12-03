import { expect, test, type Locator, type Page } from '@playwright/test';
import { loginAsGuest } from '../support/auth';
import { IS_LEGACY } from '../support/legacy';
import { routes } from '../support/routes';
import { SEED_ARTICLE_TITLES } from '../support/seed';

// Likes and dislikes on articles and comments, new in the rebuilt app.
// Seed article 1 ("Rocket Engines") and its "Thanks" comment belong to the
// guest; article 3 ("Electrical Engineering") belongs to EngineerGuy, and the
// "Great article!" comment on article 1 too. Each test clears the votes it
// casts, and asserts counts relative to what it found, so reruns and other
// specs do not matter.
test.skip(IS_LEGACY, 'The 2016 app has no votes');

const OTHERS_ARTICLE = 3;

function votes(scope: Page | Locator, noun: 'article' | 'comment'): Locator {
  return scope.getByRole('group', { name: `Votes on this ${noun}` });
}

function comment(page: Page, text: string): Locator {
  return page.getByRole('listitem').filter({ hasText: text });
}

/** The count on a vote button ("Like 4" -> 4). */
async function count(button: Locator): Promise<number> {
  const label = await button.getAttribute('aria-label');
  return Number(/(\d+)$/.exec(label ?? '')?.[1]);
}

async function voteButton(group: Locator, choice: 'Like' | 'Dislike'): Promise<Locator> {
  const button = group.getByRole('button', { name: new RegExp(`^${choice} \\d+$`) });
  await expect(button).toBeVisible();
  return button;
}

test('logged-out visitors see read-only counts', async ({ page }) => {
  await page.goto(routes.article(OTHERS_ARTICLE));
  const group = votes(page, 'article');
  await expect(group).toContainText(/\d+ likes?/);
  await expect(group).toContainText(/\d+ dislikes?/);
  await expect(group.getByRole('button')).toHaveCount(0);
  await expect(votes(page, 'comment').first().getByRole('button')).toHaveCount(0);
});

test('a user likes, switches to dislike, and clears a vote on an article; it persists and shows on the card', async ({
  page,
}) => {
  await loginAsGuest(page);
  await page.goto(routes.article(OTHERS_ARTICLE));
  const group = votes(page, 'article');
  const like = await voteButton(group, 'Like');
  const dislike = await voteButton(group, 'Dislike');
  // Start from no vote, whatever an earlier aborted run left behind.
  for (const button of [like, dislike]) {
    if ((await button.getAttribute('aria-pressed')) === 'true') await button.click();
    await expect(button).toHaveAttribute('aria-pressed', 'false');
  }
  const likes = await count(like);
  const dislikes = await count(dislike);

  await like.click();
  await expect(group.getByRole('button', { name: `Like ${likes + 1}`, exact: true })).toHaveAttribute('aria-pressed', 'true');

  await page.reload();
  await expect(group.getByRole('button', { name: `Like ${likes + 1}`, exact: true })).toHaveAttribute('aria-pressed', 'true');

  await page.goto(routes.home());
  const card = page.getByRole('article', { name: SEED_ARTICLE_TITLES[OTHERS_ARTICLE - 1], exact: true });
  await expect(votes(card, 'article')).toContainText(`${likes + 1} like`);

  await page.goto(routes.article(OTHERS_ARTICLE));
  await group.getByRole('button', { name: `Dislike ${dislikes}`, exact: true }).click();
  await expect(group.getByRole('button', { name: `Dislike ${dislikes + 1}`, exact: true })).toHaveAttribute('aria-pressed', 'true');
  await expect(group.getByRole('button', { name: `Like ${likes}`, exact: true })).toHaveAttribute('aria-pressed', 'false');

  await group.getByRole('button', { name: `Dislike ${dislikes + 1}`, exact: true }).click();
  await expect(group.getByRole('button', { name: `Dislike ${dislikes}`, exact: true })).toHaveAttribute('aria-pressed', 'false');
  await page.reload();
  await expect(group.getByRole('button', { name: `Like ${likes}`, exact: true })).toHaveAttribute('aria-pressed', 'false');
  await expect(group.getByRole('button', { name: `Dislike ${dislikes}`, exact: true })).toHaveAttribute('aria-pressed', 'false');
});

test("a user votes on other people's comments but not on their own article or comment", async ({ page }) => {
  await loginAsGuest(page);
  await page.goto(routes.article(1));
  await expect(page.getByRole('heading', { level: 1, name: SEED_ARTICLE_TITLES[0] })).toBeVisible();
  // Delete appearing means /me has loaded, so ownership is known.
  await expect(comment(page, 'Thanks').getByRole('button', { name: 'Delete' })).toBeVisible();

  await expect(votes(page, 'article').getByRole('button')).toHaveCount(0);
  await expect(votes(page, 'article')).toHaveAttribute('title', "You can't vote on your own article");
  await expect(votes(comment(page, 'Thanks'), 'comment').getByRole('button')).toHaveCount(0);

  const group = votes(comment(page, 'Great article!'), 'comment');
  const like = await voteButton(group, 'Like');
  if ((await like.getAttribute('aria-pressed')) === 'true') await like.click();
  await expect(like).toHaveAttribute('aria-pressed', 'false');
  const likes = await count(like);

  await like.click();
  await expect(group.getByRole('button', { name: `Like ${likes + 1}`, exact: true })).toHaveAttribute('aria-pressed', 'true');
  await page.reload();
  await expect(group.getByRole('button', { name: `Like ${likes + 1}`, exact: true })).toHaveAttribute('aria-pressed', 'true');

  await group.getByRole('button', { name: `Like ${likes + 1}`, exact: true }).click();
  await expect(group.getByRole('button', { name: `Like ${likes}`, exact: true })).toHaveAttribute('aria-pressed', 'false');
});
