FROM eclipse-temurin:17-jre

WORKDIR /app

# app.jar is produced by "mvn package" (finalName=app in pom.xml)
COPY target/app.jar app.jar

EXPOSE 8080

# Run as a non-root user
USER 10001

ENTRYPOINT ["java", "-jar", "app.jar"]
