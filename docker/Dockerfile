# Oryginalny projekt pisany pod PHP 5.6 - na PHP 7+/8 nie startuje bez zmian w kodzie.
FROM php:5.6-apache

# Debian Stretch jest EOL - repozytoria przeniesione do archive.debian.org
RUN sed -i 's|deb.debian.org|archive.debian.org|g; s|security.debian.org|archive.debian.org|g; /stretch-updates/d' /etc/apt/sources.list \
 && apt-get -o Acquire::Check-Valid-Until=false update \
 && apt-get install -y --no-install-recommends --allow-unauthenticated libpq-dev \
 && docker-php-ext-install pdo_pgsql \
 && a2enmod rewrite \
 && sed -ri 's/AllowOverride None/AllowOverride All/' /etc/apache2/apache2.conf \
 && rm -rf /var/lib/apt/lists/*

# Aplikacja ma na sztywno URL http://localhost/bazy/ - serwujemy ją pod /bazy/
RUN mkdir -p /var/www/html/bazy
WORKDIR /var/www/html/bazy
