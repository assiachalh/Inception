#!/bin/bash

# Allow bash to be run without requiring environment variables
if [ "$1" == "bash" ] || [ "$1" == "/bin/bash" ]; then
    exec /bin/bash
fi

#ila fcheal chi command habas script bach maykhdmch b error
set -e

DB_PASSWORD=$(cat "/run/secrets/db_password")
#DB_PASSWORD="test123"
#DB_ROOT_PASSWORD="root123"
DB_ROOT_PASSWORD=$(cat "/run/secrets/db_root_password")

# mariadb khassha had directory bach thot fiha socket/pid dyalha.
# f Debian, normalement systemd howa li kaysawbha, walakin f container
# ma kaynach systemd, donc khassna ndiroha b yeddna.
#mariadb mehtaja directory bach thaht fih files deyal runtime deyalha 
#tcreate socket dyalha w pid file dyalha, ila ma kaynach had directory, mariadb mayb9ach ykhdm.
#mysqld.sock
#mysqld.pid
mkdir -p /run/mysqld
#khali owner  , group dyal had directory mysql, bach mysqld ykhdm b user mysql w maykhdmch b root.
# ykoun andha permission bach te9dar tektab f /run/mysqld
chown mysql:mysql /run/mysqld
# ykoun andha permission bach te9dar tektab f /run/mysqld
chmod 755 /run/mysqld

# Idempotency: ila had folder khawya, ma3naha awel run -> khassna ndiro setup.
if [ ! -d "/var/lib/mysql/${MYSQL_DATABASE}" ]; then

    echo "Initializing MariaDB..."

    #mysql_install_db --user=mysql --datadir=/var/lib/mysql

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

# mysqld mubacharatan (machi mysqld_safe) bach ywlli PID1 s7i7.
exec mysqld --user=mysql