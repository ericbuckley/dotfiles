# Dotfiles

This repository contains personal configuration files (dotfiles) for a macOS/Linux development environment. It manages configurations for shell, editors, terminals, and other tools using a custom installation script that handles symlinking and initialization.

## Project Structure

The repository is organized into "groups" (directories), each representing a tool or logical collection of configs.

*   **Group Directories:** (e.g., `zsh/`, `nvim/`, `tmux/`) contain the configuration files.
*   **Archive Directory:** `archive/` stores retired or unused configurations for reference. The installer skips everything inside it, including `init.script` files.
*   **File Mapping:** Files inside an active group are mapped relative to the user's home directory (`$HOME`).
    *   Example: `nvim/.config/nvim/init.lua` is symlinked to `~/.config/nvim/init.lua`.
*   **Initialization Scripts:** Files named `init.script` within a group are executed by the installer rather than symlinked.

## Installation

The installation process is automated via `install.sh`.

### Prerequisites

**Required to run the installer**

- Bash, Git, and `curl` on `PATH`. The installer downloads plugin managers from GitHub, so it also needs network access. It uses the system file utilities; GNU coreutils are not required.
- `mise` on `PATH` for a normal install on Linux. The Homebrew step is skipped on Linux, so install `mise` yourself or pass `--no-brew-mise` to skip runtime setup.

**On macOS:** Install the Xcode Command Line Tools (`xcode-select --install`) if needed. For the normal install, make sure Homebrew is on `PATH`. The installer uses [`homebrew/Brewfile`](homebrew/Brewfile) to install `mise` and the rest of the package list. The bundle still includes GNU coreutils for the Zsh setup, but you don't need to install them first. Sign in to the Mac App Store for the listed apps, or remove the `mas` entries from your copy of the Brewfile to skip them.

**Recommended for the configs you use**

| Setup | Programs |
| --- | --- |
| Shell | Zsh, Atuin for history, `eza` for directory listings, and `bat` for the pager. |
| Editors | A recent Neovim, `ripgrep` (`rg`) for search, and `make` plus a C compiler for Telescope's native sorter. Vim is optional for editing, but Git is configured to launch `vim` unless you override it. |
| Language tools | Install only the runtimes and tools you use: Go on `PATH` for Mason to install `gopls`, Python for the URL encode/decode aliases and Python development, a JDK for `jdtls`, and Node.js/npm for TypeScript tooling. |
| Tmux | A recent tmux, `fzf` for the session picker, and `lazygit` for the Git popup. |
| Git and signing | `git-delta` for the configured pager, Git LFS for LFS repositories, and GnuPG with Pinentry for signing. |
| Terminal and desktop | Ghostty with IosevkaTerm Nerd Font for the configured look, or macOS Terminal with the included profiles. Rift is optional for window tiling on macOS. |
| Other workflows | Pi and `rtk` for the coding agent, Docker with Compose or `kubectl` for their shell integrations, and the AWS CLI if you use the AWS profiles. |

### Run

To install or update the dotfiles:

```bash
./install.sh
```

To skip the Homebrew and mise initialization steps (while still running other init scripts and creating symlinks):

```bash
./install.sh --no-brew-mise
```

**Mechanism:**
1.  **Symlinking:** Iterates through all group directories. For each file (excluding `init.script` and paths listed in `.dotfilesignore`), it creates a symbolic link in `$HOME` pointing to the file in the repo. It prompts before replacing existing files.
2.  **Initialization:** Finds and executes active `init.script` files in the repository (e.g., installing zsh antidote, tmux tpm). Scripts inside `archive/` are not run.

### Dev container

See the [portable development environment plan](DEV-ENVIRONMENT-PLAN.md) for published images, shared project checkouts, and YubiKey-backed SSH signing.

Build and run the Ubuntu 26.10 image from the repo root:

```sh
docker build -t dotfiles-dev:local .devcontainer
docker run --rm -it --hostname dotfiles-dev dotfiles-dev:local
```

`--hostname` is optional. It sets the hostname inside the container instead of using Docker's generated ID.

To work on a host checkout, run `.devcontainer/dev "$HOME/repos/project"`. The launcher mounts just that project. Add `--with-agent --signing-key "$HOME/.ssh/id_ed25519_sk.pub"` before the project path to opt in to SSH forwarding and commit signing. See `.devcontainer/dev --help` for options.

The build clones `ericbuckley/dotfiles` from GitHub into `/home/buckley/.dotfiles` and runs `install.sh` as `buckley`. It skips Homebrew, installs the configured Go and Python versions with Mise, and caches the Zsh plugins. The container starts in Zsh without mounting the host checkout or running the installer again. The image also includes Neovim, Pi, `rtk`, and `uv`. Git LFS is not installed, so files tracked by LFS check out as pointers.

In the container, tmux uses popups for `Ctrl-a *` and `Ctrl-a Ctrl-g`. Press `y` in copy mode to copy to the host clipboard if your terminal supports and allows OSC 52. No X11 or Wayland clipboard tools are needed.

The build uses the remote `master` branch by default, not local edits. Set `--build-arg DOTFILES_REF=<branch-or-tag>` to use a different branch or tag. Use `--no-cache` when rebuilding to fetch the latest commit from the same branch.

## Key Configurations

### Neovim (`nvim/`)
*   **Config:** Lua-based configuration (`init.lua`).
*   **Plugin Manager:** `lazy.nvim` (Automatically bootstrapped).

### Zsh (`zsh/`)
*   **Plugin Manager:** `antidote` (installed via `init.script`).
*   **Prompt:** `pure`.
*   **Features:** `zsh-autosuggestions`, `zsh-syntax-highlighting`, `zsh-eza`, `atuin`.

### Tmux (`tmux/`)
*   **Config:** `.tmux.conf` (Prefix set to `Ctrl-a`).
*   **Plugin Manager:** TPM (Tmux Plugin Manager).
*   **Note:** After the first launch, open a new tmux session and install the TPM plugins using `<ctrl-a> I`.

### Window Management & Terminals
*   **Window Management:** `aerospace` (for macOS tiling).
*   **Ghostty:** `ghostty/` holds the active config.
*   **macOS Terminal:** `terminal/` holds Ghostty-style profiles for Spacedust and TokyoNight Night. Double-click a `.terminal` file to import it, then choose **Terminal → Settings → Profiles → Default** to use it for new windows. Switch profiles manually when changing between light and dark mode.

## Development Conventions

*   **Adding Configs:** Create a new directory for the tool (if it doesn't exist) and replicate the path structure relative to `$HOME`. Run `./install.sh` to link it.
*   **Retiring Configs:** Move unused groups into `archive/` to keep them in the repository without installing or running them. Move a group back out of `archive/` when you want the installer to manage it again.
*   **Ignoring Files:** Add repository-only files to `.dotfilesignore` when they should not be symlinked into `$HOME`.
*   **Scripts:** Use `init.script` for actions that require execution (installing binaries, downloading plugins) instead of just linking.
*   **Idempotency:** The `install.sh` script is designed to be run multiple times safely. It checks if links already exist and match.
