# Étage 1 : compiler le jar autonome avec Maven et un JDK complet
FROM maven:3.9-eclipse-temurin-25 AS build
WORKDIR /app
# pom.xml seul d'abord : les dépendances restent en cache tant qu'il ne change pas
COPY pom.xml .
RUN mvn -B dependency:go-offline
COPY src ./src
RUN mvn -B clean package -DskipTests

# Étage 2 : uniquement un JRE et le jar, sans Maven ni sources
FROM eclipse-temurin:25-jre-noble
WORKDIR /app
COPY --from=build /app/target/demo-cicd-*.jar app.jar
USER 1000:1000
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
