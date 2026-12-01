#!/usr/bin/env bash
#MISE description="Notify when a local Claude Desktop Code turn finishes"
#MISE raw=true
#MISE quiet=true

set -euo pipefail

event=$(jq -c '{session_id, transcript_path, last_assistant_message}')
cli_id=$(jq -er '.session_id | strings | select(length > 0)' <<<"$event") || exit 0
sessions="$HOME/Library/Application Support/Claude/claude-code-sessions"
shopt -s nullglob
records=("$sessions"/*/*/local_*.json)
((${#records[@]})) || exit 0

# The hook gets a CLI ID. The click target and post-turn summary live in Desktop's record.
record=$(jq -r --arg id "$cli_id" 'select(.cliSessionId == $id) | input_filename' "${records[@]}")
[[ -f $record ]] || exit 0
desktop_id=$(jq -r '.sessionId' "$record")
[[ $desktop_id =~ ^local_[a-zA-Z0-9-]+$ ]] || exit 0

# Desktop can still have the previous turn's summary when Stop fires. Identify
# the reply from the transcript before trusting a summary tagged with its UUID.
transcript=$(jq -r '.transcript_path // empty' <<<"$event")
reply_id=""
if [[ -f $transcript ]]; then
  reply_id=$(
    { printf '%s\n' "$event"; tail -n 64 "$transcript"; } |
      jq -Rnr '
        (input | fromjson) as $hook |
        reduce (inputs | fromjson? | select(.sessionId == $hook.session_id and .isSidechain != true)
          | select(.type == "assistant" or .type == "user")) as $row (null; $row) |
        select(.type == "assistant" and ($hook.last_assistant_message | type == "string" and length > 0)) |
        select(any(.message.content[]?; .type == "text" and .text == $hook.last_assistant_message)) |
        .uuid // empty'
  )
fi

# Give Desktop the same short window it uses to receive the post-turn summary.
for delay in 0 1 1 1 1 1; do
  if ((delay)); then sleep "$delay"; fi
  banner=$(jq -c --arg reply "$reply_id" '
    def clean: strings | gsub("[[:space:][:cntrl:]]+"; " ") | ltrimstr(" ") | rtrimstr(" ") | select(length > 0);
    def preview: if length > 100 then .[:100] + "…" else . end;
    def body: clean
      | gsub("\\*\\*(?<label>[^*]+)\\*\\*"; "\(.label)")
      | gsub("\\[(?<label>[^\\]]+)\\]\\([^) ]+\\)"; "\(.label)");
    ((.postTurnSummary | select($reply != "" and .summarizes_uuid == $reply)) // {}) as $summary |
    (["need_input", "blocked", "failed"] | index($summary.status_category) != null) as $needs_input |
    {ready: ($summary != {}),
     title: ((.title | clean | preview) // "Claude Code"),
     message: ((if $needs_input then ($summary.needs_action | body) else empty end)
       // ($summary.status_detail | body)
       // (if $needs_input then "Claude is waiting for your input" else "Claude finished a task" end)
       | preview)}' "$record")
  if [[ -z $reply_id ]] || jq -e '.ready' <<<"$banner" >/dev/null; then break; fi
done

title=$(jq -r '.title' <<<"$banner")
message=$(jq -r '.message' <<<"$banner")
sender="$HOME/Applications/Claude Code Notifier.app/Contents/MacOS/terminal-notifier"
exec "$sender" -title "$title" -message "$message" -open "claude://code/continue?session=$desktop_id" </dev/null
