# One Dance Proxmox LXC Installer

Installazione guidata del server One Dance 0.5.2 su un nuovo container Debian 12.

Dalla shell PVE come root:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/maverik80/onedance-proxmox-lxc-installer/main/install.sh)"
```

Lo script crea un nuovo LXC e non modifica container esistenti. Per il primo test usare un CTID libero diverso da 103. Il reverse proxy HTTPS deve puntare all'IP del nuovo container sulla porta 8765 e supportare WebSocket.

Percorsi nel container:
- Codice: `/opt/onedance/server`
- Configurazione: `/etc/onedance/server.env`
- Database SQLite: `/var/lib/onedance/onedance.sqlite3`
- Backup: `/var/backups/onedance`

Il server viene distribuito con i requisiti minimi runtime FastAPI e Uvicorn; il database viene inizializzato automaticamente al primo avvio. Le chiavi sono generate localmente durante l'installazione e non vengono inviate a GitHub.

Comandi: `onedance-backup`; `onedance-restore /var/backups/onedance/NOME.tar.gz`; aggiornamenti futuri verranno documentati nel repository.

Nota: verifiche statiche locali; non dichiarare collaudo end-to-end su Proxmox senza averlo eseguito sul nodo reale.