Conditions (if)
bash
if [ -d "/var/lib/mysql/mysql" ]; then
    echo "Deja initialized"
else
    echo "Khass ndir initialization"
fi


[ -d "path" ] → true ila directory kayn.
[ -f "path" ] → true ila file kayn.
[ -z "$VAR" ] → true ila variable khawya.
[ "$A" = "$B" ] → comparison dyal strings.

-----------------------------------------------
 Loops (until / while)
bash
until mysqladmin ping -h mariadb --silent; do
    echo "Waiting for MariaDB..."
    sleep 2
done
until <command>; do ... done → kaykemmel ykarrer l-block 7atta l-command tnaffed b success (exit code 0). Hadi l-pattern li khassek l-wait-loop

---------------------------------------------------
exec — muhim bzzaf (chouf Part 3)
bash
exec "$@"

exec ma-kaykhla9ch process jdida — kaybeddel l-process l-7aliya (bash) b-l-process l-jdida ($@ = arguments li jaw l-script, mital mysqld). Bla exec, l-process l-akhira (mysqld) katkoun child dyal bash, machi PID1.
----------------------------------------------------
$@ vs positional arguments
bash
# CMD ["mysqld"] f Dockerfile -> $@ dakhel entrypoint.sh = "mysqld"
# CMD ["php-fpm", "-F"]       -> $@ = "php-fpm -F"
-----------------------------------------------------
set -e


Ila 7ttiti had line f l-bidaya dyal script, script kaywqef mubacharatan ila chi command fchlat (exit code ≠ 0) — mfid bach ma-tkemmelch b state incohérent.
------------------------------------------------------
Qraya mn secret file (pattern _FILE, chouf Part 12)

DB_PASSWORD=$(cat "$MYSQL_PASSWORD_FILE")

$(...) = command substitution — kaykhtare output dyal command w kay7ttou f variable.
------------------------------------------------------
- dakhal debian kaynin folder mekhssin lchi hwayj
/
├── etc/          ← configuration
├── var/          ← data
├── tmp/          ← temporary files
└── usr/
    ├── bin/      ← programs/commands
    └── local/   => li kayzid user
        └── bin/  ← programs/scripts deyali
        

--------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------
#!/bin/bash
# ^ Shebang: kaygol l-Linux Kernel "had file khass ynaffed b interpreter /bin/bash"
# bla had line, Docker/system ma-3rafch b ay language l-file maktouba, w ymken
# ynaffedha b /bin/sh (li ma-3ndouch koulchi features li bash 3ndou, mital arrays, [[ ]]...)

# ila fchel chi command habas script bach maykhdmch b error
set -e
# ^ "set -e" (errexit mode): b default, bash script kaykemmel ynaffed line b line
# hata lo chi command fchel (exit code != 0) - had comportement khtir bzzaf f
# script dyal setup, 7it ymken "mysql_install_db" tfchel (mital manque disk space)
# w script ykemmel ka lo walou ma wqe3, w ghadi ywselk l "exec mysqld" 3la data
# corrompta. "set -e" kaybeddel had comportement: awel command li kayrejje3 exit
# code != 0, script kaywqef mubacharatan (b exit code dyalha) - bach l-error
# yban f logs (docker logs) mubacharatan, machi ykhbi w ykhalik tetesnaou b ghalta.

DB_PASSWORD=$(cat "/run/secrets/db_password")
# ^ "$(...)" = command substitution: bash kaynaffed l-command li f dakhelha
# (hna "cat /run/secrets/db_password"), kayakhod l-output (stdout) dyalha,
# w kay7ottou f variable DB_PASSWORD. "cat" ghi kayqra content dyal file w
# kaytba3ha. /run/secrets/db_password howa path li docker compose kaymounti
# fih l-secret "db_password" (declared f top-level "secrets:" f compose file)
# - had file fih password f plain text, mounted read-only, w howa l-tariqa
# li kaykhalina n-avoiti n-hardcode-i password f Dockerfile aw environment
# variable (li kaybane f "docker inspect").

