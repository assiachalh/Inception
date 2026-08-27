FROM debian:bookworm
EXPOSE 443
RUN apt-get update && apt-get install -y nginx openssl && rm -rf /var/lib/apt/lists/*
RUN mkdir -p /etc/nginx/ssl /var/run/nginx
RUN openssl req -x509 -nodes -days 365 \
    -newkey rsa:2048 \
    -keyout /etc/nginx/ssl/server.key \
    -out /etc/nginx/ssl/server.crt \
    -subj "/CN=aschalh.42.fr"
COPY ./conf/nginx.conf /etc/nginx/sites-available/default
COPY ./tools/script.sh /usr/local/bin/script.sh
RUN chmod +x /usr/local/bin/script.sh
exec ["nginx" "-g" "daemon off;"]
CMD ["exec"]

