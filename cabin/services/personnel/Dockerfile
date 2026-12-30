# syntax=docker/dockerfile:1
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /build
COPY . .
RUN --mount=type=cache,target=/root/.m2/repository \
    mvn -B -ntp -pl services/personnel -am -Dmaven.test.skip=true package

FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
COPY --from=build /build/services/personnel/target/personnel-service.jar /app/app.jar
ENV SERVER_ADDRESS=0.0.0.0 SERVER_PORT=8082
USER 10001:10001
EXPOSE 8082
ENTRYPOINT ["java","-jar","/app/app.jar"]
