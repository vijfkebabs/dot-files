# dot-files

<div align="center">

![Commits](https://img.shields.io/github/commit-activity/t/vijfkebabs/dot-files?style=for-the-badge&labelColor=101418&color=1793D1)
![GitHub last commit](https://img.shields.io/github/last-commit/vijfkebabs/dot-files?style=for-the-badge&labelColor=101418&color=1793D1)
![GitHub repo size](https://img.shields.io/github/repo-size/vijfkebabs/dot-files?style=for-the-badge&labelColor=101418&color=1793D1)

</div>
 
Personal dotfiles and configuration files for my setup: a Wayland desktop on CachyOS and NixOS with [Hyprland](https://hypr.land/)/[MangoWC](https://github.com/DreamMaoMao/mangowc) and a Windows setup with Windhawk and YASB. Almost everything on the Linux side is themed from the current wallpaper with [wallust](https://codeberg.org/explosion-mental/wallust).
 
<!-- Add screenshots here, e.g. ![Desktop](screenshots/desktop.png) -->
 
> [!NOTE]
> The Linux configs are only tested on Arch Linux and NixOS and are built around **wallust**, **awww** and **waypaper**. They will not work properly without them.
> This does not apply to fastfetch, WezTerm, Windhawk and YASB.
 
## Contents
 
| Folder | What it contains | Platform |
| --- | --- | --- |
| [`hypr/`](./hypr) | [Hyprland](https://hypr.land/) config written in **Lua**, wallpaper script, wallust colors | Linux |
| [`mango/`](./mango) | [MangoWC](https://github.com/DreamMaoMao/mangowc) config, keybinds and autostart; alternative to Hyprland | Linux |
| [`wallust/`](./wallust) | `wallust.toml` and the color templates used to theme everything below | Linux |
| [`quickshell/wallpaper-picker/`](./quickshell/wallpaper-picker) | QuickShell wallpaper picker and power, Bluetooth, Wi-Fi and audio panels | Linux |
| [`quickshell/desktop-clock/`](./quickshell/desktop-clock) | Transparent, Wallust-themed desktop clock and date | Linux |
| [`waybar/`](./waybar) | [Waybar](https://github.com/Alexays/Waybar) config, style and generated colors | Linux |
| [`rofi/`](./rofi) | [Rofi](https://github.com/davatorium/rofi) launcher config and generated colors | Linux |
| [`kitty/`](./kitty) | [kitty](https://sw.kovidgoyal.net/kitty/) terminal config and generated colors | Linux / macOS |
| [`qutebrowser/`](./qutebrowser) | [qutebrowser](https://qutebrowser.org/) browser config, startpage, bookmarks and userscripts | Linux |
| [`nvim/`](./nvim) | [Neovim](https://neovim.io/) config based on [LazyVim](https://www.lazyvim.org/), with a generated `wallust` colorscheme | Linux / macOS |
| [`yazi/`](./yazi) | [Yazi](https://yazi-rs.github.io/) terminal file manager config with plugins (git, full-border, smart-enter, chmod, toggle-pane, mount) | Linux / macOS |
| [`WezTerm/`](./WezTerm) | [WezTerm](https://wezterm.org/) terminal config | Windows / Linux / macOS |
| [`fastfetch/`](./fastfetch) | [fastfetch](https://github.com/fastfetch-cli/fastfetch) configs (basic, advanced, CachyOS-specific) | Any |
| [`spicetify/`](./spicetify) | [Spicetify](https://spicetify.app/) themes (Ziro, caelestia, marketplace, wallust), the Marketplace custom app and `config-xpui.ini` | Any |
| [`Vencord/`](./Vencord) | [Vencord](https://vencord.dev/) settings, QuickCSS and the wallust theme | Any |
| [`windhawk/`](./windhawk) | [Windhawk](https://windhawk.net/) mod settings (taskbar, Start menu, tray, ...) | Windows |
| [`yasb/`](./yasb) | [YASB](https://github.com/amnweb/yasb) status bar config, styles, theme and wallpapers | Windows |
| [`flake.nix`](./flake.nix), [`modules/`](./modules) | Nix flake and [Home Manager](https://github.com/nix-community/home-manager) modules that link the Linux configs above | NixOS |
 
## Project tree

```text
.
|-- .vscode/
|   `-- settings.json
|-- btop/
|   |-- btop.conf
|   `-- themes/
|       |-- osaka-jade.theme
|       `-- wallust.theme
|-- fastfetch/
|   |-- config.jsonc
|   `-- logo.txt
|-- fish/
|   |-- config.fish
|   |-- fish_variables
|   |-- functions/
|   |   |-- fish_greeting.fish
|   |   `-- fix_konsole_colors.fish
|   `-- wallust-colors.fish
|-- flake.lock
|-- flake.nix
|-- hypr/
|   |-- colors.lua
|   |-- hyprland/
|   |   |-- animations.lua
|   |   |-- decoration.lua
|   |   |-- env.lua
|   |   |-- execs.lua
|   |   |-- general.lua
|   |   |-- gestures.lua
|   |   |-- group.lua
|   |   |-- input.lua
|   |   |-- keybinds.lua
|   |   |-- misc.lua
|   |   `-- rules.lua
|   |-- hyprland.lua
|   |-- scheme/
|   |   |-- current.lua
|   |   `-- default.lua
|   |-- scripts/
|   |   `-- wall.sh
|   |-- utils/
|   |   |-- functions.lua
|   |   `-- json.lua
|   `-- variables.lua
|-- mango/
|   |-- animations.conf
|   |-- autostart.conf
|   |-- colors.conf
|   |-- config.conf
|   |-- env.conf
|   |-- general.conf
|   |-- input.conf
|   |-- keybinds.conf
|   |-- rules.conf
|   `-- scripts/
|       `-- wall.sh
|-- kitty/
|   |-- colors-kitty.conf
|   `-- kitty.conf
|-- modules/
|   |-- apps.nix
|   |-- dotfiles.nix
|   |-- hypr.nix
|   |-- kitty.nix
|   |-- rofi.nix
|   |-- wallust.nix
|   |-- quickshell.nix
|   |-- waybar.nix
|   `-- waypaper.nix
|-- scripts/
|   |-- bluetooth-control
|   |-- dotfile-switcher
|   |-- audio-control
|   |-- toggle-audio-menu
|   |-- wifi-control
|   |-- toggle-wifi-menu
|   |-- rename-wallpaper
|   |-- toggle-bluetooth-menu
|   `-- toggle-power-menu
|-- nvim/
|   |-- .gitignore
|   |-- .neoconf.json
|   |-- colors/
|   |   `-- wallust.lua
|   |-- init.lua
|   |-- lazy-lock.json
|   |-- lazyvim.json
|   |-- LICENSE
|   |-- lua/
|   |   |-- config/
|   |   |   |-- autocmds.lua
|   |   |   |-- keymaps.lua
|   |   |   |-- lazy.lua
|   |   |   `-- options.lua
|   |   `-- plugins/
|   |       |-- colorscheme.lua
|   |       `-- example.lua
|   |-- README.md
|   `-- stylua.toml
|-- qutebrowser/
|   |-- autoconfig.yml
|   |-- bookmarks/
|   |   `-- urls
|   |-- config.py
|   |-- custom.css
|   |-- qsettings/
|   |   `-- QtProject.conf
|   |-- quickmarks
|   |-- startpage/
|   |   |-- anime-nord.png
|   |   |-- current-wallpaper
|   |   |-- index.html
|   |   |-- script.js
|   |   |-- style.css
|   |   `-- wallust.css
|   `-- wallust.py
|-- README.md
|-- rofi/
|   |-- colors.rasi
|   `-- config.rasi
|-- spicetify/
|   |-- config-xpui.ini
|   |-- CustomApps/
|   |   `-- marketplace/
|   |       |-- extension.js
|   |       |-- index.js
|   |       |-- manifest.json
|   |       |-- README.md
|   |       `-- style.css
|   `-- Themes/
|       |-- caelestia/
|       |   |-- color.ini
|       |   `-- user.css
|       |-- marketplace/
|       |   `-- color.ini
|       |-- wallust/
|       |   |-- color.ini
|       |   `-- user.css
|       `-- Ziro/
|           |-- color.ini
|           `-- user.css
|-- swaync/
|   `-- style.css
|-- Vencord/
|   |-- settings/
|   |   |-- quickCss.css
|   |   `-- settings.json
|   `-- themes/
|       `-- wallust.theme.css
|-- wallust/
|   |-- templates/
|   |   |-- btop.theme
|   |   |-- cachyos.svg.template
|   |   |-- colors
|   |   |-- colors-kitty.conf
|   |   |-- colors-pywalfox.json
|   |   |-- colors-swaync.css
|   |   |-- colors.json
|   |   |-- colors.lua
|   |   |-- colors.rasi
|   |   |-- fish-colors.fish
|   |   |-- nvim.lua
|   |   |-- qutebrowser-startpage.css
|   |   |-- spicetify.ini
|   |   |-- vencord.theme.css
|   |   `-- waybar.template.css
|   `-- wallust.toml
|-- quickshell/
|   |-- desktop-clock/
|   |   |-- shell.qml
|   |   `-- DesktopClock.qml
|   `-- wallpaper-picker/
|       |-- shell.qml
|       |-- AudioMenu.qml
|       |-- BluetoothMenu.qml
|       |-- WifiMenu.qml
|       |-- PowerMenu.qml
|       `-- WallpaperPicker.qml
|-- waybar/
|   |-- cachyos-yellow.svg
|   |-- config.jsonc
|   |-- style.css
|   `-- wallust/
|       `-- colors-waybar.css
|-- waypaper/
|   `-- config.ini
|-- WezTerm/
|   `-- wezterm.lua
|-- windhawk/
|   |-- Win11_clock_taskbar_customizer.json
|   |-- Win11_fluent_taskbar_mediaplayer.json
|   |-- Win11_notification_center_styler.json
|   |-- Win11_settings_styler.json
|   |-- Win11_Start_Menu_Styler.json
|   |-- Win11_system_tray_tweaks.json
|   `-- Win11_taskbar_styler.json
|-- yasb/
|   |-- config.yaml
|   |-- styles.css
|   |-- theme.json
|   `-- Wallpapers/
|       |-- bsod.png
|       |-- cat-bg-black2-fg-flamingo.png
|       |-- cat-bg-black2-fg-lavender.png
|       |-- cat-bg-black2-fg-maroon.png
|       |-- cat-bg-black2-fg-peach.png
|       |-- cat-bg-black2-fg-pink.png
|       |-- cat-bg-black2-fg-white.png
|       |-- cat-bg-black3-fg-lavender.png
|       |-- cat-bg-black3-fg-rosewater.png
|       |-- TN1.png
|       |-- TN10.png
|       |-- TN2.png
|       |-- TN3.png
|       |-- TN4.png
|       |-- TN5.png
|       |-- TN6.jpg
|       |-- TN7.png
|       |-- TN8.png
|       `-- TN9.png
`-- yazi/
    |-- init.lua
    |-- keymap.toml
    |-- package.toml
    |-- plugins/
    |   |-- chmod.yazi/
    |   |   |-- LICENSE
    |   |   |-- main.lua
    |   |   `-- README.md
    |   |-- full-border.yazi/
    |   |   |-- LICENSE
    |   |   |-- main.lua
    |   |   `-- README.md
    |   |-- git.yazi/
    |   |   |-- LICENSE
    |   |   |-- main.lua
    |   |   |-- README.md
    |   |   `-- types.lua
    |   |-- mount.yazi/
    |   |   |-- cross.lua
    |   |   |-- LICENSE
    |   |   |-- main.lua
    |   |   |-- README.md
    |   |   `-- sudo.lua
    |   |-- smart-enter.yazi/
    |   |   |-- LICENSE
    |   |   |-- main.lua
    |   |   `-- README.md
    |   `-- toggle-pane.yazi/
    |       |-- LICENSE
    |       |-- main.lua
    |       `-- README.md
    `-- yazi.toml
```

## Usage
 
install the required packages and clone the repo:
 
```bash
paru -S --needed hyprland mangowc awww waypaper wallust waybar rofi swaync kitty hyprshot hyprpicker hyprpolkitagent brightnessctl playerctl wireplumber networkmanager network-manager-applet bluez bluez-utils udiskie quickshell ttf-jetbrains-mono-nerd neovim yazi git base-devel tree-sitter-cli ripgrep fd lazygit fzf zoxide ffmpeg 7zip jq poppler imagemagick udisks2 fastfetch btop fish wezterm spicetify-cli python-pywalfox
git clone https://github.com/vijfkebabs/dot-files.git
cd dot-files
```

[The wallpaper collection](https://github.com/vijfkebabs/wallpapers.git) is a separate repository and should be available at `~/Documents/wallpapers` for the picker and Waypaper config to work.
 
Then copy or symlink each folder to its place (back up your own configs first). Exact paths are listed per tool below. On NixOS, follow the [NixOS](#nixos) section instead, which does the linking for you.
 
## Linux desktop
 
### Dependencies
 
Used by the Wayland configs and their keybinds: `hyprland` or `mangowc` (choose one compositor), `awww` (+ `awww-daemon`), `waypaper` (restore), `wallust`, `waybar`, `quickshell`, `rofi`, `swaync`, `kitty`, `hyprshot`, `hyprpicker`, `hyprpolkitagent`, `brightnessctl`, `playerctl`, `wpctl` (PipeWire), `nm-applet`, `bluez`/`bluez-utils` (Bluetooth widget), `udiskie`, `syncthing` and `hyprtasking` (via `hyprpm`, Hyprland only). Install what you actually use.
 
The fonts are JetBrainsMono Nerd Font.

For the terminal tools ([Neovim](#neovim) and [Yazi](#yazi)): `neovim` (0.11+), `yazi`, `git`, a C compiler (`base-devel`), `tree-sitter-cli`, `ripgrep`, `fd`, `lazygit`, `fzf`, `zoxide`, `ffmpeg`, `7zip`, `jq`, `poppler`, `imagemagick` and `udisks2` (for the Yazi mount plugin).
 
### Hyprland
 
`hypr/` is a Lua config. It needs a Hyprland version with Lua config support.
 
```bash
ln -sfn "$PWD/hypr" ~/.config/hypr
hyprctl reload
```
 
| Path | Purpose |
| --- | --- |
| `hyprland.lua` | Main config: monitor, autostart, general/decoration/animations, input (Belgian + US layout), keybinds and window rules |
| `colors.lua` | **Generated by wallust.** Provides the border colors; `hyprland.lua` falls back to default colors if it is missing |
| `variables.lua`, `scheme/` | Caelestia-style variables and color scheme (`default.lua`, `current.lua`) |
| `hyprland/` | Modular split of the config: `animations`, `decoration`, `env`, `execs`, `general`, `gestures`, `group`, `input`, `keybinds`, `misc`, `rules` |
| `utils/` | Helper modules (`functions.lua`, `json.lua`) |
| `scripts/wall.sh` | Sets the wallpaper with awww, runs wallust, then reloads Hyprland |
 
Some keybinds (`SUPER` is the main modifier):
 
| Keys | Action |
| --- | --- |
| `SUPER + Space` | Rofi app launcher |
| `SUPER + T` | Terminal (kitty) |
| `SUPER + W` / `SUPER + SHIFT + W` | QuickShell wallpaper picker / random wallpaper |
| `SUPER + ALT + O` | Dotfile profile switcher |
| `SUPER + P` / `SUPER + SHIFT + P` | Region screenshot / color picker |
| `SUPER + N` | Toggle notification center |
| `SUPER + K` | Switch keyboard layout |
| `SUPER + 1-0` (number row) | Switch workspace (`SHIFT` moves the window) |
| `ALT + Tab` | Cycle windows |
 
Keybinds are written like this:
 
```lua
local mainMod = "SUPER"
 
hl.bind(mainMod .. " + space", hl.dsp.exec_cmd("rofi -show drun"))
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("kitty"))
```

### MangoWC

`mango/` is an alternative compositor configuration converted from the Hyprland setup. It starts Waybar and the QuickShell wallpaper picker with the same wallpaper shortcuts, and uses Mango's built-in overview instead of the Hyprland tasking plugin. Install MangoWC and the shared tools you use from the [dependencies](#dependencies) list, then link and validate the config:

```bash
ln -sfn "$PWD/mango" ~/.config/mango
mango -p ~/.config/mango/config.conf
```

Choose Mango from your login manager to start the session. `SUPER + W` opens the QuickShell wallpaper picker, `SUPER + SHIFT + W` chooses a random wallpaper, and `SUPER + ALT + L` locks the screen. Waybar's power button opens the QuickShell power menu, which offers lock, log out, restart and shut down. `SUPER + Space` opens Rofi, and `SUPER + M` quits Mango. The last wallpaper chosen in the picker is saved in `~/.config/qutebrowser/startpage/current-wallpaper` and restored at login after awww starts. The complete bindings are in `mango/keybinds.conf`; startup commands are in `mango/autostart.conf`.
 
### Wallust (dynamic theming)
 
`wallust/wallust.toml` registers one template per app. Running wallust on an image renders each template and writes it to the target below:
 
| Template | Output |
| --- | --- |
| `colors.lua` | `~/.config/hypr/colors.lua` |
| `waybar.template.css` | `~/.config/waybar/wallust/colors-waybar.css` |
| `colors.rasi` | `~/.config/rofi/colors.rasi` |
| `colors-kitty.conf` | `~/.config/kitty/colors-kitty.conf` |
| `nvim.lua` | `~/.config/nvim/colors/wallust.lua` |
| `colors-swaync.css` | `~/.config/swaync/style.css` |
| `colors.json`, `colors` | `~/.cache/wallust/` (for editor tooling) |
| `colors-pywalfox.json` | `~/.cache/wal/colors.json` (Pywalfox) |
| `btop.theme` | `~/.config/btop/themes/wallust.theme` |
| `vencord.theme.css` | `~/.config/Vencord/themes/wallust.theme.css` |
| `spicetify.ini` | `~/.config/spicetify/Themes/wallust/color.ini` |
 
Setup:
 
```bash
mkdir -p ~/.config/wallust
cp -r wallust/. ~/.config/wallust/
```
 
Change the wallpaper and re-theme everything with the included script:
 
```bash
~/.config/hypr/scripts/wall.sh /path/to/wallpaper.png
```
 
It runs `awww img`, `wallust run` and reloads Hyprland when active. The QuickShell picker also refreshes SwayNC, qutebrowser, VS Code and Pywalfox after changing wallpapers.
 
After wallust runs:
 
- **Kitty, QuickShell, Rofi, Hyprland:** pick up the new colors on reload or next launch. QuickShell watches the generated Wallust palette.
- **Neovim:** run `:colorscheme wallust` (or restart Neovim) to load the new colors.
- **Vencord:** enable `wallust.theme.css` under Settings → Vencord → Themes once.
- **btop:** set `color_theme = "wallust"` in `btop.conf` and restart btop.
- **Spicetify:** run `spicetify apply` to load the new `color.ini`.
### Waybar and QuickShell
 
```bash
ln -sfn "$PWD/waybar" ~/.config/waybar
ln -sfn "$PWD/quickshell/wallpaper-picker" ~/.config/quickshell/wallpaper-picker
ln -sfn "$PWD/quickshell/desktop-clock" ~/.config/quickshell/desktop-clock
quickshell --config wallpaper-picker
```
 
Waybar is the top bar. Its audio icon opens a QuickShell panel to adjust volume, mute audio, and select an output device. The Bluetooth icon opens a panel to toggle the adapter, scan for nearby devices, and pair/connect or disconnect them. Its Wi-Fi icon opens a panel to toggle the radio, scan nearby networks, and connect or disconnect; secured networks prompt for a password. The power icon opens the QuickShell power menu. The wallpaper picker opens with `SUPER + W`; `SUPER + SHIFT + W` applies a random wallpaper. It previews images in a searchable three-column grid, supports arrow-key navigation, Enter to apply, and F2 to rename while preserving the image extension, and applies wallpapers with awww before regenerating Wallust colors. Start the optional transparent desktop clock with `quickshell --config desktop-clock`; it displays the time and date over the wallpaper and follows the generated Wallust colors.

### Dotfile profile switcher

Install the launcher and open it with `SUPER + ALT + O`:

```bash
mkdir -p ~/.local/bin
ln -sfn "$PWD/scripts/dotfile-switcher" ~/.local/bin/dotfile-switcher
dotfile-switcher
```

Add an HTTPS or SSH Git repository, choose only the supported app configs you want to try, then apply them. The switcher keeps the original configs under `~/.local/share/dotfile-switcher/backups`; choose **Restore my original configs** to switch back. It imports repository files without running install scripts and limits changes to selected folders such as `hypr`, `mango`, `waybar`, `kitty`, `nvim`, `fish`, and `rofi` under `~/.config`. Reload the apps you want to try manually. Config files themselves are still untrusted code: only apply and launch configs from repositories you trust. Profiles are kept separately under `~/.local/share/dotfile-switcher/profiles`.
 
### Rofi
 
```bash
ln -sfn "$PWD/rofi" ~/.config/rofi
rofi -show drun
```
 
`config.rasi` holds the launcher behavior and styling, and imports the generated `colors.rasi`.
 
### kitty
 
```bash
ln -sfn "$PWD/kitty" ~/.config/kitty
```
 
`kitty.conf` includes the generated `colors-kitty.conf`, so run wallust once before the first launch.

### qutebrowser

`qutebrowser/` contains the [qutebrowser](https://qutebrowser.org/) config, custom stylesheet, startpage, bookmarks and userscripts.

```bash
ln -sfn "$PWD/qutebrowser" ~/.config/qutebrowser
```

Credit for the qutebrowser config template: [nathanWorkout](https://github.com/nathanWorkout/Qutebrowser-config).

### Neovim

`nvim/` is a [LazyVim](https://www.lazyvim.org/) setup. Plugins are installed by lazy.nvim on first launch and pinned by `lazy-lock.json`. You need Neovim 0.11 or newer, plus the tools from the [dependencies](#dependencies) list.

```bash
# back up an existing config first
mv ~/.config/nvim ~/.config/nvim.bak
ln -sfn "$PWD/nvim" ~/.config/nvim
nvim
```

Wait for lazy.nvim to finish installing, restart Neovim, then run `:LazyHealth` to check that everything is OK.

| Path | Purpose |
| --- | --- |
| `init.lua` | Entry point, loads `config.lazy` |
| `lua/config/` | `lazy.lua` (plugin manager bootstrap), `options.lua`, `keymaps.lua`, `autocmds.lua` |
| `lua/plugins/` | Your own plugin specs. `colorscheme.lua` sets the LazyVim colorscheme to `wallust` |
| `colors/wallust.lua` | **Generated by wallust.** Colorscheme made from the current wallpaper |
| `lazyvim.json`, `lazy-lock.json` | LazyVim extras and locked plugin versions |
| `stylua.toml` | Formatting rules for the Lua files |

> [!NOTE]
> The colorscheme is set to `wallust`, so run wallust once (see [Wallust](#wallust-dynamic-theming)) before the first launch. Without `colors/wallust.lua`, LazyVim falls back to its default colorscheme. Inside `colors/wallust.lua`, set `transparent = true` to let the terminal background show through.

Handy keys (`<leader>` is `Space`):

| Keys | Action |
| --- | --- |
| `<leader><space>` | Find files |
| `<leader>/` | Grep in project |
| `<leader>e` | File explorer |
| `<leader>gg` | lazygit |
| `<leader>l` / `<leader>cm` | Lazy plugin manager / Mason |
| `:LazyExtras` | Enable language packs |

### Yazi

`yazi/` configures the [Yazi](https://yazi-rs.github.io/) file manager.

```bash
ln -sfn "$PWD/yazi" ~/.config/yazi
```

Install the plugins listed in `package.toml` (they are also bundled in `yazi/plugins/`):

```bash
ya pkg install
```

| Path | Purpose |
| --- | --- |
| `yazi.toml` | Registers the `git` fetchers that show git status next to files |
| `keymap.toml` | Custom keybinds (below) |
| `init.lua` | Sets up the `full-border` and `git` plugins |
| `package.toml` | Plugin list with pinned revisions |
| `plugins/` | `chmod`, `full-border`, `git`, `mount`, `smart-enter`, `toggle-pane` |

Custom keybinds:

| Key | Action |
| --- | --- |
| `l` | `smart-enter`: open files and enter folders with one key |
| `T` | `toggle-pane`: maximize the preview pane |
| `c` | `chmod`: change permissions |

The `mount` plugin has no keybind yet. To mount and unmount drives from Yazi, add this to `keymap.toml`:

```toml
[[mgr.prepend_keymap]]
on  = "M"
run = "plugin mount"
```

Start Yazi with `y` instead of `yazi` to have your shell change into the folder you were in when you quit. The wrapper is defined in `fish/config.fish`. Use `Q` to quit without changing directory.

> [!NOTE]
> Image, video and PDF previews need a terminal with an image protocol (kitty and WezTerm work) and the preview tools from the [dependencies](#dependencies) list.

### Spicetify
 
Follow the [Spicetify install instructions](https://spicetify.app/docs/getting-started), then:
 
```bash
mkdir -p ~/.config/spicetify
cp -r spicetify/Themes spicetify/CustomApps ~/.config/spicetify/
 
spicetify config current_theme wallust color_scheme wallust
spicetify apply
```
 
Themes: `Ziro`, `caelestia`, `marketplace` and the wallust-driven `wallust` theme. To use another one, change `current_theme` (and `color_scheme` if the theme has several).
 
> [!WARNING]
> `config-xpui.ini` contains absolute paths from my machine (for example `prefs_path` and `spotify_path`). Don't copy it over your own config. Compare it and keep your paths.
 
### Vencord
 
- `Vencord/themes/wallust.theme.css`: copy to your Vencord themes folder (Settings → Vencord → Themes → Open Themes Folder) and enable it.
- `Vencord/settings/quickCss.css`: paste into QuickCSS, or copy to `~/.config/Vencord/settings/`.
- `Vencord/settings/settings.json`: copy to `~/.config/Vencord/settings/` while Discord is closed.
Vesktop and Flatpak installs use different folders, so use the **Open Themes Folder** button to find yours.
 
## NixOS
 
On NixOS the Linux configs are linked by a flake using [Home Manager](https://github.com/nix-community/home-manager). Each program has its own module in `modules/`, and `flake.nix` exposes them together as `homeManagerModules.default`.
 
| Module | Installs | Links |
| --- | --- | --- |
| `modules/dotfiles.nix` | The desktop, terminal, theme and cross-platform tools | Maps the repository directories (including Mango) into `~/.config`, with wallpapers in `~/Pictures/wallpapers` and VS Code settings in `~/.config/Code/User/settings.json` |
| `modules/hypr.nix` | `hyprland` | Package module only; `dotfiles.nix` links `~/.config/hypr` |
| `modules/kitty.nix` | `kitty` | Package module only; `dotfiles.nix` links `~/.config/kitty` |
| `modules/rofi.nix` | `rofi` | Package module only; `dotfiles.nix` links `~/.config/rofi` |
| `modules/quickshell.nix` | `quickshell` | Package module; `dotfiles.nix` links `~/.config/quickshell/wallpaper-picker` |
| `modules/waybar.nix` | `waybar` | Package module; `dotfiles.nix` links `~/.config/waybar` |
| `modules/waypaper.nix` | `waypaper`, `awww` | Package module only; `dotfiles.nix` links `~/.config/waypaper` |
| `modules/wallust.nix` | `wallust` | Package module only; `dotfiles.nix` links `~/.config/wallust` |
| `modules/apps.nix` | btop, fastfetch, SwayNC, VS Code, Discord/Vencord, Spotify, Spicetify and Pywalfox | App packages and shell initialization |
 
The modules use `mkOutOfStoreSymlink`, so `~/.config/<name>` points straight at the cloned repo instead of a read-only copy in the Nix store. This is needed because wallust and waypaper write into those folders. Edits to the config files apply immediately, and `home-manager switch` is only needed after changing a `.nix` file.
 
> [!IMPORTANT]
> The modules expect the repo at `~/Documents/dot-files` and the user `itlab`. If yours differs, change the path in each `modules/*.nix` and the `homeConfigurations.itlab` name, `home.username` and `home.homeDirectory` in `flake.nix`.
 
### 1. System config
 
Add this to `/etc/nixos/configuration.nix` and run `sudo nixos-rebuild switch`:
 
```nix
{ config, pkgs, ... }:
{
  programs.hyprland.enable = true;
  programs.git.enable = true;
  programs.firefox.enable = true;
 
  # Needed for `nix run` and flakes, and for VS Code
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.config.allowUnfree = true;
 
  fonts.packages = with pkgs; [ nerd-fonts.jetbrains-mono ];
 
  # Makes Electron/Chromium apps use Wayland
  environment.sessionVariables.NIXOS_OZONE_WL = "1";
}
```
 
### 2. Clone and apply
 
```bash
git clone https://github.com/vijfkebabs/dot-files.git ~/Documents/dot-files
cd ~/Documents/dot-files
git add -A    # flakes only see files tracked by git
nix run home-manager/master -- switch --flake .#itlab
```
 
If Home Manager complains that an existing folder "would be clobbered", move or remove the old folder first (for example `rm -rf ~/.config/kitty` after saving anything you need), or use `-b backup` to keep a copy.
 
After the first run, `programs.home-manager.enable = true` provides the command:
 
```bash
home-manager switch --flake ~/Documents/dot-files#itlab
```
 
### 3. First login
 
1. Log out and choose **Hyprland** in the login manager, or run `Hyprland` from a TTY.
2. Press `SUPER + W` to open the QuickShell wallpaper picker (or run `~/.config/hypr/scripts/wall.sh <image>`). This applies the wallpaper with awww and generates the color files for Hyprland, QuickShell, Rofi and kitty.
3. Reload with `hyprctl reload` if something is not themed yet.
 
### NixOS notes
 
- `swww` was renamed to `awww` in nixpkgs. Use `awww` and `awww-daemon` in any scripts.
- Run `git add` on new files before switching. Untracked files do not exist as far as the flake is concerned.
- Commit `flake.lock` so builds are reproducible.
- Packages are installed per user by Home Manager, so don't also list the same program in `environment.systemPackages`.
 
## Cross-platform
 
### fastfetch
 
Three variants. Pick one and copy its files to `~/.config/fastfetch/`:
 
| Folder | Contents |
| --- | --- |
| `fastfetch/basic/` | `config.jsonc` |
| `fastfetch/advanced/` | `config.jsonc` + `ascii.txt` |
| `fastfetch/cachy specific/` | `config.jsonc` + `logo.txt` |
 
The config references its logo file by path, so keep the logo next to `config.jsonc` (or fix the path inside it).
 
### WezTerm
 
Copy or symlink `WezTerm/wezterm.lua` to:
 
- **Windows:** `%USERPROFILE%\.config\wezterm\wezterm.lua` or `%USERPROFILE%\.wezterm.lua`
- **macOS/Linux:** `~/.config/wezterm/wezterm.lua`
The config sets `powershell.exe` as the default program. On Linux or macOS, remove or change `config.default_prog`. Color scheme is Catppuccin Mocha, and the leader key is `Ctrl + A`.
 
## Windows
 
### Windhawk
 
Install [Windhawk](https://windhawk.net/) and the matching mods, then copy the contents of each JSON file into the **Advanced** tab of the respective mod:
 
- `Win11_taskbar_styler.json`
- `Win11_Start_Menu_Styler.json`
- `Win11_clock_taskbar_customizer.json`
- `Win11_fluent_taskbar_mediaplayer.json`
- `Win11_notification_center_styler.json`
- `Win11_settings_styler.json`
- `Win11_system_tray_tweaks.json`
### YASB
 
```powershell
winget install --id AmN.yasb
```
 
Copy or symlink the contents of `yasb/` to `%USERPROFILE%\.config\yasb\`:
 
- `config.yaml`: bar and widget configuration
- `styles.css`: styling
- `theme.json`: theme configuration
- `Wallpapers/`: wallpapers for the wallpaper widget
The config starts [komorebi](https://github.com/LGUG2323/komorebi) with `whkd` (`komorebic start --whkd`), so install those too, or remove the `komorebi` section. You may also need to update the wallpaper path in `config.yaml`.
 
## Wallpapers
 
The wallpaper collection lives in a separate repository at `~/Documents/wallpapers` and is used by the QuickShell picker and Waypaper fallback. Keep it at that path for the picker, Waypaper and Home Manager wallpaper link to work. Open the picker with `SUPER + W`; use `SUPER + SHIFT + W` to choose one randomly.

## Appearance
when you have done everything, your desktop will look like this: <br>
<img src="Desktop.png" alt="Desktop appearance" width="800">
 
## Notes
 
- These configs are tailored to my own setup and preferences. Feel free to fork and adapt them.
- There is no guarantee they will work for everyone since they are only tested on Arch Linux and NixOS, and they may break your setup.
- Use these dotfiles at your own risk.
