# 1. Web page
FROM node:22-alpine AS web
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY index.html vite.config.ts tsconfig*.json ./
COPY src ./src
RUN npm run build

# 2. Server, with the page inside
FROM maven:3.9-eclipse-temurin-21-alpine AS server
WORKDIR /app
COPY backend/pom.xml .
RUN mvn -B dependency:go-offline
COPY backend/src ./src
COPY --from=web /app/dist ./src/main/resources/static
RUN mvn -B package -DskipTests

# 3. Only what is needed to run it
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
COPY --from=server /app/target/exec-agent-backend-1.0.0.jar app.jar
USER nobody
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
