FROM docker.io/library/eclipse-temurin:25-jre-alpine

WORKDIR /app

# Copy the pre-built Spring Boot JAR (see ../copy-jars.sh)
COPY ./*.jar app.jar

EXPOSE 8550

ENTRYPOINT ["java", "-jar", "app.jar"]
