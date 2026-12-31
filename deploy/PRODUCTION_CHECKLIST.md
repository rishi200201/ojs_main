# BJISA Production Go-Live Checklist

This folder (`deploy/`) packages **Balthy Journal of Intelligent Systems and Applications (BJISA)** for production deployment using Docker Compose, Nginx, PHP 8.3-FPM, MariaDB 11.4, dedicated queue worker, and scheduled task runner.

## 1. Secrets & Config
- [ ] Copy `.env.example` to `.env` and set strong random passwords for `DB_PASSWORD`, `DB_ROOT_PASSWORD`, and real `SMTP_*` credentials.
- [ ] Copy `config.prod.TEMPLATE.inc.php` to `config.prod.inc.php`.
- [ ] Replace `bjisa.example.org` in `nginx.conf` and `config.prod.inc.php` (`base_url`, `allowed_hosts`, `oai.repository_id`).
- [ ] Generate unique secrets:
  - `app_key`: run `php lib/pkp/tools/appKey.php generate` (or copy from existing `config.inc.php` if migrating your database!)
  - `salt`, `api_key_secret`, `altcha_hmackey`: `openssl rand -hex 32`
- [ ] Set `DB_PASSWORD` in both `.env` and `config.prod.inc.php` (`[database].password`).

## 2. TLS / HTTPS & DNS
- [ ] Point DNS `A`/`AAAA` record for your domain to the production server.
- [ ] Provision TLS certificate (e.g., Let's Encrypt / Certbot) into `deploy/certs/fullchain.pem` and `deploy/certs/privkey.pem`.
- [ ] Verify HTTP redirects to HTTPS (`301`), and `Strict-Transport-Security` header is present.

## 3. Email Deliverability
- [ ] Configure real SMTP credentials (`noreply@yourdomain`).
- [ ] Add **SPF**, **DKIM**, and **DMARC** DNS records for your sending domain.
- [ ] Update the journal Contact Email & Phone under *Settings → Journal → Contact* (replace `admin@localhost.test`).

## 4. Launch & Migrate Data
- [ ] Start stack: `docker compose -f deploy/docker-compose.prod.yml up -d --build`
- [ ] If migrating from local MariaDB, export local DB (`mariadb-dump`) and import into prod `db`, copy `.runtime/ojs_files/*` into `ojs_files` volume, and keep the exact same `app_key`.
- [ ] Update any `index.php/bjisa` links if you enable `restful_urls = On`.

## 5. Security & Operations
- [ ] Rotate the `admin` account password immediately after first login.
- [ ] Confirm **ALTCHA** CAPTCHA works on Register, Login, and Lost Password, and email validation (`require_validation = On`) delivers confirmation links.
- [ ] Confirm `queue-worker` and `scheduler` containers stay `Up` and `failed_jobs` remains `0`.
- [ ] Schedule `deploy/backup.sh` via cron (e.g., `0 2 * * * /opt/bjisa/deploy/backup.sh`) and copy backups off-server (S3/Backblaze/R2).
- [ ] Test restoring one backup to a staging instance.

## 6. BJISA Editorial Launch Items
- [ ] Confirm publisher name spelling: **Varasiddhi Academic Press** vs *Varasisshi Academic Press* (`.docx` p.1).
- [ ] Confirm peer-review wording: **Double-Blind** vs *Single-Blind* label (`.docx` p.8).
- [ ] Add Editorial Board members under *Users & Roles* and *Editorial Masthead*.
- [ ] Configure a payment plugin (`Manual` bank details or `PayPal`) for the `$500 USD` APC if collecting payments inside OJS.
- [ ] Update `ISSN: In process` once assigned.
