#!/usr/bin/env bash
# Reports whether Einstein generative AI and Agentforce are on in one org. Read-only.
# Usage: scripts/check-ai.sh <org alias>
set -euo pipefail
ORG="${1:?usage: scripts/check-ai.sh <org alias>}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
( cd "$TMP" && sf project generate --name probe >/dev/null 2>&1 && cd probe && \
  sf project retrieve start --target-org "$ORG" --metadata "Settings:EinsteinGpt" --metadata "Settings:AgentPlatform" >/dev/null 2>&1 ) || true
flag() { # settings name, element
  local f; f="$(find "$TMP" -name "$1.settings-meta.xml" 2>/dev/null | head -1)"
  if [[ -n "$f" ]] && grep -q "<$2>true</$2>" "$f"; then echo on; elif [[ -n "$f" ]]; then echo off; else echo unknown; fi
}
gpt="$(flag EinsteinGpt enableEinsteinGptPlatform)"
agent="$(flag AgentPlatform enableAgentPlatform)"
echo "CHECK einstein-generative-ai $([[ $gpt == on ]] && echo PASS || echo FAIL) - $gpt"
echo "CHECK agentforce $([[ $agent == on ]] && echo PASS || echo FAIL) - $agent"
