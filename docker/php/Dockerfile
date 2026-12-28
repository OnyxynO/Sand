FROM php:8.6-fpm

# Arguments
ARG user=sand
ARG uid=1000

# PHP 8.6 : l'image officielle n'a plus pecl, les extensions s'installent avec PIE (qui les active)
COPY --from=ghcr.io/php/pie:1.6.4-bin /pie /usr/bin/pie

# Installer les dépendances système
RUN apt-get update && apt-get install -y \
    git \
    curl \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    libpq-dev \
    libzip-dev \
    zip \
    unzip \
    libtool \
    autoconf \
    && docker-php-ext-install pdo pdo_pgsql pgsql mbstring exif pcntl bcmath gd zip \
    && pie install phpredis/phpredis:6.4.0 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Installer Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Créer un utilisateur système pour exécuter Composer et Artisan
RUN useradd -G www-data,root -u $uid -d /home/$user $user \
    && mkdir -p /home/$user/.composer \
    && chown -R $user:$user /home/$user

# Définir le répertoire de travail
WORKDIR /var/www/html

USER $user
