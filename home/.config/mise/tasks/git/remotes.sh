#!/usr/bin/env bash
#MISE description="Convert GitHub remotes to SSH or HTTPS"
#USAGE flag "--ssh" help="Convert remotes to git@github.com SSH URLs"
#USAGE flag "--https" help="Convert remotes to https://github.com URLs"
#USAGE flag "-n --dry-run" help="Show changes without applying them"
#USAGE arg "[directory]" help="Repository directory; defaults to the invocation directory"

set -euo pipefail

ssh_requested="${usage_ssh:-false}"
https_requested="${usage_https:-false}"
dry_run="${usage_dry_run:-false}"

if [ "$ssh_requested" = "$https_requested" ]; then
  echo "Specify exactly one of --ssh or --https" >&2
  exit 2
fi

if [ "$ssh_requested" = "true" ]; then
  protocol="ssh"
else
  protocol="https"
fi

invocation_directory="${MISE_ORIGINAL_CWD:-$PWD}"
repository_directory="${usage_directory:-$invocation_directory}"

# Interpret relative paths relative to where mise was invoked.
case "$repository_directory" in
  /*) ;;
  *) repository_directory="$invocation_directory/$repository_directory" ;;
esac

repository_root="$(
  git -C "$repository_directory" rev-parse --show-toplevel 2>/dev/null
)" || {
  echo "Not a Git repository: $repository_directory" >&2
  exit 1
}

convert_url() {
  url="$1"

  case "$protocol:$url" in
    ssh:https://github.com/*)
      printf 'git@github.com:%s\n' "${url#https://github.com/}"
      ;;
    ssh:git@github.com:* | ssh:ssh://git@github.com/*)
      printf '%s\n' "$url"
      ;;
    https:git@github.com:*)
      printf 'https://github.com/%s\n' "${url#git@github.com:}"
      ;;
    https:ssh://git@github.com/*)
      printf 'https://github.com/%s\n' "${url#ssh://git@github.com/}"
      ;;
    https:https://github.com/*)
      printf '%s\n' "$url"
      ;;
    *)
      return 1
      ;;
  esac
}

echo "Repository: $repository_root"
echo "Protocol:   $protocol"

while IFS= read -r remote; do
  fetch_url="$(git -C "$repository_root" remote get-url "$remote")"

  if converted_fetch_url="$(convert_url "$fetch_url")"; then
    if [ "$converted_fetch_url" = "$fetch_url" ]; then
      echo "$remote: already $protocol ($fetch_url)"
    elif [ "$dry_run" = "true" ]; then
      echo "$remote: $fetch_url -> $converted_fetch_url"
    else
      git -C "$repository_root" remote set-url \
        "$remote" "$converted_fetch_url"
      echo "$remote: $fetch_url -> $converted_fetch_url"
    fi
  else
    echo "$remote: skipped unsupported URL ($fetch_url)" >&2
  fi

  # Convert a separately configured push URL, if one exists.
  push_url="$(
    git -C "$repository_root" config --local \
      --get "remote.$remote.pushurl" 2>/dev/null || true
  )"

  if [ -n "$push_url" ]; then
    if converted_push_url="$(convert_url "$push_url")"; then
      if [ "$converted_push_url" != "$push_url" ]; then
        if [ "$dry_run" = "true" ]; then
          echo "$remote push: $push_url -> $converted_push_url"
        else
          git -C "$repository_root" remote set-url \
            --push "$remote" "$converted_push_url"
          echo "$remote push: $push_url -> $converted_push_url"
        fi
      fi
    else
      echo "$remote push: skipped unsupported URL ($push_url)" >&2
    fi
  fi
done < <(git -C "$repository_root" remote)

if [ "$dry_run" != "true" ]; then
  echo
  git -C "$repository_root" remote -v
fi
