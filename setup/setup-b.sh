#!/usr/bin/env bash
# Week 6 task B on server A: wildcard certificate and two name-based virtual hosts.
# The certificate files are in ~kalle/dyn-cert/certs (downloaded from tl.oamk.fi, not in git).
# Run: sudo bash ~/linux-week6/setup/setup-b.sh
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "run with sudo"; exit 1; }

REPO="$(cd "$(dirname "$0")/.." && pwd)"
SRC=/home/kalle/dyn-cert/certs

echo "== certificate (key readable by root only)"
install -d -m 755 /etc/ssl/dyn.oulu.net
install -m 644 -o root -g root "$SRC/dyn.oulu.net.pem" /etc/ssl/dyn.oulu.net/fullchain.pem
install -m 600 -o root -g root "$SRC/dyn.oulu.net.key" /etc/ssl/dyn.oulu.net/privkey.key

echo "== document roots (different for each virtual host)"
for d in srv062 hetzner-name; do
    install -d -m 2775 -o kalle -g www-data "/var/www/$d"
    install -m 664 -o kalle -g www-data "$REPO/site/$d/index.html" "/var/www/$d/index.html"
done

echo "== nginx virtual hosts"
for s in srv062 hetzner-name; do
    install -m 644 "$REPO/nginx/$s.conf" "/etc/nginx/sites-available/$s"
    ln -sf "/etc/nginx/sites-available/$s" "/etc/nginx/sites-enabled/$s"
done
if nginx -t; then
    systemctl reload nginx
else
    echo "nginx -t failed, disabling the new sites"
    rm -f /etc/nginx/sites-enabled/srv062 /etc/nginx/sites-enabled/hetzner-name
    exit 1
fi

echo "== firewall (443 is needed for HTTPS)"
ufw allow 443/tcp
ufw status | grep -E '^(80|443)'

echo "== remove the downloaded copy from kalle's home"
rm -rf /home/kalle/dyn-cert
ss -ltnp | grep -E ':(80|443) '
echo done
