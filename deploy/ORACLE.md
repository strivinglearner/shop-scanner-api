# Deploy shop-scanner-api on Oracle Cloud Always Free (ARM)

Starts at "Oracle account created". Render keeps running until step 9.
Result: https://<ip-with-dashes>.sslip.io serving the API with automatic HTTPS, no cold starts.

Nothing here costs money if you stay on Always Free shapes: VM.Standard.A1.Flex (up to 4 OCPU / 24 GB total), 1 public IP, <=200 GB boot/block storage. Keep the account on the "Always Free" tier; do not click Upgrade.

## 1. Create the VM (Console)
1. Compute > Instances > Create instance. Name `shop-scanner-api`.
2. Image: Canonical Ubuntu 22.04 (aarch64). Shape: Ampere > VM.Standard.A1.Flex, 1 OCPU, 6 GB RAM (plenty; stays inside the free pool).
3. Networking: use the default VCN/public subnet, "Assign a public IPv4 address" = on.
4. SSH keys: "Generate a key pair" and download the private key (or paste your own public key). Boot volume: default 50 GB.
5. Create. If you get "Out of capacity for shape A1", retry later or pick another availability domain; this is common on Always Free.
6. Note the public IP, e.g. 203.0.113.10. Your hostname is 203-0-113-10.sslip.io (dots become dashes). sslip.io resolves it with no domain purchase and lets Caddy get a real certificate.
   Make the IP permanent: Instance > Attached VNICs > IPv4 addresses > edit, "Reserved public IP" (free while attached). Otherwise a stop/start can change it.

## 2. Open ports 80 and 443 (security list)
Networking > VCN > Subnet > Default Security List > Add Ingress Rules:
- Source CIDR 0.0.0.0/0, TCP, destination port 80
- Source CIDR 0.0.0.0/0, TCP, destination port 443
Port 22 (SSH) is already open. Do not open 10000; Caddy is the only public entry.

## 3. SSH in and set the OS firewall
Oracle Ubuntu images ship iptables rules that block 80/443 even after the security list is open.
```
ssh -i ~/path/key ubuntu@203.0.113.10
sudo iptables -I INPUT 6 -m state --state NEW -p tcp --dport 80 -j ACCEPT
sudo iptables -I INPUT 6 -m state --state NEW -p tcp --dport 443 -j ACCEPT
sudo apt-get update && sudo apt-get install -y iptables-persistent   # answer Yes to save rules
sudo netfilter-persistent save
```

## 4. Install Docker
```
curl -fsSL https://get.docker.com | sudo sh
sudo usermod -aG docker ubuntu && exit     # log back in so the group applies
docker version && docker compose version
```

## 5. Get the code
```
git clone https://github.com/strivinglearner/shop-scanner-api.git
cd shop-scanner-api
cp deploy/env.example .env && chmod 600 .env
```

## 6. Fill in .env (what carries over from Render)
Render holds these as environment variables (Render dashboard > shop-scanner-api > Environment). Copy the same values:
- DATABASE_URL: the Neon Postgres URL. The data lives in Neon, not on Render, so nothing to migrate. Both Render and Oracle can point at the same database during the switch.
- SECRET_KEY_BASE: copy the same value (only signs cookies/sessions; admin uses Basic auth, so a new one is also fine).
- ADMIN_PASSWORD: the same admin password (Vault entry "Shop Scanner admin (Render)"). ADMIN_USER=admin.
- CORS_ORIGINS: https://shop-scanner-app.pages.dev
- API_HOST: 203-0-113-10.sslip.io (your IP with dashes)
Edit with `nano .env`. Never commit it.

No persistent disk is needed. The container is stateless; Caddy stores its certificates in the `caddy_data` volume (keep it, or you will re-request certs).

## 7. Build and start
```
docker compose up -d --build
docker compose logs -f api     # wait for "Listening on http://0.0.0.0:10000", Ctrl+C
```
The build runs on the ARM VM itself (the Dockerfile is multi-arch). First build takes a few minutes. Startup runs `db:migrate` and an idempotent `db:seed` (seeds only an empty database), so it will not duplicate Neon's data.

## 8. Verify (before cutover)
```
curl -s https://203-0-113-10.sslip.io/up -o /dev/null -w "%{http_code}\n"             # 200
curl -s https://203-0-113-10.sslip.io/api/products | head -c 200                       # JSON
curl -s -o /dev/null -w "%{http_code}\n" https://203-0-113-10.sslip.io/admin/products  # 401
curl -s -o /dev/null -w "%{http_code}\n" -X POST https://203-0-113-10.sslip.io/api/products   # 404
```
Then open /admin/products in a browser and sign in as admin. If the certificate is not issued, check `docker compose logs caddy`: ports 80/443 must be open in both the security list and iptables (steps 2 and 3).

## 9. Cutover
1. In the shop-scanner-app repo, edit `config.js`: `export const API_BASE='https://203-0-113-10.sslip.io';` and push to main. Redeploy Cloudflare Pages.
2. Load https://shop-scanner-app.pages.dev and confirm products appear immediately.
3. Wait a day, then suspend (not delete) the Render service. Delete it later once Oracle has been stable. The Neon database stays as is.

## 10. Operate
- Update: `cd shop-scanner-api && git pull && docker compose up -d --build`
- Logs: `docker compose logs --tail 100 api`
- Auto-restart: `restart: unless-stopped` plus Docker enabled at boot (default).
- Oracle reclaims Always Free instances that sit idle for 7 days (CPU, network and memory all under about 20%). A public API gets some traffic, but if you worry, keep the account active and check the instance monthly.
- Backups: Neon keeps point-in-time history on the free plan; nothing is stored on the VM.

## Optional: local Postgres instead of Neon
Not needed. If wanted later: add a `postgres:16` service with a named volume, `pg_dump "$NEON_URL" > dump.sql`, restore into it, and change DATABASE_URL. Neon is simpler and already backed up.
