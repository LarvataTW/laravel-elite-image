FROM php:8.3.38-fpm-alpine3.24

ENV PHPIZE_DEPS \
        g++ \
        linux-headers \
        make \
        autoconf \
        re2c \
        libmcrypt-dev \
        curl-dev \
        libxml2-dev \
        oniguruma-dev \
        libpng-dev \
        freetype-dev \
        libjpeg-turbo-dev \
        libwebp-dev

# 安裝必要套件 && 安裝常用工具 && 安裝 composer && php 任務執行器
RUN apk update
RUN apk add --no-cache --virtual .build-deps $PHPIZE_DEPS
RUN apk add --no-cache \
        libstdc++ \
        vim \
        bash \
        supervisor \
        tini \
        nginx \
        libmcrypt \
        libpng \
        libwebp \
        libjpeg-turbo \
        freetype \
        libzip-dev \
        zip \
    && pecl install \
        swoole-5.1.8 \
        redis \
        mcrypt-1.0.7
# 全部套件升到倉庫最新 revision，避免下游 apk add 撞到版本落差（#695）
RUN apk upgrade --no-cache
RUN docker-php-ext-configure opcache --enable-opcache
RUN docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp
RUN docker-php-ext-install \
        pdo_mysql \
        mysqli \
        zip \
        exif \
        opcache \
        pcntl \
        gd
RUN docker-php-ext-enable \
        swoole \
        redis \
        mcrypt
RUN chmod -R 755 /usr/local/lib/php/extensions \
    && curl -s https://getcomposer.org/installer | php -- --quiet --install-dir=/usr/bin --filename=composer \
    && composer global require "laravel/envoy" \
    && chmod +x ~/.composer/vendor/bin/envoy && ln -s ~/.composer/vendor/bin/envoy /usr/bin/envoy
RUN apk del -f .build-deps \
    && rm -rf /var/cache/apk/* \
    && rm -rf /tmp/* \
    && rm /etc/nginx/http.d/default.conf \
    && rm -rf /var/www/*

# Configure nginx
COPY config/nginx.conf /etc/nginx/nginx.conf

# Configure PHP-FPM
COPY config/www.conf /usr/local/etc/php-fpm.d/www.conf
COPY config/php.ini /usr/local/etc/php/php.ini

# supervisord
COPY config/supervisord.conf /etc/supervisord.conf

COPY ./supervisord.d /etc/supervisord.d
COPY ./optional/octane /opt/octane
COPY config/nginx.sh /opt/nginx/nginx.sh

WORKDIR /var/www

# tini 作為 PID 1：回收被過繼的子行程（例如 Laravel 排程 runInBackground() 的背景工作），避免殭屍行程累積。
# 下游專案若自行設定 ENTRYPOINT，必須一併重寫 CMD（Docker 會清空繼承自 base image 的 CMD）。
ENTRYPOINT ["/sbin/tini", "--", "docker-php-entrypoint"]
# php-fpm base image 的 STOPSIGNAL 是 SIGQUIT，經 tini 轉送給 Envoy 會造成 core dump，改為 SIGTERM。
STOPSIGNAL SIGTERM

CMD [ "envoy", "run", "production"]
