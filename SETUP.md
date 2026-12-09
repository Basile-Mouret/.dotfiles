# Setup

**Machine:** ASUS Zephyrus G14 — Ryzen 7 8945HS, RTX 4060 Laptop, 32 GB RAM
**OS:** Fedora 45 COSMIC spin · zsh · kitty

## 1. Update

```sh
sudo dnf upgrade --refresh
reboot
```

## 2. Repositories

```sh
# RPM Fusion
sudo dnf install \
  https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm \
  https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm

# Terra
sudo dnf install --nogpgcheck --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release

# Flathub
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

# VS Code
sudo rpm --import https://packages.microsoft.com/keys/microsoft.asc
printf '[code]\nname=Visual Studio Code\nbaseurl=https://packages.microsoft.com/yumrepos/vscode\nenabled=1\ngpgcheck=1\ngpgkey=https://packages.microsoft.com/keys/microsoft.asc\n' \
  | sudo tee /etc/yum.repos.d/vscode.repo

# Tailscale
sudo dnf config-manager addrepo --from-repofile=https://pkgs.tailscale.com/stable/fedora/tailscale.repo

# OpenModelica
printf '[openmodelica]\nname=OpenModelica RPM Repository\nbaseurl=https://build.openmodelica.org/rpm/fc%s/\nenabled=1\ngpgcheck=0\n' "$(rpm -E %fedora)" \
  | sudo tee /etc/yum.repos.d/omc.repo
```

## 3. NVIDIA

Ref: https://opengamingcollective.github.io/asusctl/distributions/fedora.html

```sh
# Secure Boot: sign the module
sudo kmodgenca -a
sudo mokutil --import /etc/pki/akmods/certs/public_key.der
reboot   # MOK Manager → Enroll MOK → password → Continue boot

sudo dnf install akmod-nvidia xorg-x11-drv-nvidia-cuda
# wait for akmods to finish
modinfo -F version nvidia   # must print a version
reboot
nvidia-smi
```

## 4. ASUS (asusctl)

```sh
sudo dnf install asusctl asusctl-rog-gui
sudo dnf swap tuned-ppd power-profiles-daemon --allowerasing
sudo systemctl enable --now asusd.service power-profiles-daemon.service
```

## 5. Packages (dnf)

```sh
sudo dnf install \
  zsh kitty neovim tmux yazi lazygit lsd starship stow btop tree typst keyd topgrade glow cargo dbus-devel \
  firacode-nerd-fonts robotomono-nerd-fonts nerdfontssymbolsonly-nerd-fonts \
  code steam thunderbird okular nheko tailscale openmodelica-nightly gmsh \
  mangohud falcond gamescope gamescope-session-steam

chsh -s /usr/bin/zsh
```

## 6. Flatpaks

```sh
flatpak install flathub \
  app.zen_browser.zen com.bitwarden.desktop com.discordapp.Discord com.google.Chrome \
  com.heroicgameslauncher.hgl dev.aunetx.deezer org.jellyfin.JellyfinDesktop \
  org.prismlauncher.PrismLauncher org.pwmt.zathura org.zotero.Zotero \
  org.octave.Octave org.paraview.ParaView \
  io.github.kolunmi.Bazaar it.mijorus.gearlever \
  io.github.AceMythos.cosmic-ext-applet-power-monitor \
  com.vysp3r.ProtonPlus io.github.philipk.boilr
```

## 7. User tools

```sh
curl -LsSf https://astral.sh/uv/install.sh | sh          # uv
curl -fsSL https://install.julialang.org | sh            # juliaup
curl -fsSL https://claude.ai/install.sh | bash           # Claude Code
cargo install cargo-update                               # lets topgrade update cargo apps
cargo install --locked bluetui                           # Bluetooth TUI (needs dbus-devel)
```

Rust comes from dnf's `cargo`. If I ever code in Rust: `sudo dnf remove cargo rust` and use rustup instead.

## 8. Browser

Zen → Bitwarden → Google, GitHub, Firefox account.

## 9. SSH & Git

```sh
ssh-keygen -t ed25519 -C "zephyrus-$(date +%Y)" -f ~/.ssh/id_ed25519
cat ~/.ssh/id_ed25519.pub   # add to GitHub (auth + signing)
ssh -T git@github.com

git config --global user.name "Basile Mouret"
git config --global user.email "145753507+Basile-Mouret@users.noreply.github.com"
git config --global gpg.format ssh
git config --global user.signingkey ~/.ssh/id_ed25519.pub
git config --global commit.gpgsign true
```

