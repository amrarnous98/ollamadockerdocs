#!/bin/sh

# CleverDocs Ollama Entrypoint Script
# This script starts Ollama server and downloads required models

set -e

echo "🚀 Starting Ollama server..."

# Start Ollama server in the background
ollama serve &
OLLAMA_PID=$!

echo "⏳ Waiting for Ollama to be ready..."
sleep 10

# Function to check if Ollama is ready
wait_for_ollama() {
    max_attempts=30
    attempt=1
    
    while [ $attempt -le $max_attempts ]; do
        # Try different methods to check if Ollama is ready
        if (wget -q --spider http://localhost:11434/api/tags 2>/dev/null) || \
           (curl -s http://localhost:11434/api/tags > /dev/null 2>&1) || \
           (ollama list > /dev/null 2>&1); then
            echo "✅ Ollama server is ready!"
            return 0
        fi
        echo "⏳ Waiting for Ollama server... (attempt $attempt/$max_attempts)"
        sleep 2
        attempt=$((attempt + 1))
    done
    
    echo "❌ Ollama server failed to start within expected time"
    return 1
}

# Wait for Ollama to be ready
if ! wait_for_ollama; then
    echo "❌ Failed to start Ollama server"
    exit 1
fi

echo "📥 Downloading required models..."


# Download models with error handling
download_model() {
    model_name="$1"
    description="$2"
    
    echo "📥 Downloading $model_name ($description)..."
    if ollama pull "$model_name"; then
        echo "✅ Successfully downloaded $model_name"
    else
        echo "⚠️  Failed to download $model_name, continuing with other models..."
    fi
}

# Download all required models
download_model "qwen2.5vl:32b"
download_model "qwen2.5:14b-instruct"
download_model "nomic-embed-text:latest"
echo "✅ Model download process completed!"
echo "📋 Available models:"
ollama list

echo "🎉 Ollama is ready to serve requests!"

# Keep the server running
wait $OLLAMA_PID
