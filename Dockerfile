FROM thelastpickle/cassandra-reaper::3.6.0

ENV USER_ID=999

USER root
ADD run.sh /

RUN echo 'https://dl-cdn.alpinelinux.org/alpine/v3.20/main/' > /etc/apk/repositories \
    && apk add --no-cache openssl \
    && apk update \
    && apk upgrade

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

RUN chmod +x /run.sh
RUN chown ${USER_ID}:0 /run.sh

RUN chmod 777 /etc/cassandra-reaper/

VOLUME /etc/cassandra-reaper/

USER ${USER_ID}

ENTRYPOINT ["/run.sh"]

