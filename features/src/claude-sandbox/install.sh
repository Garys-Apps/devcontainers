#!/usr/bin/env bash
# Runs as root at image build time. Option values arrive as upper-cased env vars.
set -euo pipefail

SANDBOX_DIR=/usr/local/share/claude-sandbox
REMOTE_USER=${_REMOTE_USER:-root}

# Always allowed: GitHub (added by CIDR in the firewall script), npm, Anthropic
# API and login, Claude Code telemetry, VS Code marketplace and server updates.
BASE_DOMAINS=(
  registry.npmjs.org
  api.anthropic.com
  claude.ai
  console.anthropic.com
  platform.claude.com
  sentry.io
  statsig.com
  marketplace.visualstudio.com
  vscode.blob.core.windows.net
  update.code.visualstudio.com
  objects.githubusercontent.com
  release-assets.githubusercontent.com
)

apt-get update
apt-get install -y --no-install-recommends \
  iptables ipset iproute2 dnsutils aggregate jq curl sudo ca-certificates
rm -rf /var/lib/apt/lists/*

npm install -g "@anthropic-ai/claude-code@${CLAUDECODEVERSION}"

mkdir -p "$SANDBOX_DIR"
install -m 0755 "$(dirname "$0")/init-firewall.sh" "$SANDBOX_DIR/init-firewall.sh"

printf '%s\n' "${BASE_DOMAINS[@]}" > "$SANDBOX_DIR/allowed-domains"
tr ',' '\n' <<<"$ALLOWEDDOMAINS" | tr -d ' ' | sed '/^$/d' >> "$SANDBOX_DIR/allowed-domains"

if [ "$FIREWALL" = "true" ]; then
  touch "$SANDBOX_DIR/firewall-enabled"
fi

# The remote user may run the firewall script as root, and nothing else.
if [ "$REMOTE_USER" != "root" ]; then
  echo "$REMOTE_USER ALL=(root) NOPASSWD: $SANDBOX_DIR/init-firewall.sh" > /etc/sudoers.d/claude-sandbox
  chmod 0440 /etc/sudoers.d/claude-sandbox
fi

# Docker seeds an empty named volume from the image directory, mode included.
# World-writable because the CLI later remaps the remote user to the host's UID
# and only re-chowns their home.
mkdir -p /claude-config
chmod 1777 /claude-config
