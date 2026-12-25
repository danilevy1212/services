# Services

A collection docker compose files constituting the services I currently self-host.

- **[Jellyfin](jellyfin/)** - Comfy, private and self-hosted media server.
- **[qbittorrent](qbittorrent/)** - Always online, remote torrent manager.
- **[syncthing](syncthing/)** - Decentralized p2p file sharing.
- **[freshrss](https://freshrss.org/index.html)** - FreshRSS is a self-hosted RSS and Atom feed aggregator.
- **[dondominio](https://github.com/dondominio/dondns-bash)** - Dynamic DNS for the Don Dominio DNS provider.
- **[caddy](https://hub.docker.com/_/caddy)** - Reverse proxy service.
- **[pi-hole](https://pi-hole.net/)** - Say no to ads and trackers, on the DNS level. It resolves `*.dlevym.me` to the Pi for LAN clients and exposes a temporary DoH endpoint until Pi-hole 7.0.
- **[pyload](https://pyload.net/)** - Free (as in freedom) direct link download manager.
- **[MCP Gateway](mcp-gateway/)** - Docker MCP gateway for managing multiple MCP servers.
- **[SearXNG](searnxg/)** - Privacy-respecting, hackable metasearch engine.
- **[Watchtower](watchtower/)** - Automatic container image updates.

## Watchtower

Watchtower checks the labeled containers every day at 04:00 America/New_York and restarts any whose image changed. Services opt in with the `com.centurylinklabs.watchtower.enable=true` label.

Start it once with:

```bash
cd watchtower
docker compose up -d
```

It only applies image updates. Changes to a service's `compose.yaml` still need `docker compose up -d` in that service's directory.
