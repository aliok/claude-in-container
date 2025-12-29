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

# Run the container with bash shell
docker run -it --rm \
    --name claude-code-shell \
    -e ANTHROPIC_API_KEY="${ANTHROPIC_API_KEY:-}" \
    -e USER_ID="$USER_ID" \
    -e GROUP_ID="$GROUP_ID" \
    -v "$PROJECT_PATH:/workspace" \
    -v claude-config:/home/claude/.config \
    --entrypoint /bin/bash \
    claude-code:latest
