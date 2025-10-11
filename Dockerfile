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

# Copy the JAR file (this will be built by the CI/CD pipeline)
COPY --chown=allai:allai build/libs/allai-*.jar /app/allai.jar

# Make the JAR executable and create symlink
RUN chmod +x /app/allai.jar && \
    ln -sf /app/allai.jar /app/allai

# Install plugins and Python libraries
RUN if [ -n "${ALL_AI_PLUGINS}" ]; then /app/allai plugins install ${ALL_AI_PLUGINS} && rm -rf /tmp/*; fi && \
    if [ -n "${PYTHON_LIBRARIES}" ]; then uv pip install --system ${PYTHON_LIBRARIES}; fi && \
    chown -R allai:allai /app

USER allai

ENTRYPOINT ["docker-entrypoint.sh"]

CMD ["--help"]
