# Sourced by template test.sh files: `check <label> <command...>`, then `reportResults`.
FAILED=()

check() {
  local label=$1
  shift
  if "$@" >/dev/null 2>&1; then
    echo "PASS $label"
  else
    echo "FAIL $label"
    FAILED+=("$label")
  fi
}

reportResults() {
  if [ ${#FAILED[@]} -gt 0 ]; then
    echo "${#FAILED[@]} check(s) failed: ${FAILED[*]}"
    exit 1
  fi
  echo "All checks passed"
}
