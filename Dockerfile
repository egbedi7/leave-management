FROM eclipse-temurin:21-jre

WORKDIR /app

COPY target/leave-management-0.0.1-SNAPSHOT.jar app.jar

EXPOSE 8095

ENTRYPOINT ["java", "-jar", "app.jar"]
