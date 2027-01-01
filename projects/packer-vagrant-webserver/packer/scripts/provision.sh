#!/usr/bin/env bash
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends nginx

cat >/var/www/html/index.html <<'HTML'
<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Packer + Vagrant</title>
  </head>
  <body>
    <h1>Packer + Vagrant web server</h1>
    <p>This Nginx page is served from a VM built with Packer and run with Vagrant.</p>
  </body>
</html>
HTML

systemctl enable nginx
systemctl restart nginx