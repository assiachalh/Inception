# ============================================================
# 1) BASE IMAGE
# ============================================================

# Kanbniw had image mn Debian Bookworm.
# Debian = Linux distribution li ghadi nkhdmo fiha.
# Bookworm = Debian 12.
# Docker image dyalna ghadi tbda b filesystem dyal Debian,
# w mn ba3d ghadi nzido 3liha PHP-FPM, php-mysql, curl, WP-CLI...
FROM debian:bookworm


# ============================================================
# 2) PORT
# ============================================================

# PHP-FPM ghadi ykhdem 3la port 9000.
# EXPOSE ma kay7ellch l-port w ma kaydirch networking bo7do.
# Ghir kaydocumenti belli had container expected ykhdem 3la 9000.
#
# Architecture:
# Browser
#    ↓
# Nginx :443
#    ↓
# WordPress container / PHP-FPM :9000
#    ↓
# MariaDB :3306
EXPOSE 9000


# ============================================================
# 3) INSTALL PHP-FPM + PHP-MYSQL + CURL
# ============================================================

# apt-get update:
# Kayjib information/metadata 3la packages li kaynin
# f Debian repositories.
#
# IMPORTANT:
# apt-get update ma kayjibch ga3 packages l image.
# Ghir kayjib information 3lihom:
# - smiya dyal package
# - version
# - fin kayna
# - dependencies...
#
# Had information katthafed f:
# /var/lib/apt/lists/
#
# apt-get install:
# Hna kan9olo l apt:
# "7emmel w installi lia had packages:"
#
# php-fpm:
# PHP-FPM = FastCGI Process Manager.
# WordPress مكتوب بـ PHP, donc khasna PHP-FPM bach ychghal
# PHP scripts dyal WordPress.
#
# php-mysql:
# Kay3ti PHP driver/extension bach PHP y9der yconnecta
# m3a MySQL/MariaDB.
#
# curl:
# Command-line tool li kansta3mloha bach n7amlo files
# mn internet.
# Hna ghadi nsta3mloha bach n7amlo WP-CLI.
#
# --no-install-recommends:
# Kan9olo l apt:
# "installi ghir packages li daroriin w dependencies dyalhom,
# bla packages zayda li ghir recommended."
# Hada kay3awen bach nsgharo image w n9ellso packages zaydin.
#
# rm -rf /var/lib/apt/lists/*:
# apt-get update kay7et package metadata f had path.
# Mlli salina installation, ma b9inach محتاجين had metadata
# dakhal final image.
# Donc kanms7o ghir had lists bach nsgharo image.
#
# IMPORTANT:
# Had rm ma kayms7ch PHP wla php-mysql wla curl.
# Kayms7 ghir APT metadata/lists.
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        php-fpm \
        php-mysql \
        curl && \
    rm -rf /var/lib/apt/lists/*


# ============================================================
# 4) INSTALL WP-CLI
# ============================================================

# WP-CLI = command-line tool dyal WordPress.
#
# Kaykhlina ncontroliw WordPress mn terminal bla ma nحتاجو
# ndkholou l browser bach ndiro kolchi b yeddina.
#
# Examples:
#
# wp core download
#     → kay7mel files dyal WordPress
#
# wp config create
#     → kay9der ysawb wp-config.php
#
# wp core install
#     → kaydir installation dyal WordPress
#
# wp plugin install
#     → kayinstalli plugin
#
# wp theme install
#     → kayinstalli theme
#
# Donc f Inception, entrypoint.sh y9der ysta3mel WP-CLI
# bach ydir setup dyal WordPress automatiquement.
#
# curl:
#     kay7mel WP-CLI mn had URL.
#
# -s:
#     silent = ma y3tich output zayed f terminal.
#
# -L:
#     ila URL dar redirect, curl kaytbe3 redirect.
#
# -o /usr/local/bin/wp:
#     -o = output
#     ya3ni:
#     "7et dak file li 7melti f /usr/local/bin/
#      w smmih wp."
#
# /usr/local/bin:
#     had directory dakhal Linux.
#     عادةً kansta3mloha l programs/scripts li zedna 7na
#     locally, machi programs l-asasiya dyal system.
#
# /usr/local/bin/wp:
#     hna ghadi ykoun WP-CLI executable.
#
# chmod +x:
#     +x = execute permission.
#     ya3ni kan3tiw l file permission bach y9der ytkhdem
#     k executable/program.
#
# Ba3d hadchi, n9dro nsta3mlo:
#     wp
#
# bla ma nktbo path kamel.
RUN curl -sL \
    https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    -o /usr/local/bin/wp && \
    chmod +x /usr/local/bin/wp


# ============================================================
# 5) PHP-FPM CONFIGURATION
# ============================================================

# conf/word.conf:
# Hada file li 7na katbnah f project dyalna.
# Kay7tawi 3la configuration dyal PHP-FPM pool.
#
# Exemple:
# [www]
# listen = 9000
#
# Destination:
# /etc/php/8.2/fpm/pool.d/word.conf
#
# 3lach had path?
# Hit PHP-FPM f Debian kay7et configuration dyalo
# dakhal /etc/php/8.2/fpm/.
#
# pool.d/:
# fih configuration dyal PHP-FPM pools.
#
# Hna kanzido configuration dyalna bach PHP-FPM ykhdem
# بالطريقة li 7na bghina f Inception.
#
# IMPORTANT:
# /etc/php/8.2/... ma jach mn Docker.
# Jach mn PHP-FPM + Debian.
#
# Ila bghina n3rfo path, n9dro nst3mlo:
#     ls /etc/php/
#     ls /etc/php/8.2/fpm/
#
# w n9dro nchofo files li installathom package:
#     dpkg -L php8.2-fpm
COPY conf/word.conf /etc/php/8.2/fpm/pool.d/word.conf


# ============================================================
# 6) COPY WORDPRESS ENTRYPOINT SCRIPT
# ============================================================

# tools/script.sh:
# Hada script 7na li kan ktboh.
# Docker image ma kat3rfch script li 3ndna f project,
# donc khasna ncopywih dakhal image.
#
# Source:
#     tools/script.sh
#     → path f project dyalna.
#
# Destination:
#     /usr/local/bin/script.sh
#     → path dakhal Docker image.
#
# /usr/local/bin maشي path obligatoire.
# 7na khtrnah hit script dyalna custom script
# w had directory مناسبة لهاد النوع ديال executables.
COPY tools/script.sh /usr/local/bin/script.sh


# ============================================================
# 7) GIVE EXECUTE PERMISSION TO ENTRYPOINT
# ============================================================

# script.sh khaso ykoun executable.
#
# +x:
#     execute permission.
#
# Bla had permission, ila حاولنا نشغلو script مباشرة,
# momkin Linux y3ti permission denied.
RUN chmod +x /usr/local/bin/script.sh


# ============================================================
# 8) WORKING DIRECTORY
# ============================================================

# WORKDIR kay7edded l directory li ghadi ykoun
# howa l working directory default dyal commands/processes
# mn ba3d had line.
#
# /var/www/html:
# Hadi البلاصة li ghadi n7etto fiha WordPress files.
#
# WordPress ghadi ykoun تقريباً:
#
# /var/www/html/
# ├── index.php
# ├── wp-admin/
# ├── wp-content/
# ├── wp-includes/
# └── ...
#
# 3lach /var/www/html?
# Hada standard/convention dyal web applications f Linux,
# w Nginx/PHP setups kayst3mlo had location بزاف.
#
# WORKDIR ma kay3nich "create WordPress".
# Ghir kay9ol:
# "mn daba, khdem mn had directory."
WORKDIR /var/www/html


# ============================================================
# 9) START CONTAINER
# ============================================================

# ENTRYPOINT hiya l command l-asasiya li ghadi tbda
# mlli container tstarta.
#
# Hna:
#     /usr/local/bin/script.sh
#
# ya3ni mlli ndيرو:
#
#     docker compose up
#
# container ghadi tbda:
#
#     script.sh
#
# script.sh ghadi ydir initialization/setup dyal WordPress
# w f l-akher khaso ychghal PHP-FPM.
#
# F akhir script غالباً kanst3mlo:
#
#     exec "$@"
#
# bach CMD li ta7t ytsayeb howa l main process.
ENTRYPOINT ["/usr/local/bin/script.sh"]


# ============================================================
# 10) DEFAULT COMMAND
# ============================================================

# CMD kay3ti l command/arguments default l ENTRYPOINT.
#
# Hna:
#
#     php-fpm8.2
#     → program li kaychghal PHP-FPM 8.2
#
#     -F
#     → foreground
#
# 3lach foreground?
# Hit Docker khaso main process yb9a khddam.
#
# Ila PHP-FPM tkhddem f background w process principal sali,
# container momkin tw9ef.
#
# M3a ENTRYPOINT:
#
# ENTRYPOINT ["/usr/local/bin/script.sh"]
# CMD ["php-fpm8.2", "-F"]
#
# Docker kay3ti l script تقريباً:
#
# /usr/local/bin/script.sh php-fpm8.2 -F
#
# w f akhir script:
#
# exec "$@"
#
# katwli:
#
# exec php-fpm8.2 -F
#
# w PHP-FPM kaywli howa main process/PID 1.
CMD ["php-fpm8.2", "-F"]

===============================================================
===============================================================
===============================================================

# ============================================================
# DOCKER COMPOSE
# ============================================================

# docker-compose.yml kay3ti Docker التعليمات bach ybni
# w ychghal جميع services dyal Inception:
#
#   Nginx
#      ↓
#   WordPress + PHP-FPM
#      ↓
#   MariaDB
#
# Kol service khassha tkhdem f container bo7dha.
# Docker Compose howa li kayorganizi had containers
# w networking w volumes w secrets binathom.


services:


  # ==========================================================
  # 1) NGINX
  # ==========================================================

  nginx:

    # volumes:
    # Kanmountiw wordpress_data f /var/www/html.
    #
    # 3lach?
    # Hit WordPress files kaynin f had volume,
    # w Nginx khaso y9der ychof had files bach yservihom.
    #
    # WordPress container w Nginx container kaycharko
    # نفس volume:
    #
    # wordpress_data
    #       ↓
    # ┌───────────────┐
    # │               │
    # ↓               ↓
    # WordPress      Nginx
    # /var/www/html  /var/www/html
    volumes:
      - wordpress_data:/var/www/html


    # build:
    # Kan9olo l Docker Compose:
    # "Bni lia image dyal Nginx mn Dockerfile li kayn
    # f had directory."
    #
    # context:
    # Hada howa directory li Docker ghadi yst3melha
    # bach ybni image.
    #
    # Dockerfile:
    # smit Dockerfile li ghadi yst3mel.
    build:
      context: ./srcs/requirements/nginx
      dockerfile: Dockerfile


    # smit l image dyal Nginx.
    #
    # Hna ma kanpulliwch image nginx mn Docker Hub.
    # Hna image ghadi ntbnaha 7na mn Dockerfile dyalna.
    #
    # service:
    #     nginx
    #
    # image:
    #     nginx
    #
    # Ya3ni smiya dyal image hiya nafs smiya dyal service.
    image: nginx


    # Ila container tstoppa/ttay7, Docker y7awel y3awed
    # ychghelha.
    #
    # unless-stopped:
    # y3awed ystartiha ila tstoppa بسبب crash/problem,
    # walakin ila nta wa9ftiha b yeddk, ma y3awdhach ystartiha
    # automatiquement.
    restart: unless-stopped


    # Kan7etto Nginx f Docker network smitha inception_net.
    #
    # Hada kaykhli Nginx y9der yconnecta m3a
    # WordPress container.
    networks:
      - inception_net


    # Port mapping:
    #
    # "443:443"
    #
    # 443 l-oula:
    #     port f VM/host.
    #
    # 443 tanya:
    #     port dakhal Nginx container.
    #
    # Ya3ni:
    #
    # VM:443
    #    ↓
    # Nginx container:443
    #
    # Browser ghadi yconnecta HTTPS 3la port 443.
    ports:
      - "443:443"


    # healthcheck:
    # Docker kayst3mel had test bach y3ref wach Nginx
    # healthy wla la.
    #
    # CMD:
    # kaychghal command bla shell.
    #
    # curl:
    # kaydir request.
    #
    # -k:
    # kay9bel self-signed TLS certificate
    # bla ma yrefdo curl certificate verification.
    #
    # -f:
    # curl y3taber request failed ila HTTP response
    # fih error.
    #
    # https://localhost:443:
    # kanjربو Nginx mn dakhal نفس container
    # 3la HTTPS port 443.
    healthcheck:
      test: ["CMD", "curl", "-k", "-f", "https://localhost:443"]

      # Docker kay3awed healthcheck kol 10 seconds.
      interval: 10s

      # maximum time li ystanna test bach ykml.
      timeout: 5s

      # ila test failed 5 مرات متتالية,
      # container katwli unhealthy.
      retries: 5

      # 9bel ma nbdew n7sbo healthchecks,
      # kan3tiw Nginx 30 seconds bach ystarti.
      start_period: 30s


    # depends_on:
    #
    # Nginx kay7taj WordPress ykoun ready 9bel ma Nginx
    # ybda.
    #
    # condition: service_healthy
    #
    # ma kat3nich ghir "WordPress container bdAt".
    #
    # kat3ni:
    #
    # "tsenna 7ta WordPress healthcheck ygol healthy."
    depends_on:
      wordpress:
        condition: service_healthy



  # ==========================================================
  # 2) WORDPRESS
  # ==========================================================

  wordpress:

    # Kanmountiw نفس wordpress_data volume
    # li mountinah f Nginx.
    #
    # WordPress kay7et files hna:
    #
    # /var/www/html
    #
    # w Nginx kay9rahom mn nafs volume.
    volumes:
      - wordpress_data:/var/www/html


    # Kanbniw image dyal WordPress mn Dockerfile dyalna.
    #
    # context:
    # directory li fih Dockerfile + conf + tools
    # li ghadi y7tajhom Docker build.
    build:
      context: ./srcs/requirements/wordpress
      dockerfile: Dockerfile


    # smit image dyal WordPress.
    image: wordpress


    # Docker y3awed ystarti container ila tstoppa
    # بسبب crash/problem.
    restart: unless-stopped


    # WordPress f nafs network m3a Nginx w MariaDB.
    networks:
      - inception_net


    # Secrets dyal WordPress.
    #
    # Hna kan9olo Compose:
    # "3ti had secrets l WordPress container."
    #
    # Dakhal container ghadi ybanou عادةً f:
    #
    # /run/secrets/wp_password
    # /run/secrets/wp_root_password
    #
    # entrypoint.sh y9der y9rahom b:
    #
    # cat /run/secrets/wp_password
    #
    # Password ma kat7tatch f Dockerfile wla image.
    secrets:
      - wp_password
      - wp_root_password


    # env_file:
    #
    # Kan3tiw variables li kaynin f .env l WordPress container.
    #
    # .env مناسب configuration li maشي secrets.
    #
    # Exemple:
    #
    # MYSQL_DATABASE=wordpress
    # MYSQL_USER=wpuser
    # DOMAIN_NAME=aschalh.42.fr
    #
    # Passwords ma khasnach n7ettohom hna ila 3andna
    # Docker secrets.
    env_file:
      - .env


    # healthcheck dyal WordPress/PHP-FPM.
    #
    # php-fpm8.2 -t:
    # kaytesti configuration dyal PHP-FPM.
    #
    # IMPORTANT:
    # -t kaytesti configuration,
    # maشي necessarily kay3ni belli PHP-FPM ready
    # bach yst9bel requests.
    #
    # donc khasna nchofo wach had healthcheck مناسب
    # l setup النهائي dyalna.
    healthcheck:
      test: ["CMD", "php-fpm8.2", "-t"]

      interval: 10s
      timeout: 5s
      retries: 5
      start_period: 30s


    # WordPress kay7taj MariaDB tkoun ready 9bel ma ybda setup.
    #
    # service_healthy:
    # ma ybda WordPress 7ta MariaDB healthcheck
    # y3ti healthy.
    depends_on:
      mariadb:
        condition: service_healthy



  # ==========================================================
  # 3) MARIADB
  # ==========================================================

  mariadb:

    # Kanmountiw mariadb_data volume f:
    #
    # /var/lib/mysql
    #
    # Hadi hiya البلاصة fin MariaDB katkhزن database data.
    #
    # L-volume kay7mi data dyalna ila container t7yda.
    #
    # Container:
    # /var/lib/mysql
    #       ↑
    #       │
    # mariadb_data
    volumes:
      - mariadb_data:/var/lib/mysql


    # Kanbniw MariaDB image mn Dockerfile dyalna.
    build:
      context: ./srcs/requirements/mariadb
      dockerfile: Dockerfile


    # smit image dyal MariaDB.
    image: mariadb


    # Docker y3awed ystarti MariaDB ila container tstoppa
    # بسبب crash/problem.
    restart: unless-stopped


    # MariaDB f nafs Docker network m3a WordPress.
    networks:
      - inception_net


    # Secrets dyal MariaDB.
    #
    # db_password:
    # password dyal database user.
    #
    # db_root_password:
    # password dyal MariaDB root.
    #
    # Dakhal container:
    #
    # /run/secrets/db_password
    # /run/secrets/db_root_password
    #
    # script.sh dyal MariaDB kay9ra had files.
    secrets:
      - db_password
      - db_root_password


    # Variables li kaynin f .env ghadi ydkhlo
    # l MariaDB container.
    #
    # Exemple:
    #
    # MYSQL_DATABASE=wordpress
    # MYSQL_USER=wpuser
    #
    # Hna configuration,
    # maشي password.
    env_file:
      - .env


    # Healthcheck dyal MariaDB.
    #
    # mysqladmin ping:
    # kaysewel MariaDB:
    #
    # "wach server khddam w ready?"
    #
    # -h localhost:
    # kaygol lih test MariaDB li khddama f نفس container.
    #
    # Ila MariaDB ready:
    #
    # healthy
    #
    # Ila ma readyach:
    #
    # unhealthy
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost"]

      interval: 10s
      timeout: 5s
      retries: 5
      start_period: 30s



# ============================================================
# 4) VOLUMES
# ============================================================

volumes:

  # Volume dyal WordPress files.
  #
  # WordPress container:
  #     /var/www/html
  #
  # Nginx container:
  #     /var/www/html
  #
  # Bjouj kaycharko نفس volume.
  wordpress_data:

    # Docker local volume driver.
    driver: local

    driver_opts:

      # type none + bind:
      # kan9olo Docker belli had volume ghadi ykoun
      # مربوط ب directory حقيقية f VM.
      type: none
      o: bind

      # device:
      # Hada هو path الحقيقي f VM/host.
      #
      # IMPORTANT:
      # Hada machi path dakhal container.
      #
      # Hada path f Linux VM dyalk.
      #
      # Exemple:
      # /home/YOUR_USER/data/wordpress
      #
      # khas had directory tkoun موجودة.
      device: /home/aschalh/data/wordpress


  # Volume dyal MariaDB.
  #
  # kay7fed database data خارج filesystem dyal container.
  mariadb_data:

    driver: local

    driver_opts:
      type: none
      o: bind

      # Path الحقيقي f VM fin ghadi ttsjjel MariaDB data.
      device: /home/aschalh/data/mariadb



# ============================================================
# 5) NETWORK
# ============================================================

networks:

  # Kanخلقو Docker network smitha inception_net.
  #
  # Nginx + WordPress + MariaDB
  # kamlin kaydkhlo l had network.
  #
  # Hada kaykhli containers yconnectaw m3a b3diyathom
  # b service names بدل IP addresses.
  #
  # Exemple:
  #
  # WordPress → mariadb:3306
  #
  # Nginx → wordpress:9000
  inception_net:

    # bridge:
    # Docker network driver li kayخلق network
    # خاصة بالcontainers.
    driver: bridge



# ============================================================
# 6) SECRETS
# ============================================================

secrets:

  # Password dyal MariaDB user.
  #
  # Docker Compose kayqra password mn file:
  #
  # ./secrets/db_password.txt
  #
  # w kaymountiha dakhal MariaDB container
  # f:
  #
  # /run/secrets/db_password
  db_password:
    file: ./secrets/db_password.txt


  # Password dyal MariaDB root.
  #
  # source:
  # ./secrets/db_root_password.txt
  #
  # dakhal container:
  # /run/secrets/db_root_password
  db_root_password:
    file: ./secrets/db_root_password.txt


  # Password dyal WordPress user/admin.
  #
  # source:
  # ./secrets/wp_password.txt
  #
  # dakhal WordPress container:
  # /run/secrets/wp_password
  wp_password:
    file: ./secrets/wp_password.txt


  # Password root/admin dyal WordPress.
  #
  # source:
  # ./secrets/wp_root_password.txt
  #
  # dakhal WordPress container:
  # /run/secrets/wp_root_password
  wp_root_password:
    file: ./secrets/wp_root_password.txt