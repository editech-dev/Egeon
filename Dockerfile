FROM kalilinux/kali-rolling

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    kali-linux-headless \
    hping3 \
    lynis \
    rkhunter \
    chkrootkit \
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

# Install Hadolint & Trivy for defensive container security auditing
RUN curl -sSfL https://raw.githubusercontent.com/trivy-cli/trivy/main/contrib/install.sh | sh -s -- -b /usr/local/bin && \
    curl -sSfL https://github.com/hadolint/hadolint/releases/latest/download/hadolint-Linux-x86_64 -o /usr/local/bin/hadolint && \
    chmod +x /usr/local/bin/hadolint

CMD ["/bin/bash"]