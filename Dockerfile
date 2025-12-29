# Use Node.js Alpine image for smaller size
FROM node:20-alpine

# Install necessary packages
RUN apk add --no-cache \
    git \
    bash \
    sudo

# Install Claude Code CLI globally
RUN npm install -g @anthropic-ai/claude-code

# Create a non-root user with sudo capabilities
# Note: We don't specify GID as 1000 might be in use in the base image
RUN addgroup claude && \
    adduser -D -G claude claude && \
    echo "claude ALL=(ALL) NOPASSWD: ALL" >> /etc/sudoers

# Create workspace directory for mounted projects
RUN mkdir -p /workspace && \
    chown -R claude:claude /workspace

# Create directory for Claude config persistence
RUN mkdir -p /home/claude/.config && \
    chown -R claude:claude /home/claude/.config

# Switch to non-root user
USER claude

# Set working directory
WORKDIR /workspace

# Set environment variables
ENV HOME=/home/claude
ENV USER=claude

# Default command to run Claude Code CLI
CMD ["claude"]