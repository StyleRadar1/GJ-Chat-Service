# Etapa 1: compila con Maven
FROM maven:3.10.0-eclipse-temurin-27 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn -B -q dependency:go-offline
COPY src ./src
RUN mvn -B -q package -DskipTests -Dmaven.test.skip=true

# Etapa 2: imagen liviana solo con el JRE
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
RUN addgroup -S styleradar && adduser -S styleradar -G styleradar
COPY --from=build /app/target/gj-chat-service.jar app.jar
COPY docker-entrypoint.sh /app/docker-entrypoint.sh
RUN chmod 755 /app/docker-entrypoint.sh
RUN chown styleradar:styleradar app.jar
USER styleradar
ENV JAVA_TOOL_OPTIONS="-XX:MaxRAMPercentage=75.0"
EXPOSE 8320
HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
  CMD wget -qO- http://localhost:8320/actuator/health | grep -q '"status":"UP"' || exit 1
ENTRYPOINT ["/app/docker-entrypoint.sh"]
