#!/bin/sh
set -e

cd /var/www/html

if [ ! -f wp-config.php ]; then
    wp core download --force --allow-root
    wp config create --allow-root --skip-check \
        --dbname="$MYSQL_DATABASE" \
        --dbuser="$MYSQL_USER" \
        --dbpass="$(cat /run/secrets/db_password)" \
        --dbhost=mariadb
fi

if ! wp core is-installed --allow-root; then
    wp core install --allow-root --skip-email \
        --url="https://$DOMAIN_NAME" \
        --title="$WP_TITLE" \
        --admin_user="$WP_ADMIN_USER" \
        --admin_password="$(cat /run/secrets/wp_admin_password)" \
        --admin_email="$WP_ADMIN_EMAIL"
fi

if ! wp user get "$WP_USER" --allow-root > /dev/null 2>&1; then
    wp user create "$WP_USER" "$WP_USER_EMAIL" --allow-root \
        --role=author \
        --user_pass="$(cat /run/secrets/wp_user_password)"
fi

chown -R www-data:www-data /var/www/html

exec "$@"
