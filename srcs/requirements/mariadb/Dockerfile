FROM debian:bookworm

#documentaion  katgoul bli had conatainer ka listen 3la posrt 3306
EXPOSE 3306 

#daba kandiro apt-get  kanjibo ga3 packaging li kaynin   
# w kanhathoum fdak path  w mn ba3d  ka instaliw  manhoum  
#mariadb server  wkanhaydohoum hitach safi instalina dakchy 
#li kena mehtajin bih bach nsgharo image  wmayb9awch adna  
#lists w metadata li jabtha apt  mamahtjinhoumch 
#bela update   install b version 9edima 
#l-installation. Muhim: khassha tkoun
#     f NAFS L-RUN bach l-cleanup ykhdem 7a9iqatan (chouf Part 3:
#     "cache invalidation" - ila drtiha f RUN mnfsel, l-layer l-9dima
#     (fiha l-cache) tebqa mawjouda f disk, l-cleanup ghi kayghatti
#     3liha f merged view, bla ma ymse7ha 7a9iqatan).

RUN apt-get update && apt-get install -y mariadb-server  \
&& rm -rf /var/lib/apt/lists/*

#fen mariadb kathat configuration deyalha dpkg -L mariadb-server or dpkg -L mariadb-server | grep conf
#daba kanhato confi f conatianer deyal maria hitach ghadi thatajo whiya khedama
#hit conf kaygoul l mariadb-server setting li khassha tekhdmhoum, d=directory, build
COPY conf/maria.conf /etc/mysql/mariadb.conf.d/maria.conf
#script kaygoul l container kifach ykhdm  w kifach yconnecta 
#chno ndir bach nwajad wnkhdam mariadb m3a wordpress w kifach ycreate database w user w password
#te9adar thato f ay path nta tekhtaro , katcheghal f run
COPY tools/script.sh /usr/local/bin/script.sh
#excutable permission 3la script bash li kaykhdm l container
RUN chmod +x /usr/local/bin/script.sh

#mli ybda container  tebda tekhdam liya script f mysqld ka main process 
ENTRYPOINT ["/usr/local/bin/script.sh"]
#mysql  howa li kaykhdam  mariadb server
#MariaDB = smiya database server
#mysqld = process/program li kaykhdam had server => excutable
CMD ["mysqld"]