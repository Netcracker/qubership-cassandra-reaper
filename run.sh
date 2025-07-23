#!/bin/bash
set -x
set -e

CONFIG_DIR="/etc/cassandra-reaper/config"
SOURCE_DIR="/etc/cassandra-reaper"

if [[ $REAPER_CASS_NATIVE_PROTOCOL_SSL_ENCRYPTION_ENABLED == "true" ]]; then
  keytool -import -trustcacerts -noprompt -alias ca_alias -file /usr/ssl/ca.crt -keystore /tmp/truststore.jks -storepass reaper_password
  openssl pkcs12 -export -in /usr/ssl/tls.crt -inkey /usr/ssl/tls.key -out /tmp/client.p12 -CAfile /usr/ssl/ca.crt -name client-cert -passout pass:reaper_password
fi

if [[ ! -f "${CONFIG_DIR}/cassandra-reaper.yml" ]]; then
  cp "${SOURCE_DIR}/cassandra-reaper.yml" "${CONFIG_DIR}/"
fi

if [[ ! -f "${CONFIG_DIR}/shiro.ini" ]]; then
  cp "${SOURCE_DIR}/shiro.ini" "${CONFIG_DIR}/"
fi

# Ensure ownership (optional, depending on volume mount behavior)
chown -R ${USER_ID}:0 "${CONFIG_DIR}"

#call original entrypoint
exec /usr/local/bin/entrypoint.sh cassandra-reaper