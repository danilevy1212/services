# Services

This repository contains Docker Compose definitions for self-hosted services on an arm64 Raspberry Pi. Each top-level directory contains a `compose.yaml` with one or more services. The repository has no build system, test suite, linter, or CI.

## Layout and deploy flow

- Each service directory contains a `compose.yaml` and, when necessary, a `.env.example` file. Git ignores the real `.env` files.
- `watchtower/` runs Watchtower with `nickfedor/watchtower:latest`, a maintained fork of the archived `containrrr/watchtower`. It mounts `/var/run/docker.sock` and checks labeled containers daily at 04:00 America/New_York (`WATCHTOWER_SCHEDULE: "0 0 4 * * *"`). It updates only containers with the `com.centurylinklabs.watchtower.enable: "true"` label (`WATCHTOWER_LABEL_ENABLE: "true"`), removes old images (`WATCHTOWER_CLEANUP: "true"`), and enables lifecycle hooks (`WATCHTOWER_LIFECYCLE_HOOKS: "true"`).
- Start Watchtower with `cd watchtower && docker compose up -d`.
- The labeled services are caddy, freshrss, jellyfin, the mcp-gateway `gateway` service, openwebui, pihole, pyload-ng, qbittorrent, both valkey and searxng in searnxg, and syncthing. Labels on existing containers take effect only after those containers are recreated with `docker compose up -d` in the service directory.
- Watchtower updates images only. Changes to a service's `compose.yaml` (environment variables, ports, volumes, labels) still require `docker compose up -d` in that service's directory.
- `dondominio/` is not labeled for Watchtower because it builds from a local `Dockerfile`. To rebuild it, run `docker compose up -d --build` in the `dondominio/` directory.

## Environment variables

- The `compose.yaml` files get required secrets and URLs from variables with the `${VAR:?Missing ...}` syntax. Docker Compose reads these variables from a `.env` file in the same directory.
- Before you run a compose command in a directory with a `.env.example` file, create `.env` with `cp .env.example .env`.
- When you add a required variable, add it to `compose.yaml` and to `.env.example`.
- In `dondominio`, the variables are `Dockerfile` build arguments. `searnxg` uses the `SEARXNG_SECRET` variable.
- The directories with `.env` files are `dondominio`, `jellyfin`, `pihole`, and `searnxg`.

## Host-specific assumptions

- The bind mounts use absolute Raspberry Pi paths under `/media/ext1/...`. These paths do not exist on other machines. Do not change them.
- The LinuxServer-based services set `PUID=1000`, `PGID=1000`, and `TZ=America/New_York`.
- `caddy` uses `network_mode: host` and reverse-proxies `*.dlevym.me` to `localhost:<port>`. To add an HTTP service, update `caddy/Caddyfile`. The new compose file must publish the port on the host.
- `pihole/compose.yaml` binds `./../../etc-pihole` and `./../../etc-dnsmasq.d`. These paths resolve to `etc-pihole` and `etc-dnsmasq.d` in the directory two levels above `pihole/`.
- Keep image tags arm64-compatible (`arm64v8/...` or multi-arch).
- Keep the fixed `container_name` values unique. Commands such as `docker exec pihole ...` use these names.

## Service-specific notes

- `pihole/compose.yaml` defines Watchtower lifecycle hook labels that run the old `pihole -g` step before an image update. The labels are `com.centurylinklabs.watchtower.lifecycle.pre-update: "pihole -g"` with `com.centurylinklabs.watchtower.lifecycle.pre-update-timeout: "5"` (minutes). The command runs inside the running pihole container only when Watchtower is about to install an image update.
- `dondominio/script/dondomcli.sh` is a local copy of the upstream client. The file includes the source URL and a local fix for `wget` argument parsing. Keep the local copy. Do not switch to a download at build time.
- `searnxg/` mounts `settings.yml` and `limiter.toml` as read-only files and uses a `valkey` sidecar. `settings.yml` sets the valkey URL to `valkey://valkey:6379/0`.
- `openwebui/` does not appear in the README service list, but it is labeled for Watchtower.