DB_ROOT_PASSWORD=$(cat "/run/secrets/db_root_password")
# ^ nafs l-mecanisme b'dhat, ghi password mkhtalef (dyal user "root" f MariaDB,
# machi dyal user "wordpress"/l-application). Kanfarqou bin 2 passwords bach
# ila wa7d mnhoum tsraq/etkechef, l-domage ykoun mahdoud (root 3ndou privileges
# 3la koulchi, l-application user 3ndou privileges ghi 3la database dyalo).

mkdir -p /run/mysqld
# ^ "mkdir -p": kaykhla9 directory, w "-p" (parents) kaygol:
#   1. ila directory deja kayna, ma-3tich error (bla -p, mkdir kayrfod
#      ykhla9 directory li deja kayn)
#   2. ila parent directories ma-kaynin-ch (mital /run ma-kaynch), khla9hom
#      zada b tartib.
# 3lash khassna had directory: mariadb (l-package Debian) kaystaamel
# /run/mysqld bach t7ot fiha 2 files critique:
#   - mysqld.sock: Unix domain socket, l-tariqa l-asra3 li process f nafs
#     l-machine (mital "mysql" CLI client) kayconnectiw biha l-mysqld
#     (bdal TCP/IP, li 3ndou overhead zayd waqt processes f nafs l-host)
#   - mysqld.pid: file fih process ID dyal mysqld, kaystaamlouh scripts
#     bach y3rfo win howa l-process (mital bash mysqld_safe waqt monitoring)
# F installation "normale" (bla Docker), had directory kaytkhla9
# automatiquement waqt boot dyal l-machine b "systemd-tmpfiles" (service
# li kaykhla9/kaynaddaf temporary directories waqt startup). F container,
# ma-kaynch systemd (ghi process dyalna kaykhdem), donc bla had "mkdir -p"
# manuel, mysqld ghadi ykrach mn l-bidaya b error b7al
# "Can't create/write to file '/run/mysqld/mysqld.pid'".

chown mysql:mysql /run/mysqld
# ^ "chown user:group path": kaybeddel l-owner (w group) dyal file/directory.
# "mkdir" li dartha f l-line li fatet khla9 had directory b owner = root
# (7it l-process li darha, l-entrypoint script, kaykhdem b root b default -
# chouf "USER" instruction f Dockerfile, ila ma-hddadtihach, default = root).
# Walakin "mysqld" (l-process dyal MariaDB nafso) khass ykhdem b user "mysql"
# (non-root, security best practice - chouf Part 3 dyal notes dyalek dyal
# USER instruction). Ila /run/mysqld b9at owner=root, user "mysql" ma-3ndouch
# permission ykteb fiha (socket/pid files), w mysqld ghadi ykrach b
# "Permission denied". "chown mysql:mysql" kaybeddel l-owner l-user "mysql"
# w l-group l-group "mysql" (li tzadou automatiquement waqt "apt-get install
# mariadb-server" f Dockerfile dyalek).

