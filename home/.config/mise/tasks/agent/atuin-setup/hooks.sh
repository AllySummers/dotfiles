#!/usr/bin/env bash
#MISE description="Install Atuin recording hooks and the Codex notification on macOS"
#MISE raw=true

set -euo pipefail
umask 077

mise dotfiles apply \
  "$HOME/.config/mise/tasks/agent" \
  "$HOME/.codex/config.toml" \
  "$HOME/.claude/settings.json"

atuin setup --only --no-import --agent-history --agents claude-code,codex,copilot

# The Codex completion notification uses terminal-notifier, a macOS application.
[[ $(uname -s) == Darwin ]] || exit 0

add_notification() (
  local settings=$1 notify=$2 temp
  if [[ -L $settings ]]; then
    echo "Leaving symlinked hooks untouched: $settings" >&2
    return 0
  fi

  mkdir -p "$(dirname "$settings")"
  temp=$(mktemp "$settings.XXXXXX")
  trap 'rm -f "$temp"' EXIT
  {
    if [[ -f $settings ]]; then cat "$settings"; else printf '{}\n'; fi
  } | jq -e --arg notify "$notify" '
    if any(.hooks.Stop[]?.hooks[]?; .command == $notify) then .
    else .hooks.Stop += [{hooks: [{type: "command", command: $notify, async: true}]}]
    end
  ' > "$temp"

  if ! cmp -s "$settings" "$temp"; then
    mv "$temp" "$settings"
  fi
)

mise_command="\"$(command -v mise)\" --cd \"$HOME\""
# The VS Code extension sets this variable in its app-server environment.
# shellcheck disable=SC2016
codex_notify='if [ "${CODEX_INTERNAL_ORIGINATOR_OVERRIDE:-}" = codex_vscode ]; then '"$mise_command"' run --quiet --raw agent:codex-notify; fi'

add_notification "$HOME/.codex/hooks.json" "$codex_notify"
