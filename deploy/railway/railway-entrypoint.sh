#!/usr/bin/env bash
set -euo pipefail

PORT="${PORT:-8080}"

# Bind Apache dynamically to Railway's injected $PORT (idempotent across restarts)
sed -i -E "s/^Listen [0-9]+/Listen ${PORT}/" /etc/apache2/ports.conf
sed -i -E "s/<VirtualHost \*:[0-9]+>/<VirtualHost *:${PORT}>/" /etc/apache2/sites-available/000-default.conf

# Read database connection vars (supports both Railway MySQL/MariaDB plugin vars and custom DB_* vars)
DB_HOST="${DB_HOST:-${MYSQLHOST:-127.0.0.1}}"
DB_PORT="${DB_PORT:-${MYSQLPORT:-3306}}"
DB_NAME="${DB_NAME:-${MYSQLDATABASE:-ojs}}"
DB_USER="${DB_USER:-${MYSQLUSER:-ojs}}"
DB_PASSWORD="${DB_PASSWORD:-${MYSQLPASSWORD:-}}"

APP_URL="${APP_URL:-}"
if [ -z "$APP_URL" ] && [ -n "${RAILWAY_PUBLIC_DOMAIN:-}" ]; then
  APP_URL="https://${RAILWAY_PUBLIC_DOMAIN}"
fi
APP_URL="${APP_URL:-http://localhost:${PORT}}"

# Extract bare hostname for allowed_hosts & OAI repository_id
APP_HOST="$(printf '%s' "$APP_URL" | sed -E 's#^https?://##; s#/.*$##; s#:[0-9]+$##')"
ALLOWED_HOSTS="${ALLOWED_HOSTS:-[\"${APP_HOST}\"]}"
OAI_REPO_ID="${OAI_REPOSITORY_ID:-${APP_HOST}}"

# Force SSL automatically when APP_URL uses https://
if printf '%s' "$APP_URL" | grep -q '^https://'; then
  FORCE_SSL="On"
else
  FORCE_SSL="Off"
fi

# Security keys (provide persistent values in Railway Variables!)
APP_KEY="${APP_KEY:-base64:$(php -r 'echo base64_encode(random_bytes(32));')}"
SALT="${SALT:-$(php -r 'echo bin2hex(random_bytes(24));')}"
API_KEY_SECRET="${API_KEY_SECRET:-$(php -r 'echo bin2hex(random_bytes(32));')}"
ALTCHA_HMACKEY="${ALTCHA_HMACKEY:-$(php -r 'echo bin2hex(random_bytes(32));')}"
ALTCHA_ENABLED="${ALTCHA_ENABLED:-off}"

# Email configuration: uses SMTP if SMTP_HOST is provided, otherwise logs safely
if [ -n "${SMTP_HOST:-}" ]; then
  EMAIL_DEFAULT="smtp"
  SMTP_ON="On"
  SMTP_PORT="${SMTP_PORT:-587}"
  SMTP_AUTH="${SMTP_AUTH:-tls}"
  SMTP_USER="${SMTP_USER:-}"
  SMTP_PASSWORD="${SMTP_PASSWORD:-}"
  SMTP_FROM="${SMTP_FROM:-noreply@${APP_HOST}}"
  SMTP_DMARC_FROM="${SMTP_DMARC_FROM:-Off}"
  REQUIRE_VALIDATION="${REQUIRE_VALIDATION:-On}"
else
  EMAIL_DEFAULT="log"
  SMTP_ON="Off"
  SMTP_PORT="587"
  SMTP_AUTH="tls"
  SMTP_USER=""
  SMTP_PASSWORD=""
  SMTP_FROM="noreply@${APP_HOST}"
  SMTP_DMARC_FROM="Off"
  REQUIRE_VALIDATION="${REQUIRE_VALIDATION:-Off}"
fi

COOKIE_ENCRYPTION="${COOKIE_ENCRYPTION:-On}"

