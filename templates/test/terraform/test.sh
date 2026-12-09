#!/usr/bin/env bash
set -e
source "$(dirname "$0")/../test-utils.sh"

check "terraform" terraform version
check "aws cli" aws --version
check "terraform registry reachable" curl -fsS --max-time 10 -o /dev/null https://registry.terraform.io/.well-known/terraform.json
check "claude" claude --version
check "firewall blocks the rest" bash -c '! curl -sS --max-time 5 -o /dev/null https://example.com'

reportResults