## 10. Dotfiles

```sh
git clone --recurse-submodules git@github.com:Basile-Mouret/.dotfiles.git ~/Dotfiles
cd ~/Dotfiles
stow zsh nvim kitty tmux yazi starship typst applications vscode
stow --no-folding gamescope   # waits for the COSMIC greeter before gamescope starts
stow --no-folding zsh-desktop   # ~/.zsh also holds zsh-vi-mode
git clone --depth 1 https://github.com/jeffreytse/zsh-vi-mode ~/.zsh/zsh-vi-mode
git clone https://github.com/catppuccin/tmux ~/.config/tmux/plugins/catppuccin/tmux
```

`system/` needs root, so it isn't stowed. See the keyd step.

## 11. keyd (jk → Esc)

```sh
sudo install -Dm644 ~/Dotfiles/system/keyd/default.conf /etc/keyd/default.conf
sudo systemctl enable --now keyd
```

## 12. Default apps

```sh
xdg-mime default yazi.desktop inode/directory   # Yazi as file manager
```

The launcher is in `applications/` and sets `EDITOR=nvim`. Zen's "Show in folder" still opens COSMIC Files, because COSMIC Files' background helper owns the `org.freedesktop.FileManager1` service that Zen calls.

## 13. Updates

```sh
update       # topgrade without cargo, guix, julia pkgs (no compiling)
update_all   # everything, incl. slow builds
```

---

## Neovim

Neovim 0.12 · lazy.nvim · catppuccin mocha (transparent) · config in `nvim/` (stowed).

```sh
sudo dnf install neovim tree-sitter-cli ripgrep fd-find gcc   # treesitter (main branch) needs the CLI + a C compiler
nvim   # first launch: lazy installs plugins, treesitter builds typst/lua/markdown parsers
```

**LSPs** (enabled in `lua/config/lsp.lua`):

```vim
:MasonInstall tinymist harper-ls clangd
```

```sh
# Julia LS uses its own env
julia --project=~/.julia/environments/nvim-lspconfig -e 'using Pkg; Pkg.add("LanguageServer")'
```

| LSP | For |
|---|---|
| tinymist | Typst (`<leader>tm` / `tu` pin / unpin main) |
| harper-ls | Grammar/spell: md, tex, typst, gitcommit. Dictionary: `spell/en.utf-8.add` (`zg`) |
| clangd | C/C++ |
| julials | Julia |

**Plugins**

| Plugin | Use |
|---|---|
| mini.nvim | files `<leader>e`, pick `<leader>ff` / `<leader><space>` / `<leader>fh`, pairs, surround (`sa` `sd` `sr`), icons |
| nvim-cmp + LuaSnip | completion, custom snippets in `lua/snippets/`, latex symbols |
| typst-preview | `<leader>tp` / `ts` live preview in Zen |
| lazygit.nvim | `<leader>lg` |
| claudecode.nvim | `<leader>a…` (Claude Code in a split) |
| opencode.nvim | `<leader>o…`, needs the `opencode` CLI in `~/.opencode/bin` |
| which-key | shows keymaps |
| minuet-ai | disabled (OpenRouter AI completion) |

**Behaviour:** leader `Space` · auto-save on leaving insert mode · `gy`/`gp` system clipboard · visual `( [ { " '` surround the selection · `Tab`/`S-Tab` indent.

## VS Code

Installed from the Microsoft repo (`code`). `settings.json` + `keybindings.json` in `vscode/` (stowed).

```sh
code --install-extension vscodevim.vim \
  --install-extension anthropic.claude-code \
  --install-extension ms-python.python \
  --install-extension ms-toolsai.jupyter \
  --install-extension google.colab
```

`ms-python.python` pulls in Pylance, debugpy and python-envs, and `ms-toolsai.jupyter` pulls in its renderers, keymap, cell-tags and slideshow.

| Setting | |
|---|---|
| Vim | leader `Space` · `<leader>e` explorer · `w` save · `q` close · `f` quick open · `b` editors · `H`/`L` prev/next tab · `C-h`/`C-l` move between panes |
| Claude Code | in panel, terminal mode · `Shift+Enter` = newline in terminal |
| Copilot | disabled |
| Terminal | GPU acceleration off, scroll ×3 |

