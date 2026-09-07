FROM debian:bookworm

RUN apt-get update && \
    apt-get install -y nginx curl && \
    rm -rf /var/lib/apt/lists/*

COPY tools/index.html /var/www/html/index.html

RUN rm -f /etc/nginx/sites-enabled/default

COPY conf/static.conf /etc/nginx/sites-available/static.conf

RUN ln -s /etc/nginx/sites-available/static.conf \
    /etc/nginx/sites-enabled/static.conf

EXPOSE 8080

CMD ["nginx", "-g", "daemon off;"]