#!/bin/bash

set -e

DB_PASSWORD=$(awk -F= '/^MYSQL_PASSWORD=/{print $2; exit}' /run/secrets/db_password)
DB_ROOT_PASSWORD=$(awk -F= '/^MYSQL_ROOT_PASSWORD=/{print $2; exit}' /run/secrets/db_password)

: "${DB_PASSWORD:?MYSQL_PASSWORD is missing from db_password secret}"
: "${DB_ROOT_PASSWORD:?MYSQL_ROOT_PASSWORD is missing from db_password secret}"

mkdir -p /run/mysqld
chown mysql:mysql /run/mysqld
chmod 755 /run/mysqld

if [ ! -d "/var/lib/mysql/${MYSQL_DATABASE}" ]; then

    echo "Initializing MariaDB..."

    mysqld --user=mysql &

    until mysqladmin ping --silent; do
        sleep 1
    done

    mysql -u root <<EOF
CREATE DATABASE IF NOT EXISTS ${MYSQL_DATABASE};
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON ${MYSQL_DATABASE}.* TO '${MYSQL_USER}'@'%';
ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}';
FLUSH PRIVILEGES;
EOF

    mysqladmin -u root -p"${DB_ROOT_PASSWORD}" shutdown
fi

exec mysqld --user=mysql