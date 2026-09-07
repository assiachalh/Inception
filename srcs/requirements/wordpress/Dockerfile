FROM debian:bookworm

EXPOSE 9000

RUN apt-get update \
    && apt-get install -y \
        php-fpm \
        php-mysql \
        php8.2-redis \
        mariadb-client \
        curl \
    && rm -rf /var/lib/apt/lists/*

RUN curl -o /usr/local/bin/wp \
    -sO https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x /usr/local/bin/wp

COPY conf/word.conf /etc/php/8.2/fpm/pool.d/www.conf
COPY tools/script.sh /usr/local/bin/script.sh

RUN chmod +x /usr/local/bin/script.sh

WORKDIR /var/www/html


ENTRYPOINT ["/usr/local/bin/script.sh"]

CMD ["php-fpm8.2", "-F"]