# Idempotency: ila had folder khawya, ma3naha awel run -> khassna ndiro setup.
if [ ! -d "/var/lib/mysql/mysql" ]; then
# ^ "[ ! -d "path" ]": test conditionnel bash.
#   "-d path" = true ila "path" kayn w howa directory (machi file 3adi).
#   "!" = negation (l-3aks).
#   Donc l-condition kamla: "ila /var/lib/mysql/mysql ma-kaynach (wla
#   kayn walakin machi directory)".
# 3lash /var/lib/mysql/mysql b'dhat: had sub-directory (smitha "mysql", nafs
# smiya b l-parent, confusing walakin s7i7a) fiha "system tables" - tables
# internes li MariaDB kaystaamelhom bach ydabber users, privileges, w
# metadata dyalha nafsha (mital "mysql.user" table li fiha koulchi users w
# passwords hashed dyalhom). "mysql_install_db" (l-command li ghadi ndiro
# taht) howa li kaykhla9 had directory + system tables l-awla mra. Ila
# lqinaha deja kayna, ma3naha l-volume (mounted f /var/lib/mysql) deja fiha
# data mn run sabqa dyal container (chouf Part 5 dyal notes dyalek dyal
# persistence b volumes) - donc l-initialization deja sarat, w ila
# 3awdnaha nadiro, script ghadi yfchel (mysql_install_db kayrfod ykhdem
# 3la directory li deja fiha data) aw, khtar ktar, ymken ykhassar data
# mawjouda.

    echo "Initializing MariaDB..."
    # ^ "echo": ghi kaytba3 text l-stdout. Mfid bach t3ref (mn "docker logs")
    # f ay branch dyal l-if script dakhel, khassatan waqt debugging.

    mysql_install_db --user=mysql --datadir=/var/lib/mysql
    # ^ Command rasmi dyal MariaDB li kaykhla9 l-"system tables" l-awla mra:
    #   --user=mysql: kaygol l-command "khdem/khla9 files b owner mysql"
    #     (nafs l-mabda2 dyal chown li fatet - files li ghadi ykhla9 khass
    #     ykounou accessible mn user mysql, machi root)
    #   --datadir=/var/lib/mysql: fin ghadi ykhla9 had l-files (had path
    #     howa l-istandard, w howa l-path li Named Volume dyalek (chouf
    #     Part 5) khass ykoun mounted 3lih, bach data tb9a persistante)
    # Ba3d had command, /var/lib/mysql/mysql (li checkina 3liha f l-if)
    # ghadi tkoun mawjouda.

    mysqld --user=mysql &
    # ^ "mysqld": l-executable/binary li kaydir l-khedma 7a9iqiya dyal
    # MariaDB server (l-process li kayst9bel SQL queries, kayqra/kaykteb
    # data...). "--user=mysql": kaygol l-process "khdem b UID/GID dyal
    # user mysql", machi root (security - même lo l-entrypoint script
    # nafso kaykhdem b root, l-process dyal mysqld nafso ma-khassouch).
    # "&" f l-akhir: hadi l-mafta7 - kaygol l-bash "chghel had command
    # f BACKGROUND (asynchrone), w kemmel l-script mubacharatan, bla
    # matsenna l-command tkemmel". Bla "&", script ghadi yb9a "wa9ef"
    # 3la had line l-abad (7it mysqld, ka database server, ma-kaykhrejsh
    # mnou raso - kaybqa khddam l-infini bach yst9bel connections), w
    # l-lines li mn ba3d (mysql -u root ...) ma-ghadich ynaffedou 7atta.
    # Donc hna 3ndna 2 processes: bash (l-script, PID X) w mysqld (child
    # process, PID Y) - kaykhdmou f "parallel" (conceptuellement).

    until mysqladmin ping --silent; do
        sleep 1
    done
    # ^ "until <condition>; do ... done": l-3aks dyal "while" - kaykemmel
    # ykarrer l-block (dakhel do...done) MA DAM l-condition (mysqladmin
    # ping --silent) kaTFCHEL (exit code != 0), w kaywqef mlli l-condition
    # TENJEH (exit code = 0).
    #   "mysqladmin ping": command li kaydir "ping" l-mysqld (kaycheck
    #     wach l-server 3andou connection disponible w kaydawi). Ila
    #     mysqld mazal ma-bdach ykhdem 7a9iqatan (l-"&" li fatet ghi
    #     chghlat l-process, walakin khassou chwiya dyal wa9t bach
    #     ywlli ready ykhdem/yst9bel connections), "mysqladmin ping"
    #     ghadi yfchel (exit code != 0, machi kaytba3 walou b sebab
    #     "--silent").
    #   "--silent": kaykhelli mysqladmin ma-kaytba3-ch message (success
    #     aw error) l-stdout - ghi l-exit code howa li muhim hna, machi
    #     l-output textuel.
    #   "sleep 1": ntsennaw second wa7da qbel matal l-command mrra khra
    #     (bach ma-nchghloush CPU b tests mtakarrira bla ma yb9a chi
    #     wa9t l-nefas).
    # Had loop kamel = "wait-loop" (chouf Part 6 dyal notes dyalek) -
    # kaykhalina n-avoiti n-diro SQL commands qbel ma mysqld tkoun
    # 7a9iqatan ready (ila darnahoum bkri bzzaf, ghadi yban error
    # "Can't connect to local MySQL server").

    mysql -u root <<EOF
