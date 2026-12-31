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
  REQUIRE_VALIDATION="${REQUIRE_VALIDATION:-On}"
else
  EMAIL_DEFAULT="log"
  SMTP_ON="Off"
  SMTP_PORT="587"
  SMTP_AUTH="tls"
  SMTP_USER=""
  SMTP_PASSWORD=""
  SMTP_FROM="noreply@${APP_HOST}"
  REQUIRE_VALIDATION="${REQUIRE_VALIDATION:-Off}"
fi

INSTALLED="${OJS_INSTALLED:-On}"
COOKIE_ENCRYPTION="${COOKIE_ENCRYPTION:-On}"

# Generate /var/www/html/config.inc.php cleanly from environment variables
cat > /var/www/html/config.inc.php <<EOF
; <?php exit; // DO NOT DELETE?>
; Auto-generated at startup from Railway environment variables

[general]
app_key = "${APP_KEY}"
installed = ${INSTALLED}
base_url = "${APP_URL}"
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
allowed_hosts = '${ALLOWED_HOSTS}'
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
cookie_encryption = ${COOKIE_ENCRYPTION}
force_ssl = ${FORCE_SSL}
force_login_ssl = ${FORCE_SSL}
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
force_dmarc_compliant_from = Off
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

# Ensure writable runtime directories (important if a Railway volume is mounted fresh)
mkdir -p /var/ojs/files \
         /var/www/html/cache/t_compile \
         /var/www/html/cache/t_cache \
         /var/www/html/cache/t_config \
         /var/www/html/cache/_db \
         /var/www/html/cache/opcache \
         /var/www/html/public
chown www-data:www-data /var/www/html/config.inc.php
chmod 640 /var/www/html/config.inc.php
chown -R www-data:www-data /var/ojs/files /var/www/html/cache /var/www/html/public || true

exec apache2-foreground
