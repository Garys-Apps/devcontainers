#!/usr/bin/env bash
set -e
source "$(dirname "$0")/../test-utils.sh"

check "python" python3 --version
check "pypi reachable" curl -fsS --max-time 10 -o /dev/null https://pypi.org/simple/
check "claude" claude --version
check "firewall blocks the rest" bash -c '! curl -sS --max-time 5 -o /dev/null https://example.com'

reportResults
