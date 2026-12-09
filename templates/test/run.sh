#!/usr/bin/env bash
# Smoke-test one template: apply its option defaults, swap the published
# claude-sandbox feature for the local copy, bring the container up, run the
# template's test.sh inside it, and tear it down.
# Usage: templates/test/run.sh <template-id>   (from the repo root)
set -euo pipefail

template=$1
work=$(mktemp -d)
label="template-test=$template"
trap 'docker rm -f $(docker ps -aq --filter "label=$label") >/dev/null 2>&1 || true; rm -rf "$work"' EXIT

cp -R "templates/src/$template/." "$work/"

for option in $(jq -r '.options // {} | keys[]' "$work/devcontainer-template.json"); do
  value=$(jq -r --arg o "$option" '.options[$o].default' "$work/devcontainer-template.json")
  find "$work/.devcontainer" -type f -exec sed -i "s|\${templateOption:$option}|$value|g" {} +
done

cp -R features/src/claude-sandbox "$work/.devcontainer/claude-sandbox"
sed -i 's|"ghcr.io/[^"]*/claude-sandbox:[0-9]*"|"./claude-sandbox"|' "$work/.devcontainer/devcontainer.json"

mkdir "$work/test-project"
cp "templates/test/$template/test.sh" templates/test/test-utils.sh "$work/test-project/"
sed -i 's|"$(dirname "$0")/../test-utils.sh"|"$(dirname "$0")/test-utils.sh"|' "$work/test-project/test.sh"

npx -y @devcontainers/cli up --id-label "$label" --workspace-folder "$work"
npx -y @devcontainers/cli exec --id-label "$label" --workspace-folder "$work" bash test-project/test.sh
