# syntax=docker/dockerfile:1
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /build
COPY pom.xml .
COPY services/performance/pom.xml services/performance/pom.xml
COPY services/performance/src/main/ services/performance/src/main/
COPY frontend/src/views/performance/ frontend/src/views/performance/
COPY frontend/src/api/performance/ frontend/src/api/performance/
RUN --mount=type=cache,target=/root/.m2/repository \
    mvn -B -ntp -f services/performance/pom.xml -Dmaven.test.skip=true package

FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
COPY --from=build /build/services/performance/target/performance.jar /app/performance.jar
ENV PERFORMANCE_BIND_ADDRESS=0.0.0.0 PERFORMANCE_PORT=8084
USER 10001:10001
EXPOSE 8084
HEALTHCHECK --interval=10s --timeout=5s --start-period=60s --retries=6 \
    CMD wget -q -O /dev/null http://127.0.0.1:8084/actuator/health/readiness || exit 1
ENTRYPOINT ["java", "-jar", "/app/performance.jar"]
