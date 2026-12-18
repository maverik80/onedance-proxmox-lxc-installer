#!/usr/bin/env bash
set -Eeuo pipefail
REPO="maverik80/onedance-proxmox-lxc-installer"
BRANCH="main"
BASE="https://raw.githubusercontent.com/${REPO}/${BRANCH}"
WORK="$(mktemp -d /tmp/onedance-lxc-installer.XXXXXX)"
cleanup(){ rm -rf "$WORK"; }
trap cleanup EXIT
need(){ command -v "$1" >/dev/null 2>&1 || { echo "Comando mancante: $1" >&2; exit 1; }; }
[[ $EUID -eq 0 ]] || { echo "Esegui dalla shell PVE come root." >&2; exit 1; }
need curl; need tar; need bash
echo "One Dance LXC Installer - download da GitHub"
for path in install_proxmox.sh server/onedance_server.py server/requirements.txt scripts/onedance-backup scripts/onedance-update scripts/onedance-restore README_ITALIANO.md; do
  mkdir -p "$WORK/$(dirname "$path")"
  echo "Download $path"
  curl --fail --location --silent --show-error "$BASE/$path" -o "$WORK/$path"
done
chmod 0755 "$WORK/install_proxmox.sh" "$WORK/scripts/"*
chmod 0644 "$WORK/server/"* "$WORK/README_ITALIANO.md"
echo "Verifica sintassi..."
bash -n "$WORK/install_proxmox.sh"
python3 -m py_compile "$WORK/server/onedance_server.py" 2>/dev/null || {
  echo "python3 non presente sul nodo: controllo Python rinviato al container." >&2
}
exec bash "$WORK/install_proxmox.sh"
