---
name: cicd-sast-sca-auditor
description: Comprehensive manual for Static Application Security Testing (SAST) with Semgrep, Software Composition Analysis (SCA) with Trivy, SBOM generation, and GitHub Actions workflow security auditing.
---

# Skill Manual: CI/CD SAST, SCA & Workflow Security Auditing

## Overview & Scope
This skill manual covers procedures for identifying vulnerabilities in application source code (SAST), third-party open-source dependencies (SCA), Software Bill of Materials (SBOM) generation, and securing CI/CD automation pipelines (GitHub Actions, GitLab CI).

---

## 1. Static Application Security Testing (SAST) with Semgrep

Semgrep is a fast, open-source static analysis engine for searching code, enforcing code standards, and finding security bugs.

### Semgrep Execution Commands
```bash
# Scan code using the OWASP Top 10 rule pack
semgrep --config p/owasp-top-ten /workspace

# Scan using official security audit rulesets
semgrep --config p/security-audit /workspace

# Generate SARIF report for GitHub Code Scanning integration
semgrep --config p/security-audit --sarif --output /workspace/sast-report.sarif /workspace

# Generate JSON report for automated processing
semgrep --config p/security-audit --json --output /workspace/sast-report.json /workspace
```

### Custom Semgrep Rule Examples

#### Rule 1: Detecting Hardcoded API Keys & Tokens
```yaml
rules:
  - id: hardcoded-api-key
    patterns:
      - pattern-either:
          - pattern: $KEY = "sk_live_..."
          - pattern: $KEY = "AIzaSy..."
          - pattern: $KEY = "ghp_..."
    message: "Hardcoded API key or secret token detected in source code."
    languages: [python, javascript, typescript, go]
    severity: ERROR
```

#### Rule 2: Detecting Command Injection in Python
```yaml
rules:
  - id: python-command-injection
    patterns:
      - pattern: os.system($CMD)
      - pattern-not: os.system("...")
    message: "Potential Command Injection: User-controlled input passed directly to os.system()."
    languages: [python]
    severity: ERROR
```

---

## 2. Software Composition Analysis (SCA) & SBOM Generation with Trivy

Software Composition Analysis scans project lockfiles (`package-lock.json`, `go.sum`, `requirements.txt`, `Cargo.lock`, `Gemfile.lock`) for known Common Vulnerabilities and Exposures (CVEs).

### Trivy SCA Commands
```bash
# Scan repository dependencies for High and Critical vulnerabilities
trivy fs --severity HIGH,CRITICAL /workspace

# Include unfixed vulnerabilities and output JSON report
trivy fs --severity HIGH,CRITICAL --format json --output /workspace/sca-report.json /workspace

# Generate Software Bill of Materials (SBOM) in CycloneDX format
trivy fs --format cyclonedx --output /workspace/sbom.json /workspace

# Scan for license compliance violations
trivy fs --scanners license /workspace
```

### Dependency Audit & Filtering with `jq`
```bash
# Extract CVE ID, package name, installed version, and fixed version from Trivy JSON
jq -r '.Results[].Vulnerabilities[]? | select(.Severity=="CRITICAL" or .Severity=="HIGH") | "\(.VulnerabilityID) | \(.PkgName) | Installed: \(.InstalledVersion) | Fixed: \(.FixedVersion)"' /workspace/sca-report.json
```

---

## 3. GitHub Actions Pipeline Security Auditing

When auditing `.github/workflows/*.yml`, check for the following pipeline security risks:

### Checklist of Workflow Vulnerabilities

1. **Unpinned Third-Party Actions**:
   - *Risk*: Third-party action tags (e.g. `@v1`, `@main`) can be mutated by compromised maintainers.
   - *Fix*: Pin actions to their full immutable 40-character commit SHA:
     ```yaml
     # Insecure:
     - uses: actions/checkout@v4
     # Secure:
     - uses: actions/checkout@b4ffde65f46336ab88eb53be808477a3936bae11 # v4.1.1
     ```

2. **Excessive `GITHUB_TOKEN` Permissions**:
   - *Risk*: Default `GITHUB_TOKEN` may have write permissions across the entire repo.
   - *Fix*: Set top-level explicit minimal read-only permissions:
     ```yaml
     permissions:
       contents: read
     ```

3. **Script Injection in `run:` Steps**:
   - *Risk*: Directly evaluating untrusted GitHub event parameters (e.g. `${{ github.event.issue.title }}`) inside a bash shell enables arbitrary code execution.
   - *Fix*: Assign untrusted variables to intermediate shell environment variables:
     ```yaml
     # Insecure:
     - run: echo "${{ github.event.issue.title }}"

     # Secure:
     - env:
         ISSUE_TITLE: ${{ github.event.issue.title }}
       run: echo "$ISSUE_TITLE"
     ```

4. **Pull Request Target Triggers (`pull_request_target`)**:
   - *Risk*: `pull_request_target` executes in the context of the base repository and has access to repository secrets, making untrusted PR checkouts dangerous.
   - *Fix*: Never checkout untrusted code in a `pull_request_target` workflow.

### Secure GitHub Actions Workflow Template
```yaml
name: Security Audit Pipeline

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

permissions:
  contents: read

jobs:
  sast-sca-scan:
    name: Run SAST & SCA Audits
    runs-on: ubuntu-latest
    steps:
      - name: Checkout Code
        uses: actions/checkout@b4ffde65f46336ab88eb53be808477a3936bae11 # v4.1.1

      - name: Run Trivy SCA Scan
        uses: aquasecurity/trivy-action@0.18.0
        with:
          scan-type: 'fs'
          ignore-unfixed: true
          format: 'sarif'
          output: 'trivy-results.sarif'
          severity: 'HIGH,CRITICAL'
```
