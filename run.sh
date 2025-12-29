#!/bin/bash

# Script to run Claude Code CLI in Docker container
# Usage: ./run.sh [path-to-project]

set -e

# Load environment variables from .env file if it exists
if [ -f .env ]; then
    export $(grep -v '^#' .env | xargs)
fi

# Check if ANTHROPIC_API_KEY is set
if [ -z "$ANTHROPIC_API_KEY" ]; then
    echo "Error: ANTHROPIC_API_KEY environment variable is not set"
    echo "Please set it in .env file or export it before running this script"
    exit 1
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

# Run the container
docker run -it --rm \
    --name claude-code-cli \
    -e ANTHROPIC_API_KEY="$ANTHROPIC_API_KEY" \
    -e USER_ID="$USER_ID" \
    -e GROUP_ID="$GROUP_ID" \
    -v "$PROJECT_PATH:/workspace" \
    -v claude-config:/home/claude/.config \
    claude-code:latest