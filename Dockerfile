# ============================================================
# La Doñita Gourmet · imagen para Render (o cualquier Docker)
# 1) Maven compila el WAR   2) Tomcat 10.1 + JDK 17 lo sirve como ROOT.war
# Variables de entorno (en Render → Environment):
#   LADONITA_DB_MODO=mysql · LADONITA_DB_URL · LADONITA_DB_USER · LADONITA_DB_PASSWORD
#   LADONITA_APP_URL=https://<tu-servicio>.onrender.com · LADONITA_APP_WHATSAPP=51937227925
#   Correo:   LADONITA_MAIL_HOST · LADONITA_MAIL_PORT · LADONITA_MAIL_USUARIO · LADONITA_MAIL_CLAVE
#   WhatsApp: LADONITA_WHATSAPP_TOKEN · LADONITA_WHATSAPP_PHONE_ID (opcional, envío automático)
# ============================================================
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app
COPY JavaNetbeans/pom.xml JavaNetbeans/pom.xml
RUN mvn -B -q -f JavaNetbeans/pom.xml dependency:go-offline
COPY . .
RUN mvn -B -f JavaNetbeans/pom.xml clean package -DskipTests

FROM tomcat:10.1-jdk17-temurin
RUN rm -rf /usr/local/tomcat/webapps/*
# HZ-05: sin versión del servidor en las páginas de error.
# RemoteIpValve: Render entrega HTTPS a través de su proxy (X-Forwarded-For / X-Forwarded-Proto);
# así la app conoce la IP real (límite de consultas de /seguimiento) y que la conexión es HTTPS (HSTS).
RUN sed -i 's#</Host>#  <Valve className="org.apache.catalina.valves.RemoteIpValve" remoteIpHeader="x-forwarded-for" protocolHeader="x-forwarded-proto" />\n        <Valve className="org.apache.catalina.valves.ErrorReportValve" showReport="false" showServerInfo="false" />\n      </Host>#' /usr/local/tomcat/conf/server.xml
COPY --from=build /app/JavaNetbeans/target/ladonita.war /usr/local/tomcat/webapps/ROOT.war
ENV JAVA_OPTS="-Xmx300m -Duser.timezone=America/Lima" \
    LADONITA_DB_MODO="mysql" \
    LADONITA_APP_COOKIE_SEGURA="true" \
    LADONITA_LOG_DIR="/usr/local/tomcat/logs/ladonita"
EXPOSE 8080
