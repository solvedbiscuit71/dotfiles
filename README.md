# Dotfiles

Configuration for my current setup:

| Tool | Role | Config |
| --- | --- | --- |
| [Ghostty](https://ghostty.org) | Terminal emulator | `ghostty/config` |
| [Neovim](https://neovim.io) | Text editor | `nvim/init.lua` |
| [Yazi](https://github.com/sxyazi/yazi) | File manager | `yazi/theme.toml`, `yazi/init.lua` |
| [Git](https://git-scm.com) | Version control | `git/.gitconfig` |
| [Zsh](https://www.zsh.org) | Shell | `zsh/.zshrc` |

Font: [ZedMono Nerd Font Mono](https://github.com/ryanoasis/nerd-fonts/tree/master/patched-fonts/ZedMono) at size 14.

Configs for tools I no longer use (aerospace, alacritty, kanata, tmux, VS Code) are kept in the
repository, but commented out of `install-config` and `remove-config`.

# Installation

Install Xcode

```sh
xcode-select --install
```

Install Homebrew

```sh
/bin/sh -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)"
```

# Scripts

1. `install-packages`: uses brew and git to install necessary packages and software.
2. `install-config`: creates folder and symlinks to configuration files.
3. `remove-config`: remove folder and unlink symlinks to configuration files.

# Additional Softwares

- [Ariv Tools](https://ariv.one/tools/)
- [Battery Toolkit](https://github.com/mhaeuser/Battery-Toolkit)
- [Dropshelf](https://pilotmoon.com/dropshelf/)
- [Ice](https://github.com/jordanbaird/Ice)
- [Obsidian](https://github.com/obsidianmd/obsidian-releases)
- [SaneSideButtons](https://github.com/thealpa/SaneSideButtons)
- [Search](https://searchbrowser.app/)
- [Stats](https://github.com/exelban/stats)
- [Vicinae](https://www.vicinae.com)
- [Vivaldi](https://vivaldi.com)
- [Vorssaint](https://vorssaint.com/)
