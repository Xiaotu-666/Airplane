# syntax=docker/dockerfile:1
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /build
COPY . .
RUN --mount=type=cache,target=/root/.m2/repository \
    mvn -B -ntp -pl services/registry -am -Dmaven.test.skip=true package

FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
COPY --from=build /build/services/registry/target/registry.jar /app/app.jar
ENV CABIN_BIND=0.0.0.0 REGISTRY_PORT=8761 REGISTRY_HOSTNAME=registry
USER 10001:10001
EXPOSE 8761
ENTRYPOINT ["java","-jar","/app/app.jar"]
