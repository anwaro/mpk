# Obraz produkcyjny (Coolify): kod wbudowany w obraz zamiast bind-mounta.
FROM php:5.6-apache

# Debian Stretch jest EOL - repozytoria przeniesione do archive.debian.org
RUN sed -i 's|deb.debian.org|archive.debian.org|g; s|security.debian.org|archive.debian.org|g; /stretch-updates/d' /etc/apt/sources.list \
 && apt-get -o Acquire::Check-Valid-Until=false update \
 && apt-get install -y --no-install-recommends --allow-unauthenticated libpq-dev \
 && docker-php-ext-install pdo_pgsql \
 && a2enmod rewrite \
 && sed -ri 's/AllowOverride None/AllowOverride All/' /etc/apache2/apache2.conf \
 && rm -rf /var/lib/apt/lists/*

# Aplikacja działa pod /bazy/ - względne przekierowanie z / (działa za proxy HTTPS)
RUN echo '<?php header("Location: /bazy/", true, 302);' > /var/www/html/index.php
WORKDIR /var/www/html/bazy
COPY . /var/www/html/bazy
RUN rm -rf docker database nbproject Dockerfile docker-compose*.yml .git \
 && chown -R www-data:www-data /var/www/html/bazy
