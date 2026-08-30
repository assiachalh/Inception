FROM debian:bookworm

EXPOSE 80 443

RUN apt-get update && apt-get install -y nginx openssl curl && rm -rf /var/lib/apt/lists/*
#openssl kaykhdm bach ncreateiw ssl certificate w key wmn ba3d nginx confi kaysta3mlhoum
#ssl_certificate /etc/nginx/ssl/server.crt;
#ssl_certificate_key /etc/nginx/ssl/server.key;
# create path nhato fih server.key , server.crt
#-p kaydir create directory wla kaydir create path ila ma kaynach
RUN mkdir -p /etc/nginx/ssl

#Command li kaysawweb self-signed certificate

#   -x509: kaygol openssl "sawweb certificate self-signed mubacharatan"
#     (bdal l-flow l-3adi li khass CSR - Certificate Signing Request -
#     mnfsel li ghadi ttsift l CA khariji bach ysigniha; hna 7na "CA"
#     dyalna nafsna).

#   -nodes: (No DES) private key ghadi tetkhzen BLA passphrase/password.
#     Muhim f container: ila l-key mchafra b passphrase, Nginx ghadi
#     yatleb password waqt startup w ma-y9derch yebda automatiquement
#     (bla intervention manuelle) - "nodes" kaykhali l-startup automatique.

#   -newkey rsa:2048: kaykhla9 private key jdida, RSA algorithm, 2048-bit
#     (l-minimum li kayt9bel daba, security-wise).

#   -keyout /etc/nginx/ssl/server.key: fin ghadi tetkhzen l-private key
#     (khassa tb9a secret, chmod 600 f l-line li mn ba3d).

#   -out /etc/nginx/ssl/server.crt: fin ghadi ytkhzen l-certificate
#     (public, fih l-public key + identity).

#   -sub matsawlnich ela info wahda b wahda ana ghadi n3tihoum lik direct 
#  f l-command line, b format "/key=value" (ex: "/CN=aschalh.42.fr").
#  hitach hena kankhdmo b docker build  ykhdam fmara machi kola mara yw9af w yasawlk
#  CN = Common Name 
RUN openssl req -x509 -nodes -days 365 \
    -newkey rsa:2048 \
    -keyout /etc/nginx/ssl/server.key \
    -out /etc/nginx/ssl/server.crt \
    -subj "/CN=aschalh.42.fr"

#root build  read + write  hitach  makhasch chi user akhor y9der yqra w yktb 3la dakchi li kayn f server.key
RUN chmod 600 /etc/nginx/ssl/server.key
#owner read + write , group read  hitach fiha public key donc y9der y9ra 
RUN chmod 644 /etc/nginx/ssl/server.crt

#dpkg -L nginx | grep sites
COPY ./conf/nginx.conf /etc/nginx/sites-available/default


ENTRYPOINT ["nginx", "-g", "daemon off;"]
