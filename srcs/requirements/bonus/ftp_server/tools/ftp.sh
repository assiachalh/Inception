#!/bin/bash

set -e

echo "Starting FTP server..."

FTP_USER="${FTP_USER:-ftpuser}"
FTP_PASSWORD="${FTP_PASSWORD:-ftppassword}"

mkdir -p /var/run/vsftpd/empty

# Create FTP user if it doesn't exist
if ! id "$FTP_USER" >/dev/null 2>&1; then
    useradd -d /var/www/html -s /bin/bash "$FTP_USER"
fi

usermod -aG www-data "$FTP_USER"

echo "$FTP_USER:$FTP_PASSWORD" | chpasswd

# Keep PHP ownership usable while allowing FTP uploads through the shared group.
chown -R "$FTP_USER:www-data" /var/www/html
chmod -R g+rwX /var/www/html

cat > /etc/vsftpd.conf <<EOF
listen=YES
listen_ipv6=NO

anonymous_enable=NO
local_enable=YES
write_enable=YES

local_umask=022

use_localtime=YES

chroot_local_user=YES
allow_writeable_chroot=YES

local_root=/var/www/html

pasv_enable=YES
pasv_min_port=21000
pasv_max_port=21010

xferlog_enable=YES

EOF

exec "$@"