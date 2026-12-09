#!/bin/sh
set -e

if [ ! -f /etc/nginx/ssl/inception.crt ]; then
    mkdir -p /etc/nginx/ssl
    openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
        -subj "/CN=$DOMAIN_NAME" \
        -keyout /etc/nginx/ssl/inception.key \
        -out /etc/nginx/ssl/inception.crt
fi

exec "$@"
