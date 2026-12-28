# ==============================================================================
# CampusConnect - Production Dockerfile for Render Deployment
# Runtime: Apache Tomcat 9 (javax.servlet) on Eclipse Temurin JDK 17
# ==============================================================================
FROM tomcat:9.0-jdk17-temurin

LABEL maintainer="CampusConnect LTCE"
LABEL description="Official Campus Events & Opportunities Hub - Lokmanya Tilak College of Engineering"

# Remove default Tomcat web applications
RUN rm -rf /usr/local/tomcat/webapps/*

WORKDIR /app

COPY src/ /app/src/
COPY WebContent/ /app/WebContent/
COPY entrypoint.sh /entrypoint.sh

RUN chmod +x /entrypoint.sh

# Compile Java MVC classes
RUN mkdir -p /app/WebContent/WEB-INF/classes && \
    find /app/src -name "*.java" > /app/sources.txt && \
    javac -encoding UTF-8 \
      -cp "/app/WebContent/WEB-INF/lib/*:/usr/local/tomcat/lib/*" \
      -d /app/WebContent/WEB-INF/classes \
      @/app/sources.txt && \
    rm -f /app/sources.txt

# Deploy strictly ONE context (ROOT) and remove build sources
RUN cp -r /app/WebContent /usr/local/tomcat/webapps/ROOT && \
    rm -rf /app/src /app/WebContent

# Speed up Tomcat initialization: Skip unnecessary JAR scanning during boot
RUN sed -i 's/tomcat.util.scan.StandardJarScanFilter.jarsToSkip=/tomcat.util.scan.StandardJarScanFilter.jarsToSkip=*.jar,/g' /usr/local/tomcat/conf/catalina.properties

# Run as non-root user
RUN groupadd -r campusconnect && useradd -r -g campusconnect -d /usr/local/tomcat -s /sbin/nologin campusconnect && \
    chown -R campusconnect:campusconnect /usr/local/tomcat /app /entrypoint.sh

WORKDIR /usr/local/tomcat
USER campusconnect

EXPOSE 8080

ENTRYPOINT ["/entrypoint.sh"]
