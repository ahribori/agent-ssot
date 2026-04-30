#!/usr/bin/env bash
set -euo pipefail

SSOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
CLAUDE_BACKUP="$HOME/.claude-backup-$TIMESTAMP"
CODEX_BACKUP="$HOME/.codex-backup-$TIMESTAMP"

CLAUDE_BACKUP_USED=0
CODEX_BACKUP_USED=0

link_dir() {
    local src="$1"
    local dst="$2"
    local backup_root="$3"
    local backup_flag_var="$4"

    if [[ -L "$dst" ]]; then
        local current
        current="$(readlink "$dst")"
        if [[ "$current" == "$src" ]]; then
            echo "  skip   $dst (already linked)"
            return 0
        fi
        echo "  unlink $dst (was → $current)"
        rm "$dst"
    elif [[ -e "$dst" ]]; then
        mkdir -p "$backup_root"
        echo "  backup $dst → $backup_root/"
        mv "$dst" "$backup_root/"
        printf -v "$backup_flag_var" '%s' 1
        eval "$backup_flag_var=1"
    fi

    mkdir -p "$(dirname "$dst")"
    ln -s "$src" "$dst"
    echo "  link   $dst → $src"
}

echo "SSOT: $SSOT_DIR"
echo

echo "[claude]"
link_dir "$SSOT_DIR/claude/agents"   "$HOME/.claude/agents"   "$CLAUDE_BACKUP" CLAUDE_BACKUP_USED
link_dir "$SSOT_DIR/claude/commands" "$HOME/.claude/commands" "$CLAUDE_BACKUP" CLAUDE_BACKUP_USED

echo
echo "[codex]"
link_dir "$SSOT_DIR/codex/rules" "$HOME/.codex/rules" "$CODEX_BACKUP" CODEX_BACKUP_USED

# codex/skills: 항목별 심링크 (.system 및 외부 심링크 보존)
if [[ -d "$SSOT_DIR/codex/skills" ]]; then
    mkdir -p "$HOME/.codex/skills"
    shopt -s nullglob
    for skill_path in "$SSOT_DIR/codex/skills"/*/; do
        skill_name="$(basename "$skill_path")"
        link_dir "$SSOT_DIR/codex/skills/$skill_name" \
                 "$HOME/.codex/skills/$skill_name" \
                 "$CODEX_BACKUP" CODEX_BACKUP_USED
    done
    shopt -u nullglob
fi

echo
echo "Done."
[[ "$CLAUDE_BACKUP_USED" == "1" ]] && echo "Backup: $CLAUDE_BACKUP"
[[ "$CODEX_BACKUP_USED" == "1" ]] && echo "Backup: $CODEX_BACKUP"
exit 0
