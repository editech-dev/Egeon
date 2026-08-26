---
name: openvas-scanner-manager
description: Operational manual for gvm-cli commands, Greenbone Management Protocol (GMP) XML queries, and OpenVAS report processing.
---

# Skill Manual: OpenVAS / Greenbone Vulnerability Scanner Management

## Overview & Scope
This skill manual covers command-line execution, GMP XML request construction, and report extraction for OpenVAS / Greenbone Community Edition (GCE) using `gvm-cli`.

---

## 1. Prerequisites & Installation

To communicate with OpenVAS from Kali Linux:

```bash
# Install gvm-cli Python package inside Kali container
pip install gvm-tools
```

---

## 2. GMP Protocol Commands via `gvm-cli`

### 1. Authenticating & Polling Version
```bash
docker exec -u gvm openvas_gvm gvm-cli --gmp-username "$USERNAME" --gmp-password "$PASSWORD" socket --sockpath /run/gvmd/gvmd.sock --xml "<get_version/>"
```

### 2. Listing Available Scan Configurations
```bash
docker exec -u gvm openvas_gvm gvm-cli --gmp-username "$USERNAME" --gmp-password "$PASSWORD" socket --sockpath /run/gvmd/gvmd.sock --xml "<get_configs/>"
```

### 3. Creating a Target Host
```bash
docker exec -u gvm openvas_gvm gvm-cli --gmp-username "$USERNAME" --gmp-password "$PASSWORD" socket --sockpath /run/gvmd/gvmd.sock --xml \
  "<create_target><name>Local Lab Audit</name><hosts>127.0.0.1</hosts></create_target>"
```

### 4. Starting a Scan Task
```bash
docker exec -u gvm openvas_gvm gvm-cli --gmp-username "$USERNAME" --gmp-password "$PASSWORD" socket --sockpath /run/gvmd/gvmd.sock --xml \
  "<start_task task_id=\"TASK_UUID_HERE\"/>"
```

### 5. Exporting Scan Report in XML Format
```bash
docker exec -u gvm openvas_gvm gvm-cli --gmp-username "$USERNAME" --gmp-password "$PASSWORD" socket --sockpath /run/gvmd/gvmd.sock --xml \
  "<get_reports report_id=\"REPORT_UUID_HERE\" format_id=\"a92445b6-4ede-11e3-a4b3-406186ea4fc5\"/>" > openvas-report.xml
```

---

## 3. Extracting CVE Findings from OpenVAS XML Reports with `xmlstarlet` or `python3`

```python
# Quick Python snippet to extract CVEs and Threat Levels from OpenVAS XML
import xml.etree.ElementTree as ET

tree = ET.parse('openvas-report.xml')
root = tree.getroot()

for result in root.findall('.//result'):
    name = result.find('name').text if result.find('name') is not None else 'Unknown'
    threat = result.find('threat').text if result.find('threat') is not None else 'N/A'
    cve = result.find('.//cve').text if result.find('.//cve') is not None else 'N/A'
    print(f"CVE: {cve} | Threat: {threat} | Finding: {name}")
```
