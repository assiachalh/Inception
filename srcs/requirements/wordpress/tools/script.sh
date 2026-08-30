#!/bin/bash

set -e

echo "Starting WordPress container..."

# Wait for MariaDB to be ready
until mysqladmin ping -h mariadb --silent; do
    echo "Waiting for MariaDB..."
    sleep 2
done

# Read database credentials from secrets
DB_PASSWORD=$(cat "/run/secrets/db_password")
DB_ROOT_PASSWORD=$(cat "/run/secrets/db_root_password")

# Check if WordPress is already installed
if [ ! -f "/var/www/html/wp-config.php" ]; then
    echo "Installing WordPress..."
    
    cd /var/www/html
    
    # Download WordPress
    wp core download --allow-root
    
    # Create wp-config.php
    wp config create --allow-root \
        --dbname="$MYSQL_DATABASE" \
        --dbuser="$MYSQL_USER" \
        --dbpass="$DB_PASSWORD" \
        --dbhost="mariadb:3306"
    
    # Install WordPress
    wp core install --allow-root \
        --url="https://aschalh.42.fr" \
        --title="Inception" \
        --admin_user="$WP_ADMIN_USER" \
        --admin_password="$DB_PASSWORD" \
        --admin_email="admin@aschalh.42.fr"
    
    echo "WordPress installation complete!"
fi

exec "$@"