---
name: nmap-scanner
description: Complete operational manual for Nmap network reconnaissance — port scanning, service/OS detection, NSE scripting engine, output parsing, and firewall evasion techniques in Kali Linux.
---

# Skill Manual: Nmap Network Scanner

## Overview & Scope
This skill manual provides exhaustive technical reference for the Nmap (`nmap`) network scanner — the industry-standard tool for network discovery, port scanning, service/version detection, OS fingerprinting, NSE (Nmap Scripting Engine) vulnerability scripting, and output parsing. All references are drawn from the official Nmap Reference Guide (https://nmap.org/book/man.html), NSE Portal (https://nmap.org/nsedoc/), and related sub-documentation.

This skill also covers the `python-nmap` Python library (v0.7.1) for programmatic scan execution and XML result parsing, enabling automation and integration with other subagents (e.g., `metasploit-exploiter`, `vulnerability-triage-manager`).

---

## 1. Target Specification

```bash
nmap scanme.nmap.org                          # Single host
nmap 192.168.0.0/24                           # CIDR subnet
nmap 10.0.0-255.1-254                         # Octet range
nmap -iL targets.txt                          # Host list from file
nmap -iR 100                                  # 100 random targets
nmap --exclude 192.168.1.1                    # Exclude host
nmap --excludefile exclude.txt                # Exclude from file
```

---

## 2. Host Discovery (Ping Sweeping)

### Primary Methods

| Flag | Description |
|------|-------------|
| `-sn` | Ping scan only — disable port scan (network sweep) |
| `-Pn` | Skip host discovery — treat all hosts as online |
| `-PE` | ICMP Echo Request ping |
| `-PP` | ICMP Timestamp Request |
| `-PM` | ICMP Address Mask Request |
| `-PS<ports>` | TCP SYN ping (default port 80) |
| `-PA<ports>` | TCP ACK ping (default port 80) |
| `-PU<ports>` | UDP ping (default port 40125) |
| `-PY<ports>` | SCTP INIT ping |
| `-PO<protocols>` | IP Protocol ping |
| `-n` | No DNS resolution (faster) |
| `-R` | Always resolve DNS |
| `--dns-servers srv1,srv2` | Custom DNS servers |
| `--traceroute` | Trace path to each host |

### Discovery Recipes
```bash
# Rapid ping sweep of a subnet
nmap -sn -T4 192.168.1.0/24

# Aggressive discovery with multiple probes
nmap -PE -PS22,80,443 -PA80 -PU53 -T4 10.0.0.0/24

# Skip discovery — assume all hosts are up
nmap -Pn -p 22,80,443 192.168.1.0/24

# ARP-only LAN discovery (automatic for local subnets)
nmap -sn 192.168.1.0/24
```

---

## 3. Port Scanning Techniques

### TCP Scan Types

| Scan | Flag | Description | Root? |
|------|------|-------------|-------|
| **TCP SYN (Stealth)** | `-sS` | Half-open scan. SYN → SYN/ACK=open, RST=closed. **Default**. | Yes |
| **TCP Connect** | `-sT` | Full 3-way handshake via OS `connect()`. | No |
| **TCP ACK** | `-sA` | Maps firewall rulesets. RST=unfiltered, no response=filtered. | Yes |
| **TCP Window** | `-sW` | Like ACK but examines TCP Window field for open/closed | Yes |
| **TCP NULL** | `-sN` | No flags set. RST=closed, no response=open|filtered | Yes |
| **TCP FIN** | `-sF` | FIN flag only. RST=closed, no response=open|filtered | Yes |
| **TCP Xmas** | `-sX` | FIN+PSH+URG flags. RST=closed, no response=open|filtered | Yes |
| **TCP Maimon** | `-sM` | FIN/ACK probe. RST=closed, no response=open|filtered | Yes |
| **Idle Scan** | `-sI <zombie:port>` | Blind scan via zombie IP ID sequences. Fully stealthy. | Yes |
| **FTP Bounce** | `-b <ftp relay>` | Exploit FTP proxy feature. Rarely works today. | No |
| **Custom Flags** | `--scanflags URGACKPSHRSTSYNFIN` | Arbitrary TCP flag combinations | Yes |

### UDP Scan

| Flag | Description |
|------|-------------|
| `-sU` | UDP scan. Open ports may not respond → `open|filtered`. Closed → ICMP port unreachable. |
| `--defeat-icmp-ratelimit` | Work around ICMP rate limiting on Linux (1 ICMP unreachable/sec) |

### SCTP Scan Types

| Scan | Flag | Description |
|------|------|-------------|
| SCTP INIT | `-sY` | Half-open. INIT-ACK=open, ABORT=closed |
| SCTP COOKIE ECHO | `-sZ` | Cannot distinguish open from filtered |

### IP Protocol Scan

```bash
nmap -sO <target>         # Determine which IP protocols are supported
```

### Port Specification

```bash
-p 22                          # Single port
-p 22,80,443                   # Multiple ports
-p 1-65535                     # All ports
-p U:53,111,137,T:21-25,80,443 # Combined UDP/TCP/SCTP
-F                             # Fast — top 100 ports only
--top-ports 1000               # Scan n most common ports (default: 1000)
-r                             # Sequential order (no randomization)
--exclude-ports 1-100          # Exclude ports
```

### Port State Meanings

| State | Meaning |
|-------|---------|
| `open` | Application actively listening |
| `closed` | Reachable but no application listening |
| `filtered` | Firewall/packet filter blocking probe |
| `unfiltered` | Reachable but state could not be determined (ACK scan) |
| `open\|filtered` | Nmap cannot distinguish (UDP, NULL, FIN, Xmas) |
| `closed\|filtered` | Rare (IP ID idle scan) |

---

## 4. Service & Version Detection

| Flag | Description |
|------|-------------|
| `-sV` | Probe open ports to determine service, application name, version, OS type |
| `--version-intensity <0-9>` | Probe intensity (default: 7). Higher = more probes, more accurate |
| `--version-light` | Alias for `--version-intensity 2` (faster) |
| `--version-all` | Alias for `--version-intensity 9` (most thorough) |
| `--version-trace` | Debug service scanning activity |

```bash
# Fast service detection
nmap -sV --version-light -p 22,80,443,8080,3306 target

# Deep service fingerprinting
nmap -sV --version-all -p- target

# Combined SYN scan + version detection
nmap -sS -sV -T4 target
```

---

## 5. OS Fingerprinting

| Flag | Description |
|------|-------------|
| `-O` | Enable OS detection via TCP/IP stack fingerprinting |
| `--osscan-limit` | Only attempt OS detection on targets with 1 open + 1 closed TCP port |
| `--osscan-guess` / `--fuzzy` | Show nearest-match OS guesses even with low accuracy |
| `--max-os-tries <n>` | Max retries (default: 5 if conditions favorable, 2 otherwise) |

```bash
# Full OS detection
nmap -O --osscan-guess -T4 target
```

---

## 6. Timing & Performance Templates

### Timing Templates (`-T`)

| Template | Number | Delay Between Probes | Max RTT | Initial RTT | Max Retries | Use Case |
|----------|--------|---------------------|---------|-------------|-------------|----------|
| **paranoid** | T0 | 5 min | default | default | default | IDS evasion |
| **sneaky** | T1 | 15 sec | default | default | default | IDS evasion |
| **polite** | T2 | 0.4 sec | default | default | default | Reducing bandwidth load |
| **normal** | T3 | dynamic | default | default | default | **Default** |
| **aggressive** | T4 | max TCP 10ms | 1250ms | 500ms | 6 | Modern reliable networks |
| **insane** | T5 | max TCP 5ms | 300ms | 250ms | 2 | LAN / fast networks |

### Fine-Grained Performance Tuning

```bash
--min-hostgroup 64 --max-hostgroup 256       # Host group sizes
--min-parallelism 10 --max-parallelism 100   # Probe parallelization
--min-rtt-timeout 100ms --max-rtt-timeout 500ms
--initial-rtt-timeout 250ms
--max-retries 3                               # Probe retransmissions
--host-timeout 15m                            # Give up on slow hosts
--scan-delay 100ms --max-scan-delay 1s        # Inter-probe delay
--min-rate 100 --max-rate 500                 # Packets/second
--defeat-rst-ratelimit                        # Ignore RST rate limits
--defeat-icmp-ratelimit                       # Ignore ICMP rate limits
```

---

## 7. NSE Scripting Engine

### Script Selection

```bash
-sC / --script=default                       # Default safe scripts
--script <spec>                              # Custom script specification
--script-args <n1=v1,n2=v2,...>              # Script arguments
--script-args-file <file>                     # Arguments from file
--script-help <script>                        # Show script documentation
--script-trace                                # Debug script execution
--script-updatedb                             # Update script database
```

### Script Specification Syntax

```bash
nmap --script=default,safe                                  # Multiple categories
nmap --script=smb-os-discovery                               # Single script
nmap --script=http-*                                        # Wildcard glob
nmap --script="default or safe"                             # Union
nmap --script="default and safe"                            # Intersection
nmap --script="not intrusive"                               # Exclusion
nmap --script="(default or vuln) and not http-*"            # Complex boolean
nmap --script=vuln,+ssl-heartbleed                          # Force run (ignore portrule)
nmap --script=all                                           # All scripts (very aggressive!)
```

### Script Argument Examples

```bash
nmap --script=http-brute --script-args 'user=root,pass=toor'
nmap --script=ftp-anon --script-args 'ftp-anon.maxlist=50'
nmap --script=smb-brute --script-args 'smbuser=admin,smbpass=dictionary.txt'
nmap --script=http-title --script-args 'http.useragent="Mozilla/5.0"'
```

### Script Categories Reference

| Category | Description | Key Scripts |
|----------|-------------|-------------|
| **`auth`** | Authentication credential tests | `x11-access`, `ftp-anon`, `oracle-enum-users` |
| **`broadcast`** | Network broadcast discovery | DHCP/SD discovery of new targets |
| **`brute`** | Brute-force credential guessing | `http-brute`, `snmp-brute`, `ssh-brute` |
| **`default`** | Run with `-sC` / `-A` | `ssh-hostkey`, `http-auth`, `banner` |
| **`discovery`** | Active information gathering | `html-title`, `smb-enum-shares`, `snmp-sysdescr` |
| **`dos`** | Denial of service testing | Crash-test vulnerable services |
| **`exploit`** | Active vulnerability exploitation | `jdwp-exec`, `http-shellshock`, `smb-vuln-ms17-010` |
| **`external`** | Send data to third-party resources | `whois-ip`, `dns-brute` (some) |
| **`fuzzer`** | Protocol/application fuzzing | `dns-fuzz`, `http-form-fuzzer` |
| **`intrusive`** | High risk of crashing targets or detection | `http-open-proxy`, `snmp-brute` |
| **`malware`** | Detect malware/backdoors | `smtp-strangeport`, `auth-spoof` |
| **`safe`** | Low risk, general discovery | `ssh-hostkey`, `html-title`, `ssl-enum-ciphers` |
| **`version`** | Extended version detection (auto) | Not selectable manually |
| **`vuln`** | Check for known vulnerabilities | `ssl-heartbleed`, `http-shellshock`, `smb-vuln-ms17-010`, `afp-path-vuln`, `realvnc-auth-bypass` |

### NSE Phases

| Phase | When Executed | Rule Function |
|-------|---------------|---------------|
| **Prerule** | Before any scanning | `prerule()` |
| **Host** | After host discovery, per host | `hostrule()` |
| **Service** | Against specific services on open ports (most common) | `portrule()` |
| **Postrule** | After all targets scanned | `postrule()` |

### Common Vulnerability Scanning Recipes

```bash
# Comprehensive vulnerability scan (all vuln scripts)
nmap --script=vuln -sV -T4 target

# SMB-specific vulnerability scan (EternalBlue, etc.)
nmap --script=smb-vuln* -p 139,445 target

# SSL/TLS vulnerability scan (Heartbleed, CCS, POODLE, etc.)
nmap --script=ssl* -p 443 target

# Web application vulnerability assessment
nmap --script="http-* and vuln" -p 80,443,8080 target

# Safe enumeration + vulnerability check
nmap -sV -sC --script=default,safe,vuln -T4 -oA full_scan target

# Database enumeration
nmap --script=mysql-enum,mssql-info,oracle-sid-brute target
```

---

## 8. Firewall / IDS Evasion & Spoofing

```bash
-f                                            # Fragment packets (8 bytes after IP header)
-ff                                           # Fragment to 16 bytes (more aggressive)
--mtu <val>                                   # Custom MTU fragmentation (multiple of 8)
-D <decoy1,decoy2,ME,RND:5>                  # Decoy scan (ME = your position)
-S <IP_Address>                               # Spoof source IP address
-e <interface>                                # Use specific network interface
-g <port> / --source-port <port>              # Spoof source port (e.g. 53, 80, 443)
--data <hex>                                  # Append binary payload
--data-string <str>                           # Append ASCII payload
--data-length <n>                             # Append random bytes
--ip-options <R|S|T|U|L|hex>                 # IP options (record-route, source routing, timestamp)
--ttl <val>                                   # Set custom TTL
--spoof-mac <0|mac|vendor>                    # Spoof MAC address
--badsum                                      # Bogus TCP/UDP checksum
--proxies <url1,url2>                         # Relay NSE/version probes through HTTP/SOCKS4 proxies
```

---

## 9. Output Formats & Parsing

### Output Options

| Flag | Format | Notes |
|------|--------|-------|
| `-oN <file>` | Normal | Human-readable |
| `-oX <file>` | XML | **Preferred for programmatic parsing** |
| `-oS <file>` | Script Kiddie | Humor format (l33t-speak) |
| `-oG <file>` | Grepable | **Deprecated**. One line per host, tab/colon delimited |
| `-oA <basename>` | All formats | Produces `.nmap`, `.xml`, `.gnmap` simultaneously |
| `-v` / `-vv` / `-v3` | Verbosity | Increase output detail |
| `-d` / `-d9` | Debug | Debugging levels (9 = maximum) |
| `--reason` | Port state reason | Show why a port was determined open/closed/filtered |
| `--open` | Only open ports | Show only open (or open|filtered, unfiltered) ports |
| `--stats-every <time>` | Periodic stats | `--stats-every 10s` |
| `--packet-trace` | Packet-level trace | Show all packets sent/received |
| `--append-output` | Append mode | Append to output files instead of overwriting |
| `--resume <filename>` | Resume scan | Continue an aborted scan |
| `--stylesheet <path/URL>` | XSL stylesheet | Custom XML stylesheet (default: nmap.xsl) |
| `--webxml` | Web stylesheet | Alias for `--stylesheet https://nmap.org/svn/docs/nmap.xsl` |
| `--no-stylesheet` | Raw XML | Omit XSL processing instruction |

### Filename `strftime` Conversions
```bash
nmap -oA 'scan-%Y%m%d-%H%M' target    # scan-20240728-1430
# Supported: %H, %M, %S, %m, %d, %y, %Y, %T (=%H%M%S), %R (=%H%M), %D (=%m%d%y)
```

### XML Output Structure (for `-oX`)

```xml
<?xml version="1.0"?>
<nmaprun scanner="nmap" args="nmap -sV -oX - target" start="1315618421"
         startstr="Fri Sep  9 18:33:41 2011" version="7.80" xmloutputversion="1.05">
  <scaninfo type="syn" protocol="tcp" numservices="1000" services="1-1000"/>
  <host starttime="1315618421" endtime="1315618434">
    <status state="up" reason="syn-ack"/>
    <address addr="192.168.1.1" addrtype="ipv4"/>
    <address addr="00:11:22:33:44:55" addrtype="mac" vendor="Intel"/>
    <hostnames>
      <hostname name="server.local" type="user"/>
      <hostname name="192-168-1-1.isp.net" type="PTR"/>
    </hostnames>
    <ports>
      <extraports state="closed" count="998">
        <extrareasons reason="resets" count="998"/>
      </extraports>
      <port protocol="tcp" portid="22">
        <state state="open" reason="syn-ack" reason_ttl="64"/>
        <service name="ssh" product="OpenSSH" version="8.9p1 Ubuntu 3ubuntu0.6"
                 extrainfo="Ubuntu Linux; protocol 2.0" ostype="Linux"
                 method="probed" conf="10">
          <cpe>cpe:/a:openbsd:openssh:8.9p1</cpe>
          <cpe>cpe:/o:linux:linux_kernel</cpe>
        </service>
        <script id="ssh-hostkey" output="&#xa;  256 SHA256:... (ECDSA)"/>
      </port>
      <port protocol="tcp" portid="80">
        <state state="open" reason="syn-ack" reason_ttl="64"/>
        <service name="http" product="Apache httpd" version="2.4.52"
                 method="probed" conf="10">
          <cpe>cpe:/a:apache:http_server:2.4.52</cpe>
        </service>
        <script id="http-title" output="Welcome to Apache"/>
      </port>
    </ports>
    <os>
      <portused state="open" proto="tcp" portid="22"/>
      <portused state="closed" proto="tcp" portid="1"/>
      <osmatch name="Linux 5.15" accuracy="100" line="12345">
        <osclass type="general purpose" vendor="Linux" osfamily="Linux"
                 osgen="5.X" accuracy="100">
          <cpe>cpe:/o:linux:linux_kernel:5.15</cpe>
        </osclass>
      </osmatch>
    </os>
    <uptime seconds="23450" lastboot="Fri Sep  9 12:03:04 2011"/>
    <distance value="1"/>
    <trace port="80" proto="tcp">
      <hop ttl="1" ipaddr="10.0.0.1" rtt="1.23" host="router.local"/>
    </trace>
    <times srtt="26517" rttvar="19989" to="106473"/>
  </host>
  <runstats>
    <finished time="1315618434" timestr="Fri Sep  9 18:33:54 2011"
              elapsed="13.66" exit="success"
              summary="Nmap done; 1 IP address (1 host up) scanned in 13.66 seconds"/>
    <hosts up="1" down="0" total="1"/>
  </runstats>
</nmaprun>
```

Key XML attributes for parsing:
- `<status state="up|down"/>` — host online/offline
- `<port protocol="tcp|udp|sctp" portid="...">`
- `<state state="open|closed|filtered|unfiltered|open|filtered|closed|filtered"/>`
- `<service method="table|probed" conf="1-10">` — confidence (10 = highest)
- `<hostname type="user|PTR">` — user-specified or reverse-DNS
- `<osmatch accuracy="0-100">` — OS fingerprint match confidence
- `<script id="..." output="..."/>` — NSE script output within `<port>` elements

### Grepable Format (`-oG`) — Deprecated

```
# Nmap 7.80 scan initiated ... as: nmap -oG - 192.168.1.1
Host: 192.168.1.1 (hostname)	Ports: 22/open/tcp//ssh//OpenSSH 8.9p1/,
80/open/tcp//http//Apache httpd 2.4.52/,443/closed/tcp//https///	Ignored State: filtered (997)
```

---

## 10. `python-nmap` Library (v0.7.1)

**Install**: `pip install python-nmap`
**PyPI**: https://pypi.org/project/python-nmap/
**License**: GPL-3.0

### Basic Usage — Synchronous Scanning

```python
import nmap

nm = nmap.PortScanner()

# Run a scan
nm.scan(hosts='192.168.1.0/24', arguments='-sS -sV -T4')

# Scan overview
print(nm.command_line())     # 'nmap -oX - -sS -sV -T4 192.168.1.0/24'
print(nm.scaninfo())         # Protocol info: {'tcp': {'services': '1-1000', 'method': 'syn'}}
print(nm.all_hosts())        # ['192.168.1.1', '192.168.1.10', ...]

# Per-host data access
for host in nm.all_hosts():
    print(f"Host: {host} ({nm[host].hostname()})")
    print(f"State: {nm[host].state()}")
    print(f"MAC: {nm[host]['addresses'].get('mac', 'N/A')}")
    print(f"Vendor: {nm[host]['vendor']}")

    for proto in nm[host].all_protocols():
        print(f"  Protocol: {proto}")
        ports = nm[host][proto].keys()
        for port in sorted(ports):
            port_info = nm[host][proto][port]
            state = port_info['state']
            name = port_info['name']
            product = port_info.get('product', '')
            version = port_info.get('version', '')
            extrainfo = port_info.get('extrainfo', '')
            script_output = port_info.get('script', {})
            cpe = port_info.get('cpe', '')

            print(f"    {port}/{proto}: {state} [{name}] {product} {version}")
            if script_output:
                for script_id, output in script_output.items():
                    print(f"      NSE [{script_id}]: {output.strip()}")

    # OS detection results
    if 'osmatch' in nm[host]:
        for osmatch in nm[host]['osmatch']:
            print(f"  OS Match: {osmatch['name']} (Accuracy: {osmatch['accuracy']}%)")

    # Uptime
    if 'uptime' in nm[host]:
        uptime_seconds = int(nm[host]['uptime']['seconds'])
        print(f"  Uptime: {uptime_seconds}s")

    # Host-level NSE scripts
    if 'hostscript' in nm[host]:
        for script in nm[host]['hostscript']:
            print(f"  Host Script [{script['id']}]: {script['output']}")

# CSV export
print(nm.csv())

# Scan statistics
print(nm.scanstats())
```

### Asynchronous Scanning (`PortScannerAsync`)

```python
import nmap
import time

nma = nmap.PortScannerAsync()

def callback_result(host, scan_result):
    print(f"Completed: {host}")
    print(f"  Status: {scan_result['status']['state']}")
    for proto in scan_result.get('tcp', {}):
        for port in scan_result['tcp'][proto]:
            print(f"    Port {port}: {scan_result['tcp'][proto]['state']}")

nma.scan(hosts='192.168.1.0/24', arguments='-sS -T4 -F', callback=callback_result)

while nma.still_scanning():
    print(f"Waiting... progress pending")
    nma.wait(5)
```

### Python-based XML Parsing (Manual)

```python
import xml.etree.ElementTree as ET

tree = ET.parse('scan_output.xml')
root = tree.getroot()

# Extract scan metadata
scan_args = root.get('args')
scan_version = root.get('version')
start_time = root.get('startstr')

# Iterate hosts
for host in root.findall('.//host'):
    status = host.find('status').get('state')
    if status != 'up':
        continue

    addresses = {}
    for addr in host.findall('address'):
        addresses[addr.get('addrtype')] = addr.get('addr')

    print(f"IP: {addresses.get('ipv4')} | MAC: {addresses.get('mac', 'N/A')}")

    # Ports
    for port in host.findall('.//port'):
        portid = port.get('portid')
        protocol = port.get('protocol')
        state_elem = port.find('state')
        state = state_elem.get('state') if state_elem is not None else 'unknown'
        reason = state_elem.get('reason', '') if state_elem is not None else ''

        service = port.find('service')
        service_name = service.get('name') if service is not None else 'unknown'
        product = service.get('product', '') if service is not None else ''

        # NSE script output
        scripts = {}
        for script in port.findall('script'):
            scripts[script.get('id')] = script.get('output', '')

        print(f"  {portid}/{protocol}: {state} [{service_name}] {product}")

        for cve_id in _extract_cves_from_script_output(scripts):
            print(f"    [!] CVE Found: {cve_id}")

    # OS matches
    for osmatch in host.findall('.//osmatch'):
        name = osmatch.get('name')
        accuracy = osmatch.get('accuracy')
        print(f"  OS: {name} ({accuracy}% accuracy)")


def _extract_cves_from_script_output(scripts):
    """Extract CVE IDs from NSE script output text."""
    import re
    cves = set()
    for output in scripts.values():
        if output:
            found = re.findall(r'CVE-\d{4}-\d{4,}', output)
            cves.update(found)
    return sorted(cves)
```

### Scan Parameters (Full API)

```python
nm.scan(
    hosts='192.168.1.0/24',       # String or list of hosts
    ports='22-443',                # Optional: ports (e.g. '22,80,443')
    arguments='-sS -sV -O -sC',   # Additional nmap arguments
    sudo=True,                     # Run with sudo (for raw socket scans)
    timeout=300                    # Timeout in seconds
)
```

---

## 11. Common Scan Recipes

### Reconnaissance

```bash
# Complete reconnaissance: OS, version, default scripts, traceroute
nmap -A -T4 target

# Network inventory (host discovery only)
nmap -sn 192.168.0.0/24

# List scan (no packets sent, reverse-DNS only)
nmap -sL 192.168.1.0/24

# All 65535 TCP ports with service detection
nmap -sS -sV -p- -T4 target

# UDP scan on common ports + TCP SYN
nmap -sS -sU -T4 -p T:22,80,443,8080,U:53,161,500 target
```

### Vulnerability Assessment

```bash
# Full vulnerability scan with NSE
nmap --script=vuln -sV -T4 target

# Heartbleed check
nmap --script=ssl-heartbleed -p 443 target

# SMB vulnerability scan (EternalBlue, SMBGhost, etc.)
nmap --script=smb-vuln* -p 139,445 target

# Shellshock check
nmap --script=http-shellshock -p 80,443 target

# WordPress vulnerability scan
nmap --script=http-wordpress* -p 80,443 target
```

### Firewall Audit

```bash
# Firewall rule mapping (ACK scan)
nmap -sA target

# Determine filtered vs unfiltered ports
nmap -sA -sW target

# Bypass with decoys and fragmentation
nmap -sS -D RND:10 -f -T2 target

# Source port spoofing (bypass firewall misconfigs)
nmap -sS --source-port 53 target
```

### XML Output for Programmatic Use

```bash
nmap -oX scan-$(date +%Y%m%d-%H%M).xml -sV --script=vuln -T4 target
```

---

## 12. Runtime Keyboard Interaction

| Key | Effect |
|-----|--------|
| `v` / `V` | Increase / decrease verbosity |
| `d` / `D` | Increase / decrease debug level |
| `p` / `P` | Turn on/off packet tracing |
| `?` | Display help screen |
| Any other | Print current status (progress, ETA) |

---

## 13. Legal & Ethical Guidelines

- **Only scan networks and hosts you own or have explicit written authorization to scan.**
- Unauthorized scanning may violate computer fraud laws (CFAA, GDPR, etc.).
- Use `--scan-delay` to avoid overwhelming target networks.
- For production environments, use `-T2` or `-T3` to minimize disruption.
- Always respect scope boundaries defined in Rules of Engagement (RoE).

---

## References

| Resource | URL |
|----------|-----|
| Nmap Reference Guide | https://nmap.org/book/man.html |
| NSE Portal | https://nmap.org/nsedoc/ |
| NSE Documentation | https://nmap.org/book/nse.html |
| Output Formats | https://nmap.org/book/output.html |
| XML Output DTD | https://svn.nmap.org/nmap/docs/nmap.dtd |
| python-nmap PyPI | https://pypi.org/project/python-nmap/ |
| python-nmap Docs | http://xael.org/pages/python-nmap-en.html |
| Zenmap User Guide | https://nmap.org/book/zenmap.html |
| Nmap Legal Notices | https://nmap.org/book/legal.html |
