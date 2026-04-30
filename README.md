# agent-ssot

Claude Code / Codex CLI에서 사용하는 **자기완결적 설정**(에이전트, 슬래시 커맨드, 룰, 스킬)을 여러 디바이스에서 동기화하기 위한 SSOT(Single Source of Truth) 저장소.

각 디바이스의 `~/.claude/`, `~/.codex/`에서 이 저장소를 향한 **심링크**로 설정을 공유한다.

## 동기화 대상

| 항목 | SSOT 경로 | 심링크 위치 |
|---|---|---|
| Claude 서브에이전트 | `claude/agents/` | `~/.claude/agents` |
| Claude 슬래시 커맨드 | `claude/commands/` | `~/.claude/commands` |
| Codex 룰 | `codex/rules/` | `~/.codex/rules` |
| Codex 스킬 (사용자 작성) | `codex/skills/<name>/` | `~/.codex/skills/<name>` |

## 동기화하지 **않는** 것

머신별 경로·시크릿·런타임 상태가 얽혀있어 의도적으로 제외:

- `~/.claude/settings.json`, `~/.claude/settings.local.json` — 도구가 자동 갱신, 머신별 권한 차이
- `~/.codex/config.toml` — `[projects.*]` 머신 고유 경로 + MCP 시크릿 박힐 가능성
- `~/.codex/mcp.json`, `~/.codex/auth.json` — 시크릿 / 인증
- 모든 런타임 상태 (sessions, history, cache, logs, sqlite, plugins, telemetry, ...)
- `~/.codex/skills/.system/` — Codex 내부

## 설치

```sh
git clone <repo-url> ~/Dev/repo/ahribori/agent-ssot
cd ~/Dev/repo/ahribori/agent-ssot
./install.sh
```

`install.sh`는:
1. 기존 `~/.claude/agents` 등 일반 디렉토리가 있으면 `~/.claude-backup-<timestamp>/`로 이동
2. SSOT를 가리키는 심링크를 생성
3. 이미 SSOT를 가리키는 심링크가 있으면 그대로 둠

## 제거

```sh
./uninstall.sh
```

SSOT를 가리키는 심링크만 제거한다. 백업 디렉토리(`~/.claude-backup-*`, `~/.codex-backup-*`)는 자동 복원하지 않으므로, 필요하면 직접 `mv` 한다.

## 새 항목 추가하기

### Claude 서브에이전트 / 슬래시 커맨드

`claude/agents/` 또는 `claude/commands/`에 `.md` 파일을 추가하면 즉시 반영된다 (디렉토리째 심링크되어 있음). 커밋 후 다른 디바이스에서 `git pull`만 하면 됨.

### Codex 스킬

스킬은 항목별 심링크이므로 새 스킬 추가 시 `install.sh`를 다시 실행해야 한다.

```sh
mkdir -p codex/skills/my-skill
# (스킬 파일 작성)
./install.sh
git add codex/skills/my-skill && git commit -m "..."
```

다른 디바이스에서는 `git pull && ./install.sh`.

## 새 디바이스 등록

```sh
git clone <repo-url> ~/Dev/repo/ahribori/agent-ssot
cd ~/Dev/repo/ahribori/agent-ssot
./install.sh
```

## 참고

`~/.codex/config.toml`에 평문 시크릿(GitLab PAT, Atlassian 토큰)이 박혀 있다면, SSOT 작업과 별개로 `~/.config/mcp/mcp.env`로 옮기고 `bash -lc "source ~/.config/mcp/mcp.env; exec ..."` 패턴으로 리팩터하는 것을 권장한다 (이미 `~/.codex/mcp.json`은 그 패턴).
