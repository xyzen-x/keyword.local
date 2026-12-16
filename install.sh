#!/usr/bin/env bash
# Installs keyword.local and enables it on boot. Run with: sudo ./install.sh
set -euo pipefail
cd "$(dirname "$0")"
install -m 755 keyword-local /usr/local/bin/keyword-local
install -m 644 keyword-local.service /etc/systemd/system/keyword-local.service
systemctl daemon-reload
systemctl enable keyword-local.service
systemctl restart keyword-local.service
echo "Done. Try: sudo keyword-local add myapp 192.168.1.50:8080  ->  http://myapp.local"
