#!/usr/bin/env bash
#MISE description="Notify when a Codex turn finishes in VS Code"
#MISE raw=true
#MISE quiet=true

set -euo pipefail

case "${__CFBundleIdentifier:-}" in
  com.microsoft.VSCode) scheme=vscode ;;
  com.microsoft.VSCodeInsiders) scheme=vscode-insiders ;;
  *) exit 0 ;;
esac

event=$(jq -c 'select(.hook_event_name == "Stop")')
session_id=$(jq -r '.session_id // empty' <<<"$event")
[[ $session_id =~ ^[a-zA-Z0-9_-]+$ ]] || exit 0

workspace=$(jq -r '.cwd // "/" | split("/") | map(select(length > 0)) | last // "VS Code"' <<<"$event")
message=$(jq -r '
  (.last_assistant_message // ""
    | gsub("[[:space:][:cntrl:]]+"; " ")
    | gsub("\\*\\*(?<label>[^*]+)\\*\\*"; "\(.label)")
    | gsub("\\[(?<label>[^\\]]+)\\]\\([^) ]+\\)"; "\(.label)")
    | ltrimstr(" ") | rtrimstr(" ")
    | select(length > 0)) // "Codex finished a turn"
  | if length > 100 then .[:100] + "…" else . end
' <<<"$event")

printf '%s' "$message" | terminal-notifier \
  -title "Codex · $workspace" \
  -group "codex-vscode-$session_id" \
  -open "$scheme://openai.chatgpt/local/$session_id"
