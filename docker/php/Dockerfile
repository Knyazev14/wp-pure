ARG PHP_VERSION=8.2
FROM php:${PHP_VERSION}-fpm-alpine

# Установка системных зависимостей
RUN apk add --no-cache \
    bash \
    git \
    curl \
    libpng-dev \
    libjpeg-turbo-dev \
    libwebp-dev \
    freetype-dev \
    oniguruma-dev \
    libxml2-dev \
    libzip-dev \
    unzip \
    openssh-client \
    libsodium-dev \
    icu-dev \
    linux-headers \
    $PHPIZE_DEPS

# Установка PHP расширений
RUN docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp \
    && docker-php-ext-install -j$(nproc) \
        pdo_mysql \
        mysqli \
        exif \
        pcntl \
        bcmath \
        gd \
        zip \
        intl \
        sodium \
        opcache \
    && pecl install xdebug \
    && docker-php-ext-enable xdebug

# Установка Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Установка WP-CLI
RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x wp-cli.phar \
    && mv wp-cli.phar /usr/local/bin/wp

# Копирование PHP конфигурации
COPY php.ini /usr/local/etc/php/conf.d/custom.ini

# Очистка
RUN rm -rf /var/cache/apk/* /tmp/*

WORKDIR /var/www/html