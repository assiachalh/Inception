FROM debian:bookworm

RUN apt-get update && \
    apt-get install -y vsftpd && \
    rm -rf /var/lib/apt/lists/*

COPY tools/ftp.sh /usr/local/bin/ftp.sh

RUN chmod +x /usr/local/bin/ftp.sh

EXPOSE 21 21000-21010

ENTRYPOINT ["/usr/local/bin/ftp.sh"]

CMD ["vsftpd", "/etc/vsftpd.conf"]