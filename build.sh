#!/bin/bash

# Script to build the Claude Code CLI Docker image
# Usage: ./build.sh

set -e

IMAGE_NAME="claude-code"
IMAGE_TAG="latest"

echo "Building Docker image: ${IMAGE_NAME}:${IMAGE_TAG}"

docker build -t "${IMAGE_NAME}:${IMAGE_TAG}" .

echo ""
echo "Build complete!"
echo "Image: ${IMAGE_NAME}:${IMAGE_TAG}"
echo ""
echo "To run the container, use: ./run.sh [path-to-project]"