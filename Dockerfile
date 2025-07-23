FROM thelastpickle/cassandra-reaper:3.8.0

ENV USER_ID=999

USER root

ADD run.sh /

# Use specific Alpine version and install required packages
RUN echo 'https://dl-cdn.alpinelinux.org/alpine/v3.20/main/' > /etc/apk/repositories \
    && apk add --no-cache openssl \
    && apk update \
    && apk upgrade

# Set ownership on original files (read-only source)
RUN chown ${USER_ID}:0 \
    /etc/cassandra-reaper/cassandra-reaper.yml \
    /usr/local/lib/cassandra-reaper.jar \
    /usr/local/bin/entrypoint.sh \
    /usr/local/bin/configure-persistence.sh \
    /usr/local/bin/configure-webui-authentication.sh \
    /usr/local/bin/configure-metrics.sh \
    /usr/local/bin/configure-jmx-credentials.sh \
    /usr/local/bin/spreaper \
    /etc/cassandra-reaper/shiro.ini && \
    chown -R ${USER_ID}:0 \
    /var/lib/cassandra-reaper \
    /usr/local/bin/entrypoint.sh \
    /etc/cassandra-reaper/shiro \
    /var/log/cassandra-reaper

# Make run.sh executable and owned by the same UID
RUN chmod +x /run.sh && \
    chown ${USER_ID}:0 /run.sh

# Create new config dir for volume mount
RUN mkdir -p /etc/cassandra-reaper/config && \
    chown -R ${USER_ID}:0 /etc/cassandra-reaper/config

# This is the new writable mount
VOLUME /etc/cassandra-reaper/config

USER ${USER_ID}

ENTRYPOINT ["/run.sh"]
