# Pasang CrowdSec + firewall bouncer

Jalankan di server sebagai user dengan sudo. Untuk server kantor: **minta
izin DevOps dulu**. Bouncer mengubah aturan firewall, dan salah setel bisa
memblokir akses ke server.

## 1. Engine (container)

```bash
cd server/crowdsec
cp .env.example .env
sed -i "s/^BOUNCER_KEY_FIREWALL=.*/BOUNCER_KEY_FIREWALL=$(openssl rand -hex 32)/" .env
chmod 600 .env
docker compose up -d
docker exec crowdsec cscli lapi status        # harus "successfully interact"
docker exec crowdsec cscli collections list    # koleksi di compose terpasang
```

## 2. Aktifkan access log Traefik

CrowdSec butuh log akses Traefik untuk mendeteksi serangan web.

- **Coolify:** Servers > (server) > Proxy > Configuration. Pastikan ada
  `--accesslog=true` dan `--accesslog.format=json`. Restart proxy.
- **Dokploy:** Traefik > File System `traefik.yml`, tambahkan
  `accessLog: { format: json }`. Restart Traefik.

Cek: `docker logs --tail 5 coolify-proxy` (atau `dokploy-traefik`) harus
menampilkan baris JSON per request.

## 3. Firewall bouncer (di host)

Ikuti repositori resmi paket CrowdSec (packagecloud) untuk distro kamu,
lalu:

```bash
sudo apt install crowdsec-firewall-bouncer-nftables   # atau -iptables
sudo nano /etc/crowdsec/bouncers/crowdsec-firewall-bouncer.yaml
#   api_url: http://127.0.0.1:8080/
#   api_key: <isi BOUNCER_KEY_FIREWALL dari .env>
sudo systemctl restart crowdsec-firewall-bouncer
docker exec crowdsec cscli bouncers list    # "firewall" harus valid
```

## 4. Jangan sampai mengunci diri sendiri

Sebelum menguji, masukkan IP kamu ke allowlist:

```bash
docker exec crowdsec cscli allowlists create saya -d "IP admin"
docker exec crowdsec cscli allowlists add saya <IP-kamu>
```

## 5. Cek berkala

```bash
docker exec crowdsec cscli alerts list      # serangan yang terdeteksi
docker exec crowdsec cscli decisions list   # IP yang sedang diblokir
docker exec crowdsec cscli metrics          # log apa saja yang terbaca
```

Kalau `cscli metrics` tidak menunjukkan baris dari Traefik, langkah 2 belum
jalan.
