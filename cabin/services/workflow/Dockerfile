# syntax=docker/dockerfile:1
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /build
COPY . .
RUN --mount=type=cache,target=/root/.m2/repository \
    mvn -B -ntp -pl services/workflow -am -Dmaven.test.skip=true package

FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
COPY --from=build /build/services/workflow/target/workflow-0.1.0-SNAPSHOT.jar /app/workflow.jar
ENV CABIN_BIND=0.0.0.0 WORKFLOW_PORT=8085
USER 10001:10001
EXPOSE 8085
ENTRYPOINT ["java","-jar","/app/workflow.jar"]
