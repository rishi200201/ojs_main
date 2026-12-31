; <?php exit; // DO NOT DELETE?>
; Production OJS 3.5.0-7 Configuration Template for BJISA (Varasiddhi Academic Press)
; Copy to deploy/config.prod.inc.php and replace every CHANGE_ME placeholder.

[general]
app_key = "CHANGE_ME_RUN_php_lib_pkp_tools_appKey_php_generate"
installed = On
base_url = "https://bjisa.example.org"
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
allowed_hosts = '["bjisa.example.org"]'
trust_x_forwarded_for = Off
show_upgrade_warning = On
enable_minified = On
enable_beacon = On
sitewide_privacy_statement = Off
user_validation_period = 28
sandbox = Off

[database]
driver = mysqli
host = db
port = 3306
username = ojs_app
password = "CHANGE_ME_STRONG_DB_PASSWORD"
name = ojs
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
cookie_encryption = On
force_ssl = On
force_login_ssl = On
session_check_ip = On
session_expire_on_close = Off
remember_me_lifetime = 30
encryption = sha1
salt = "CHANGE_ME_64_CHAR_RANDOM_HEX"
api_key_secret = "CHANGE_ME_64_CHAR_RANDOM_HEX"
reset_seconds = 7200
allowed_html = "a[href|target|title],em,strong,cite,code,ul,ol,li[class],dl,dt,dd,b,i,u,img[src|alt],sup,sub,br,p"
allowed_title_html = "b,i,u,sup,sub"

[email]
default = smtp
smtp = On
smtp_server = smtp.example.org
smtp_port = 587
smtp_auth = tls
smtp_username = "noreply@bjisa.example.org"
smtp_password = "CHANGE_ME_SMTP_PASSWORD"
allow_envelope_sender = On
default_envelope_sender = "noreply@bjisa.example.org"
force_default_envelope_sender = On
force_dmarc_compliant_from = On
dmarc_compliant_from_displayname = '%n via %s'
require_validation = On
validation_timeout = 14

[search]
min_word_length = 3
results_per_keyword = 500
index[application/pdf] = "/usr/bin/pdftotext -enc UTF-8 -nopgbrk %s - | /usr/bin/tr '[:cntrl:]' ' '"

[oai]
oai = On
repository_id = bjisa.example.org
oai_max_records = 100

[interface]
items_per_page = 25
page_links = 10

[captcha]
recaptcha = off
altcha = on
altcha_hmackey = "CHANGE_ME_64_CHAR_RANDOM_HEX"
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
job_runner = Off
job_runner_max_jobs = 30
job_runner_max_execution_time = 30
job_runner_max_memory = 80
job_runner_cross_request_lock = On
process_jobs_at_task_scheduler = Off
delete_failed_jobs_after = 180

[schedule]
task_runner = Off
task_runner_interval = 60
scheduled_tasks_report_error_only = On

[invitations]
expiration_days = 3
