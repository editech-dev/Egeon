FROM hadolint/hadolint:latest-debian AS hadolint-stage

#hadolint ignore=DL3007
FROM aquasec/trivy:latest AS trivy-stage

#hadolint ignore=DL3007
FROM kalilinux/kali-rolling:latest

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8

# Copy Hadolint and Trivy binaries from official multi-stage build images
COPY --from=hadolint-stage /bin/hadolint /usr/local/bin/hadolint
COPY --from=trivy-stage /usr/local/bin/trivy /usr/local/bin/trivy

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# Install Kali Linux tool metapackages, defensive auditing, and mobile security suites (Android & iOS)
#hadolint ignore=DL3008
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    kali-tools-top10 \
    kali-tools-vulnerability \
    kali-tools-web \
    lynis \
    rkhunter \
    chkrootkit \
    hping3 \
    adb \
    fastboot \
    apktool \
    dex2jar \
    jadx \
    apksigner \
    zipalign \
    libimobiledevice-utils \
    libimobiledevice-1.0-6 \
    usbmuxd \
    libplist-utils \
    radare2 \
    gvm-tools \
    frida-tools \
    objection \
    python3-nmap \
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

# Install lightweight Python Metasploit RPC wrapper
#hadolint ignore=DL3013
RUN pip3 install --break-system-packages --no-cache-dir \
    pymetasploit3==1.0.6

WORKDIR /workspace

CMD ["/bin/bash"]