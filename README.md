# One Dance Proxmox LXC Installer

Installer ufficiale per distribuire **One Dance Server 0.5.2** in un nuovo container Debian 12 su Proxmox VE.

## Installazione rapida

Dalla shell del nodo Proxmox (root):

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/maverik80/onedance-proxmox-lxc-installer/main/install.sh)"
```

Il bootstrap scarica i file direttamente da questo repository e avvia l'installazione guidata.

## Sicurezza e cautela

- Crea un **nuovo** LXC: non modifica container esistenti.
- Per il primo test scegliere un CTID libero (predefinito 1030), diverso dal container attuale 103.
- Genera chiavi amministrativa e di firma casuali e le mostra al termine: conservarle in modo sicuro.
- Non carica né pubblica configurazioni, database, token o credenziali.
- Richiede accesso Internet al nodo e al container.
- La configurazione OAuth pubblica predefinita è `https://onedance.duckdns.org`; modificarla solo se si usa un proprio dominio e si riconfigura anche il reverse proxy.

## Dopo l'installazione

Nel container:
- servizio: `systemctl status onedance`
- log: `journalctl -u onedance -n 100 --no-pager`
- health: `curl -fsS http://127.0.0.1:8765/health`
- configurazione: `/etc/onedance/server.env`
- database: `/var/lib/onedance/onedance.sqlite3`
- backup: `onedance-backup`

Il server ascolta sulla porta TCP 8765. Per l'accesso OAuth esterno configurare il reverse proxy HTTPS con supporto WebSocket verso l'IP del container.

## Limiti di verifica

Sono inclusi controlli statici su Bash e Python. Non è dichiarata una prova end-to-end su ogni versione/configurazione Proxmox: eseguire il primo test su un CTID nuovo e verificare rete, storage, template, health e OAuth prima di migrare o sostituire qualsiasi server esistente.
