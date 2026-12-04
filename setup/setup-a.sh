#!/usr/bin/env bash
# Week 6 task A on server A (dev-kalle): Docker, SearXNG container, nginx reverse proxy.
# Run: sudo bash ~/linux-week6/setup/setup-a.sh
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "run with sudo"; exit 1; }

REPO="$(cd "$(dirname "$0")/.." && pwd)"
SITE=/etc/nginx/sites-available/week-1
IP=46.62.229.94

echo "== docker (Ubuntu's docker.io package, includes docker-proxy)"
DEBIAN_FRONTEND=noninteractive apt-get install -y -q docker.io
systemctl enable --now docker
docker --version

echo "== searxng image and container"
docker pull searxng/searxng:latest
install -d -m 755 /opt/searxng/config
if ! docker container inspect searxng &>/dev/null; then
    # -p 127.0.0.1:8080:8080: docker-proxy listens on localhost only, so the
    # container is reachable from the internet only through nginx
    docker run -d --name searxng --restart unless-stopped \
        -p 127.0.0.1:8080:8080 \
        -v /opt/searxng/config:/etc/searxng \
        -e SEARXNG_BASE_URL="http://$IP/salainenhakukone/" \
        searxng/searxng:latest
fi
for _ in $(seq 1 30); do curl -fsS -o /dev/null http://127.0.0.1:8080/ && break; sleep 2; done

echo "== nginx: /salainenhakukone/ in the existing site"
install -m 644 "$REPO/nginx/viikko6.conf" /etc/nginx/snippets/viikko6.conf
if ! grep -q 'snippets/viikko6.conf' "$SITE"; then
    cp -p "$SITE" /root/week-1.before-viikko6
    sed -i '/include snippets\/viikko5\.conf;/a\	include snippets/viikko6.conf;' "$SITE"
fi
if nginx -t; then
    systemctl reload nginx
else
    echo "nginx -t failed, restoring"; cp -p /root/week-1.before-viikko6 "$SITE"; exit 1
fi

echo "== check"
docker ps
docker stats --no-stream
ss -ltnp | grep 8080
curl -s -o /dev/null -w "http://$IP/salainenhakukone/ -> %{http_code}\n" "http://127.0.0.1/salainenhakukone/"
