# Build stage contains Maven and compiler; runtime contains only the JRE and built artifact.
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /src
COPY pom.xml .
COPY src ./src
RUN mvn --batch-mode --no-transfer-progress -DskipTests package

FROM eclipse-temurin:17-jre
WORKDIR /app
# Numeric non-root identity works with Kubernetes runAsNonRoot.
COPY --from=build /src/target/cloud-native-java-backend-platform-0.0.1-SNAPSHOT.jar app.jar
USER 10001:10001
ENV SERVER_ADDRESS=0.0.0.0
EXPOSE 8080
ENTRYPOINT ["java","-jar","/app/app.jar"]
