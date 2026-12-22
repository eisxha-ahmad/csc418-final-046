FROM eclipse-temurin:17-jre
COPY target/shopcalc.jar /app/shopcalc.jar
EXPOSE 8080
CMD ["java", "-jar", "/app/shopcalc.jar"]
