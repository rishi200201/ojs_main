FROM php:8.3-fpm-bookworm

# Install system dependencies, MariaDB client, poppler-utils (pdftotext), and PHP extensions
RUN apt-get update && apt-get install -y --no-install-recommends \
    libfreetype6-dev \
    libicu-dev \
    libjpeg62-turbo-dev \
    libonig-dev \
    libpng-dev \
    libwebp-dev \
    libxml2-dev \
    libxslt1-dev \
    libzip-dev \
    poppler-utils \
    mariadb-client \
    tar \
    unzip \
    && docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp \
    && docker-php-ext-install -j$(nproc) \
        bcmath \
        ftp \
        gd \
        intl \
        mbstring \
        mysqli \
        opcache \
        pdo_mysql \
        xsl \
        zip \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Production PHP hardening & OPcache tuning
RUN { \
    echo 'expose_php = Off'; \
    echo 'display_errors = Off'; \
    echo 'display_startup_errors = Off'; \
    echo 'log_errors = On'; \
    echo 'error_log = /proc/self/fd/2'; \
    echo 'memory_limit = 512M'; \
    echo 'upload_max_filesize = 64M'; \
    echo 'post_max_size = 64M'; \
    echo 'max_execution_time = 120'; \
    echo 'date.timezone = UTC'; \
    echo 'opcache.enable = 1'; \
    echo 'opcache.memory_consumption = 128'; \
    echo 'opcache.interned_strings_buffer = 16'; \
    echo 'opcache.max_accelerated_files = 16000'; \
    echo 'opcache.validate_timestamps = 0'; \
    echo 'session.cookie_httponly = 1'; \
    echo 'session.cookie_secure = 1'; \
    echo 'session.use_strict_mode = 1'; \
    } > /usr/local/etc/php/conf.d/ojs-prod.ini

WORKDIR /var/www/html

COPY ojs-3.5.0-7 /var/www/html

RUN mkdir -p /var/ojs/files /var/www/html/cache /var/www/html/public \
    && chown -R www-data:www-data /var/ojs/files /var/www/html/cache /var/www/html/public \
    && chmod -R 755 /var/www/html \
    && chmod -R 770 /var/ojs/files /var/www/html/cache

USER www-data
