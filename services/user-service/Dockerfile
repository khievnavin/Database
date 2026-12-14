# Use GraalVM Community Edition (e.g., JDK 21 or 25)
FROM docker.io/library/eclipse-temurin:25-jre-alpine

WORKDIR /app

# Copy your pre-built Spring Boot / Java JAR
COPY ./*.jar app.jar

EXPOSE 8554

ENTRYPOINT ["java", "-jar", "app.jar"]
