FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn -B -DskipTests dependency:go-offline
COPY src ./src
RUN mvn -B -DskipTests clean package


FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
RUN mkdir -p /app/data \
    && chown -R 10001:10001 /app
COPY --from=build /app/target/*.jar app.jar
USER 10001:10001
EXPOSE 8084
ENTRYPOINT ["java", "-jar", "app.jar"]