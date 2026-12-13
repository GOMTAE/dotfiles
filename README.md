# dotfiles

This is my personal fork of [Kunchen's dotfiles](https://github.com/kunchenguid/dotfiles).
The original walkthrough is available at https://youtu.be/5N-okeDdIuI.

My personal Mac setup, managed with nix-darwin and home-manager.
One repo, one command, and a fresh Mac ends up configured the same way every time.

## Contributing / Using This Repo

These are my personal dotfiles, adapted from Kunchen's setup and shared publicly
so people can read them, learn from them, and fork them freely.

## What you get

Running the switch builds:

- System settings (dark mode, key repeat, dock, Finder, trackpad)
- Homebrew apps (casks and CLI tools)
- Nix user packages (ripgrep, fd, fzf, jq, lazygit, Neovim, uv, Hack Nerd Font)
- Shell (zsh, aliases, starship prompt)
- Editor (Neovim config with the rose-pine moon theme)
- Terminal (WezTerm config with the rose-pine moon theme)
- Agent configs (Claude, Codex, Copilot, and opencode share one `AGENTS.md`)

## Prerequisites

- Apple Silicon Mac, by default.
- Intel Mac: change one line.
  In `configuration.nix`, set `nixpkgs.hostPlatform = "x86_64-darwin";` (the comment right there tells you the same thing).

## Fresh-machine setup

On a brand new Mac, from a bare clone of this repo:

```sh
git clone https://github.com/GOMTAE/dotfiles.git
cd dotfiles
```

Before you run it: review "Make it yours" below.
Change the host label or CPU architecture if needed, and read the Homebrew cleanup warning.
`bootstrap.sh` applies the config to your machine, so do this first.

```sh
./bootstrap.sh
```

`bootstrap.sh` does four things, in order:

1. Installs Determinate Nix, if it isn't already installed.
2. Symlinks this repo to `~/.dotfiles`.
   This has to happen before the first build, because `home/common.nix` points at config files through `~/.dotfiles`.
3. Checks the `user` configured in `flake.nix` against your actual macOS username, and offers to fix it for you if they differ.
4. Runs the first `darwin-rebuild switch`.
   It fetches the `darwin-rebuild` tool from the nix-darwin 26.05 release branch, then applies this repo's locked flake config.

If Homebrew already exists, `nix-homebrew.autoMigrate = true` lets nix-homebrew
take ownership of that installation while keeping its installed packages. The
declared Homebrew cleanup policy is applied afterward.

If Home Manager encounters an existing file it needs to manage, it preserves
the original beside it with a `.pre-nix` suffix during the first activation.

After that, `darwin-rebuild` exists and you're on the normal workflow below.

### Validate without applying

Once Nix is installed (`bootstrap.sh` step 1 handles that), you can check that the config builds without touching your system - handy when you have edited something:

```sh
nix flake check --no-build
nix build .#darwinConfigurations.mac.system --dry-run
```

If you renamed the host label in "Make it yours", substitute your label for `mac` in these commands.

## Daily use

Edit the config files in place, then apply:

```sh
./rebuild.sh
```

That's it.
No separate build-and-copy step.

## Make it yours

This repo is mine.
If you clone it, review these before you run `bootstrap.sh`:

- **Username**: this fork uses `user = "tae"` in `flake.nix`. Run `./bootstrap.sh` to have it detect and offer to fix a different macOS username, or edit that line yourself.
  Everything else (`configuration.nix`, `home/*.nix`, home directory paths) is threaded from that one variable.
- **Host label** `"mac"`, in three places: `flake.nix` (the `darwinConfigurations."mac"` name), `rebuild.sh` (the `#mac` at the end of the flake reference), and `bootstrap.sh`'s first-switch command (also `#mac`).
  All three have to match.
- **CPU architecture**, `hostPlatform` in `configuration.nix` (see Prerequisites above).

**Git identity:** `home/common.nix` sets my personal identity by default and switches to
my work identity for repositories anywhere under `~/dev/work/`.
Repositories under `~/dev/personal/` use the personal default.
Replace both identities before using this configuration as your own:

```nix
programs.git = {
  enable = true;
  settings.user = {
    name = "Personal Name";
    email = "personal@example.com";
  };
  includes = [{
    condition = "gitdir:~/dev/work/";
    contents.user = {
      name = "Work Name";
      email = "work@example.com";
    };
  }];
};
```

**Homebrew cleanup warning:** `configuration.nix` sets `homebrew.onActivation.cleanup = "zap"`.
That means every time you switch, Homebrew removes any package or cask on your machine that isn't listed in the `brews` and `casks` arrays in `configuration.nix`.
If you already have Homebrew stuff installed that isn't in that list, the first switch will uninstall it.
Read through `brews` and `casks` before you run `bootstrap.sh` or `rebuild.sh` for the first time, and add anything you want to keep.

**About `herdr`:** it's in the `brews` list.
It's a real public Homebrew formula (`brew info herdr` finds it in homebrew-core, no tap needed), so it will install fine.
If you don't use it, just remove it from `brews` in your copy.

**Heads-up:**

- `home/AGENTS.md` is my personal agent policy, and `home/common.nix` installs it for Claude, Codex, Copilot, and opencode.
  If you clone this repo, you'd silently inherit my agent instructions - edit or delete `home/AGENTS.md` if you don't want that.
- `home/.claude/settings.json` enables the Superwhisper Claude Code plugin and
  configures a lightweight model/context status line.
- The `cc` and `co` shell aliases in `home/common.nix` are high-agency shortcuts: `claude --dangerously-skip-permissions` and `codex --full-auto`.
  They're convenient for me, but know what they do before you use them.

## Repo tour

- `flake.nix` - the entry point.
  Wires up nixpkgs, nix-darwin, home-manager, and nix-homebrew, and declares the `mac` machine.
- `configuration.nix` - system-level config: macOS defaults, Homebrew.
- `home/common.nix` - user-level config shared by every machine: shell, packages, prompt, and the symlinks described below.
- `home/darwin.nix` - macOS-only user-level parts (home directory, WezTerm link).
- `home/linux.nix` - Linux and WSL-only parts (home directory, hq's packages, npm prefix).
- `rebuild.sh` - re-applies the config after the first switch.
  Run this every time you make a change.
- `bootstrap-linux.sh` - the root-only Linux and WSL steps (Claude Code managed settings, sandbox packages, lingering).
- `claude-managed.json` - the Claude Code managed settings every machine gets: marketplaces and forced-on plugins.
- `setup-agents.sh` - links only the shared agent instructions and personal
  skills on macOS, Linux, or WSL, for machines without Nix.
- `home/` - the actual config files that get symlinked into place (Neovim, WezTerm, herdr, Claude settings, the shared `AGENTS.md`).

## Linux and WSL

The same flake also builds a standalone home-manager configuration for x86_64 Linux (WSL2 and Ubuntu laptops).
It shares `home/common.nix` with the Mac (packages, git, zsh, starship, Neovim, herdr, shared agent instructions) and adds `home/linux.nix` (home directory, the packages hq needs, an npm prefix in `~/.npm-global`).
macOS-only parts (WezTerm link, home directory) stay in `home/darwin.nix`.

1. Install Nix with the Determinate installer: `curl -fsSL https://install.determinate.systems/nix | sh -s -- install`
2. Clone to `~/.dotfiles`: `git clone https://github.com/GOMTAE/dotfiles.git ~/.dotfiles`
3. Apply: `nix run home-manager -- switch --impure --flake ~/.dotfiles#linux`
   (`--impure` takes the user name from `$USER`, so the Linux user name does not have to match `user` in `flake.nix`.)
4. Run `./bootstrap-linux.sh` for the root-only steps Nix cannot do. It needs no Nix, so it also works alone:
   - writes the Claude Code managed settings (`claude-managed.json`, the same file the Mac installs) to `/etc/claude-code/managed-settings.d/`;
   - installs `bubblewrap` and `socat` from apt. bubblewrap comes from apt on purpose: Ubuntu 24.04's AppArmor only allows `/usr/bin/bwrap`;
   - enables lingering, so user services start at boot.
5. By hand:
   - WSL: enable systemd with `[boot]` / `systemd=true` in `/etc/wsl.conf`, then `wsl --shutdown`.
   - WSL: run Tailscale inside WSL.
   - WSL: keep repos under `~`, not `/mnt/c`.
6. Set up hq afterwards with `hq setup`.

Nothing here touches the Mac: `darwinConfigurations.mac` is unchanged.

### Without Nix

On a machine without Nix, you can reuse only the agent instructions and personal skills:

```sh
git clone https://github.com/GOMTAE/dotfiles.git ~/dotfiles
cd ~/dotfiles
./setup-agents.sh
```

The script links the shared instructions for Codex, Claude Code, and Copilot CLI.
It also links any agent-specific skills added under `home/skills/`. Keep reusable
personal workflows here, but keep project-specific or confidential company
instructions and skills in the repository that owns them.

## How the symlinks work

The files under `home/` are the real files - editing them here is editing your live config, no rebuild needed to see the change in your editor.
`home/common.nix` uses `mkOutOfStoreSymlink` to point paths like `~/.config/nvim` straight at `home/.config/nvim` in this repo, so the two never drift out of sync.
You only run `./rebuild.sh` when you change something that isn't just a symlinked file, like a package list or a system default.

## Notes

The first time you launch `nvim`, it bootstraps [lazy.nvim](https://github.com/folke/lazy.nvim) by cloning plugins from GitHub.
That needs network access once; after that it's offline.
Neovim and WezTerm both use the rose-pine moon theme.
Neovim keeps italics off and uses a transparent background on macOS, Windows, and WSL so it matches the terminal setup.

## License

This repo is licensed under MIT No Attribution.
See `LICENSE`.