CREATE DATABASE IF NOT EXISTS ${MYSQL_DATABASE};
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON ${MYSQL_DATABASE}.* TO '${MYSQL_USER}'@'%';
ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}';
FLUSH PRIVILEGES;
EOF
    # ^ "mysql -u root <<EOF ... EOF": had syntax smitha "heredoc" (here
    # document). "<<EOF" kaygol l-bash "khod koulchi li jaya (l-lines li
    # mn ba3d) 7atta tal9a "EOF" b-wa7daha f line, w siftha ka input
    # (stdin) l-command li 9belha (hna "mysql -u root")". Donc, bdal ma
    # nkatbou 5 commands SQL mnfslin (5 mrat "mysql -u root -e '...'"),
    # kansiftouhoum kamlin f "connection wa7da" l-mysql client.
    #   "mysql -u root": kayconnecti l-mysql server (client CLI) b user
    #     "root". Muhim tal9ah: had l-marra hna, "root" mazal 3andou
    #     BLA PASSWORD (default waqt "mysql_install_db" l-awla mra,
    #     l-authentification kaykoun "unix socket auth" aw bla password
    #     l-l-instance jdida) - lihada l-command ma-3tатch "-p" (password
    #     flag) hna, w l-ALTER USER (khtwa 4 taht) howa li ghadi
    #     y3ti root password l-l-marra l-oula.
    #   Line 1 (CREATE DATABASE): kaykhla9 database smitha
    #     ${MYSQL_DATABASE} (variable environment, jaya mn "environment:"
    #     f docker-compose.yml, mital "wordpress") - "IF NOT EXISTS"
    #     idempotency zada 3la mustawa SQL (ila database deja kayna,
    #     ma-3tich error).
    #   Line 2 (CREATE USER): kaykhla9 user MariaDB (machi user Linux!
    #     had 2 mafahim mkhtalfin totalement) smitha ${MYSQL_USER}
    #     (mital "wordpress"), accessible mn "%" (ay host/IP - muhim
    #     f context Docker, 7it WordPress container 3andou IP mkhtalef,
    #     w "%" kaykhali koulchi IPs), "IDENTIFIED BY" = password dyalo
    #     (l-value li jayin mn DB_PASSWORD, l-variable li 9rina mn secret
    #     f bidaya script).
    #   Line 3 (GRANT ALL PRIVILEGES): kay3ti l-user ${MYSQL_USER}
    #     privileges kamlin (SELECT, INSERT, UPDATE, DELETE, CREATE
    #     TABLE...) GHI 3la database ${MYSQL_DATABASE} (l-"."."*" ba3d
    #     l-ism dyal database ka3ni "koulchi tables dakhelha") - machi
    #     3la databases okhrin, hadi l-mabda2 dyal "least privilege"
    #     (security: user dyal l-application ma-khassouch ykoun 3andou
    #     access l-koulchi f l-server).
    #   Line 4 (ALTER USER root): hna kanbeddlou password dyal "root"
    #     mn "bla password" (default) l-DB_ROOT_PASSWORD (jayin mn
    #     secret). Ba3d had line, root ma-3adch accessible bla password.
    #   Line 5 (FLUSH PRIVILEGES): kaygol l-mysqld "3awed 9ra permissions
    #     tables mn disk l-memory" - waqt tbeddel privileges/users b SQL
    #     mubacharatan (machi b commands rasmiyin b7al GRANT waqt
    #     l-modification wa7ha ta7ta hadi kafya, walakin best practice
    #     dima tzidha bach ma-ykounch chi cache qdim mst3ml).

    mysqladmin -u root -p"${DB_ROOT_PASSWORD}" shutdown
    # ^ Kanwa9fou l-instance dyal mysqld li chghlnaha b "&" (l-instance
    # dyal "setup"). "-p${DB_ROOT_PASSWORD}" (bla space bin -p w
    # l-password, syntax dyal mysqladmin): daba root 3andou password
    # (bdlnaha f khtwa li fatet), donc khassna n3tiwha bach l-command
    # "shutdown" ykhdem (bla password s7i7, mysqladmin ghadi yrfod
    # ynaffed l-command, 7it "shutdown" operation sensible/privilegiée).
    # 3lash kanwa9fouha: bach l-instance l-finale (l-wa7ida li ghadi
    # tkoun PID1 dakhel container, chouf khtwa "exec mysqld" f l-akhir)
    # tbda "propre" - bla 2 processes dyal mysqld kaykhdmou f nafs
    # l-wa9t (conflict 3la port 3306 w 3la socket file).

    echo "Done."
