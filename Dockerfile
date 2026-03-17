
# Stage 1: Build the application

FROM maven:3.9.9-eclipse-temurin-17 AS builder

# Set working directory
WORKDIR /app

# Copy pom.xml first (for dependency caching)
COPY springmvc/pom.xml .

# Download dependencies
RUN mvn dependency:go-offline -B

# Copy source code
COPY springmvc/src ./src

# Build WAR file
RUN mvn clean package -DskipTests

# -----------------------------
# Stage 2: Run on Tomcat
# -----------------------------
FROM tomcat:9.0-jdk17-temurin

# Remove default apps
RUN rm -rf /usr/local/tomcat/webapps/*

# Copy WAR from builder stage
COPY --from=builder /app/target/*.war /usr/local/tomcat/webapps/ROOT.war

# Expose port
EXPOSE 8080

# Start Tomcat
CMD ["catalina.sh", "run"]