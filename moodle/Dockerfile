ARG PHP_IMAGE
FROM ${PHP_IMAGE}

RUN apt-get update \
    && apt-get install -y --no-install-recommends libicu-dev libjpeg62-turbo-dev \
       libpng-dev libpq-dev libsodium-dev libxml2-dev libzip-dev \
    && docker-php-ext-configure gd --with-jpeg \
    && docker-php-ext-install -j2 gd intl opcache pgsql soap zip \
    && (php -m | grep -qx sodium || docker-php-ext-install sodium) \
    && yes '' | pecl install redis-6.3.0 \
    && docker-php-ext-enable redis \
    && rm -rf /var/lib/apt/lists/* /tmp/pear

ARG MOODLE_VERSION=5.3.2
ARG MOODLE_SHA256=69ba3599264548129277efa3cc1a728c866d05e6ed67d810b4c04f2986b6d9ce
RUN curl -fsSL --retry 3 \
        "https://download.moodle.org/download.php/direct/stable503/moodle-${MOODLE_VERSION}.tgz" \
        -o /tmp/moodle.tgz \
    && echo "${MOODLE_SHA256}  /tmp/moodle.tgz" | sha256sum -c - \
    && mkdir -p /opt/moodle /var/moodledata \
    && tar -xzf /tmp/moodle.tgz --strip-components=1 -C /opt/moodle \
    && rm /tmp/moodle.tgz \
    && chown -R root:root /opt/moodle \
    && chmod -R go-w /opt/moodle \
    && chown www-data:www-data /var/moodledata \
    && chmod 0750 /var/moodledata

COPY moodle/apache.conf /etc/apache2/sites-available/000-default.conf
COPY moodle/php.ini /usr/local/etc/php/conf.d/moodle.ini
COPY moodle/config.php /opt/moodle/config.php
WORKDIR /opt/moodle
