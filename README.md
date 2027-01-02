# dotfiles

> **Work in progress** — this repo is very much incomplete. Things may be missing, broken, or subject to change.

My personal dotfiles, managed with [mise](https://mise.jdx.dev) `[dotfiles]`.

## quick start

Run this in a terminal with `curl`. This setup requires mise 2027.1.1 or later.

```sh
curl -fsSL https://mise.run | sh -s -- bootstrap \
  --from AllySummers/dotfiles --from-dir "$HOME/.dotfiles" \
  --config-dir home/.config/mise --review
```

The installer passes the arguments to
[`mise bootstrap --from`](https://mise.jdx.dev/bootstrap/from-repository.html).
Bootstrap clones this repo to `~/.dotfiles` and links `~/.config/mise` to
`home/.config/mise` in the checkout. Review the source commit before loading its
config and review the planned changes before applying them. Bootstrap can
install packages, change the login shell and apply macOS preferences. To use a
branch, append `@<branch>` to `AllySummers/dotfiles`.

`--config-dir` needs `~/.config/mise` to be missing, empty or already that
link. On a machine set up before this layout, move the old directory away
first.

```sh
mise bootstrap --update   # pull ~/.dotfiles and bootstrap again
mise dotfiles apply       # reapply links and merges only
```

To try a fresh install of the pushed `main` branch in a throwaway container, run:

```sh
docker run --rm -it ubuntu:24.04 bash -o pipefail -c '
  apt-get update && apt-get install -y curl git sudo &&
  curl -fsSL https://mise.run | sh -s -- bootstrap \
    --from AllySummers/dotfiles@main --from-dir "$HOME/.dotfiles" \
    --config-dir home/.config/mise --yes &&
  exec bash
'
```

## what's in here

- **zsh** — shell config, aliases, env vars, and options split across tidy files
- **mise** — tool versions for Node.js, Python, Deno, and a bunch of CLI utilities
- **sheldon** — zsh plugin manager
- **atuin** — shell history
- **git** — shared settings managed by mise, with machine-local overrides via include
- **VS Code / VS Code Insiders** — shared JSONC settings and editor-specific keys, merged per platform
- **AI agents** — Atuin command history, notifications on macOS, shared skills and instructions

## agent setup

Bootstrap installs Atuin recording hooks for Claude Code, Codex and Copilot.
The hooks record the commands agents run. The shared Atuin config also saves
command output and agent conversations. Output stays on the machine;
conversations sync only after `atuin login`. On macOS, setup also adds a
completion notification for the Codex extension in VS Code.

```sh
mise run agent:setup  # skills, shared instructions, hooks, Atuin MCP and mod, Context7
mise run agent:hooks  # only the recording hooks and the Codex notification
```

Atuin MCP is configured for Codex, Claude Code and Copilot. Context7 may open a
browser for authentication. Restart agents after setup, and rerun `agent:setup`
after upgrading Atuin to update its mod.
Review new Codex hooks in Settings → Hooks or with `/hooks`.

[Shared skills](agents/skills) are linked into `~/.agents/skills` and
`~/.claude/skills` by `mise install`, so edits apply at once. To add one, create
its directory and add it to `[skills]` in `home/.config/mise/conf.d/agents.toml`. Skills that
come with installed tools, such as hk and worktrunk, are linked too.

The [shared disclosure instruction](agents/ai-disclosure.md)
uses a short footer for text posted on my behalf. It follows each project's
requirements when they differ.

The macOS notification setup skips a symlinked hooks file.

## zsh completions

Open a new terminal after bootstrap. With experimental features enabled in
the global config, `mise activate zsh` registers completion for `mise` itself
and [loads tool completions on demand](https://mise.jdx.dev/dev-tools/packslip-resources.html#declared-completions),
including when you type `wt` directly. Use the global `[completions]` table
for commands missing from Packslip and the mise registry.

If you want completion for a mise task that forwards arguments with
`delegate="wt"`, run `mise completion zsh --tool wt --install` once. This
makes a version-aware loader available on the exported `FPATH` to the
separate zsh process Usage starts for delegation.

## how it works

`mise bootstrap` does everything in order:

1. **`[bootstrap.packages]`** — installs apt/pacman/dnf packages (Linux) or brew formulae and casks (macOS)
2. **`[dotfiles]` apply** — creates symlinks and merges editor settings
3. **`[bootstrap.settings]`** — writes Git settings and macOS system preferences
4. **`[bootstrap.user]`** — sets the login shell to zsh
5. **`mise install [tools]`** — installs the configured tools from the global config and links agent skills
6. **`[tasks.bootstrap]`** — installs atuin agent hooks and applies custom app icons on macOS

## repo layout

```
home/.zshenv                          -> ~/.zshenv
home/.zprofile                        -> ~/.zprofile
home/.zshrc                           -> ~/.zshrc
home/.config/zsh/                     -> ~/.config/zsh/  (symlink-each; keeps untracked secrets.zsh / local.zsh)
home/.config/sheldon/plugins.toml     -> ~/.config/sheldon/plugins.toml
home/.config/atuin/config.toml        -> ~/.config/atuin/config.toml
home/.config/mise/                    <- ~/.config/mise  (one directory link, made by bootstrap)
agents/skills/<name>/                 -> ~/.agents/skills/<name>, ~/.claude/skills/<name>
agents/copilot/                       -> ~/.copilot/agents/  (symlink-each)
agents/ai-disclosure.md               -> ~/.claude/rules/, a block in ~/.codex/AGENTS.md
agents/ai-disclosure.instructions.md.tera (wraps the same text for ~/.copilot/instructions/)
templates/editors/settings.jsonc (shared editor settings and portable mise path)
templates/editors/vscode.json         (VS Code / Insiders update mode and theme)
home/.vscode/extensions/cursor-dotfiles/ -> ~/.vscode/extensions/cursor-dotfiles
                                       -> ~/.vscode-insiders/extensions/cursor-dotfiles
```

Editor settings use mise JSONC merges (`merge = true`, `format = "jsonc"`). `templates/editors/settings.jsonc` holds shared settings and renders the platform-specific `mise.binPath`; `vscode.json` holds VS Code overrides, including `update.mode` and `workbench.colorTheme`. VS Code stable and Insiders use the same overrides. Comments and keys outside these sources stay in each editor's file. Managed keys are restored on apply; removing a key from a source leaves its existing value in the editor's file.

[VS Code approvals](https://code.visualstudio.com/docs/agents/run/approvals): [the VS Code template](templates/editors/vscode.json) guides Copilot's **Assisted** reviewer and adds terminal and documentation URL rules alongside VS Code's defaults. To persist a grant for one MCP tool, use **Chat: Manage Tool Approval** and select the individual tool, not its server. `chat.tools.eligibleForAutoApproval` controls eligibility; it does not grant approval. These settings do not change Codex or Claude's permission modes.

Editor merge entries live in `home/.config/mise/config.<os>.toml`, loaded through `auto_env`:

| Platform | Settings directory (`<editor>/User/settings.json`) |
|----------|--------------------------------------------------|
| Linux    | `~/.config/<editor>/User/settings.json` |
| macOS    | `~/Library/Application Support/<editor>/User/settings.json` |
| Windows  | `~/AppData/Roaming/<editor>/User/settings.json` |

`<editor>` is `Code` or `Code - Insiders`. The global mise config keeps each topic in `conf.d/` (`tools.toml`, `dotfiles.toml`, `agents.toml`, `bootstrap.toml`, `git.toml`) and its tasks in `tasks/`. The matching `config.<os>.toml` holds only what `os = [...]` can't express, such as these settings files.

Preview or apply only the editor settings on macOS:

```sh
mise dotfiles diff "$HOME/Library/Application Support/"{Code,"Code - Insiders"}/User/settings.json
mise dotfiles apply "$HOME/Library/Application Support/"{Code,"Code - Insiders"}/User/settings.json
```

The local **Cursor (Dotfiles)** theme is a standalone extension in
`home/.vscode/extensions/cursor-dotfiles/`. It contains only a manifest and the
combined theme JSON. Syntax rules and the default code-text colour come from
`cursor-theme.json`; all other colours, including the editor background, come
from `vscode-2026-theme.json`. The combined file is self-contained and does not
depend on either temporary source file. Mise links the directory into both VS
Code extension folders; the shared VS Code / Insiders overrides select it
automatically.

Install or update just the theme links:

```sh
mise dotfiles apply "$HOME/.vscode/extensions/cursor-dotfiles" "$HOME/.vscode-insiders/extensions/cursor-dotfiles"
```

Apply the editor settings as shown above on macOS (use the paths in the table on
other platforms), or select **Cursor (Dotfiles)** with **Preferences: Color
Theme**. Run **Developer: Reload Window** after installing or editing the theme;
restart VS Code if the new extension is not discovered. No build or Marketplace
installation is needed.

On macOS, bootstrap applies custom icons to apps in `/Applications`:

- [VS Code and Insiders](assets/vscode-icons/README.md): dark blue and green icons
  from [dhanishgajjar/vscode-icons](https://github.com/dhanishgajjar/vscode-icons).
- [Kitty](assets/kitty-icon/README.md): Outrun (Neue) from
  [k0nserv/kitty-icon](https://github.com/k0nserv/kitty-icon).

One task applies all three and skips apps that are not installed. `fileicon` is
a macOS-only mise tool, installed through its npm backend. Its verified upstream
package has a scoped allowance for mise's low-download check.

```sh
mise run icons           # apply the icons if an app or icon changed since the last run
mise run icons --force   # apply them anyway
```

Git stores the source `.icns` assets; the task applies macOS custom-icon
metadata. An app update may remove that metadata. The task then clears your Dock
icon cache and restarts the Dock. Reopen running apps if their icons remain
stale.

The Kitty asset is also linked to `~/.config/kitty/kitty.app.icns` so Kitty can
apply it at startup.

On macOS, formulae and applications are declared under `[bootstrap.packages]` in `conf.d/bootstrap.toml`, each with `os = "macos"`; there is no Brewfile. Preview changes with `mise bootstrap packages apply --dry-run`, then install missing packages with `mise bootstrap packages apply`. Existing Homebrew-installed casks remain Homebrew-owned, so use Homebrew or the app updater to maintain them.

## machine-local overrides (not tracked)

```
~/.config/zsh/secrets.zsh   # secrets, API keys
~/.config/zsh/local.zsh     # machine-specific aliases / PATH additions
~/.gitconfig.local          # per-machine git identity, signing key / credential helpers
```

## license

MIT — do whatever you want with it.

That said, if you do something cool with this stuff, I'd genuinely love to hear about it. No obligation, just share if you feel like it. :)
