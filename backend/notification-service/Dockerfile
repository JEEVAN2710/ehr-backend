# ============================================
# Stage 1: Build the application with Maven
# ============================================
FROM maven:3.9-eclipse-temurin-17-alpine AS build

WORKDIR /app

# Copy dependency descriptor first to leverage Docker layer caching
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Copy source code and build the JAR
COPY src ./src
RUN mvn clean package -DskipTests -B

# ============================================
# Stage 2: Create a lightweight runtime image
# ============================================
FROM eclipse-temurin:17-jre-alpine

LABEL maintainer="MedicalLocker Team"
LABEL description="MedicalLocker EHR Notification Microservice"

WORKDIR /app

# Create a non-root user for security
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# Copy the built JAR from the build stage
COPY --from=build /app/target/notification-service-1.0.0.jar app.jar

# Switch to non-root user
USER appuser

# Expose the application port
EXPOSE 8081

# Health check
HEALTHCHECK --interval=30s --timeout=10s --retries=3 \
    CMD wget -qO- http://localhost:8081/api/health || exit 1

# Run the application
ENTRYPOINT ["java", "-jar", "app.jar"]
