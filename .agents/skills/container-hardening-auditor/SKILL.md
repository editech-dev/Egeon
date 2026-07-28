---
name: container-hardening-auditor
description: Comprehensive container hardening manual, CIS Docker Benchmark checklists, Hadolint rule guides, Trivy config scans, Lynis auditing, and Docker security best practices in Kali Linux.
---

# Skill Manual: Container Hardening & Security Auditing

## Overview & Scope
This skill provides complete technical instructions, command recipes, ruleset references, and audit procedures for hardening Docker container images, Docker Compose orchestration files, and Linux host runtime environments against security threats.

All audit checks align with the **CIS Docker Benchmark v1.6.0**, **NIST SP 800-190 (Application Container Security Guide)**, and **OWASP Docker Top 10**.

---

## 1. Dockerfile Hardening & Linting with Hadolint

`hadolint` is a smart Dockerfile linter that parses Dockerfiles into an AST and enforces best practices built on top of ShellCheck.

### Hadolint Execution Commands
```bash
# Run Hadolint against a local Dockerfile
hadolint /workspace/Dockerfile

# Output in JSON format for automated ingestion
hadolint --format json /workspace/Dockerfile > /workspace/hadolint-report.json

# Ignore specific rules if justified
hadolint --ignore DL3008 --ignore DL3013 /workspace/Dockerfile
```

### Critical Hadolint Rules & Remediation Matrix

| Rule ID | Severity | Violation | Remediation Procedure |
| :--- | :--- | :--- | :--- |
| **DL3002** | High | Last user should not be root | Insert `USER <non-root-uid>` before `CMD` or `ENTRYPOINT`. |
| **DL3003** | Medium | Use `WORKDIR` instead of `cd` | Replace `RUN cd /app && ...` with `WORKDIR /app`. |
| **DL3006** | High | Always tag the version of an image | Replace `FROM ubuntu` with pinned version e.g. `FROM ubuntu:22.04`. |
| **DL3007** | Medium | Using `latest` tag | Pin explicit version tags or digest hashes (`@sha256:...`). |
| **DL3008** | High | Pin versions in `apt-get install` | Use `apt-get install -y package=1.2.3*` to guarantee deterministic builds. |
| **DL3009** | Low | Delete the `apt-get` lists after installing | Add `&& rm -rf /var/lib/apt/lists/*` in the same `RUN` instruction. |
| **DL3013** | High | Pin versions in `pip` | Use `pip install --no-cache-dir package==1.2.3`. |
| **DL3018** | High | Pin versions in `apk add` | Use `apk add --no-cache package=1.2.3`. |

### Hardened Production Dockerfile Reference
```dockerfile
# Stage 1: Build & Compilation (Discarded after build)
FROM golang:1.22.1-alpine3.19 AS builder
RUN apk add --no-cache git=2.43.0-r0
WORKDIR /build
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -ldflags="-w -s" -o /build/app-binary .

# Stage 2: Minimal Distroless Unprivileged Execution
FROM gcr.io/distroless/static-debian12:nonroot
WORKDIR /app
COPY --from=builder --chown=nonroot:nonroot /build/app-binary /app/app-binary
USER 65532:65532
EXPOSE 8080
ENTRYPOINT ["/app/app-binary"]
```

---

## 2. Infrastructure-as-Code (IaC) Auditing with Trivy

Trivy audits IaC configurations (Dockerfile, Docker Compose, Kubernetes manifests) for security misconfigurations.

### Trivy IaC Commands
```bash
# Audit Dockerfile and Docker Compose manifests
trivy config /workspace

# Output in JSON for automated processing
trivy config --format json --output /workspace/trivy-config-audit.json /workspace

# Filter only High and Critical misconfigurations
trivy config --severity HIGH,CRITICAL /workspace
```

---

## 3. Docker Compose Hardening Checklist

When auditing `docker-compose.yml`, inspect for the following hardening directives:

### 1. Capability Restriction (`cap_drop` / `cap_add`)
Drop all Linux kernel capabilities by default, adding back only specific necessary capabilities:
```yaml
cap_drop:
  - ALL
cap_add:
  - NET_BIND_SERVICE # Required only if binding to ports < 1024
```

### 2. Read-Only Root Filesystem & Tmpfs
Prevent attackers from writing malicious binaries or scripts to disk:
```yaml
read_only: true
tmpfs:
  - /tmp:rw,noexec,nosuid,size=64m
  - /run:rw,noexec,nosuid,size=32m
```

### 3. Security Options (`security_opt`)
Enforce no privilege escalation and apply Seccomp/AppArmor profiles:
```yaml
security_opt:
  - no-new-privileges:true
  - seccomp:/etc/docker/seccomp-profile.json
```

### 4. Resource Limits & CPU/Memory Caps
Prevent Denial of Service (DoS) from resource exhaustion:
```yaml
deploy:
  resources:
    limits:
      cpus: '0.50'
      memory: 512M
      pids: 100
```

### 5. Hardened Docker Compose Example
```yaml
services:
  secure-service:
    build:
      context: .
      dockerfile: Dockerfile
    container_name: secure_app_instance
    user: "10001:10001"
    read_only: true
    security_opt:
      - no-new-privileges:true
    cap_drop:
      - ALL
    tmpfs:
      - /tmp:rw,noexec,nosuid
    volumes:
      - ./config:/app/config:ro
    deploy:
      resources:
        limits:
          cpus: '0.25'
          memory: 256M
          pids: 50
    restart: unless-stopped
```

---

## 4. System & Container Auditing with Lynis in Kali Linux

Lynis is an automated security auditing tool for Unix/Linux systems that calculates a Hardening Index and flags compliance issues.

### Lynis Audit Commands
```bash
# Run a quick system-wide security audit
lynis audit system --quick

# Run an auditor session without waiting for interactive prompts
lynis audit system --auditor "Container-Hardening-Auditor" --cronjob

# Inspect the generated log and data files
cat /var/log/lynis.log
cat /var/log/lynis-report.dat | grep -E "^warning|^suggestion"
```

### Extracting Lynis Warnings & Suggestions with `grep`
```bash
# Extract all warnings from the Lynis report
grep "^warning\[\]=" /var/log/lynis-report.dat | cut -d'=' -f2

# Extract suggestions with details
grep "^suggestion\[\]=" /var/log/lynis-report.dat | cut -d'=' -f2
```

---

## 5. Host Integrity & Rootkit Verification

To ensure the host or container environment has not been compromised by rootkits or unauthorized modifications:

```bash
# Check host integrity with chkrootkit
chkrootkit -q

# Run rootkit hunter scan with automatic database updates
rkhunter --check --sk --nocol
```
