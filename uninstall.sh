#!/usr/bin/env bash
set -euo pipefail

SSOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

unlink_if_ssot() {
    local dst="$1"
    if [[ -L "$dst" ]]; then
        local current
        current="$(readlink "$dst")"
        if [[ "$current" == "$SSOT_DIR/"* ]]; then
            rm "$dst"
            echo "  removed $dst"
            return 0
        fi
        echo "  skip    $dst (links to $current, not SSOT)"
        return 0
    fi
    if [[ -e "$dst" ]]; then
        echo "  skip    $dst (not a symlink)"
    fi
}

echo "SSOT: $SSOT_DIR"
echo

echo "[claude]"
unlink_if_ssot "$HOME/.claude/agents"
unlink_if_ssot "$HOME/.claude/commands"

echo
echo "[codex]"
unlink_if_ssot "$HOME/.codex/rules"

if [[ -d "$HOME/.codex/skills" ]]; then
    shopt -s nullglob
    for entry in "$HOME/.codex/skills"/*; do
        unlink_if_ssot "$entry"
    done
    shopt -u nullglob
fi

echo
echo "Done. 백업 디렉토리(~/.claude-backup-*, ~/.codex-backup-*)는 그대로 두었습니다 — 필요 시 수동 복원하세요."
exit 0