## COSMIC

Applied by hand in **Settings**. Settings files: `~/.config/cosmic/` (not in the repo).

| Area | Setting |
|---|---|
| Keyboard | French AZERTY, Caps Lock → Super, repeat 600 ms / 25 |
| Touchpad | natural scroll, two-finger scroll, click-finger (no tap-to-click) |
| Windows | auto-tiling on, gaps 2, active hint 1 |
| Appearance | dark, default palette, radius 8 · UI font Adwaita Sans, mono FiraCode Nerd Font Mono |
| Panel | top, XS, autohide on overlap, expand to edges · centre: clock · left: tiling, notifications, power monitor, status area · right: audio, bluetooth, network, battery, power |
| Dock | disabled |
| Idle | screen off 30 min · suspend 45 min (battery) / 2 h (AC) |
| Clock | 12 h, week starts Sunday |
| Shortcuts | `Super+Shift+S` screenshot · terminal = kitty · `Super+F` → Yazi (default file manager) |

Panel applet: Power Monitor (Flatpak, see Flatpaks).

## Gaming

| Launcher | Source |
|---|---|
| Steam | dnf (RPM Fusion), see [RPM Fusion Steam](https://rpmfusion.org/Howto/Steam) |
| Heroic (Epic/GOG), Prism (Minecraft) | Flatpak |
| Emulators | AppImage, managed with Gear Lever |

Packages are in the dnf and Flatpak lists above: mangohud, falcond, gamescope, gamescope-session-steam, ProtonPlus, BoilR.

**Steam**
- Settings → Compatibility → Steam Play for all titles.
- Install Proton-CachyOS with [ProtonPlus](https://github.com/Vysp3r/ProtonPlus).
- Desktop launch option: `mangohud %command%`.

**falcond** ([repo](https://git.pika-os.com/general-packages/falcond)): automatic per-game performance profiles, no launch option needed. Conflicts with gamemode.
```sh
sudo systemctl enable --now falcond
```

**Gamescope session** ([gamescope](https://github.com/ValveSoftware/gamescope) · [gamescope-session](https://github.com/ChimeraOS/gamescope-session))
- Log out, then pick the Steam (gamescope) session in the greeter. *Switch to Desktop* goes back.
- If it drops straight back to login: the greeter still held the GPU (`Device or resource busy` in `journalctl --user -b | grep gamescope`). The `gamescope` stow package fixes this. It also sets a portal backend for the session (Flatpak apps need it).
- HDR: the `gamescope` package enables it and declares the OLED panel as HDR (its EDID hides it in the DisplayID block). Then Steam → Settings → Display → *Enable HDR*, plus the in-game HDR option.
- Resolution: Steam → Settings → Display → resolution = native; per app: Properties → Game resolution → Native.
- Every game must be in Steam: use [BoilR](https://github.com/PhilipK/BoilR) for Heroic games, and Steam → *Add a Non-Steam Game* for everything else.
- Games with their own launcher: add a skip argument in Heroic → game settings → *Game arguments*. For CD Projekt RED games it's `--launcher-skip`.

**MangoHud** ([docs](https://github.com/flightlessmango/MangoHud))
- Desktop: per game via launch option or Heroic's toggle. `Right Shift + F12` shows or hides it. Config: `~/.config/MangoHud/MangoHud.conf`.
- Gamescope session: Quick Access (`…`) → Performance → Overlay level.

**dGPU (RTX 4060)**
- Desktop: right-click → *Launch using discrete GPU*.
- Session: check the GPU line in MangoHud. If a game is on the iGPU, use the launch option:
  `__NV_PRIME_RENDER_OFFLOAD=1 __VK_LAYER_NV_optimus=NVIDIA_only __GLX_VENDOR_LIBRARY_NAME=nvidia %command%`

**After an NVIDIA driver update:** run `flatpak update` and check that `flatpak list --runtime | grep nvidia` matches `modinfo -F version nvidia`. Otherwise Flatpak apps lose GPU acceleration.

## Clusters
See [CLUSTER.md](CLUSTER.md).

## Personal servers
TODO: package manager (dnf/apt) for zsh, tmux, neovim, starship, yazi, lazygit, lsd, ripgrep, fd · stow `zsh` + a new `zsh-server` package · no GUI apps.
