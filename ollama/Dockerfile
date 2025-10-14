# Custom Ollama Docker image with automatic model downloading
FROM ollama/ollama:latest

# Install required tools for the entrypoint script
RUN apt-get update && apt-get install -y \
    curl \
    wget \
    && rm -rf /var/lib/apt/lists/*

# Copy the entrypoint script
COPY entrypoint.sh /entrypoint.sh

# Make the entrypoint script executable and ensure Unix line endings
RUN chmod +x /entrypoint.sh && \
    sed -i 's/\r$//' /entrypoint.sh

# Expose the Ollama API port
EXPOSE 11434

# Set the entrypoint script to run when the container starts
ENTRYPOINT ["/entrypoint.sh"]
