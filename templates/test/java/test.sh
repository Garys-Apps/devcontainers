#!/usr/bin/env bash
set -e
source "$(dirname "$0")/../test-utils.sh"

check "java" java -version
check "maven central reachable" curl -fsS --max-time 10 -o /dev/null https://repo.maven.apache.org/maven2/
check "claude" claude --version
check "firewall blocks the rest" bash -c '! curl -sS --max-time 5 -o /dev/null https://example.com'

reportResults
