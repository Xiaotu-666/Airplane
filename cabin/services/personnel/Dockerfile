ARG JAVA_IMAGE=eclipse-temurin:21-jre-alpine
FROM ${JAVA_IMAGE}
COPY target/personnel-service.jar /app.jar
USER 10001:10001
CMD ["java","-jar","/app.jar"]
