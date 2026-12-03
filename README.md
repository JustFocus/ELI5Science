# ELI5Science

**Live: https://eli5science.app** (use "Log In as Guest" to try it without an account)

ELI5Science makes hard science articles understandable, in the style of RapGenius: select a passage of an article and attach an "explain like I'm five" annotation to it. Other readers can suggest improvements to annotations and comment on articles.

![Home page](./docs/screenshots/home.png)

## Features

- **Annotate by selecting text.** Logged-in users select a passage of the article body, and the new-annotation form opens beside it. Annotations cannot overlap (touching is fine); the rule is enforced on the server and mirrored in the browser.
  ![Creating an annotation](./docs/screenshots/new-annotation.png)
- **Annotated passages are highlighted links.** Opening one shows its explanation, its author's expertise and the suggested improvements, each with its own URL (`/articles/:id/annotations/:annotation_id`).
  ![An open annotation](./docs/screenshots/annotation.png)
- **Comments** on articles and **improvements** on annotations. Only the author can delete their own content, checked server-side.
- **Accounts:** sign up with a username and a free-text expertise ("Astrophysicist"); profile pages list a user's articles; owners create and delete articles.

Built in 2016 as an App Academy capstone named ELI5ience (Rails 4, React 0.14 + Flux, Heroku), then rebuilt in 2026: Rails 8.1 JSON API, React 19 + TypeScript SPA built with Vite, Postgres 18, and a Playwright acceptance suite that also ran against the 2016 app. Deployed with Kamal to a single small VM (`docs/deploy.md`). The rebuild plan is `docs/upgrade-plan.md`; the 2016 code is at the `legacy-baseline` tag.

## Development

The host needs only Docker (with the compose plugin). Do not install Ruby on the host: all Ruby and Rails commands run through `docker compose`.

```sh
docker compose up                             # db:prepare, then Rails on http://localhost:3000 plus the Vite dev server (hot reload); health check: /up
docker compose run --rm app bin/rails db:seed # seed data (idempotent)
docker compose run --rm app bin/rails db:test:prepare test    # tests
docker compose run --rm app bin/rubocop       # lint
docker compose run --rm app bin/brakeman      # static security scan
docker compose run --rm app bin/bundler-audit # gem vulnerability audit
docker compose run --rm app bin/rails console # any other Rails command
docker compose down                           # stop (keeps the database, gem and node_modules volumes; add -v to wipe them)
```

- Stack: Ruby 4.0, Rails 8.1, Postgres 18, Node 24 (see `.node-version`). Gems and `node_modules` live in named volumes, so the first run is slower. The compose entrypoint reinstalls npm packages when `package-lock.json` changes.
- `docker compose up` also runs the Vite dev server (`bin/dev` starts both). Edits under `app/frontend/` hot reload in the browser. Host ports are `APP_PORT` (Rails, default 3000) and `VITE_PORT` (Vite, default 3036), e.g. `APP_PORT=3041 VITE_PORT=3042 docker compose -p mine up`.
- There is no Rails credentials file or `config/master.key`. Production secrets come from ENV; deploys are described in `docs/deploy.md`.
- The legacy app (for the e2e baseline) runs separately on port 3001; see `docker/legacy/README.md` on the `legacy-baseline` tag.

### Frontend

The frontend (React 19, TypeScript, Vite, TanStack Query, React Router, Bootstrap 5 via Sass) is in `app/frontend/`. The npm scripts can run on the host (Node 24) or in the container (`docker compose run --rm app npm run lint`):

```sh
npm ci              # install packages
npm run dev         # Vite dev server alone (docker compose up already runs it)
npm run build       # production build into public/vite (also run by rails assets:precompile)
npm run typecheck   # tsc --noEmit
npm run lint        # eslint
npm test            # vitest (jsdom + React Testing Library)
npm run test:coverage  # same, plus the 100% coverage gate on app/frontend/lib/ (CI runs this)
```

The e2e suite is separate: see `e2e/README.md`.

## Original design docs

The 2016 design docs are in [`docs/ogdocs.md`](./docs/ogdocs.md). They are historical; `docs/api.md` and `db/schema.rb` are current.
