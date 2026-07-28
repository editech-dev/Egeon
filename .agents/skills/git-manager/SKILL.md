---
name: git-manager
description: Best practices for atomic git staging, conventional commit messages, and local repository branch management.
---

# Skill Manual: Git Version Control Management

## Overview
This skill provides guidelines for managing local git repositories cleanly, ensuring atomic commits grouped by logical responsibility.

---

## 1. Staging Strategy by Responsibility

When staging files, separate them into distinct commit buckets:

### Bucket 1: Repository Infrastructure (`chore`)
- Files: `.gitignore`, build setup, environment variables.
- Command:
  ```bash
  git add .gitignore
  git commit -m "chore(repo): configure .gitignore to track .agents and ignore volume data"
  ```

### Bucket 2: Container & Build Hardening (`feat(docker)`)
- Files: `Dockerfile`, `docker-compose.yml`, `docker-compose.openvas.yml`.
- Command:
  ```bash
  git add Dockerfile docker-compose.yml
  git commit -m "feat(docker): add defensive security tools and workspace volume mount"
  ```

### Bucket 3: Agent Core & Documentation (`docs` / `feat(agents)`)
- Files: `AGENTS.md`, `agents.md`, `README.md`.
- Command:
  ```bash
  git add AGENTS.md agents.md README.md
  git commit -m "docs: add master AGENTS.md and update README for defensive security architecture"
  ```

### Bucket 4: Specific Agent & Skill Subdirectories (`feat(skills)`)
- Files: `.agents/agents/<name>/`, `.agents/skills/<name>/`.
- Command:
  ```bash
  git add .agents/agents/container-hardening-auditor .agents/skills/container-hardening-auditor
  git commit -m "feat(agents): implement container-hardening-auditor subagent and skill manual"
  ```

---

## 2. Commit Message Syntax Reference

Use Conventional Commits format:
`<type>(<scope>): <short summary>`

Types:
- `feat`: A new feature, subagent, skill, or tool integration.
- `fix`: A bug fix or syntax correction.
- `docs`: Documentation only changes.
- `refactor`: Code change that neither fixes a bug nor adds a feature.
- `chore`: Repository configuration, `.gitignore`, build tasks.
