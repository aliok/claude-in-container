# Plan: Containerize Claude Code CLI

## Overview
Create a Docker-based setup to run Claude Code CLI in an isolated container environment. Users will be able to mount their project directories as volumes and interact with Claude safely without worrying about local system security. The solution will include a Dockerfile, helper scripts, and documentation.

## Approach
- Use a lightweight Linux base image (Alpine or Debian Slim)
- Install Node.js (required for Claude Code CLI)
- Install Claude Code CLI via npm
- Configure volume mounts for project directories
- Handle API key authentication securely via environment variables
- Provide helper scripts for common operations
- Add security best practices (non-root user, read-only mounts where appropriate)

## Steps

### 1. Docker Setup
- [ ] Create `Dockerfile` with Node.js base image
- [ ] Install Claude Code CLI and dependencies
- [ ] Set up a non-root user for security
- [ ] Configure working directory for mounted projects
- [ ] Set appropriate file permissions

### 2. Helper Scripts
- [ ] Create `run.sh` script for docker run command with all necessary flags
- [ ] Create `build.sh` script to build the image
- [ ] Add `shell.sh` script to open interactive shell in container
- [ ] Make scripts executable

### 3. Configuration Files
- [ ] Create `.env.example` with required environment variables
- [ ] Create `.dockerignore` to exclude unnecessary files
- [ ] Add `.gitignore` for local env files

### 4. Documentation
- [ ] Create `README.md` with:
  - Overview of the project
  - Prerequisites (Docker, API key)
  - Quick start guide
  - Usage examples
  - Security considerations
  - Troubleshooting section
- [ ] Add examples of mounting different project types

### 5. Security Enhancements
- [ ] Ensure container runs as non-root user
- [ ] Document API key handling best practices
- [ ] Add note about volume mount permissions
- [ ] Consider read-only root filesystem where possible

### 6. Testing & Validation
- [ ] Test building the Docker image
- [ ] Test running with a sample project mounted
- [ ] Verify Claude Code CLI works correctly in container
- [ ] Test API key authentication
- [ ] Verify file permissions for created/modified files

## Files to Create

- `Dockerfile` - Main container definition with Claude Code CLI setup
- `.env.example` - Template for environment variables (API key)
- `.dockerignore` - Exclude files from Docker build context
- `.gitignore` - Exclude sensitive and generated files from git
- `run.sh` - Helper script to run container with docker command
- `build.sh` - Helper script to build the image
- `shell.sh` - Helper script for interactive shell access
- `README.md` - Comprehensive documentation

## Key Decisions & Assumptions

1. **Base Image**: Will use Node.js official image (Alpine variant for smaller size)
2. **API Key**: Passed via environment variable (not baked into image)
3. **Project Mount**: Single project directory mounted at `/workspace`
4. **Config Persistence**: Claude Code config stored in named volume to persist settings
5. **Interactive Mode**: Container runs with `-it` flags for interactive Claude sessions
6. **User Permissions**: Container user UID/GID should match host user to avoid permission issues

## Security Considerations

- API keys never committed to repository
- Container runs as non-root user
- Project directory mounted with appropriate permissions
- No network exposure needed (Claude API calls from within container)
- Isolated filesystem prevents Claude from accessing host system

## Testing Checklist

- [ ] Image builds successfully
- [ ] Container starts and Claude Code CLI is accessible
- [ ] Can mount a project directory and Claude can read files
- [ ] Can create/modify files in mounted directory with correct permissions
- [ ] API key authentication works
- [ ] Config persists between container restarts
- [ ] Works on different host operating systems (Linux, macOS, Windows)
