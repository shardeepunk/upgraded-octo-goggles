#!/bin/bash
# Install Herdr in Claude Code cloud sessions. herdr.dev and GitHub release downloads are
# blocked there, so take the signed nixpkgs build of herdr 0.9.5 from cache.nixos.org.
set -euo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

HERDR_STORE_PATH=/nix/store/ik2hsxj90z65ncdw2bg293rv25v23jad-herdr-0.9.5
PROFILE_BIN="$HOME/.nix-profile/bin"

if [ "$("$PROFILE_BIN/herdr" --version 2>/dev/null)" != "herdr 0.9.5" ]; then
  nix --extra-experimental-features 'nix-command flakes' profile add "$HERDR_STORE_PATH" >&2
fi

# Claude Code integration: working/blocked/idle status and session resume inside Herdr.
if ! "$PROFILE_BIN/herdr" integration status 2>/dev/null | grep -q '^claude: current'; then
  "$PROFILE_BIN/herdr" integration install claude >&2
fi

if [ -n "${CLAUDE_ENV_FILE:-}" ]; then
  echo "export PATH=\"$PROFILE_BIN:\$PATH\"" >> "$CLAUDE_ENV_FILE"
fi
