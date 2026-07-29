FROM hadolint/hadolint:latest-debian AS hadolint-stage

#hadolint ignore=DL3007
FROM kalilinux/kali-rolling:latest

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8

# Copy Hadolint binary from official multi-stage build image
COPY --from=hadolint-stage /bin/hadolint /usr/local/bin/hadolint

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# Install Kali Linux tool metapackages and defensive auditing software
#hadolint ignore=DL3008
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    kali-tools-top10 \
    kali-tools-vulnerability \
    kali-tools-web \
    kali-tools-defensive \
    lynis \
    rkhunter \
    chkrootkit \
    hping3 \
    adb \
    net-tools \
    iputils-ping \
    jq \
    yq \
    git \
    curl \
    python3-pip \
    python3-venv \
    ca-certificates \
    && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Install Trivy vulnerability & container scanner
RUN curl -sSfL https://raw.githubusercontent.com/trivy-cli/trivy/main/contrib/install.sh | sh -s -- -b /usr/local/bin

# Install Python automation wrappers for Nmap, Metasploit, and GVM / OpenVAS
#hadolint ignore=DL3013
RUN pip3 install --break-system-packages --no-cache-dir \
    python-nmap==0.7.1 \
    pymetasploit3==1.0.6 \
    gvm-tools==24.7.0

WORKDIR /workspace

CMD ["/bin/bash"]