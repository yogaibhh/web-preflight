# Installing CrowdSec + the firewall bouncer

Run this on the server as a user with sudo. For company servers: **ask
DevOps first**. The bouncer changes firewall rules, and a wrong setting can
lock you out of the server.

## 1. Engine (container)

```bash
cd server/crowdsec
cp .env.example .env
sed -i "s/^BOUNCER_KEY_FIREWALL=.*/BOUNCER_KEY_FIREWALL=$(openssl rand -hex 32)/" .env
chmod 600 .env
docker compose up -d
docker exec crowdsec cscli lapi status        # should say "successfully interact"
docker exec crowdsec cscli collections list    # collections from the compose file are installed
```

## 2. Turn on the Traefik access log

CrowdSec needs Traefik access logs to detect web attacks.

- **Coolify:** Servers > (server) > Proxy > Configuration. Make sure
  `--accesslog=true` and `--accesslog.format=json` are there. Restart the proxy.
- **Dokploy:** Traefik > File System `traefik.yml`, add
  `accessLog: { format: json }`. Restart Traefik.

Check: `docker logs --tail 5 coolify-proxy` (or `dokploy-traefik`) should
show one JSON line per request.

## 3. Firewall bouncer (on the host)

Follow CrowdSec's official package repository (packagecloud) for your
distro, then:

```bash
sudo apt install crowdsec-firewall-bouncer-nftables   # or -iptables
sudo nano /etc/crowdsec/bouncers/crowdsec-firewall-bouncer.yaml
#   api_url: http://127.0.0.1:8080/
#   api_key: <BOUNCER_KEY_FIREWALL from .env>
sudo systemctl restart crowdsec-firewall-bouncer
docker exec crowdsec cscli bouncers list    # "firewall" should be valid
```

## 4. Do not lock yourself out

Before testing, put your own IP on an allowlist:

```bash
docker exec crowdsec cscli allowlists create me -d "admin IPs"
docker exec crowdsec cscli allowlists add me <your-IP>
```

## 5. Regular checks

```bash
docker exec crowdsec cscli alerts list      # detected attacks
docker exec crowdsec cscli decisions list   # IPs currently blocked
docker exec crowdsec cscli metrics          # which logs are being read
```

If `cscli metrics` shows no lines from Traefik, step 2 is not working yet.
