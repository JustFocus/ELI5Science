ELI5Science test plan
===================

What we test, and at which layer. Every new feature lands with its API contract (`docs/api.md`), request, Vitest and e2e tests.

Principles
----------

*   **Behavior first, implementation second.** The most durable tests are black-box tests of user-visible behavior: the e2e suite is the acceptance gate, and it survives rewrites of either side.
*   **Test the security model explicitly.** Every write endpoint gets unauthenticated, non-owner and owner cases.
*   **No flakiness tolerated.** Use deterministic seeds, no sleeps (use Playwright auto-waiting and explicit expectations), and isolated databases per test run. A flaky test is a bug and gets fixed, not retried.
*   **Fast feedback.** Unit and request tests run in seconds locally and in CI. E2E runs locally on demand (see CI below).

Layers
------

### 1\. E2E acceptance suite (Playwright, TypeScript)

Location: `e2e/` at the repo root, with its own `package.json` so it is independent of the app's frontend tooling. How to run it: `e2e/README.md`.

Runs against a base URL, so the same specs target the local app and production (`docs/deploy.md`). URLs come from `support/routes.ts`. Specs use role and text locators, not CSS tied to markup.

Specs, one file per flow:

| Spec | Covers |
|---|---|
| `auth.spec.ts` | Sign up (incl. duplicate username -> error), log in, wrong password, guest login, log out, navbar state per session |
| `articles.spec.ts` | Home lists seed articles, open article, create article (logged in), create blocked when logged out, owner deletes own article from profile |
| `annotations.spec.ts` | Highlighted passages render at correct text; click opens annotation; select text -> form -> create; overlap with existing annotation rejected; logged-out user cannot create; owner can delete, non-owner sees no delete |
| `improvements.spec.ts` | Add and delete own improvement on an annotation; count updates |
| `comments.spec.ts` | Add and delete own comment; logged-out prompt |
| `votes.spec.ts` | Like, switch to dislike, clear a vote on an article (persists, shows on the home card); vote on others' comments; no voting on own article or comment; logged-out read-only counts |
| `profile.spec.ts` | Profile shows username, expertise and only that user's articles |
| `visual.spec.ts` | Screenshot comparison of key pages and states (home, article, annotation open, annotation form, profile, login) |

Every fixed bug gets a regression spec (for example: annotating a repeated phrase, deep links to an annotation, session revocation on sign-out, duplicate usernames).

Visual baselines are committed under `e2e/__screenshots__/` and are an automatic gate. Regenerate them only for intentional UI changes, and review every changed PNG.

### 2\. Backend tests (Minitest, Rails 8)

*   **Model tests** (`test/models/`):
    *   Presence and uniqueness validations, including case-insensitive username.
    *   Annotation offset rules: in bounds, positive length, and no overlap on the same article (touching edges allowed, matched in the frontend).
    *   `image_link` accepts only http(s) URLs or paths on this site.
    *   Dependent destroys.
*   **Request tests** (`test/integration/`) for every endpoint:
    *   Happy path with response shape asserted against `docs/api.md`.
    *   401 when logged out.
    *   404 when acting on another user's record.
    *   422 with the standard error shape on invalid input.
    *   CSRF enforced: a request without the token is rejected. Test this in one dedicated test with forgery protection enabled.
*   **Auth tests:**
    *   Login, logout, guest login.
    *   Rate limiting on repeated failed logins.
    *   Session revocation on logout.
    *   Redirect behavior.
*   **Fixtures:** realistic YAML fixtures with associations by label, not ids. Seeds are tested by running `db:seed` on an empty DB (counts, idempotency, validity, self-hosted cover images).
*   **Static analysis as tests:** `rubocop`, `brakeman` (zero warnings), and `bundler-audit` (no known CVEs) all fail CI.

### 3\. Frontend unit and component tests (Vitest + React Testing Library)

*   **Pure logic, exhaustively:**
    *   Converting a DOM `Range` to body offsets, including repeated phrases, selections spanning highlighted annotation links, and empty or whitespace selections.
    *   Overlap detection, kept identical to the server rule. Share test vectors with the model tests through a JSON fixture file, so both sides prove the same cases.
    *   Splitting the body into text and annotation segments.
*   **Components:**
    *   Annotation panel states.
    *   Forms show a login prompt when logged out.
    *   Owner-only controls.
    *   Error display on failed mutations, using a mocked API client.
*   Type checking (`tsc --noEmit`) and ESLint fail CI.

### 4\. Deploy and production checks

*   **Production smoke:** a tagged, read-only subset of the E2E suite (`@smoke`, currently just "home page loads"), run by hand against production (`docs/deploy.md`). Not yet automated after deploys.
*   The `/up` health check is verified by kamal-proxy before traffic switches.
*   No backup or restore testing: the data has no value. Rebuilding from seeds is covered by the seeds idempotency test (layer 2) and the post-deploy smoke run.

CI (GitHub Actions)
-------------------

`.github/workflows/ci.yml` runs on every PR and on `master`:

1.  **scan_ruby:** brakeman, bundler-audit.
2.  **lint:** rubocop.
3.  **test:** Minitest against a Postgres service.
4.  **frontend:** `npm audit --omit=dev`, eslint, tsc, Vitest with the `lib/` coverage gate, and the production build.

Deploy runs only after CI passes on `master`. The e2e suite is not in CI yet; run it locally before merging UI or flow changes.

Coverage targets
----------------

Coverage is a smoke alarm, not a goal.

*   Backend: SimpleCov at 95%+ line coverage on `app/models` and `app/controllers`.
*   Frontend: 100% branch, line and function coverage on `app/frontend/lib/` (the offset, segmentation and overlap modules), enforced by `npm run test:coverage` in CI. No target for UI components.
*   E2E: every flow in `AGENTS.md` has at least one spec, and every fixed bug has a regression test.
