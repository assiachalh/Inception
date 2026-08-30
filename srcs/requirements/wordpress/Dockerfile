FROM debian:bookworm

EXPOSE 9000

# php-fpm  process manager li kaykhdm php scripts w kaydirha output html bach y9der nginx yserveha
# php-mysql  package kay3ti php 9odra yatasssal b mariadb/MYSQL , bela biha php maykounch ando driver li kaykhdm m3a mariadb
# curl  kaydir download w upload files mn web servers bach nhamlo WP-CLI 
RUN apt-get update && apt-get install -y  php-fpm php-mysql mariadb-client curl \
    && rm -rf /var/lib/apt/lists/*

#wp-cli kaykhlik tehakmi f wordpress mn terminal kay3awan script ydir setup wordpress w ycreate database w user w password
# w yinstall plugins w themes w ydir update w backup w restore belama tehtaji diri koulchy byadak
# kay3tina command bach nthakmo f wordpress download / config / install / ...
# path /usr/local/bin/wp het file executable li kaydir download mn github w kaydir chmod +x bach ykhdm executable hena fhad path
# curl -o  hamal output w hato f path li 3tina

RUN curl -o /usr/local/bin/wp -sO https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x /usr/local/bin/wp

COPY conf/word.conf /etc/php/8.2/fpm/pool.d/www.conf
COPY tools/script.sh /usr/local/bin/script.sh

RUN chmod +x /usr/local/bin/script.sh

WORKDIR /var/www/html


ENTRYPOINT ["/usr/local/bin/script.sh"]
CMD ["php-fpm8.2", "-F"]