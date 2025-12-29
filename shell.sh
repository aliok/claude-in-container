#!/bin/bash

# Script to open an interactive shell in the Claude Code CLI container
# Usage: ./shell.sh [path-to-project]

set -e

# Load environment variables from .env file if it exists
if [ -f .env ]; then
    export $(grep -v '^#' .env | xargs)
fi

# Determine project path (default to current directory)
PROJECT_PATH="${1:-.}"

# Convert to absolute path
PROJECT_PATH=$(cd "$PROJECT_PATH" && pwd)

# Get current user UID and GID for proper file permissions
USER_ID=$(id -u)
GROUP_ID=$(id -g)

echo "Opening shell in Claude Code CLI container..."
echo "Project path: $PROJECT_PATH"
echo "User ID: $USER_ID:$GROUP_ID"

# Determine gcloud credentials file path
GCLOUD_CREDS_FILE="${HOME}/.config/gcloud/application_default_credentials.json"
CONTAINER_CREDS_PATH="/tmp/gcloud-creds.json"

# Build docker run command
DOCKER_CMD="docker run -it --rm \
    --name claude-code-shell \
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

    # Mount gcloud credentials if the file exists
    if [ -f "$GCLOUD_CREDS_FILE" ]; then
        DOCKER_CMD="$DOCKER_CMD \
    -e GOOGLE_APPLICATION_CREDENTIALS=\"$CONTAINER_CREDS_PATH\" \
    -v \"$GCLOUD_CREDS_FILE:$CONTAINER_CREDS_PATH:ro\""
    fi
else
    # Standard Anthropic API
    DOCKER_CMD="$DOCKER_CMD \
    -e ANTHROPIC_API_KEY=\"${ANTHROPIC_API_KEY:-}\""
fi

# Add entrypoint and image name, then execute
DOCKER_CMD="$DOCKER_CMD \
    --entrypoint /bin/bash \
    claude-code:latest"

eval $DOCKER_CMD
