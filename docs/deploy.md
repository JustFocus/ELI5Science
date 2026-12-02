Production deploy
=================

`https://eli5science.app` runs on one GCP e2-micro VM (free tier, 1 GB RAM, static IP `34.41.85.118`) with [Kamal](https://kamal-deploy.org): the app container, a Postgres 18 accessory and kamal-proxy (Let's Encrypt TLS). Config: `config/deploy.yml`, `.kamal/secrets`. Sizing decisions are in `docs/upgrade-plan.md` (Phase 4).

How deploys happen
------------------

`.github/workflows/deploy.yml` runs `bin/kamal setup` (a deploy that also boots any missing accessory) after CI passes on a push to `master`: it builds the image on the runner, pushes it to `ghcr.io/justfocus/eli5ience`, and the server only pulls it. Run the workflow by hand (Actions > Deploy > Run workflow) to redeploy.

On every boot the container runs `db:prepare db:seed` (`bin/docker-entrypoint`). The seeds are idempotent, so the demo content always exists.

GitHub Actions secrets (repo settings):

*   `SSH_PRIVATE_KEY` - private half of the `eli5ience-deploy` key; the public half is in the VM's SSH keys metadata for user `deploy`.
*   `SECRET_KEY_BASE` - `openssl rand -hex 64`. Changing it logs everyone out.
*   `POSTGRES_PASSWORD` - set once when the db accessory first boots; changing it later needs `ALTER USER` in Postgres too.

The registry password is the workflow's own `GITHUB_TOKEN`. There is no `config/master.key` or Rails credentials file; secrets come from ENV.

New server
----------

1.  GCP: e2-micro in `us-central1` (same region as the static IP), Debian, **standard persistent disk** 30 GB or less, "Allow HTTP" and "Allow HTTPS" traffic. Add the deploy public key under SSH Keys as `deploy:ssh-ed25519 ... eli5ience-deploy` (GCP creates the user with sudo).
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
docker compose run --rm -v ~/.ssh/eli5ience_deploy:/home/rails/.ssh/id_ed25519:ro \
  -e KAMAL_REGISTRY_PASSWORD -e SECRET_KEY_BASE -e POSTGRES_PASSWORD app bin/kamal logs
```

Aliases in `config/deploy.yml`: `logs`, `console`, `shell`, `dbc`.

There are no backups by design. To start over: `bin/kamal accessory remove db`, delete `/home/deploy/eli5ience-db/data` on the server (the db accessory's `data` directory), then `bin/kamal accessory boot db` and redeploy; the seeds restore the demo content.
