FROM debian:bookworm

EXPOSE 80 443

RUN apt-get update \
    && apt-get install -y nginx openssl curl \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /etc/nginx/ssl

RUN openssl req -x509 -nodes -days 365 \
    -newkey rsa:2048 \
    -keyout /etc/nginx/ssl/server.key \
    -out /etc/nginx/ssl/server.crt \
    -subj "/CN=aschalh.42.fr"

RUN chmod 600 /etc/nginx/ssl/server.key \
    && chmod 644 /etc/nginx/ssl/server.crt

COPY ./conf/nginx.conf /etc/nginx/sites-available/default


ENTRYPOINT ["nginx", "-g", "daemon off;"]