# ^ mn ba3d ghadi tji "fi" (chouf taht), l-branch "if" salat hna.
else
    echo "Already initialized."
fi
# ^ "fi" = "if" maqloub, hadi l-tariqa b-ha bash kay3arf fyn kaywqef l-block
# dyal l-condition (b7al "}" f languages okhrin b7al C/JavaScript). "else"
# (l-branch li ghadi ynaffed ila l-condition dyal l-if kanet FALSE, ya3ni
# /var/lib/mysql/mysql KAYNA) ghi kaytba3 message "Already initialized" -
# koulchi l-mar7ala dyal initialization (mysql_install_db, temporary
# instance, SQL setup) katetkhtaa kamla, 7it deja saret f run sabqa.

exec mysqld
# ^ "exec": had command howa l-akhir w l-akthar muhim f l-script kamel.
# "exec <command>" f bash ma-kaykhla9-ch process/child jdid (b7al ma
# kaywqe3 m33 "&" li st3mlnaha fuq, aw ghi ma3 ay command 3adi) - "exec"
# KAYBEDDEL l-process l-7ali (l-bash script li rah kaynaffed daba) BINAFSSO
# b l-command l-jdid (hna "mysqld"), b NAFS L-PID.
# Ya3ni:
#   Qbel "exec mysqld": PID 1 (l-process principal dakhel container) =
#     bash (l-script "entrypoint.sh").
#   Ba3d "exec mysqld": PID 1 (NAFS L-PID, bla ma ytbeddel) = mysqld
#     (l-process dyal bash "khtafa" - kaywlli mysqld 7a9iqatan, machi
#     ghi kaychghlha kaddam b7al child).
# 3lach had haja critique: Docker (waqt "docker stop") kaysift signal
# SIGTERM l PID1 dakhel container - ghi biha. Ila PID1 howa bash (ila
# st3mlna "mysqld" bla "exec", aw st3mlna "mysqld_safe" li howa
# wrapper/fork zada), SIGTERM ghadi ywsel l-bash, machi l-mysqld
# 7a9iqatan - w bash ma-3ndouch "handler" special l-had signal, donc
# mysqld (li howa child, machi PID1) ymkin ma-tetwa9fsh b tariqa
# "gracieuse" (graceful shutdown: kaysara7 connections, kaykteb data
# li mazal f memory l-disk, kaysera7 files bla corruption) - w Docker,
# ba3d 10 secondes (default timeout), ghadi ysift SIGKILL (kill force,
# bla negotiation), li ymken ykhalef data corrompta (chouf Part 3 dyal
# notes dyalek: "PID1 problem", l-mafhoum kamel mcharra7 hnak b tafsil
# zyad).
# B "exec mysqld", SIGTERM kaywsel l-mysqld MUBACHARATAN (7it howa PID1
# 7a9iqatan), w mysqld 3andou l-code li kaydir graceful shutdown waqt
# ma-yst9bel SIGTERM.