# ELI5Science E2E acceptance suite

Playwright + TypeScript black-box tests of user-visible behavior, run against a
local app or production. See `docs/test-plan.md` (layer 1) for scope.

## Running

The suite does not start the app. Start it with `docker compose up`, then reset the DB with `docker compose stop app && docker compose run --rm app bin/rails db:reset && docker compose start app`. `db:reset` fails while the app holds open connections (it can succeed right after a restart, before any request), and `db:seed:replant` keeps the old ID sequence, which breaks specs that open `/articles/1` and `/users/2`. Run Playwright in the official image matching the `@playwright/test` version in `package-lock.json`, because the visual baselines were rendered there:

```sh
docker run --rm --network host --ipc host -v "$PWD:/e2e" -w /e2e \
  mcr.microsoft.com/playwright:v1.65.0-noble npx playwright test
```

Running on the host works for the functional specs (`npm install`, then `npx playwright test --project=chromium --no-deps`), but host font rendering fails the visual specs.

## Options

- `BASE_URL` (default `http://localhost:3000`) is the app under test. Production smoke tests are in `docs/deploy.md`.
- `npm run test:smoke` runs only the `@smoke` tagged specs.
- `npm run typecheck` runs `tsc --noEmit`.

The suite expects a freshly seeded database (`db/seeds.rb`); reset it before every full run. Visual specs run first as their own Playwright project, because functional specs create data that would change the screenshots. Specs assert on the constants in `support/seed.ts`.

## Updating visual baselines

Visual specs compare screenshots against `__screenshots__/`. After an
intentional UI change, regenerate the baselines by adding
`--project=visual --update-snapshots=all` to the container command above, then
review them:

```sh
git diff -- __screenshots__/
```

Generate baselines in the same environment that compares them (the Linux
container or CI image), because font rendering differs across operating systems.
Review every changed PNG before committing it.

## No retries

`retries` is `0` and must stay that way. A test that fails intermittently is a
bug: find the cause (usually a missing explicit expectation or shared-state
leak) and fix it. Do not add retries, `waitForTimeout` sleeps, or
`test.describe.configure({ retries })`. Specs run one at a time because the app
shares one seeded database.

## Artifacts

On failure Playwright keeps a trace (`test-results/`) and a screenshot. CI also
writes an HTML report to `playwright-report/`. All three are gitignored.

## Layout

- `playwright.config.ts` - projects, reporter, baseURL, snapshot paths.
- `support/routes.ts` - route helpers.
- `support/auth.ts` - `loginAsGuest`, `login`, `logout` helpers.
- `support/home.ts` - home page controls.
- `support/app.ts` - app name and text/API-path matchers shared by specs.
- `support/seed.ts` - seed users and article titles, mirrored from `db/seeds.rb`.
- `tests/` - spec files, one per flow.
