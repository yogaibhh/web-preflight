# Production servers (layer 6)

| Folder | What it does | Runs on |
|---|---|---|
| `crowdsec/` | Detects + blocks attacker IPs | The app server |
| `uptime-kuma/` | Watches whether apps are up, Telegram alerts | ANOTHER server (a small one is enough) |
| `langfuse/` | Tracks AI feature quality and cost | Its own server (16 GB RAM) |

Every service only binds ports on `127.0.0.1`. Outside access goes through
an HTTPS reverse proxy, not open ports.

**Company servers:** everything in this folder needs DevOps approval. Never
install it quietly, even if you have SSH access.

## Uptime Kuma + Telegram (short version)

1. `cd uptime-kuma && docker compose up -d`, point a domain at `127.0.0.1:3001`.
2. Open it, create the admin account, turn on 2FA (Settings > Security).
3. Telegram: chat with @BotFather, `/newbot`, save the bot token. Send your
   bot a message, then in Uptime Kuma: Settings > Notifications > Setup
   Notification > Telegram, enter the token, press "Auto Get" for the Chat
   ID, then Test.
4. Add monitors per app:
   - HTTP(s) to `https://your-app/healthz`, 60 second interval, 2 retries.
   - HTTP(s) - Keyword on the home page, with the app title as the keyword.
   - Certificate Expiry: alert 14 days before the SSL certificate expires.
5. A public status page (optional) for your users.
