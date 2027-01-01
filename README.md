# Balthy Journal of Intelligent Systems and Applications (BJISA)

Production-ready **Open Journal Systems (OJS) 3.5.0-7 LTS** deployment for **Balthy Journal of Intelligent Systems and Applications (BJISA)**, published by **Varasiddhi Vinayaka Academic Press**.

- **Live Site:** https://www.balthyjournals.com
- **Platform:** OJS `3.5.0-7` LTS (PHP 8.3 + MariaDB 11.x + Apache)
- **Theme:** Upgrade-safe child theme `plugins/themes/bjisa` (`v3.1.0.0`) — upstream OJS core PHP and GPL v3 license headers remain unmodified (only `plugins/generic/webFeed/templates/rss2.tpl` carries a 2-line PHP 8.3 `date_format` patch preventing an HTTP 500 when no issues are published yet).

## Repository Structure

```text
.
├── ojs-3.5.0-7/                          # OJS 3.5.0-7 LTS core (unmodified)
│   └── plugins/themes/bjisa/             # BJISA custom light scholarly child theme (v3.1.0.0)
│       ├── BjisaThemePlugin.php
│       ├── images/                       # Official BJISA & Varasiddhi Press logos
│       ├── js/bjisa-forms.js             # Mobile nav, password toggle, live form UX
│       ├── locale/en/locale.po
│       ├── styles/bjisa.css              # Modern light theme + print stylesheet
│       └── templates/frontend/components/# header, headerHead (SEO/OG), footer
├── deploy/                               # Docker / VPS production bundle (Nginx + PHP-FPM)
│   ├── Dockerfile
│   ├── docker-compose.prod.yml
│   ├── nginx.conf
│   ├── config.prod.TEMPLATE.inc.php
│   ├── .env.example
│   ├── backup.sh
│   ├── PRODUCTION_CHECKLIST.md
│   └── railway/                          # Railway container & automation assets
│       ├── apache-ojs.conf               # Hardened VirtualHost (HSTS, COOP, gzip, caching)
│       ├── railway-entrypoint.sh         # Config generator & idempotent auto-bootstrap
│       ├── bootstrap-bjisa.php           # BJISA journal, sections, policies & theme setup
│       ├── backup-railway.ps1            # On-demand MariaDB backup helper (Windows)
│       └── RAILWAY_DEPLOY.md             # Step-by-step Railway deployment guide
├── Dockerfile.railway                    # Railway root Dockerfile (PHP 8.3 + Apache + OPcache)
├── railway.json                          # Railway build, healthcheck & restart config
├── start-ojs.ps1 / start-ojs.bat         # Local portable Windows start scripts
├── stop-ojs.ps1 / stop-ojs.bat           # Local portable Windows stop scripts
└── .github/workflows/bjisa-ci.yml        # Automated CI checks (syntax, JSON, secret guard)
```

## Local Development (Windows Portable Runtime)

Local binaries and secrets stay inside `.runtime/` (gitignored).

```powershell
# Start MariaDB + PHP built-in server on http://127.0.0.1:8000
.\start-ojs.bat

# Stop local services
.\stop-ojs.bat
```

## Deploying to Railway

1. Connect this GitHub repository (`main` branch) to Railway. `railway.json` automatically builds `Dockerfile.railway`.
2. Attach a **MariaDB 11.x** service with a persistent volume mounted at `/var/lib/mysql`.
3. Configure environment variables on the web service (never commit secrets to Git):
   - Database: `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD` (reference MariaDB variables)
   - App & security: `APP_URL`, `ALLOWED_HOSTS`, `OAI_REPOSITORY_ID`, `APP_KEY`, `SALT`, `API_KEY_SECRET`, `COOKIE_ENCRYPTION=On`, `ALTCHA_ENABLED=on`, `ALTCHA_HMACKEY`
   - Bootstrap (first run only, idempotent): `AUTO_BOOTSTRAP=1`, `OJS_INSTALLED=On`, `OJS_ADMIN_USER`, `OJS_ADMIN_EMAIL`, `OJS_ADMIN_PASSWORD`
   - Optional SMTP mail: `SMTP_HOST`, `SMTP_PORT`, `SMTP_AUTH`, `SMTP_USER`, `SMTP_PASSWORD`, `SMTP_FROM`, `SMTP_DMARC_FROM`
4. See [deploy/railway/RAILWAY_DEPLOY.md](deploy/railway/RAILWAY_DEPLOY.md) for the full guide.

## Backups

- **Docker / VPS:** run [deploy/backup.sh](deploy/backup.sh) via cron.
- **Railway (Windows):** run [deploy/railway/backup-railway.ps1](deploy/railway/backup-railway.ps1) with a temporary Railway TCP proxy connection (delete the TCP proxy afterward so MariaDB stays private).

## Theme Customization

All visual branding, typography, SEO/Open Graph tags, print styles, and registration form enhancements live inside `ojs-3.5.0-7/plugins/themes/bjisa/`. Edit files there rather than modifying OJS core so future `3.5.x` security updates remain drop-in safe.

## Security & Production Checklist

- Secrets (`config.inc.php`, `.env`, `.runtime/`, `*.sql`, `*.docx`) are excluded via `.gitignore` and enforced by CI.
- Apache blocks direct web access to config files, lockfiles, backups, dotfiles, `dbscripts/`, `cache/`, `tools/`, and PHP execution in `public/`.
- Security headers enabled: `Strict-Transport-Security`, `X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`, `Permissions-Policy`, `Cross-Origin-Opener-Policy`.
- **Before accepting live manuscripts:**
  1. Rotate the default admin password to a strong unique password in OJS.
  2. Mount a persistent volume at `/var/ojs/files` (or migrate to S3/VPS storage) so uploaded PDFs survive redeploys.
  3. Configure SMTP credentials plus DNS `SPF`, `DKIM`, and `DMARC` records for reliable email delivery.
  4. Complete journal launch content (ISSN once assigned, Editorial Board, first issue, and payment gateway if collecting APCs).
  5. See [deploy/PRODUCTION_CHECKLIST.md](deploy/PRODUCTION_CHECKLIST.md) for the complete launch audit.

## License

OJS core is licensed under the GNU General Public License v3 (see `ojs-3.5.0-7/docs/COPYING`).
