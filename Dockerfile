# Multi-stage build for ALL AI
FROM eclipse-temurin:21-jdk-jammy AS builder

WORKDIR /app

# Install Node.js and Git for frontend build
RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - && \
    apt-get update && \
    apt-get install -y nodejs git && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Copy Gradle wrapper and build files
COPY gradlew gradlew.bat ./
COPY gradle/ gradle/
COPY build.gradle settings.gradle ./
COPY gradle-docker.properties ./
COPY build-docker.sh build-docker-alt.sh build-docker-final.sh build-docker-simple.sh build-docker-ultra-simple.sh build-docker-final-robust.sh build-docker.gradle ./

# Copy source code
COPY . .

# Build the application
RUN chmod +x ./gradlew build-docker.sh build-docker-alt.sh build-docker-final.sh build-docker-simple.sh build-docker-ultra-simple.sh build-docker-final-robust.sh && \
    ./build-docker-final-robust.sh

# Runtime stage
FROM eclipse-temurin:21-jre-jammy

ARG ALL_AI_PLUGINS=""
ARG APT_PACKAGES=""
ARG PYTHON_LIBRARIES=""

WORKDIR /app

RUN groupadd allai && \
    useradd -m -g allai allai

# Copy docker entrypoint and scripts first
COPY --chown=allai:allai docker /

# Install system dependencies
RUN apt-get update -y && \
    apt-get upgrade -y && \
    if [ -n "${APT_PACKAGES}" ]; then apt-get install -y --no-install-recommends ${APT_PACKAGES}; fi && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/* /var/tmp/* /tmp/* && \
    curl -LsSf https://astral.sh/uv/0.6.17/install.sh | sh && mv /root/.local/bin/uv /bin && mv /root/.local/bin/uvx /bin

# Copy the built JAR from builder stage
COPY --from=builder --chown=allai:allai /app/build/railway/allai.jar /app/allai.jar

# Make the JAR executable and create symlink
RUN chmod +x /app/allai.jar && \
    ln -sf /app/allai.jar /app/allai

# Install plugins and Python libraries
RUN if [ -n "${ALL_AI_PLUGINS}" ]; then \
        java -jar /app/allai.jar plugins install ${ALL_AI_PLUGINS} && \
        rm -rf /tmp/*; \
    fi && \
    if [ -n "${PYTHON_LIBRARIES}" ]; then \
        uv pip install --system ${PYTHON_LIBRARIES}; \
    fi && \
    chown -R allai:allai /app

# Switch to non-root user
USER allai

# Expose port (Railway will set PORT environment variable)
EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD curl -f http://localhost:8080/api/v1/health || exit 1

# Default command (Railway will override with startCommand from railway.json)
CMD ["java", "-jar", "/app/allai.jar", "server", "standalone"]