write_config() {
  local INST_FLAG="$1"
  local SSL_FLAG="${2:-$FORCE_SSL}"
  local COOKIE_ENC_FLAG="${3:-$COOKIE_ENCRYPTION}"
  local URL_VAL="${4:-$APP_URL}"
  local HOSTS_VAL="${5:-$ALLOWED_HOSTS}"
  cat > /var/www/html/config.inc.php <<EOF
; <?php exit; // DO NOT DELETE?>
; Auto-generated at startup from Railway environment variables

[general]
app_key = "${APP_KEY}"
installed = ${INST_FLAG}
base_url = "${URL_VAL}"
strict = Off
session_cookie_name = OJSSID
session_lifetime = 7
session_samesite = Lax
time_zone = "UTC"
date_format_short = "Y-m-d"
date_format_long = "F j, Y"
datetime_format_short = "Y-m-d h:i A"
datetime_format_long = "F j, Y - h:i A"
time_format = "h:i A"
allow_url_fopen = Off
restful_urls = Off
allowed_hosts = '${HOSTS_VAL}'
trust_x_forwarded_for = On
show_upgrade_warning = On
enable_minified = On
enable_beacon = Off
sitewide_privacy_statement = Off
user_validation_period = 28
sandbox = Off

[database]
driver = mysqli
host = "${DB_HOST}"
port = ${DB_PORT}
username = "${DB_USER}"
password = "${DB_PASSWORD}"
name = "${DB_NAME}"
debug = Off

[cache]
default = file
path = cache/opcache
web_cache = Off
web_cache_hours = 1

[i18n]
locale = en
connection_charset = utf8

[files]
files_dir = /var/ojs/files
public_files_dir = public
public_user_dir_size = 5000
umask = 0022

[finfo]

[security]
cipher = aes-256-cbc
cookie_encryption = ${COOKIE_ENC_FLAG}
force_ssl = ${SSL_FLAG}
force_login_ssl = ${SSL_FLAG}
session_check_ip = Off
session_expire_on_close = Off
remember_me_lifetime = 30
encryption = sha1
salt = "${SALT}"
api_key_secret = "${API_KEY_SECRET}"
reset_seconds = 7200
allowed_html = "a[href|target|title],em,strong,cite,code,ul,ol,li[class],dl,dt,dd,b,i,u,img[src|alt],sup,sub,br,p"
allowed_title_html = "b,i,u,sup,sub"

[email]
default = ${EMAIL_DEFAULT}
smtp = ${SMTP_ON}
smtp_server = "${SMTP_HOST:-}"
smtp_port = ${SMTP_PORT}
smtp_auth = ${SMTP_AUTH}
smtp_username = "${SMTP_USER}"
smtp_password = "${SMTP_PASSWORD}"
allow_envelope_sender = On
default_envelope_sender = "${SMTP_FROM}"
force_default_envelope_sender = On
force_dmarc_compliant_from = ${SMTP_DMARC_FROM}
require_validation = ${REQUIRE_VALIDATION}
validation_timeout = 14

[search]
min_word_length = 3
results_per_keyword = 500
index[application/pdf] = "/usr/bin/pdftotext -enc UTF-8 -nopgbrk %s - | /usr/bin/tr '[:cntrl:]' ' '"

[oai]
oai = On
repository_id = "${OAI_REPO_ID}"
oai_max_records = 100

[interface]
items_per_page = 25
page_links = 10

[captcha]
recaptcha = off
altcha = ${ALTCHA_ENABLED}
altcha_hmackey = "${ALTCHA_HMACKEY}"
altcha_on_register = on
altcha_on_login = on
altcha_on_lost_password = on
altcha_encrypt_number = 10000

[cli]
tar = /bin/tar
xslt_command = ""

[debug]
show_stacktrace = Off
display_errors = Off
deprecation_warnings = Off
log_web_service_info = Off

[queues]
default_connection = "database"
default_queue = "queue"
job_runner = On
job_runner_max_jobs = 10
job_runner_max_execution_time = 25
job_runner_max_memory = 60
job_runner_cross_request_lock = On
process_jobs_at_task_scheduler = Off
delete_failed_jobs_after = 180

[schedule]
task_runner = On
task_runner_interval = 300
scheduled_tasks_report_error_only = On

[invitations]
expiration_days = 3
EOF
  chown www-data:www-data /var/www/html/config.inc.php
  chmod 640 /var/www/html/config.inc.php
}

# Ensure writable runtime directories
mkdir -p /var/ojs/files \
         /var/www/html/cache/t_compile \
         /var/www/html/cache/t_cache \
         /var/www/html/cache/t_config \
         /var/www/html/cache/_db \
         /var/www/html/cache/opcache \
         /var/www/html/public
chown -R www-data:www-data /var/ojs/files /var/www/html/cache /var/www/html/public || true

# Validate required database vars early with a clear message (never prints secrets)
if [ -z "${DB_HOST:-}" ] || [ -z "${DB_NAME:-}" ] || [ -z "${DB_USER:-}" ]; then
  echo "[startup] WARNING: Database variables (DB_HOST/DB_NAME/DB_USER) are not fully set." >&2
