#!/bin/bash

# Script to run Claude Code CLI in Docker container
# Usage: ./run.sh [path-to-project]

set -e

# Load environment variables from .env file if it exists
if [ -f .env ]; then
    export $(grep -v '^#' .env | xargs)
fi

# Check authentication configuration
if [ "$CLAUDE_CODE_USE_VERTEX" = "true" ] || [ "$CLAUDE_CODE_USE_VERTEX" = "1" ]; then
    echo "Using Google Vertex AI deployment"
    if [ -z "$ANTHROPIC_VERTEX_PROJECT_ID" ] || [ -z "$CLOUD_ML_REGION" ]; then
        echo "Error: Vertex AI requires ANTHROPIC_VERTEX_PROJECT_ID and CLOUD_ML_REGION"
        exit 1
    fi
else
    # Standard Anthropic API
    if [ -z "$ANTHROPIC_API_KEY" ]; then
        echo "Error: ANTHROPIC_API_KEY environment variable is not set"
        echo "Please set it in .env file or export it before running this script"
        echo ""
        echo "For Vertex AI deployment, set CLAUDE_CODE_USE_VERTEX=true instead"
        exit 1
    fi
fi

# Determine project path (default to current directory)
PROJECT_PATH="${1:-.}"

# Convert to absolute path
PROJECT_PATH=$(cd "$PROJECT_PATH" && pwd)

# Get current user UID and GID for proper file permissions
USER_ID=$(id -u)
GROUP_ID=$(id -g)

echo "Starting Claude Code CLI in container..."
echo "Project path: $PROJECT_PATH"
echo "User ID: $USER_ID:$GROUP_ID"

# Determine gcloud config path
GCLOUD_CONFIG_PATH="${HOME}/.config/gcloud"

# Build docker run command
DOCKER_CMD="docker run -it --rm \
    --name claude-code-cli \
    -e USER_ID=\"$USER_ID\" \
    -e GROUP_ID=\"$GROUP_ID\" \
    -v \"$PROJECT_PATH:/workspace\" \
    -v claude-config:/home/claude/.config/claude-code"

# Add authentication based on deployment type
if [ "$CLAUDE_CODE_USE_VERTEX" = "true" ] || [ "$CLAUDE_CODE_USE_VERTEX" = "1" ]; then
    # Vertex AI configuration
    DOCKER_CMD="$DOCKER_CMD \
    -e CLAUDE_CODE_USE_VERTEX=\"$CLAUDE_CODE_USE_VERTEX\" \
    -e CLOUD_ML_REGION=\"$CLOUD_ML_REGION\" \
    -e ANTHROPIC_VERTEX_PROJECT_ID=\"$ANTHROPIC_VERTEX_PROJECT_ID\""

    # Mount gcloud config if it exists
    if [ -d "$GCLOUD_CONFIG_PATH" ]; then
        DOCKER_CMD="$DOCKER_CMD \
    -v \"$GCLOUD_CONFIG_PATH:/home/claude/.config/gcloud:ro\""
        echo "Mounting gcloud config for Vertex AI authentication"
    else
        echo "Warning: gcloud config not found at $GCLOUD_CONFIG_PATH"
        echo "Run 'gcloud auth application-default login' to set up authentication"
    fi
else
    # Standard Anthropic API
    DOCKER_CMD="$DOCKER_CMD \
    -e ANTHROPIC_API_KEY=\"$ANTHROPIC_API_KEY\""
fi

# Add image name and execute
DOCKER_CMD="$DOCKER_CMD \
    claude-code:latest"

eval $DOCKER_CMD