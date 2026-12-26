# ---- Etapa 1: separar el jar en capas ----
FROM eclipse-temurin:17-jre AS builder
WORKDIR /builder
COPY build/libs/*.jar application.jar
RUN java -Djarmode=tools -jar application.jar extract --layers --destination extracted

# ---- Etapa 2: imagen final ----
FROM eclipse-temurin:17-jre
WORKDIR /app

# Usuario sin privilegios: la app no corre como root
RUN groupadd --system app && useradd --system --gid app --no-create-home app

# Capas ordenadas de la que menos cambia a la que más cambia
COPY --from=builder /builder/extracted/dependencies/ ./
COPY --from=builder /builder/extracted/spring-boot-loader/ ./
COPY --from=builder /builder/extracted/snapshot-dependencies/ ./
RUN true
COPY --from=builder /builder/extracted/application/ ./

USER app

# La JVM usa como máximo el 75% de la memoria que le asigne el contenedor
ENV JAVA_TOOL_OPTIONS="-XX:MaxRAMPercentage=75.0"

EXPOSE 8080
ENTRYPOINT ["java", "-jar", "application.jar"]