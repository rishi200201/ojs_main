# Deploy BJISA on Railway Free Tier ($0/month)

This setup runs **Balthy Journal of Intelligent Systems and Applications (BJISA)** on **Railway Free Tier** (`$5/month` free credit, no credit card, sleeps when idle and wakes on traffic).

## Important Free-Tier Limits
* **Up to 3 services, 1 project, 0.5 GB RAM per service** — enough for **BJISA Web (Apache + PHP 8.3)** + **MySQL/MariaDB**.
* **Only 1 persistent volume (0.5 GB max) on Free plan:**
  * Put that 1 volume on **MySQL/MariaDB** so your database never resets — OR, even better, host your **MySQL** free on an external free provider (e.g., Aiven / TiDB Cloud Serverless) and mount Railway's 1 volume at **`/var/ojs/files`** so **both** your DB *and* uploaded manuscript PDFs persist forever!
  * *(Your official BJISA & Varasiddhi logos live inside `plugins/themes/bjisa/images/`, so they never disappear on redeploy.)*
* Note: Railway Free sleeps services after 5–10 min idle; the first visit after sleep takes ~3–6 seconds to wake up.

---

## Step 1 — Export Your Local BJISA Database (Windows PowerShell)
Run inside `f:\ojs main`:
```powershell
& '.\.runtime\mariadb\bin\mariadb-dump.exe' -h 127.0.0.1 -P 3306 -u ojs -pbalthy123 --single-transaction ojs > bjisa-db.sql
```
Also copy the `app_key = "..."` value from `ojs-3.5.0-7\config.inc.php` (you will paste it into Railway Variables so existing encrypted data stays valid).

---

## Step 2 — Push Project to a Private GitHub Repo
`.gitignore` and `.dockerignore` already exclude `.runtime/`, local secrets, caches, `config.inc.php`, and `*.sql`.
```powershell
git init
git add .
git commit -m "BJISA OJS 3.5.0-7 with Railway free-tier setup"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/bjisa-ojs.git
git push -u origin main
```

---

## Step 3 — Create Project & Database on Railway
1. Go to https://railway.com → **New Project**.
2. Click **+ New → Database → Add MySQL** *(or MariaDB template — do **not** pick MongoDB)*.

---

## Step 4 — Add the BJISA Backend Service
1. In the same Railway project, click **+ New → GitHub Repo** and select `bjisa-ojs`.
2. In the new service's **Settings → Build**:
   * **Dockerfile Path:** `Dockerfile.railway`
3. In **Settings → Networking**:
   * Click **Generate Domain** (gives you `https://your-app.up.railway.app`).
4. In **Variables**, add:
   | Variable | Value |
   | :--- | :--- |
   | `MYSQLHOST` | `${{MySQL.MYSQLHOST}}` *(or your DB service name)* |
   | `MYSQLPORT` | `${{MySQL.MYSQLPORT}}` |
   | `MYSQLDATABASE` | `${{MySQL.MYSQLDATABASE}}` |
   | `MYSQLUSER` | `${{MySQL.MYSQLUSER}}` |
   | `MYSQLPASSWORD` | `${{MySQL.MYSQLPASSWORD}}` |
   | `APP_KEY` | *(paste your `app_key` from local `config.inc.php`)* |
   | `SALT` | *(random 48-char hex)* |
   | `API_KEY_SECRET` | *(random 64-char hex)* |
   | `ALTCHA_ENABLED` | `on` |
   | `ALTCHA_HMACKEY` | *(random 64-char hex)* |
   | `OJS_INSTALLED` | `On` |

   *(Optional for real email sending later — add `SMTP_HOST`, `SMTP_PORT`, `SMTP_AUTH=tls`, `SMTP_USER`, `SMTP_PASSWORD`, `SMTP_FROM`. Without `SMTP_HOST`, OJS safely logs emails to Railway logs instead of failing.)*

5. *(If using Railway's 1 volume for uploads with an external DB)*: click **+ Add Volume**, mount path `/var/ojs/files`.

---

## Step 5 — Import `bjisa-db.sql` into Railway MySQL
Grab the **Public Network** `MYSQL_PUBLIC_URL` from Railway's MySQL service (**Variables / Connect** tab) and run from PowerShell:
```powershell
Get-Content bjisa-db.sql -Raw | & '.\.runtime\mariadb\bin\mariadb.exe' -h PUBLIC_HOST -P PUBLIC_PORT -u root -pPUBLIC_PASSWORD railway
```
*(Wait for Railway to show **Active**, then open `https://your-app.up.railway.app/index.php/bjisa`!)*

---

## Step 6 — Immediately After First Login
1. Log in at `https://your-app.up.railway.app/index.php/bjisa/login`.
2. **Immediately change the `admin` password** (do NOT leave `balthy123` on a live public URL!).
3. Update **Settings → Journal → Contact** with your real editorial email & phone.
4. *(Optional)* Add your custom domain under **Settings → Networking → Custom Domain** (free automatic HTTPS!).
