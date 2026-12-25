# Services

This repository targets an arm64 Raspberry Pi.

Update `README.md` and this file when a change affects the services, setup, or behavior they document.

## Deploy and environment

- Before you run a compose command in a directory with a `.env.example` file, create `.env` with `cp .env.example .env`.
- When you add a required variable, add it to `compose.yaml` and to `.env.example`.
- Watchtower label changes on existing containers take effect only after you recreate them with `docker compose up -d` in the service directory.
- `dondominio/` builds from a local `Dockerfile` and is not labeled for Watchtower. Rebuild it with `docker compose up -d --build` in `dondominio/`.

## Host-specific assumptions

- Do not change the bind mount paths under `/media/ext1/...`; they do not exist on other machines.
- New LinuxServer-based services set `PUID=1000`, `PGID=1000`, and `TZ=America/New_York`.
- `caddy` uses `network_mode: host` and reverse-proxies `*.dlevym.me` to `localhost:<port>`. To add an HTTP service, update `caddy/Caddyfile` and publish its port on the host.
- Do not normalize the relative bind paths in `pihole/compose.yaml` (`./../../etc-pihole`, `./../../etc-dnsmasq.d`); they intentionally resolve two levels above `pihole/`.
- Keep image tags arm64-compatible (`arm64v8/...` or multi-arch).
- Keep the fixed `container_name` values unique. Commands such as `docker exec pihole ...` use these names.

## Service-specific notes

- `pihole/compose.yaml` runs `pihole -g` before Watchtower installs an image update; keep that pre-update hook.
- `pihole/compose.yaml` sets `FTLCONF_misc_dnsmasq_lines` so Pi-hole resolves `*.dlevym.me` to `10.0.0.202`. Changing this requires recreating Pi-hole with `docker compose up -d` in `pihole/`.
- `pihole/compose.yaml` includes a temporary `doh-server` sidecar and `caddy/Caddyfile` exposes it through LAN-only `doh.dlevym.me`. Remove both after Pi-hole 7.0 ships native `dns.doh`.
- `dondominio/script/dondomcli.sh` is vendored and locally patched for `wget` argument parsing. Keep the local copy; do not download it at build time.
