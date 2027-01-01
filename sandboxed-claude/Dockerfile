# A T3 Code server with Claude Code, for the T3 desktop app to pair with as a
# remote environment. Everything Claude does (tool calls, terminals, git) runs
# in here. It is published to the Mac on 127.0.0.1:3873 only; see the README
# for what it can still reach.
#
# T3 must run glibc (no Alpine). Keep T3_VERSION equal to the desktop app's
# version (T3 Code > About) and bump both together.
FROM node:22-bookworm-slim

ARG T3_VERSION=0.1.12
# From the release's SHA256SUMS, pinned here so a re-published release fails
# the build instead of being trusted. Update both with T3_VERSION.
ARG T3_SHA256_ARM64=29cfbab19117aa436f1700382afb9cfe5d7ef47609cabba9356271a0bca5ad98
ARG T3_SHA256_X64=9ba3db46e3554fb9970fd5ede9e823c2f6d6f6763f40340bd4c8ef6b09501c54
ARG CLAUDE_CODE_VERSION=2.1.358
ARG TARGETARCH

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# Base tooling plus the GitHub CLI, which `gh auth setup-git` turns into the
# HTTPS credential helper for cloning and pushing.
RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    ca-certificates curl git jq less openssh-client procps ripgrep \
  && install -d -m 0755 /etc/apt/keyrings \
  && curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
    -o /etc/apt/keyrings/githubcli-archive-keyring.gpg \
  && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
    > /etc/apt/sources.list.d/github-cli.list \
  && apt-get update \
  && apt-get install -y --no-install-recommends gh \
  && rm -rf /var/lib/apt/lists/*

# The `t3` npm package only downloads this same release archive on first run,
# into ~/.t3, which is a volume here. Fetch and verify it at build time so the
# pinned server ships in the image instead.
RUN case "$TARGETARCH" in \
      amd64) arch=x64 sum="$T3_SHA256_X64" ;; \
      arm64) arch=arm64 sum="$T3_SHA256_ARM64" ;; \
      *) echo "unsupported architecture: $TARGETARCH" >&2; exit 1 ;; \
    esac \
  && archive="t3-${T3_VERSION}-linux-${arch}.tar.gz" \
  && cd /tmp \
  && curl -fsSLO "https://github.com/pingdotgg/t3code/releases/download/v${T3_VERSION}/${archive}" \
  && echo "${sum}  ${archive}" | sha256sum -c - \
  && mkdir -p /opt/t3 \
  && tar --no-same-owner -xzf "$archive" -C /opt/t3 --strip-components=1 \
  && rm "$archive" \
  && /opt/t3/t3 --version

# Installed root-owned, so the agent cannot rewrite its own binary.
RUN npm install -g "@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}" \
  && npm cache clean --force

# Both directories become named volumes; Docker copies this ownership into
# them when they are first created.
RUN install -d -o node -g node /workspace

ENV PATH="/opt/t3:${PATH}" \
  DISABLE_AUTOUPDATER=1

USER node
WORKDIR /workspace
EXPOSE 3773

# 0.0.0.0 inside the container; compose publishes it on 127.0.0.1:3873 only.
CMD ["t3", "serve", "--host", "0.0.0.0", "--port", "3773", "/workspace"]
