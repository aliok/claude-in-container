# Claude Code CLI in Docker

Run Claude Code CLI in a secure, isolated Docker container. This setup allows you to interact with Claude safely without worrying about local system security, as all operations are sandboxed within the container.

## Overview

This project provides a Docker-based environment for running the Claude Code CLI. Your project files are mounted as volumes, and Claude can read and modify them within the container's isolated environment.

## Prerequisites

- Docker installed on your system
- An Anthropic API key (get one at https://console.anthropic.com/)

## Quick Start

1. **Clone this repository**

```bash
git clone <repository-url>
cd claude-in-container
```

2. **Set up your API key**

Copy the example environment file and add your API key:

```bash
cp .env.example .env
# Edit .env and replace 'your_api_key_here' with your actual API key
```

3. **Build the Docker image**

```bash
./build.sh
```

4. **Run Claude Code CLI**

```bash
# Run with current directory as project
./run.sh

# Run with a specific project directory
./run.sh /path/to/your/project
```

## Usage

### Running Claude Code CLI

The `run.sh` script starts Claude Code CLI in a container with your project mounted:

```bash
./run.sh [path-to-project]
```

If no path is specified, it uses the current directory.

### Opening an Interactive Shell

To explore the container or debug, use the shell script:

```bash
./shell.sh [path-to-project]
```

This opens a bash shell inside the container where you can manually run commands.

### Building the Image

To rebuild the Docker image (e.g., after updating the Dockerfile):

```bash
./build.sh
```

## Examples

### Working with a Node.js Project

```bash
./run.sh ~/projects/my-node-app
```

### Working with a Python Project

```bash
./run.sh ~/projects/my-python-app
```

### Working with a Go Project

```bash
./run.sh ~/projects/my-go-app
```

### Working with the Current Directory

```bash
cd ~/projects/my-app
./run.sh
```

## How It Works

1. **Isolated Environment**: The container runs Claude Code CLI in a completely isolated environment
2. **Volume Mounting**: Your project directory is mounted at `/workspace` inside the container
3. **API Authentication**: Your Anthropic API key is passed securely via environment variables
4. **Persistent Config**: Claude's configuration is stored in a Docker volume (`claude-config`) that persists between runs
5. **File Permissions**: The container runs as a non-root user with UID/GID matching your host user to avoid permission issues

## Security Considerations

### API Key Security

- Never commit your `.env` file to version control (it's already in `.gitignore`)
- Your API key is passed to the container at runtime, not baked into the image
- The API key is only accessible within the container

### Container Isolation

- Claude runs in an isolated container and cannot access your host system directly
- Only the mounted project directory is accessible to Claude
- The container runs as a non-root user for additional security
- No ports are exposed; the container only makes outbound API calls to Anthropic

### File Access

- Claude can read and modify files in the mounted project directory
- Claude cannot access files outside the mounted directory
- Files created by Claude will have the same permissions as your host user

## Troubleshooting

### "ANTHROPIC_API_KEY environment variable is not set"

Make sure you've created a `.env` file with your API key:

```bash
cp .env.example .env
# Edit .env and add your API key
```

### Permission Issues with Created Files

The container automatically matches your host user's UID/GID. If you still experience permission issues, check that your project directory is readable and writable by your user.

### Container Build Fails

Ensure you have a working internet connection and Docker is running properly. Try:

```bash
docker system prune -a
./build.sh
```

### Claude Code CLI Not Found

If the build succeeds but Claude isn't found, the npm installation may have failed. Check the build output for errors and ensure you have internet connectivity during the build.

### Cannot Connect to Docker Daemon

Make sure Docker is running:

```bash
# macOS/Windows
# Start Docker Desktop

# Linux
sudo systemctl start docker
```

## Configuration

### Custom Docker Image Name

Edit `build.sh` and `run.sh` to change the image name:

```bash
IMAGE_NAME="your-custom-name"
```

### Additional Environment Variables

Add any additional environment variables to your `.env` file. They will be automatically loaded by the run script.

### Persistent Configuration

Claude's configuration is stored in a named Docker volume called `claude-config`. This persists between container runs. To reset it:

```bash
docker volume rm claude-config
```

## Advanced Usage

### Running Without Helper Scripts

You can run the container directly if needed:

```bash
docker run -it --rm \
  -e ANTHROPIC_API_KEY="your-api-key" \
  -v "$(pwd):/workspace" \
  -v claude-config:/home/claude/.config \
  claude-code:latest
```

### Inspecting the Container

To see what's inside the running container:

```bash
./shell.sh
ls -la /workspace
which claude
env | grep ANTHROPIC
```

### Using a Different Base Image

Edit the `Dockerfile` to use a different Node.js version:

```dockerfile
FROM node:18-alpine  # or node:20-alpine, etc.
```

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

## License

This project is provided as-is for use with Claude Code CLI.