fi

# Check if MariaDB is reachable and whether OJS `versions` table exists yet
DB_READY=0
for i in $(seq 1 15); do
  if mariadb --host="${DB_HOST}" --port="${DB_PORT}" --user="${DB_USER}" --password="${DB_PASSWORD}" --skip-ssl -e "SELECT 1;" "${DB_NAME}" >/dev/null 2>&1; then
    DB_READY=1
    break
  fi
  echo "[bootstrap] Waiting for database ${DB_HOST}:${DB_PORT} (attempt ${i}/15)..."
  sleep 2
done

HAS_VERSIONS=0
if [ "$DB_READY" -eq 1 ]; then
  if mariadb --host="${DB_HOST}" --port="${DB_PORT}" --user="${DB_USER}" --password="${DB_PASSWORD}" --skip-ssl -N -e "SHOW TABLES LIKE 'versions';" "${DB_NAME}" 2>/dev/null | grep -q '^versions$'; then
    HAS_VERSIONS=1
  fi
fi

# Auto-install OJS + BJISA cleanly on a fresh empty database
if [ "$DB_READY" -eq 1 ] && [ "$HAS_VERSIONS" -eq 0 ] && [ "${AUTO_BOOTSTRAP:-1}" = "1" ]; then
  echo "[bootstrap] Fresh database detected — starting automatic OJS + BJISA setup..."
  write_config "Off" "Off" "Off" "http://127.0.0.1:${PORT}" '["127.0.0.1", "localhost"]'

  # Start Apache temporarily in background to run OJS's real HTTP web installer (avoids CLI router bugs)
  apache2-foreground &
  APACHE_PID=$!
  sleep 3

  ADMIN_USER="${OJS_ADMIN_USER:-admin}"
  ADMIN_PASS="${OJS_ADMIN_PASSWORD:-$(php -r 'echo "Bjisa!" . bin2hex(random_bytes(6));')}"
  ADMIN_EMAIL="${OJS_ADMIN_EMAIL:-admin@localhost.test}"

  echo "[bootstrap] Submitting OJS installer..."
  php -r '
    $port = getenv("PORT") ?: "8080";
    $ch = curl_init("http://127.0.0.1:{$port}/index.php/index/en/install/install");
    curl_setopt($ch, CURLOPT_POST, true);
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_FOLLOWLOCATION, true);
    curl_setopt($ch, CURLOPT_TIMEOUT, 240);
    curl_setopt($ch, CURLOPT_HTTPHEADER, ["Host: 127.0.0.1:{$port}"]);
    curl_setopt($ch, CURLOPT_POSTFIELDS, http_build_query([
      "locale" => "en",
      "timeZone" => "UTC",
      "filesDir" => "/var/ojs/files",
      "adminUsername" => getenv("OJS_ADMIN_USER") ?: "admin",
      "adminPassword" => $argv[1],
      "adminPassword2" => $argv[1],
      "adminEmail" => getenv("OJS_ADMIN_EMAIL") ?: "admin@localhost.test",
      "databaseDriver" => "mysqli",
      "databaseHost" => getenv("DB_HOST") ?: getenv("MYSQLHOST"),
      "databaseUsername" => getenv("DB_USER") ?: getenv("MYSQLUSER"),
      "databasePassword" => getenv("DB_PASSWORD") ?: getenv("MYSQLPASSWORD"),
      "databaseName" => getenv("DB_NAME") ?: getenv("MYSQLDATABASE"),
      "oaiRepositoryId" => parse_url(getenv("APP_URL") ?: "https://localhost", PHP_URL_HOST),
    ]));
    $res = curl_exec($ch);
    $code = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    curl_close($ch);
    echo "[bootstrap] Installer HTTP={$code} success=" . (strpos((string)$res, "completed successfully") !== false ? "YES" : "NO") . "\n";
  ' "$ADMIN_PASS" || true

    # Temporarily use http://127.0.0.1 for internal bootstrap curl calls
    write_config "On" "Off" "Off" "http://127.0.0.1:${PORT}" '["127.0.0.1", "localhost"]'
    # Create the BJISA journal via REST API if no journal exists yet
  HAS_JOURNAL=$(mariadb --host="${DB_HOST}" --port="${DB_PORT}" --user="${DB_USER}" --password="${DB_PASSWORD}" --skip-ssl -N -e "SELECT COUNT(*) FROM journals;" "${DB_NAME}" 2>/dev/null || echo "0")
  if [ "$HAS_JOURNAL" = "0" ]; then
    echo "[bootstrap] Creating BJISA journal and applying v3.1.0 theme & policies..."
    php -r '
      $port = getenv("PORT") ?: "8080";
      $host = "127.0.0.1:{$port}";
      $cookie = "/tmp/bjisa_boot_cookies.txt";
      @unlink($cookie);
      $ch = curl_init("http://127.0.0.1:{$port}/index.php/index/login");
      curl_setopt_array($ch, [CURLOPT_RETURNTRANSFER=>true, CURLOPT_COOKIEJAR=>$cookie, CURLOPT_COOKIEFILE=>$cookie, CURLOPT_HTTPHEADER=>["Host: {$host}"]]);
      $html = curl_exec($ch);
      preg_match("/name=\"csrfToken\"\s+value=\"([^\"]+)\"/", (string)$html, $m);
      $csrf = $m[1] ?? "";
      curl_setopt_array($ch, [CURLOPT_URL=>"http://127.0.0.1:{$port}/index.php/index/login/signIn", CURLOPT_POST=>true, CURLOPT_FOLLOWLOCATION=>true, CURLOPT_POSTFIELDS=>http_build_query(["csrfToken"=>$csrf,"source"=>"","username"=>getenv("OJS_ADMIN_USER") ?: "admin","password"=>$argv[1]])]);
      curl_exec($ch);
      curl_setopt_array($ch, [CURLOPT_URL=>"http://127.0.0.1:{$port}/index.php/index/admin/contexts", CURLOPT_POST=>false, CURLOPT_FOLLOWLOCATION=>true]);
      $adminHtml = (string)curl_exec($ch);
      preg_match("/csrfToken\"\s*:\s*\"([^\"]+)\"/", $adminHtml, $m2);
      if (!$m2) preg_match("/name=\"csrf-token\"\s+content=\"([^\"]+)\"/", $adminHtml, $m2);
      $apiCsrf = $m2[1] ?? "";
      $payload = json_encode([
        "name"=>["en"=>"Balthy Journal of Intelligent Systems and Applications"],
        "acronym"=>["en"=>"BJISA"],
        "urlPath"=>"bjisa",
        "enabled"=>true,
        "primaryLocale"=>"en",
        "supportedLocales"=>["en"],
        "supportedFormLocales"=>["en"],
        "supportedSubmissionLocales"=>["en"],
        "supportedDefaultSubmissionLocale"=>"en",
        "contactName"=>"Varasiddhi Vinayaka Academic Press",
        "contactEmail"=>getenv("OJS_ADMIN_EMAIL") ?: "admin@localhost.test",
        "country"=>"IN",
        "disableUserReg"=>false,
      ]);
      curl_setopt_array($ch, [CURLOPT_URL=>"http://127.0.0.1:{$port}/index.php/index/api/v1/contexts", CURLOPT_POST=>true, CURLOPT_POSTFIELDS=>$payload, CURLOPT_HTTPHEADER=>["Host: {$host}","Content-Type: application/json","X-Csrf-Token: {$apiCsrf}"]]);
      $res = curl_exec($ch);
      $code = curl_getinfo($ch, CURLINFO_HTTP_CODE);
      curl_close($ch);
      @unlink($cookie);
      echo "[bootstrap] Create journal API HTTP={$code}\n";
    ' "$ADMIN_PASS" || true

    # Apply full BJISA branding, sections, static pages, nav bar, and v3.1.0 light theme
    php /usr/local/bin/bootstrap-bjisa.php || true
  fi

  # Clear caches & stop temp Apache before exec
  rm -rf /var/www/html/cache/t_compile/* /var/www/html/cache/t_cache/* /var/www/html/cache/t_config/* /var/www/html/cache/_db/* /var/www/html/cache/*.php || true
  kill "$APACHE_PID" 2>/dev/null || true
  wait "$APACHE_PID" 2>/dev/null || true
  echo "[bootstrap] Automatic BJISA setup finished!"
fi

# Always rewrite final production config.inc.php cleanly
write_config "${OJS_INSTALLED:-On}"
rm -rf /var/www/html/cache/t_compile/* /var/www/html/cache/t_cache/* /var/www/html/cache/t_config/* /var/www/html/cache/_db/* /var/www/html/cache/*.php || true
chown -R www-data:www-data /var/ojs/files /var/www/html/cache /var/www/html/public || true

exec apache2-foreground
