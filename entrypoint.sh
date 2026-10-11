#!/bin/sh
set -e

# Support dynamic PORT environment variable provided by Render or cloud hosts
PORT="${PORT:-8080}"
echo "[CampusConnect] Binding Tomcat HTTP port to: $PORT"

if [ -f /usr/local/tomcat/conf/server.xml ]; then
    sed -i "s/port=\"8080\"/port=\"$PORT\"/g" /usr/local/tomcat/conf/server.xml
fi

# High-Performance Fast-Boot Flags for Render Free Tier (0.1 CPU, 512MB RAM)
# 1. -Xms128m -Xmx384m: Prevents OOM kills while leaving headroom for OS & native threads
# 2. -XX:TieredStopAtLevel=1: Restricts JIT to C1 compiler for up to 3x faster container boot
# 3. -Djava.security.egd=file:/dev/./urandom: Eliminates entropy blocking on Linux during startup
export CATALINA_OPTS="-Xms128m -Xmx384m -XX:+UseG1GC -XX:TieredStopAtLevel=1 -Djava.security.egd=file:/dev/./urandom ${CATALINA_OPTS}"

exec catalina.sh run
