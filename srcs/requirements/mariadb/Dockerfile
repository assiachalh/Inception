FROM debian:bookworm

EXPOSE 3306

RUN apt-get update \
    && apt-get install -y mariadb-server \
    && rm -rf /var/lib/apt/lists/*

COPY conf/maria.conf /etc/mysql/mariadb.conf.d/99-maria.cnf
COPY tools/script.sh /usr/local/bin/script.sh

RUN chmod +x /usr/local/bin/script.sh


CMD ["/usr/local/bin/script.sh"]