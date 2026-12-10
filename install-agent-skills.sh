#!/usr/bin/env bash
# Installs five agent-skill repos on your laptop (macOS/Linux).
# Needs: git, Node.js 20.10+, and Bun 1.3.3+ for gstack (setup offers to install it).
# Run:  bash install-agent-skills.sh
set -euo pipefail

SRC="$HOME/code/agent-skills"   # local copies of the source repos
mkdir -p "$SRC" "$HOME/.claude/skills"

clone() {  # clone <url> <dir>, or pull if it already exists
  if [ -d "$2/.git" ]; then git -C "$2" pull --ff-only; else git clone --depth 1 "$1" "$2"; fi
}

echo "==> 1/5 gstack (garrytan/gstack) -> ~/.claude/skills/gstack"
clone https://github.com/garrytan/gstack.git "$HOME/.claude/skills/gstack"
(cd "$HOME/.claude/skills/gstack" && ./setup)

echo "==> 2/5 mattpocock/skills -> $SRC/mattpocock-skills"
clone https://github.com/mattpocock/skills.git "$SRC/mattpocock-skills"

echo "==> 3/5 cursor/plugins (pstack folder only) -> $SRC/cursor-plugins/pstack"
if [ ! -d "$SRC/cursor-plugins/.git" ]; then
  git clone --depth 1 --filter=blob:none --sparse https://github.com/cursor/plugins.git "$SRC/cursor-plugins"
fi
git -C "$SRC/cursor-plugins" sparse-checkout set pstack
git -C "$SRC/cursor-plugins" pull --ff-only

echo "==> 4/5 andrej-karpathy-skills -> $SRC/andrej-karpathy-skills"
clone https://github.com/forrestchang/andrej-karpathy-skills.git "$SRC/andrej-karpathy-skills"

echo "==> 5/5 Game-Anything (HKUDS) -> $SRC/game-anything, workspace ~/code/game-workspace"
# Needs Node.js 20.10+. Game-Anything installs into a workspace folder, not globally:
# open ~/code/game-workspace in Claude Code to use it.
clone https://github.com/HKUDS/Game-Anything.git "$SRC/game-anything"
(cd "$SRC/game-anything" && npm install --no-audit --no-fund && bash scripts/install.sh "$HOME/code/game-workspace")

echo "==> Registering plugins with Claude Code"
if command -v claude >/dev/null 2>&1; then
  plug() {  # plug <marketplace-repo> <plugin@marketplace>; a failure doesn't stop the rest
    claude plugin marketplace add "$1" && claude plugin install "$2" || echo "!! $2 failed; retry inside Claude Code with /plugin"
  }
  plug mattpocock/skills                   mattpocock-skills@mattpocock
  plug cursor/plugins                      pstack@cursor-plugins
  plug forrestchang/andrej-karpathy-skills andrej-karpathy-skills@karpathy-skills
else
  echo "Claude Code CLI not found. Run these inside Claude Code instead:"
  echo "  /plugin marketplace add mattpocock/skills"
  echo "  /plugin install mattpocock-skills@mattpocock"
  echo "  /plugin marketplace add cursor/plugins"
  echo "  /plugin install pstack@cursor-plugins"
  echo "  /plugin marketplace add forrestchang/andrej-karpathy-skills"
  echo "  /plugin install andrej-karpathy-skills@karpathy-skills"
fi

cat <<'EOF'

Done. Restart Claude Code, then run once per project:
  /setup-matt-pocock-skills     (mattpocock/skills)
  /pstack:setup-pstack          (pstack)
gstack skills to try: /review, /qa, /gstack-ship, /office-hours
Game-Anything: open ~/code/game-workspace in Claude Code and say
  "Use ga-start to make a game about ..."
EOF
