#!/usr/bin/env bash
# Default-options test, run by `devcontainer features test` against each base image.
set -e
source dev-container-features-test-lib

check "claude installed" claude --version
check "config dir isolated" bash -c '[ "$CLAUDE_CONFIG_DIR" = /claude-config ] && [ -w /claude-config ]'
check "firewall allows github" curl -fsS --max-time 10 -o /dev/null https://api.github.com/zen
check "firewall blocks the rest" bash -c '! curl -sS --max-time 5 -o /dev/null https://example.com'

reportResults
