#!/usr/bin/env bash
set -e
source "$(dirname "$0")/../test-utils.sh"

check "node" node --version
check "npm registry reachable" curl -fsS --max-time 10 -o /dev/null https://registry.npmjs.org/
check "claude" claude --version
check "firewall blocks the rest" bash -c '! curl -sS --max-time 5 -o /dev/null https://example.com'

reportResults
