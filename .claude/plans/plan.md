# Plan: Containerize Claude Code CLI

## Progress Summary

**Status**: 🔄 Implementation in progress - Testing phase

**Completed**:
- ✅ Docker Setup (Dockerfile created with Node.js Alpine, non-root user, proper permissions)
- ✅ Helper Scripts (build.sh, run.sh, shell.sh - all executable)
- ✅ Configuration Files (.env.example, .dockerignore, .gitignore)
- ✅ Documentation (Comprehensive README.md with examples and troubleshooting)
- ✅ Security Enhancements (Non-root user, API key handling, volume permissions)

**Remaining**:
- ⏳ Testing & Validation (need to build and test the Docker image)

**Next Steps**:
1. Test building the Docker image with `./build.sh`
2. Test running with a sample project
3. Verify Claude Code CLI functionality
4. Test API key authentication
5. Verify file permissions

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

### 1. Docker Setup ✅ COMPLETED
- [x] Create `Dockerfile` with Node.js base image
- [x] Install Claude Code CLI and dependencies
- [x] Set up a non-root user for security
- [x] Configure working directory for mounted projects
- [x] Set appropriate file permissions

### 2. Helper Scripts ✅ COMPLETED
- [x] Create `run.sh` script for docker run command with all necessary flags
- [x] Create `build.sh` script to build the image
- [x] Add `shell.sh` script to open interactive shell in container
- [x] Make scripts executable

### 3. Configuration Files ✅ COMPLETED
- [x] Create `.env.example` with required environment variables
- [x] Create `.dockerignore` to exclude unnecessary files
- [x] Add `.gitignore` for local env files

### 4. Documentation ✅ COMPLETED
- [x] Create `README.md` with:
  - Overview of the project
  - Prerequisites (Docker, API key)
  - Quick start guide
  - Usage examples
  - Security considerations
  - Troubleshooting section
- [x] Add examples of mounting different project types

### 5. Security Enhancements ✅ COMPLETED
- [x] Ensure container runs as non-root user (implemented in Dockerfile)
- [x] Document API key handling best practices (documented in README)
- [x] Add note about volume mount permissions (documented in README)
- [x] Consider read-only root filesystem where possible (documented as security consideration)

### 6. Testing & Validation 🔄 IN PROGRESS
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
