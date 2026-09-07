#!/bin/sh

set -e

echo "Starting Portainer..."

exec /usr/local/bin/portainer \
    --data /data \
    --assets /opt/portainer \
    --http-disabled