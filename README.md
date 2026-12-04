# linux-week6: Docker, DNS and HTTPS

Linux course week 6, on my Hetzner server (46.62.229.94). Documentation with the screenshot:
http://46.62.229.94/viikko6/

- SearXNG in Docker behind nginx: http://46.62.229.94/salainenhakukone/
- HTTPS virtual host: https://srv062.dyn.oulu.net/ (also HTTP)
- HTTP-only virtual host: http://static.94.229.62.46.clients.your-server.de/ (Hetzner's DNS name for the IP)

| Path | What |
|------|------|
| `setup/setup-a.sh` | installs docker.io, runs `searxng/searxng:latest` on 127.0.0.1:8080, adds the nginx snippet |
| `setup/setup-b.sh` | installs the wildcard certificate, the two virtual hosts and their document roots |
| `nginx/viikko6.conf` | `/salainenhakukone/` reverse proxy, included in the existing site |
| `nginx/srv062.conf`, `nginx/hetzner-name.conf` | the virtual hosts |
| `site/` | the pages of both virtual hosts and `/viikko6/` |
| `screenshots/docker-ps-stats.png` | `docker ps` and `docker stats` with the container running |

The certificate's private key and the DynDNS password are not in this repository.
