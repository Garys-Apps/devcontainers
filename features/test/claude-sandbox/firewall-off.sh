#!/usr/bin/env bash
set -e
source dev-container-features-test-lib

check "claude installed" claude --version
check "open internet reachable" curl -fsS --max-time 10 -o /dev/null https://example.com

reportResults
