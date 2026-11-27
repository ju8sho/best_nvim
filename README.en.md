# Neovim (LazyVim) — for Fedora and Ubuntu

> Language: [O'zbekcha](README.md) · **English**

This repository holds a personal LazyVim configuration that lives in `~/.config/nvim`.
It has two main goals:

1. Your chosen **theme family** and **mode** (`system | dark | light`) are remembered on every machine.
2. The same setup works on **Fedora** and **Ubuntu/Debian**; the OS difference is limited to package names.

---

## 1. Quick start

```bash
git clone git@github.com:ju8sho/best_nvim.git ~/.config/nvim
cd ~/.config/nvim
./scripts/setup.sh --check   # optional: checks only, changes nothing
./scripts/setup.sh           # packages, font, state and plugins
nvim
```

If SSH is not configured on this machine, use HTTPS for the first command:

```bash
git clone https://github.com/ju8sho/best_nvim.git ~/.config/nvim
```

The following sections explain why each step exists.

---

## 2. What this repository does

| Feature | Explanation |
|---|---|
| **Theme choice persists** | The family you pick with `<leader>uC` is written to `~/.local/state/nvim/colorscheme`. It is restored on the next Neovim launch. |
| **`system` mode** | When the desktop switches dark/light (Noctalia, GNOME, other freedesktop portals), Neovim colors update **live**. |
| **`jb` theme** | Tuned to look like RustRover / IntelliJ New UI: Rust syntax, inlay hints, terminal colors, tab close buttons. |
| **IntelliJ-style layout** | Breadcrumbs sit **above** the code (winbar), tabs are square, the gutter is stable, the right margin appears only for Rust/Lua, and the statusline shows a `jb · system` indicator. |
| **Rust tooling** | `rustaceanvim` (rust-analyzer), LSPs via Mason, optional RustOwl (only when `cargo` exists). |
| **Per-machine state** | The state file is not in git — Ubuntu and Fedora never overwrite each other's theme choice. |

> Note: `system` is the correct mode name now. Old configs using `auto` are still read, but treated as `system`.

---

## 3. Requirements

| Item | Fedora | Ubuntu / Debian | Why |
|---|---|---|---|
| Neovim ≥ **0.11** | `dnf install neovim` | The script downloads the official tarball | LazyVim's minimum version |
| `git`, `curl`, `unzip`, `tar` | present | present | fetch lazy.nvim and plugins |
| `ripgrep` | `ripgrep` | `ripgrep` | fast text search |
| `gcc`, `make`, `python3`, `nodejs`, `npm` | `gcc gcc-c++ make python3 nodejs npm` | `build-essential python3 nodejs npm` | Treesitter parsers and Mason LSPs |
| `gdbus`, `gsettings` | `glib2` | `libglib2.0-bin` | watch the system dark/light mode |
| Nerd Font | installed by the script | installed by the script | the `󰅖` close icon on tabs |
| `cargo` (optional) | `rustup` | `rustup` | RustOwl is enabled only then |

`scripts/setup.sh` installs all of these. The table only explains why they are needed.

---

## 4. Installation — step by step

### 4.1. Prepare the folder

Neovim expects the configuration at **exactly** `~/.config/nvim`. If an old folder is already there, back it up first (do not delete it):

```bash
mv ~/.config/nvim ~/.config/nvim.backup.$(date +%F)
```

### 4.2. Clone the repository

```bash
git clone git@github.com:ju8sho/best_nvim.git ~/.config/nvim
```

Or HTTPS (when SSH is not configured):

```bash
git clone https://github.com/ju8sho/best_nvim.git ~/.config/nvim
```

### 4.3. Check first (optional, safe)

```bash
cd ~/.config/nvim
./scripts/setup.sh --check
```

This mode **changes nothing**: it only reports the OS, Neovim version, font, state file and tool availability. You can see what is missing before installing anything.

### 4.4. Full setup

```bash
./scripts/setup.sh
```

In order, the script does this:

1. **Detects the OS** — from `/etc/os-release`: `dnf` on Fedora/RHEL, `apt` on Ubuntu/Debian. Config files are identical on both.
2. **Installs packages** — the list from the table above. It may ask for your `sudo` password; that is normal.
3. **Checks Neovim** — if older than 0.11, it installs the official release into `~/.local/lib/nvim-official` and uses `~/.local/bin/nvim`. The system Neovim is not removed.
4. **Installs the Nerd Font** — JetBrainsMono Nerd Font goes to `~/.local/share/fonts` and `fc-cache` is refreshed.
5. **Protects the state file** — if it exists, **nothing is written**; it only creates `jb\nsystem\n` when missing. Your theme choice is never overwritten.
6. **Creates a symlink if needed** — when the repo was cloned elsewhere, `~/.config/nvim` points to it. If the path is taken, it reports the conflict and replaces nothing.
7. **Installs plugins** — `nvim --headless -c 'Lazy! sync' -c 'qa!'`.

It ends with `Tayyor! Neovimni oching: nvim` ("Ready! Open Neovim: nvim").

### 4.5. Select the terminal font

The script installs the font **files**, but your terminal decides which font to use. In Kitty, Ghostty, Foot or another terminal, select:

```
JetBrainsMono Nerd Font
```

Verify with:

```bash
fc-list | grep -i 'JetBrainsMono Nerd Font'
```

Without it, the tab close icon `󰅖` appears as a square. That is a font issue, not a theme bug.

### 4.6. First launch

```bash
nvim
```

Inside Neovim, check:

| Command | Expected result |
|---|---|
| `:lua print(vim.version())` | At least `0.11.0` recommended |
| `:Lazy` | Plugin list without errors |
| `:lua print(vim.g.colors_name)` | `jb` or your chosen theme |
| `<leader>uC` | Theme picker opens |

---

## 5. Theme control

| Key / command | Effect |
|---|---|
| `<leader>uC` | Theme picker. Hovering applies colors **immediately**; `Esc` cancels, `Enter` saves. |
| `:ThemeSystem` | Bind the theme family to the system mode (in sync with Noctalia/GNOME). |
| `:ThemeDark` | Lock dark mode — desktop changes are ignored. |
| `:ThemeLight` | Lock light mode. |
| `:colorscheme catppuccin-mocha` | Pick an exact variant and save it. |

### 5.1. The state file

File: `~/.local/state/nvim/colorscheme` (or `$XDG_STATE_HOME/nvim/colorscheme` when set).

Example:

```
jb
system
```

| Line | Meaning |
|---|---|
| 1 | Theme family: `jb`, `catppuccin`, `tokyonight`, `kanagawa`, `nightfox`, `rose-pine`, `gruvbox`, `vscode` |
| 2 | Mode: `system`, `dark` or `light` |
| 3 | Exact variant — only written for a manual choice (e.g. `catppuccin-mocha`) |

Old single-line files are still read: `auto` is treated as `system`.

This file is **not in git**: cloning does not erase it, and the setup script never overwrites an existing one.

### 5.2. How `system` mode works

1. On startup, Neovim attaches to the freedesktop portal with `gdbus monitor`.
2. When Noctalia or GNOME changes the theme, the portal emits a signal:
   - `uint32 1` = **dark**
   - `uint32 2` = **light**
3. Neovim reapplies colors within 100 ms.
4. If `gdbus monitor` fails, the portal is polled every 5 seconds (fallback).
5. If nothing is available, **dark** is assumed.

---

## 6. Updating

```bash
cd ~/.config/nvim
git pull
nvim --headless -c 'Lazy! update' -c 'qa!'
```

`lazy-lock.json` is committed so plugin versions stay in sync between machines.

---

## 7. Troubleshooting

### The theme does not follow the system

```bash
gdbus call --session \
  --dest org.freedesktop.portal.Desktop \
  --object-path /org/freedesktop/portal/desktop \
  --method org.freedesktop.portal.Settings.Read \
  org.freedesktop.appearance color-scheme
```

The result should be `uint32 1` or `uint32 2`. If the command is missing, install `glib2` / `libglib2.0-bin`, or rerun `./scripts/setup.sh`.

### Icons appear as squares

The Nerd Font is missing or not selected in the terminal. See 4.5.

### RustOwl does not load

Without `cargo`, the plugin is **intentionally disabled** — this is not an error. Install Rust from [rustup.rs](https://rustup.rs/) and restart Neovim.

### Neovim is too old

`nvim --version` must be at least `0.11.0`. `./scripts/setup.sh` installs the official version automatically.

### `Permission denied (publickey)` on push

Two common causes:

1. **The key is passphrase-protected and no agent is running.** In your own terminal:
   ```bash
   mkdir -p ~/.ssh/agent
   eval "$(ssh-agent -a ~/.ssh/agent/sock -s)"
   ssh-add ~/.ssh/id_ed25519      # asks for your passphrase here
   ssh -T git@github.com
   ```
   `Hi ju8sho! You've successfully authenticated, but GitHub does not provide shell access.` is **success**, not an error. Then:
   ```bash
   SSH_AUTH_SOCK=$HOME/.ssh/agent/sock git -C ~/.config/nvim push
   ```
2. **The public key is not on GitHub.** Add the output of `cat ~/.ssh/id_ed25519.pub` at *Settings → SSH and GPG keys → New SSH key*.

**A GPG key is not needed for push.** GitHub calls the section "SSH and GPG keys", but GPG only signs commits; a normal `git push` uses the SSH key.

---

## 8. File layout

```
~/.config/nvim/
├── init.lua                  # Entry point: theme.setup() + lazy.nvim
├── lazyvim.json              # Enabled LazyVim extras (Rust, DAP, JSON, ...)
├── lazy-lock.json            # Plugin versions (lockfile)
├── lua/
│   ├── config/
│   │   ├── theme.lua         # Theme state, system watcher, picker, jb colors
│   │   ├── keymaps.lua       # <leader>uC and theme commands
│   │   ├── winbar.lua        # Top breadcrumbs (navic)
│   │   ├── autocmds.lua      # Per-filetype right margin
│   │   ├── lazy.lua          # lazy.nvim bootstrap
│   │   ├── options.lua       # Neovim options
│   │   └── terminal.lua      # Terminal window and colors
│   └── plugins/
│       ├── colorscheme.lua   # Theme plugins
│       ├── ui.lua            # Bufferline: tab close buttons
│       ├── rust.lua          # rustaceanvim / rust-analyzer
│       └── rustowl.lua       # Optional RustOwl (only with cargo)
├── after/ftplugin/rust.lua   # Extra Rust file settings
└── scripts/setup.sh          # Fedora/Ubuntu automatic setup
```

---

## 9. Privacy

- There are **no tokens, passwords or private keys** in this repository.
- The state file (theme choice) is not tracked by git.
- `.agent/` is in `.gitignore` — local agent notes never reach GitHub.
- The script downloads only from official sources (GitHub releases, distro repositories).
- Never put your SSH passphrase anywhere, including this README.

---

**Summary:** clone → `./scripts/setup.sh` → select the Nerd Font in your terminal → `nvim`. The theme now persists on both operating systems and follows the desktop in `system` mode.
