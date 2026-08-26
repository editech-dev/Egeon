FROM hadolint/hadolint:latest-debian AS hadolint-stage

#hadolint ignore=DL3007
FROM aquasec/trivy:latest AS trivy-stage

#hadolint ignore=DL3007
FROM kalilinux/kali-rolling@sha256:ef7a551400b01dc501ff97f192c5b2b1ec629576dab5032822190cd2684ca4e1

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
    net-tools \
    iputils-ping \
    jq \
    yq \
    git \
    curl \
    python3-pip \
    python3-venv \
    python3-dev \
    build-essential \
    libffi-dev \
    libssl-dev \
    ca-certificates \
    && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Install Python automation wrappers and mobile dynamic analysis frameworks (Frida & Objection)
# Use --ignore-installed to prevent pip from failing on Debian-provided packages without RECORD files (e.g. python3-click)
#hadolint ignore=DL3013
RUN pip3 install --break-system-packages --ignore-installed --no-cache-dir \
    python-nmap==0.7.1 \
    pymetasploit3==1.0.6 \
    frida-tools \
    objection

WORKDIR /workspace

CMD ["/bin/bash"]