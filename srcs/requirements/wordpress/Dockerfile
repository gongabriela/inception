FROM debian:12

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
    ca-certificates curl php-cli php-fpm php-mysql php-curl \
    php-gd php-intl php-mbstring php-xml php-zip \
 && rm -rf /var/lib/apt/lists/* \
 && curl -fsSL -o /usr/local/bin/wp https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
 && chmod +x /usr/local/bin/wp \
 && mkdir -p /run/php /var/www/html

COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf
COPY tools/init.sh /usr/local/bin/init.sh
RUN chmod +x /usr/local/bin/init.sh

WORKDIR /var/www/html
EXPOSE 9000
ENTRYPOINT ["init.sh"]
CMD ["php-fpm8.2", "-F"]
