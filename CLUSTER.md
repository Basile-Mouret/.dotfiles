# Cluster setup

No root, no package manager. Everything goes in `~/.local/bin`, configs are symlinked from `~/Dotfiles`.
Commands are for x86_64 (`uname -m`). For aarch64, swap the arch in file names (see each install page).

## 0. Prepare

```sh
mkdir -p ~/.local/bin ~/.local/opt
git clone https://github.com/Basile-Mouret/.dotfiles.git ~/Dotfiles
module avail zsh tmux gcc   # use modules where they exist
```

## 1. zsh

Usually installed. If not: `module load zsh`. `chsh` is usually blocked, so add to `~/.bashrc`:

```sh
[ -t 1 ] && command -v zsh >/dev/null && exec zsh -l
```

Vi mode, see [zsh-vi-mode install](https://github.com/jeffreytse/zsh-vi-mode#installation):

```sh
git clone --depth 1 https://github.com/jeffreytse/zsh-vi-mode ~/.zsh/zsh-vi-mode
```

## 2. starship

See the [starship install guide](https://starship.rs/guide/#%F0%9F%9A%80-installation):

```sh
curl -sS https://starship.rs/install.sh | sh -s -- -b ~/.local/bin
```

## 3. Neovim

See [Neovim INSTALL.md](https://github.com/neovim/neovim/blob/master/INSTALL.md) → Linux → Pre-built archives:

```sh
cd ~/.local/opt
curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
rm -rf nvim && tar xzf nvim-linux-x86_64.tar.gz && mv nvim-linux-x86_64 nvim && rm nvim-linux-x86_64.tar.gz
ln -sf ~/.local/opt/nvim/bin/nvim ~/.local/bin/nvim
nvim --version   # if it fails (old glibc): use the AppImage with --appimage-extract
```

Treesitter needs a C compiler (`module load gcc`) and the
[tree-sitter CLI](https://github.com/tree-sitter/tree-sitter/releases):

```sh
curl -L https://github.com/tree-sitter/tree-sitter/releases/latest/download/tree-sitter-linux-x64.gz \
  | gunzip > ~/.local/bin/tree-sitter && chmod +x ~/.local/bin/tree-sitter
```

## 4. tmux

Usually installed, otherwise `module load tmux`. Theme, see [catppuccin/tmux install](https://github.com/catppuccin/tmux#installation):

```sh
git clone https://github.com/catppuccin/tmux ~/.config/tmux/plugins/catppuccin/tmux
```

## 5. yazi

See [Yazi installation → Official binaries](https://yazi-rs.github.io/docs/installation#binaries):

```sh
cd /tmp && curl -LO https://github.com/sxyazi/yazi/releases/latest/download/yazi-x86_64-unknown-linux-musl.zip
unzip -o yazi-x86_64-unknown-linux-musl.zip   # no unzip: python3 -m zipfile -e <zip> .
install -m755 yazi-x86_64-unknown-linux-musl/{yazi,ya} ~/.local/bin/
```

## 6. lazygit, lsd, ripgrep, fd

These file names contain the version, so check each release page first and set `V`.

**lazygit**: [install](https://github.com/jesseduffield/lazygit#binary-releases) · [releases](https://github.com/jesseduffield/lazygit/releases)
```sh
V=0.67.0
curl -L https://github.com/jesseduffield/lazygit/releases/download/v$V/lazygit_${V}_Linux_x86_64.tar.gz \
  | tar xz -C ~/.local/bin lazygit
```

**lsd**: [install](https://github.com/lsd-rs/lsd#installation) · [releases](https://github.com/lsd-rs/lsd/releases)
```sh
V=1.2.0
curl -L https://github.com/lsd-rs/lsd/releases/download/v$V/lsd-v$V-x86_64-unknown-linux-musl.tar.gz \
  | tar xz --strip-components=1 -C ~/.local/bin lsd-v$V-x86_64-unknown-linux-musl/lsd
```

**ripgrep**: [install](https://github.com/BurntSushi/ripgrep#installation) · [releases](https://github.com/BurntSushi/ripgrep/releases)
```sh
V=16.0.0
curl -L https://github.com/BurntSushi/ripgrep/releases/download/$V/ripgrep-$V-x86_64-unknown-linux-musl.tar.gz \
  | tar xz --strip-components=1 -C ~/.local/bin ripgrep-$V-x86_64-unknown-linux-musl/rg
```

**fd**: [install](https://github.com/sharkdp/fd#installation) · [releases](https://github.com/sharkdp/fd/releases)
```sh
V=10.5.2
curl -L https://github.com/sharkdp/fd/releases/download/v$V/fd-v$V-x86_64-unknown-linux-musl.tar.gz \
  | tar xz --strip-components=1 -C ~/.local/bin fd-v$V-x86_64-unknown-linux-musl/fd
```

## 7. Link configs

With stow (if available): `cd ~/Dotfiles && stow --no-folding zsh zsh-cluster starship nvim tmux yazi`

Without stow, symlink each file. First move any existing files aside, e.g. `mv ~/.zshrc ~/.zshrc.bak`:

```sh
cd ~/Dotfiles
for p in zsh zsh-cluster starship nvim tmux yazi; do
  (cd $p && find . -type f) | while read -r f; do
    mkdir -p ~/"$(dirname "$f")" && ln -sfn ~/Dotfiles/$p/"${f#./}" ~/"${f#./}"
  done
done
```

Cluster-specific shell config (modules, `$SCRATCH`) goes in `zsh-cluster/.zsh/cluster.zsh`.

## 8. First run

```sh
exec zsh
nvim   # lazy installs plugins, treesitter builds parsers
```

From the laptop, connect with `ssh` (aliased to `kitten ssh` in kitty) so the cluster gets kitty's terminfo.

## Update

Re-run the install step of any tool. For the versioned ones, check the release page and bump `V`.
In nvim: `:Lazy sync` and `:MasonUpdate`.
