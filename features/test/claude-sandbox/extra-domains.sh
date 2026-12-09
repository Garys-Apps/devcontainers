#!/usr/bin/env bash
set -e
source dev-container-features-test-lib

check "extra domain allowed" curl -fsS --max-time 10 -o /dev/null https://pypi.org/simple/
check "unlisted domain still blocked" bash -c '! curl -sS --max-time 5 -o /dev/null https://example.com'

reportResults
