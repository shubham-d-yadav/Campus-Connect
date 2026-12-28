#!/bin/sh
set -e

PORT="${PORT:-8080}"
echo "[CampusConnect] Binding Tomcat HTTP port to: $PORT"

if [ -f /usr/local/tomcat/conf/server.xml ]; then
    sed -i "s/port=\"8080\"/port=\"$PORT\"/g" /usr/local/tomcat/conf/server.xml
fi

# Configurable JVM memory and flags via environment variables
JAVA_XMS="${JAVA_XMS:-128m}"
JAVA_XMX="${JAVA_XMX:-384m}"
JVM_OPTS="${JVM_OPTS:--XX:+UseG1GC -XX:TieredStopAtLevel=1 -Djava.security.egd=file:/dev/./urandom}"
export CATALINA_OPTS="-Xms${JAVA_XMS} -Xmx${JAVA_XMX} ${JVM_OPTS} ${CATALINA_OPTS}"

exec catalina.sh run
