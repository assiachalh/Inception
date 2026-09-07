FROM debian:bookworm-slim

RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates curl tar && \
    rm -rf /var/lib/apt/lists/*

RUN curl -fsSL \
    https://github.com/portainer/portainer/releases/download/2.39.2/portainer-2.39.2-linux-amd64.tar.gz \
    -o /tmp/portainer.tar.gz && \
    tar -xzf /tmp/portainer.tar.gz -C /tmp && \
    mv /tmp/portainer/portainer /usr/local/bin/portainer && \
    mkdir -p /opt/portainer && \
    mv /tmp/portainer/public /opt/portainer/public && \
    rm -rf /tmp/portainer /tmp/portainer.tar.gz && \
    chmod +x /usr/local/bin/portainer

COPY tools/start.sh /usr/local/bin/start.sh

RUN chmod +x /usr/local/bin/start.sh

EXPOSE 9443

ENTRYPOINT ["/usr/local/bin/start.sh"]