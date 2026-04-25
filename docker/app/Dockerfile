FROM composer:2.8 AS vendor
WORKDIR /app
COPY composer.json composer.lock ./
RUN composer install \
    --no-dev \
    --prefer-dist \
    --no-interaction \
    --no-progress \
    --optimize-autoloader \
    --no-scripts

FROM node:22-alpine AS assets
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY resources resources
COPY public public
COPY vite.config.ts tsconfig.json ./
RUN npm run build

FROM php:8.3-fpm-alpine AS runtime
ARG APP_ENV=production
ENV APP_ENV=${APP_ENV}
ENV PHP_OPCACHE_VALIDATE_TIMESTAMPS=0

WORKDIR /var/www-base

RUN apk add --no-cache \
    bash \
    curl \
    fcgi \
    libpq \
    libzip \
    oniguruma \
    postgresql-client \
    shadow \
    unzip \
    zip \
    && apk add --no-cache --virtual .build-deps \
    $PHPIZE_DEPS \
    libpq-dev \
    libzip-dev \
    oniguruma-dev \
    && docker-php-ext-install -j"$(nproc)" bcmath opcache pdo_pgsql zip \
    && apk del .build-deps

COPY --from=composer:2.8 /usr/bin/composer /usr/local/bin/composer
COPY docker/php/conf.d/app.ini /usr/local/etc/php/conf.d/zzz-app.ini
COPY docker/app/entrypoint.sh /usr/local/bin/entrypoint.sh

RUN chmod +x /usr/local/bin/entrypoint.sh \
    && addgroup -g 1000 app \
    && adduser -D -u 1000 -G app app

COPY . /var/www-base
# Copy dependency/build artifacts from previous stages for a small final image.
COPY --from=vendor /app/vendor /var/www-base/vendor
COPY --from=assets /app/public/build /var/www-base/public/build

RUN mkdir -p /var/www-base/storage /var/www-base/bootstrap/cache \
    && chown -R app:app /var/www-base \
    && chmod -R ug+rwx /var/www-base/storage /var/www-base/bootstrap/cache

USER app
WORKDIR /var/www
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["php-fpm", "-F"]
