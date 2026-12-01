#!/usr/bin/env bash
#MISE description="Install the Codex disclosure and VS Code notification hooks"
#MISE raw=true

set -euo pipefail
umask 077

platform=$(uname -s)
case "$platform" in
  MINGW*|MSYS*|CYGWIN*)
    home_path=$(cygpath -m "$HOME")
    mise_command="& \"$home_path/AppData/Local/mise/mise.exe\" --cd \"$home_path\""
    ;;
  *)
    mise_command="\"$HOME/.local/bin/mise\" --cd \"$HOME\""
    ;;
esac

disclosure="$mise_command run --quiet --raw agent:disclosure codex"
# The VS Code extension sets this variable in its app-server environment.
# shellcheck disable=SC2016
notify='if [ "${CODEX_INTERNAL_ORIGINATOR_OVERRIDE:-}" = codex_vscode ]; then '"$mise_command"' run --quiet --raw agent:codex-notify; fi'

settings="$HOME/.codex/hooks.json"
mkdir -p "$HOME/.codex"
temp=$(mktemp "$settings.XXXXXX")
trap 'rm -f "$temp"' EXIT

# Read only the live file so hook groups installed by other tools keep their positions.
{
  if [[ -f $settings ]]; then cat "$settings"; else printf '{}\n'; fi
} | jq -e --arg platform "$platform" --arg disclosure "$disclosure" --arg notify "$notify" '
  def install($event; $group):
    if any(.hooks[$event][]?.hooks[]?; .command == $group.hooks[0].command) then .
    else .hooks[$event] += [$group]
    end;
  install("PostToolUse"; {
    matcher: "Bash",
    hooks: [{type: "command", command: $disclosure, timeout: 5}]
  }) |
  if $platform == "Darwin" then
    install("Stop"; {hooks: [{type: "command", command: $notify, async: true}]})
  else . end
' > "$temp"

if ! cmp -s "$settings" "$temp"; then
  mv "$temp" "$settings"
fi
