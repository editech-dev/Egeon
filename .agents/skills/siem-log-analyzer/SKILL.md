---
name: siem-log-analyzer
description: Extensive technical manual for security log analysis, regex pattern matching, Linux authentication logs, Nginx/Apache web access logs, Docker daemon events, and rootkit detection in Kali Linux.
---

# Skill Manual: SIEM & Security Log Analysis

## Overview & Scope
This skill manual provides comprehensive technical procedures, command-line one-liners, regex pattern libraries, and log parsing workflows for identifying malicious behavior, authentication failures, privilege escalation, and system anomalies across Linux hosts, container runtimes, and web servers.

---

## 1. Linux Authentication & System Log Analysis (`/var/log/auth.log`)

Authentication logs record SSH sessions, `sudo` commands, user logins, and PAM events.

### Detecting SSH Brute-Force Attacks

#### Count Failed Password Attempts by Source IP
```bash
grep "Failed password for" /var/log/auth.log | awk '{if ($(NF-5)=="invalid") print $(NF-2); else print $(NF-3)}' | sort | uniq -c | sort -nr | head -n 20
```

#### Identify Targeted Usernames in Brute-Force Campaigns
```bash
grep "Failed password" /var/log/auth.log | awk '{for(i=1;i<=NF;i++) if($i=="for") print $(i+1)}' | sort | uniq -c | sort -nr | head -n 20
```

#### Detect Successful Logins Following Multiple Failures (Brute-Force Success)
```bash
grep -E "Failed password|Accepted password" /var/log/auth.log | awk '{print $1,$2,$3,$5,$6,$9,$11}'
```

### Auditing Sudo Commands & Privilege Escalation
```bash
# List all commands executed via sudo along with user and terminal
grep "sudo:" /var/log/auth.log | awk '{print $1, $2, $3, $5, $6, "USER=" $7, "COMMAND=" $0}'

# Detect failed sudo authentication attempts
grep "sudo:" /var/log/auth.log | grep "authentication failure"
```

---

## 2. Web Server Access Log Analysis (Nginx / Apache)

Web access logs store client request IP, timestamp, HTTP method, URI path, status code, response size, and User-Agent strings.

### Log Format Reference (Nginx Combined Format)
`$remote_addr - $remote_user [$time_local] "$request" $status $body_bytes_sent "$http_referer" "$http_user_agent"`

### 1. Identifying Top Requester IP Addresses
```bash
awk '{print $1}' /var/log/nginx/access.log | sort | uniq -c | sort -nr | head -n 20
```

### 2. Detecting Web Attack Signatures via Regex Pattern Matching

#### A. SQL Injection (SQLi) Patterns
```bash
grep -i -E "(union|select|insert|concat|information_schema|or 1=1|sleep\(|benchmark\()" /var/log/nginx/access.log
```

#### B. Directory Traversal / Path Traversal Patterns
```bash
grep -i -E "(\.\./|\.\.\\|/etc/passwd|/etc/shadow|/proc/self/environ)" /var/log/nginx/access.log
```

#### C. Cross-Site Scripting (XSS) Patterns
```bash
grep -i -E "(<script|javascript:|onload=|onerror=|alert\()" /var/log/nginx/access.log
```

#### D. Command Injection Patterns
```bash
grep -i -E "(;|\|\||&&|\$\(|\`|/bin/sh|/bin/bash|wget|curl)" /var/log/nginx/access.log
```

### 3. Analyzing HTTP Response Code Spikes (404, 403, 500)
```bash
# Count response status codes per IP address
awk '{print $1, $9}' /var/log/nginx/access.log | sort | uniq -c | sort -nr | head -n 20
```

---

## 3. Docker Container Log & Event Auditing

Container log auditing helps detect unauthorized container executions or shell spawns inside running containers.

### Monitoring Docker Runtime Events
```bash
# Monitor container creation, execution spawns, and destruction in real-time
docker events --filter 'event=exec_create' --filter 'event=start' --filter 'event=die'
```

### Inspecting Container JSON Log Files with `jq`
```bash
# Parse stderr messages from raw container log files
jq -r 'select(.stream=="stderr") | "\(.time) | \(.log)"' /var/lib/docker/containers/*/*.log
```

---

## 4. Rootkit & Integrity Inspection in Kali Linux

```bash
# Execute quiet chkrootkit inspection
chkrootkit -q

# Run rkhunter check excluding non-error output
rkhunter --check --sk --nocol --report-warnings-only
```

---

## 5. Security Incident Investigation Report Template

```markdown
# Security Log Incident Report

## 1. Incident Overview
- **Investigator**: SIEM Log Analyzer Subagent
- **Source Log File**: `/var/log/auth.log`
- **Time Range**: `2026-07-28 08:00:00` to `2026-07-28 10:30:00`
- **Classification**: SSH Brute-Force Attempt followed by Privilege Escalation Audit

## 2. Chronological Attack Timeline

| Timestamp | Source IP | Event Type | Details / Raw Log Excerpt |
| :--- | :--- | :--- | :--- |
| 08:14:22 | 198.51.100.45 | SSH Failed Login | `Failed password for invalid user admin from 198.51.100.45 port 44210` |
| 08:14:25 | 198.51.100.45 | SSH Failed Login | `Failed password for invalid user root from 198.51.100.45 port 44212` |
| 08:45:10 | 198.51.100.45 | SSH Successful Login | `Accepted password for deployer from 198.51.100.45 port 45102` |
| 08:46:01 | Local (`deployer`) | Sudo Execution | `COMMAND=/usr/bin/apt-get update` |

## 3. Findings & Security Recommendations
1. **IP Blocking**: Block IP `198.51.100.45` immediately at the host firewall level (`iptables` / `nftables`).
2. **SSH Hardening**: Disable password authentication in `/etc/ssh/sshd_config` (`PasswordAuthentication no`) and enforce SSH key authentication only.
3. **Automated Protection**: Deploy `fail2ban` to monitor `/var/log/auth.log` and automatically drop IPs with >3 failed attempts.
```
