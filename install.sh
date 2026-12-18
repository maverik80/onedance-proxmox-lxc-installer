#!/usr/bin/env bash
set -Eeuo pipefail

REPO="maverik80/onedance-proxmox-lxc-installer"
BRANCH="main"
BASE="https://raw.githubusercontent.com/${REPO}/${BRANCH}"
WORK="$(mktemp -d /tmp/onedance-lxc-installer.XXXXXX)"
cleanup(){ rm -rf "$WORK"; }
trap cleanup EXIT
need(){ command -v "$1" >/dev/null 2>&1 || { echo "Comando mancante: $1" >&2; exit 1; }; }

[[ $EUID -eq 0 ]] || { echo "ERRORE: eseguire dalla shell PVE come root." >&2; exit 1; }
for c in curl tar bash base64 gzip; do need "$c"; done
echo "======================================================"
echo " ONE DANCE - INSTALLER PROXMOX LXC"
echo " Repository: ${REPO} (${BRANCH})"
echo "======================================================"

download(){
  local path="$1"
  mkdir -p "$WORK/$(dirname "$path")"
  echo "Download: $path"
  curl --fail --location --silent --show-error --retry 3 --retry-delay 2 -H "Cache-Control: no-cache" "$BASE/$path?nocache=$(date +%s%N)" -o "$WORK/$path"
}
download install_proxmox.sh
grep -q 'ACTIVE_STORES' "$WORK/install_proxmox.sh" || { echo "Installer scaricato non aggiornato/incompleto: interrompo." >&2; exit 1; }
download server/onedance_server.py.gz.b64
download server/requirements.txt
download scripts/onedance-backup
download scripts/onedance-update
download scripts/onedance-restore

echo "Verifica archivio sorgente..."
base64 -d "$WORK/server/onedance_server.py.gz.b64" > "$WORK/server/onedance_server.py.gz"
gzip -t "$WORK/server/onedance_server.py.gz"
gzip -dc "$WORK/server/onedance_server.py.gz" > "$WORK/server/onedance_server.py"
grep -q 'VERSION = "0.5.2"' "$WORK/server/onedance_server.py" || { echo "Versione sorgente inattesa: installazione annullata." >&2; exit 1; }
chmod 0755 "$WORK/install_proxmox.sh" "$WORK/scripts/"*
chmod 0644 "$WORK/server/onedance_server.py" "$WORK/server/requirements.txt"
bash -n "$WORK/install_proxmox.sh"
if command -v python3 >/dev/null 2>&1; then
  python3 -m py_compile "$WORK/server/onedance_server.py"
fi
rm -f "$WORK/server/onedance_server.py.gz.b64" "$WORK/server/onedance_server.py.gz"
echo "Controlli preliminari superati. Avvio procedura guidata."
bash "$WORK/install_proxmox.sh"
