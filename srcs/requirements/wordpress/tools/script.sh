#!/bin/bash

set -e

echo "Starting WordPress container..."

DB_PASSWORD=$(awk -F= '/^MYSQL_PASSWORD=/{print $2; exit}' /run/secrets/db_password)

: "${DB_PASSWORD:?MYSQL_PASSWORD is missing from db_password secret}"

echo "Waiting for MariaDB..."

until mysqladmin ping \
    -h mariadb \
    -P 3306 \
    -u "$MYSQL_USER" \
    -p"$DB_PASSWORD" \
    --silent
do
    echo "Waiting for MariaDB..."
    sleep 3
done

WP_ADMIN_PASSWORD=${WP_ADMIN_PASSWORD:-$(awk -F= '/^WP_ADMIN_PASSWORD=/{print $2; exit}' /run/secrets/wp_password)}
WP_USER_PASSWORD=${WP_USER_PASSWORD:-$(awk -F= '/^WP_USER_PASSWORD=/{print $2; exit}' /run/secrets/wp_password)}

WP_ADMIN=${WP_ADMIN:-${WP_ADMIN_USER:-assia_chalh}}
WP_URL=${WP_URL:-https://aschalh.42.fr}

: "${WP_ADMIN_PASSWORD:?WP_ADMIN_PASSWORD is missing from wp_password secret}"
: "${WP_USER_PASSWORD:?WP_USER_PASSWORD is missing from wp_password secret}"

if [ -f "/var/www/html/wp-config.php" ]; then
    wp config set DB_HOST "mariadb:3306" \
        --type=constant \
        --allow-root
fi

if [ ! -f "/var/www/html/wp-config.php" ]; then

    echo "Installing WordPress..."

    cd /var/www/html

    wp core download --allow-root

    wp config create \
        --allow-root \
        --dbname="$MYSQL_DATABASE" \
        --dbuser="$MYSQL_USER" \
        --dbpass="$DB_PASSWORD" \
        --dbhost="mariadb:3306"

    wp core install \
        --allow-root \
        --url="$WP_URL" \
        --title="Inception" \
        --admin_user="$WP_ADMIN" \
        --admin_password="$WP_ADMIN_PASSWORD" \
        --admin_email="admin@aschalh.42.fr"

    echo "WordPress installation complete!"
fi

wp option update home "$WP_URL" --allow-root
wp option update siteurl "$WP_URL" --allow-root

if ! wp user get "$WP_ADMIN" --allow-root >/dev/null 2>&1; then

    wp user create \
        "$WP_ADMIN" \
        "admin@aschalh.42.fr" \
        --user_pass="$WP_ADMIN_PASSWORD" \
        --role=administrator \
        --allow-root

else

    wp user update "$WP_ADMIN" \
        --user_pass="$WP_ADMIN_PASSWORD" \
        --role=administrator \
        --allow-root
fi

if ! wp user get "$WP_USER" --allow-root >/dev/null 2>&1; then

    wp user create \
        "$WP_USER" \
        "${WP_USER}@aschalh.42.fr" \
        --user_pass="$WP_USER_PASSWORD" \
        --role=author \
        --allow-root

else

    wp user update "$WP_USER" \
        --user_pass="$WP_USER_PASSWORD" \
        --role=author \
        --allow-root
fi

echo "Configuring Redis..."

wp config set WP_REDIS_HOST "redis" --allow-root
wp config set WP_REDIS_PORT 6379 --raw --allow-root

if ! wp plugin is-installed redis-cache --allow-root >/dev/null 2>&1; then
    wp plugin install redis-cache --activate --allow-root

elif ! wp plugin is-active redis-cache --allow-root >/dev/null 2>&1; then
    wp plugin activate redis-cache --allow-root
fi

wp redis enable --allow-root

echo "Redis configuration complete!"
echo "WordPress is ready!"

exec "$@"