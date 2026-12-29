# syntax=docker/dockerfile:1
FROM maven:3.9-eclipse-temurin-21 AS backend
WORKDIR /build
COPY pom.xml .
COPY gateway/ gateway/
COPY services/ services/
COPY shared/ shared/
COPY frontend/src/ frontend/src/
RUN --mount=type=cache,target=/root/.m2/repository \
    mvn -B -ntp -DskipTests package

FROM node:24-alpine AS frontend
WORKDIR /build
COPY frontend/package.json frontend/package-lock.json ./
RUN --mount=type=cache,target=/root/.npm npm ci --no-audit --no-fund
COPY frontend/ ./
RUN npm run build

FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
ENV JAVA_TOOL_OPTIONS="-Xms64m -Xmx384m -Duser.timezone=UTC"
COPY --from=backend /build/gateway/target/gateway.jar gateway.jar
COPY --from=backend /build/services/identity/target/identity.jar identity.jar
COPY --from=backend /build/services/personnel/target/personnel-service.jar personnel.jar
COPY --from=backend /build/services/event/target/event-0.1.0-SNAPSHOT.jar event.jar
COPY --from=backend /build/services/performance/target/performance.jar performance.jar
COPY --from=backend /build/services/workflow/target/workflow-0.1.0-SNAPSHOT.jar workflow.jar
COPY --from=frontend /build/dist/ frontend/
USER 10001:10001
ENTRYPOINT ["java","-jar"]
