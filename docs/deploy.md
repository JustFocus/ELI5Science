Production deploy
=================

`https://eli5science.app` runs on one GCP e2-micro VM (free tier, 1 GB RAM, static IP `34.41.85.118`) with [Kamal](https://kamal-deploy.org): the app container, a Postgres 18 accessory and kamal-proxy (Let's Encrypt TLS). Config: `config/deploy.yml`, `.kamal/secrets`.

Sizing and budget
-----------------

This is a toy site with almost no traffic, so it runs on the smallest free box:

*   GCP e2-micro free tier: the VM must be in `us-west1`, `us-central1` or `us-east1`, with a **standard persistent disk** (the console defaults to balanced, which is not free) of 30 GB or less. Free egress is 1 GB/month. Fallback if GCP stops working out: AWS Lightsail 1 GB (~$7/mo).
*   Memory budget about 400-600 MB: one Puma process in single mode (no `WEB_CONCURRENCY`, 3 threads, about 95 MB), Postgres tuned small (the db accessory's `cmd`), kamal-proxy, and a 2 GB swap file. Solid Queue is off (it would fork four more processes, about +130 MB); set `SOLID_QUEUE_IN_PUMA` when a feature needs jobs.
*   Images are built in CI, so no build runs on the 1 GB box.
*   No backups: the data has no value, and recovery is a fresh database volume plus `db:seed` (see the end of this file). `db:seed` must stay idempotent because it runs on every boot.

How deploys happen
------------------

`.github/workflows/deploy.yml` runs `bin/kamal setup` (a deploy that also boots any missing accessory) after CI passes on a push to `master`: it builds the image on the runner, pushes it to `ghcr.io/justfocus/eli5science`, and the server only pulls it. Run the workflow by hand (Actions > Deploy > Run workflow) to redeploy.

On every boot the container runs `db:prepare db:seed` (`bin/docker-entrypoint`). The seeds are idempotent, so the demo content always exists.

GitHub Actions secrets (repo settings):

*   `SSH_PRIVATE_KEY` - private half of the `eli5science-deploy` key; the public half is in the VM's SSH keys metadata for user `deploy`.
*   `SECRET_KEY_BASE` - `openssl rand -hex 64`. Changing it logs everyone out.
*   `POSTGRES_PASSWORD` - set once when the db accessory first boots; changing it later needs `ALTER USER` in Postgres too.

The registry password is the workflow's own `GITHUB_TOKEN`. There is no `config/master.key` or Rails credentials file; secrets come from ENV.

New server
----------

1.  GCP: e2-micro in `us-central1` (same region as the static IP), Debian, **standard persistent disk** 30 GB or less, "Allow HTTP" and "Allow HTTPS" traffic. On the VM edit page, add the deploy public key under SSH Keys with `deploy` as its comment (`ssh-ed25519 AAAA... deploy`): the console takes the username from the comment, and creates the user with sudo.
2.  DNS (Cloudflare): A records `@` and `www` to the IP, "DNS only" (grey cloud) so kamal-proxy can get its Let's Encrypt certificates. `.app` is HSTS-preloaded, so browsers load nothing until HTTPS works.
3.  Docker and swap (as `deploy`):

    ```sh
    curl -fsSL https://get.docker.com | sudo sh
    sudo usermod -aG docker deploy
    sudo fallocate -l 2G /swapfile && sudo chmod 600 /swapfile && sudo mkswap /swapfile && sudo swapon /swapfile
    echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
    ```

4.  Run the Deploy workflow.

Operating it
------------

Kamal needs Ruby, so run it through compose with the deploy key and the secrets in your environment, for example:

```sh
docker compose run --rm -v ~/.ssh/eli5science_deploy:/home/rails/.ssh/id_ed25519:ro \
  -e KAMAL_REGISTRY_PASSWORD -e SECRET_KEY_BASE -e POSTGRES_PASSWORD app bin/kamal logs
```

Aliases in `config/deploy.yml`: `logs`, `console`, `shell`, `dbc`. For a quick look, plain SSH also works (`ssh deploy@34.41.85.118`, then `docker ps`, `docker logs kamal-proxy`, or `docker exec <web container> ./bin/rails runner ...`).

The owner keeps a copy of the production secrets outside the repo (`~/.config/eli5science/production.env`, readable only by them); GitHub secrets cannot be read back.

A container takes about 65 s to become healthy on the e2-micro (`deploy_timeout` in `config/deploy.yml` explains why), and a full deploy about 2.5 minutes.

Smoke test
----------

The whole Playwright suite runs against production when the database is a fresh seed (the visual specs need the seed ids), from `e2e/`:

```sh
date -u +%FT%TZ   # note the start time
docker run --rm --network host --ipc host -v "$PWD:/e2e" -w /e2e \
  -e BASE_URL=https://eli5science.app mcr.microsoft.com/playwright:v1.65.0-noble npx playwright test
```

The functional specs create users, articles and comments on the live site. Delete them right after the run, in the web container, with the start time:

```ruby
t = Time.utc(2026, 12, 2, 22, 39, 45)
ActiveRecord::Base.transaction do
  [Improvement, Comment, Annotation, Article, User].each { |m| m.where(created_at: t..).destroy_all }
end
```

Afterwards the counts should match a fresh seed (11 users, 18 articles, 59 annotations, 35 improvements, 59 comments, 114 article votes, 113 comment votes; `test/integration/seeds_test.rb` has the current numbers).

There are no backups by design. To start over: `bin/kamal accessory remove db`, delete `/home/deploy/eli5science-db/data` on the server (the db accessory's `data` directory), then `bin/kamal accessory boot db` and redeploy; the seeds restore the demo content.
