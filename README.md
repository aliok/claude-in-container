# Claude Code CLI in Docker

Run Claude Code CLI in a secure, isolated Docker container. This setup allows you to interact with Claude safely without worrying about local system security, as all operations are sandboxed within the container.

## Overview

This project provides a Docker-based environment for running the Claude Code CLI. Your project files are mounted as volumes, and Claude can read and modify them within the container's isolated environment.

## Prerequisites

- Docker installed on your system
- **One of the following authentication methods:**
  - **Standard API**: An Anthropic API key (get one at https://console.anthropic.com/)
  - **Google Vertex AI**: gcloud CLI configured and authenticated with `gcloud auth application-default login`

## Quick Start

### Option A: Standard Anthropic API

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

### Option B: Google Vertex AI

1. **Clone this repository**

```bash
git clone <repository-url>
cd claude-in-container
```

2. **Set up Vertex AI configuration**

```bash
cp .env.example .env
# Edit .env and configure Vertex AI settings:
# CLAUDE_CODE_USE_VERTEX=true
# CLOUD_ML_REGION=us-east5  # or your preferred region
# ANTHROPIC_VERTEX_PROJECT_ID=your-gcp-project-id
```

3. **Authenticate with gcloud**

```bash
gcloud auth application-default login
```

### Build and Run (Both Options)

**Build the Docker image**

```bash
./build.sh
```

**Run Claude Code CLI**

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
3. **Authentication**:
   - **Standard API**: Your Anthropic API key is passed securely via environment variables
   - **Vertex AI**: Your gcloud credentials file (`application_default_credentials.json`) is mounted read-only and Vertex AI configuration is passed via environment variables
4. **Persistent Config**: Claude's configuration is stored in a Docker volume (`claude-config`) that persists between runs
5. **File Permissions**: The container runs as a non-root user to avoid permission issues

## Security Considerations

### API Key Security

- Never commit your `.env` file to version control (it's already in `.gitignore`)
- **Standard API**: Your API key is passed to the container at runtime, not baked into the image
- **Vertex AI**: Your gcloud credentials are mounted read-only and never copied into the container
- Credentials are only accessible within the container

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

### Vertex AI: "gcloud credentials not found"

If you see this warning when using Vertex AI, you need to authenticate with gcloud:

```bash
gcloud auth application-default login
```

This creates the credentials file at `~/.config/gcloud/application_default_credentials.json` which will be mounted into the container.

### Vertex AI: Authentication Errors

If you get authentication errors with Vertex AI:

1. Verify your gcloud authentication:
```bash
gcloud auth application-default print-access-token
```

2. Ensure you have the correct permissions in your GCP project:
```bash
gcloud projects get-iam-policy $ANTHROPIC_VERTEX_PROJECT_ID
```

3. Verify your `.env` file has the correct values:
   - `CLAUDE_CODE_USE_VERTEX=true`
   - `CLOUD_ML_REGION` matches your GCP region (e.g., `us-east5`)
   - `ANTHROPIC_VERTEX_PROJECT_ID` matches your GCP project ID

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
