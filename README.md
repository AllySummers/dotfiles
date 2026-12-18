# dotfiles

> **Work in progress** — this repo is very much incomplete. Things may be missing, broken, or subject to change.

My personal dotfiles, managed with [mise](https://mise.jdx.dev) `[dotfiles]`.

## quick start

```sh
bash <(curl -fsSL https://raw.githubusercontent.com/AllySummers/dotfiles/main/setup.sh)
```

[setup.sh](setup.sh) targets macOS, Arch, Ubuntu and Debian. It installs
prerequisites and mise, clones this repo to `~/.dotfiles`, seeds the mise config
and runs `mise bootstrap --yes`. This can install packages, change the login
shell and apply macOS preferences. To try it in a disposable environment from
a checkout, run `mise run setup-vm arch` with Docker available.

Flags:

```
--repo <url>      Use a different dotfiles repo.
--branch <branch> Check out a specific branch.
```

Environment:

```
DOTFILES_SOURCE   If set to an existing directory, links it as the dotfiles
                  root instead of cloning --repo. Useful for testing local
                  uncommitted changes inside a VM or container.
```

## what's in here

- **zsh** — shell config, aliases, env vars, and options split across tidy files
- **mise** — tool versions for Node.js, Python, Go, Deno, and a bunch of CLI utilities
- **sheldon** — zsh plugin manager
- **atuin** — shell history
- **git** — base gitconfig with machine-local overrides via include
- **VS Code / VS Code Insiders** — shared JSONC settings and editor-specific keys, merged per platform
- **AI agents** — Atuin command history, notifications on macOS and optional shared instructions

## agent setup

Bootstrap installs Atuin recording hooks for Claude Code, Codex and Copilot.
The hooks record commands without enabling optional output or conversation
capture. On macOS, setup also adds completion notifications for Claude Code
and the Codex extension in VS Code.

```sh
mise run dotfiles:agent:hooks  # refresh recording hooks and notifications
mise run agent:atuin-setup:mcp # apply Atuin MCP registrations
mise run agent:atuin-setup     # both of the above
mise run dotfiles:apm:setup    # install and compile shared instructions
mise run dotfiles:agent:setup  # APM, hooks, Atuin MCP and Context7
```

Atuin MCP is configured for Codex, Claude Code and Copilot, plus Claude Desktop
on macOS and Windows. Context7 may open a browser for authentication. The
`--force` option on `dotfiles:agent:setup` forwards to APM setup, which replaces
the global Copilot and Codex `AGENTS.md` files. Restart agents after setup.
Review new Codex hooks in Settings → Hooks or with `/hooks`.

The [shared disclosure instruction](home/.apm/instructions/ai-disclosure.instructions.md)
uses a short footer for text posted on my behalf. It follows each project's
requirements when they differ. Graphify and Open Code Review are disabled in
the tool and skill lists.

**Upgrading an existing install** — Run `mise run dotfiles:agent:hooks` to
remove the previous disclosure and Cursor recording commands, then
`mise run dotfiles:apm:setup` to refresh instructions. Setup skips symlinked
hook files. Existing merged settings, such as Codex's preferred editor and
VS Code's old disclosure approval, may need clearing in the app.

## zsh completions

With mise 2026.12.9 or later, run this once after bootstrap and open a new terminal.

```sh
mise completion zsh --install
```

This installs completion for the `mise` command. [mise activation](https://mise.jdx.dev/dev-tools/packslip-resources.html#declared-completions)
loads tool completions on demand, including when you type `wt` directly. Use
the global `[completions]` table for commands missing from Packslip and the
mise registry.

If you want completion for a mise task that forwards arguments with
`delegate="wt"`, run `mise completion zsh --tool wt --install` once. This
makes a version-aware loader available on the exported `FPATH` to the
separate zsh process Usage starts for delegation.

The install hooks for Hyperfine, Killport and QSV put their zsh completions in
`$XDG_DATA_HOME/zsh/site-functions` on macOS and Linux. To populate them for
tools you already have, run `mise install hyperfine killport qsv` from your home
directory and open a new terminal. Hyperfine and Killport ship their scripts
with the binaries. For QSV, the hook supplies the installed version to a mise
task that fetches the script from the matching upstream tag.


## how it works

`mise bootstrap` does everything in order:

1. **`[bootstrap.packages]`** — installs apt/pacman/dnf packages (Linux) or brew formulae and casks (macOS)
2. **`[dotfiles]` apply** — creates symlinks and merges editor settings
3. **`[bootstrap.settings.macos.defaults]`** — writes macOS system preferences
4. **`[bootstrap.user]`** — sets the login shell to zsh
5. **`mise install [tools]`** — installs the configured tools from the global config
6. **`[tasks.bootstrap]`** — installs atuin agent hooks and applies custom app icons on macOS

## repo layout

```
home/.zshenv                          -> ~/.zshenv
home/.zprofile                        -> ~/.zprofile
home/.zshrc                           -> ~/.zshrc
home/.gitconfig                       -> ~/.gitconfig
home/.config/zsh/                     -> ~/.config/zsh/  (symlink-each; keeps untracked secrets.zsh / local.zsh)
home/.config/sheldon/plugins.toml     -> ~/.config/sheldon/plugins.toml
home/.config/atuin/config.toml        -> ~/.config/atuin/config.toml
home/.config/mise/config.toml         -> ~/.config/mise/config.toml  (self-managed symlink)
home/.config/mise/config.<os>.toml    -> ~/.config/mise/config.<os>.toml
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

`<editor>` is `Code` or `Code - Insiders`. Other platform-specific configuration lives in the matching `config.<os>.toml` file alongside the global `config.toml`.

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

The app tasks share a mise task template, use task-local vars, and skip missing
apps. The aggregate task selects them by the `app-icon` tag. `fileicon` is a
macOS-only mise tool, installed through its npm backend. Its verified upstream
package has a scoped allowance for mise's low-download check.

```sh
mise run dotfiles:icons        # apply all three, or reapply after an app update
mise run dotfiles:icons:kitty  # apply only Kitty
```

Individual VS Code tasks are `dotfiles:icons:vscode` and
`dotfiles:icons:vscode-insiders`.

Git stores the source `.icns` assets; the tasks apply macOS custom-icon metadata.
An app update may remove that metadata. After `dotfiles:icons` finishes,
`dotfiles:icons:refresh` clears your Dock icon cache and restarts the Dock once.
Individual app tasks do not refresh the Dock. You can also run the refresh task
directly. Reopen running apps if their icons remain stale.

The Kitty asset is also linked to `~/.config/kitty/kitty.app.icns` so Kitty can
apply it at startup.

On macOS, formulae and applications are declared under `[bootstrap.packages]` in `config.macos.toml`; there is no Brewfile. Preview changes with `mise bootstrap packages apply --dry-run`, then install missing packages with `mise bootstrap packages apply`. Existing Homebrew-installed casks remain Homebrew-owned, so use Homebrew or the app updater to maintain them.

## machine-local overrides (not tracked)

```
~/.config/zsh/secrets.zsh   # secrets, API keys
~/.config/zsh/local.zsh     # machine-specific aliases / PATH additions
~/.gitconfig.local          # per-machine git identity / signing key
```

## license

MIT — do whatever you want with it.

That said, if you do something cool with this stuff, I'd genuinely love to hear about it. No obligation, just share if you feel like it. :)
