# dot-files
 
<div align="center">
 
![Commits](https://img.shields.io/github/commit-activity/t/vijfkebabs/dot-files?style=for-the-badge&labelColor=101418&color=1793D1)
![GitHub last commit](https://img.shields.io/github/last-commit/vijfkebabs/dot-files?style=for-the-badge&labelColor=101418&color=1793D1)
![GitHub repo size](https://img.shields.io/github/repo-size/vijfkebabs/dot-files?style=for-the-badge&labelColor=101418&color=1793D1)
 
</div>
 
Personal dotfiles and configuration files for my setup: a desktop on [CachyOS](https://cachyos.org/) and [NixOS](https://nixos.org/) with [Hyprland](https://hypr.land/)/[MangoWC](https://github.com/DreamMaoMao/mangowc) and a Windows setup with [Windhawk](https://windhawk.net/) and [YASB](https://yasb.dev/). Almost everything on the Linux side is themed from the current wallpaper with [wallust](https://codeberg.org/explosion-mental/wallust).
 
<img src="Desktop.png" alt="Desktop appearance" width="800">
 
> [!NOTE]
> The Linux configs are only tested on Arch Linux and NixOS and are built around **wallust**, They will not work in their full potential without it.
> This does not apply to fastfetch, WezTerm, Windhawk and YASB.
 
## Contents
 
| Folder | What it contains | Platform |
| --- | --- | --- |
| [`hypr/`](./hypr) | [Hyprland](https://hypr.land/) config written in **Lua**, wallpaper script, wallust colors | Linux |
| [`mango/`](./mango) | [MangoWC](https://github.com/DreamMaoMao/mangowc) config, keybinds and autostart; alternative to Hyprland | Linux |
| [`wallust/`](./wallust) | `wallust.toml` and the color templates used to theme everything below | Linux |
| [`quickshell/wallpaper-picker/`](./quickshell/wallpaper-picker) | QuickShell wallpaper picker, notification center and hover popups for power, Bluetooth, Wi-Fi, audio, CPU/RAM and battery | Linux |
| [`quickshell/clipboard-picker/`](./quickshell/clipboard-picker) | Searchable clipboard history with image previews and persistent pins | Linux |
| [`quickshell/music-popup/`](./quickshell/music-popup) | Vinyl-style music widget that opens when hovering Waybar's media module | Linux |
| [`quickshell/desktop-clock/`](./quickshell/desktop-clock) | Wallust-themed desktop clock and date | Linux |
| [`waybar/`](./waybar) | [Waybar](https://github.com/Alexays/Waybar) config, style and generated colors | Linux |
| [`scripts/`](./scripts) | Helper scripts for the widgets, wallpaper picker, dotfile switcher and config sync | Linux |
| [`rofi/`](./rofi) | [Rofi](https://github.com/davatorium/rofi) launcher config and generated colors | Linux |
| [`kitty/`](./kitty) | [kitty](https://sw.kovidgoyal.net/kitty/) terminal config and generated colors | Linux / macOS |
| [`fish/`](./fish), [`starship.toml`](./starship.toml) | fish shell config and functions, Starship prompt | Linux |
| [`btop/`](./btop) | btop config and themes | Linux |
| [`gtk-3.0/`](./gtk-3.0), [`gtk-4.0/`](./gtk-4.0) | GTK theme, colors and window decorations | Linux |
| [`qutebrowser/`](./qutebrowser) | [qutebrowser](https://qutebrowser.org/) browser config, startpage, bookmarks and userscripts | Linux |
| [`librewolf/`](./librewolf) | LibreWolf `userChrome.css` | Any |
| [`nvim/`](./nvim) | [Neovim](https://neovim.io/) config based on [LazyVim](https://www.lazyvim.org/), with a generated `wallust` colorscheme | Linux / macOS |
| [`yazi/`](./yazi) | [Yazi](https://yazi-rs.github.io/) terminal file manager config with plugins (git, full-border, smart-enter, chmod, toggle-pane, mount) | Linux / macOS |
| [`WezTerm/`](./WezTerm) | [WezTerm](https://wezterm.org/) terminal config | Windows / Linux / macOS |
| [`fastfetch/`](./fastfetch) | [fastfetch](https://github.com/fastfetch-cli/fastfetch) configs (basic, advanced, CachyOS-specific) | Any |
| [`spicetify/`](./spicetify) | [Spicetify](https://spicetify.app/) themes (Ziro, caelestia, marketplace, Sleek, wallust), the Marketplace custom app and `config-xpui.ini` | Any |
| [`Vencord/`](./Vencord) | [Vencord](https://vencord.dev/) settings, QuickCSS and themes | Any |
| [`windhawk/`](./windhawk) | [Windhawk](https://windhawk.net/) mod settings (taskbar, Start menu, tray, ...) | Windows |
| [`yasb/`](./yasb) | [YASB](https://github.com/amnweb/yasb) status bar config, styles, theme and wallpapers | Windows |
| [`nixos/`](./nixos) | NixOS system and hardware configuration | NixOS |
| [`flake.nix`](./flake.nix), [`modules/`](./modules) | Nix flake and [Home Manager](https://github.com/nix-community/home-manager) modules that link the Linux configs above | NixOS |
 
## Project tree
 
```text
.
|-- .vscode/
|   `-- settings.json
|-- btop/
|   |-- btop.conf
|   `-- themes/            matugen, osaka-jade, wallust
|-- fastfetch/
|   |-- config.jsonc
|   `-- logo.txt
|-- fish/
|   |-- config.fish
|   |-- fish_variables
|   |-- functions/         copilot, fish_greeting, fix_konsole_colors
|   `-- wallust-colors.fish
|-- gtk-3.0/               CSS, settings.ini, bookmarks and assets/
|-- gtk-4.0/               CSS, settings.ini and assets/
|-- hypr/
|   |-- colors.lua
|   |-- hyprland/
|   |   |-- animations.lua
|   |   |-- autoexecs.lua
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
|   |-- hyprviz
|   |-- scheme/            current.lua, default.lua
|   |-- scripts/wall.sh
|   |-- utils/             functions.lua, json.lua
|   `-- variables.lua
|-- kitty/
|   |-- colors-kitty.conf
|   |-- kitty.conf
|   `-- themes/Matugen.conf
|-- librewolf/
|   `-- userChrome.css
|-- mango/
|   |-- animations.conf
|   |-- autostart.conf
|   |-- colors.conf
|   |-- config.conf
|   |-- env.conf
|   |-- general.conf
|   |-- input.conf
|   |-- keybinds.conf
|   |-- monitors.conf
|   |-- rules.conf
|   `-- scripts/           restore-wallpaper.sh, wall.sh
|-- modules/
|   |-- dotfiles.nix
|   |-- hypr.nix
|   |-- kitty.nix
|   |-- mango.nix
|   |-- quickshell.nix
|   |-- rofi.nix
|   |-- spicetify.nix
|   |-- wallust.nix
|   |-- waybar.nix
|   `-- waypaper.nix
|-- nixos/
|   |-- configuration.nix
|   `-- hardware-configuration.nix
|-- nvim/
|   |-- colors/wallust.lua
|   |-- init.lua
|   |-- lazy-lock.json
|   |-- lazyvim.json
|   |-- LICENSE
|   |-- lua/
|   |   |-- config/        autocmds, keymaps, lazy, options
|   |   `-- plugins/       colorscheme, example, surround
|   |-- README.md
|   `-- stylua.toml
|-- quickshell/
|   |-- clipboard-picker/
|   |   |-- ClipboardMenu.qml
|   |   `-- shell.qml
|   |-- desktop-clock/
|   |   |-- DesktopClock.qml
|   |   `-- shell.qml
|   |-- music-popup/
|   |   `-- shell.qml
|   `-- wallpaper-picker/
|       |-- shell.qml
|       |-- AudioMenu.qml
|       |-- BatteryMenu.qml
|       |-- BluetoothMenu.qml
|       |-- HoverPopup.qml
|       |-- MenuButton.qml
|       |-- NotificationCard.qml
|       |-- NotificationMenu.qml
|       |-- PowerMenu.qml
|       |-- CpuMenu.qml
|       |-- RamMenu.qml
|       |-- WallpaperPicker.qml
|       |-- WallpaperTransition.qml
|       |-- walltrace.frag
|       `-- WifiMenu.qml
|-- qutebrowser/
|   |-- autoconfig.yml
|   |-- bookmarks/urls
|   |-- config.py
|   |-- custom.css
|   |-- greasemonkey/
|   |-- qsettings/QtProject.conf
|   |-- quickmarks
|   |-- startpage/
|   `-- wallust.py
|-- rofi/
|   |-- colors.rasi
|   |-- config.rasi
|   `-- saturn.png
|-- scripts/
|   |-- audio-control
|   |-- bluetooth-control
|   |-- clipboard-control
|   |-- dotfile-switcher
|   |-- list-wallpapers
|   |-- rename-wallpaper
|   |-- sync-dots.fish
|   |-- toggle-audio-menu
|   |-- toggle-bluetooth-menu
|   |-- toggle-power-menu
|   |-- toggle-wifi-menu
|   |-- trace-wallpaper
|   `-- wifi-control
|-- spicetify/
|   |-- config-xpui.ini
|   |-- CustomApps/marketplace/
|   |-- Extensions/
|   `-- Themes/            caelestia, marketplace, Sleek, wallust, Ziro
|-- Vencord/
|   |-- settings/          quickCss.css, settings.json
|   `-- themes/            caelestia, wallust
|-- wallust/
|   |-- templates/
|   |   |-- btop.theme
|   |   |-- cachyos.svg.template
|   |   |-- cava.conf
|   |   |-- colors
|   |   |-- colors-dripfetch.yaml
|   |   |-- colors-kitty.conf
|   |   |-- colors-pywalfox.json
|   |   |-- colors.json
|   |   |-- colors.lua
|   |   |-- colors.rasi
|   |   |-- fish-colors.fish
|   |   |-- mango.conf
|   |   |-- music-widget.json
|   |   |-- nvim.lua
|   |   |-- qutebrowser-startpage.css
|   |   |-- spicetify.ini
|   |   |-- sunbird.theme.css
|   |   |-- vencord.theme.css
|   |   |-- waybar.template.css
|   |   `-- yazi-theme.toml
|   `-- wallust.toml
|-- waybar/
|   |-- cachyos-yellow.svg
|   |-- config.jsonc
|   |-- style.css
|   `-- wallust/colors-waybar.css
|-- waypaper/
|   `-- config.ini
|-- WezTerm/
|   `-- wezterm.lua
|-- windhawk/              one JSON file per mod
|-- yasb/
|   |-- config.yaml
|   |-- styles.css
|   |-- theme.json
|   `-- Wallpapers/
|-- yazi/
|   |-- init.lua
|   |-- keymap.toml
|   |-- package.toml
|   |-- plugins/           chmod, full-border, git, mount, smart-enter, toggle-pane
|   |-- theme.toml
|   `-- yazi.toml
|-- Desktop.png
|-- flake.lock
|-- flake.nix
|-- install.sh
|-- README.md
`-- starship.toml
```
 
## Usage
 
Install the required packages and clone the repo:
 
```bash
paru -S --needed hyprland mangowm awww waypaper wallust waybar rofi kitty hyprshot hyprpicker hyprpolkitagent brightnessctl playerctl wireplumber networkmanager network-manager-applet bluez bluez-utils udiskie quickshell cliphist wl-clipboard upower power-profiles-daemon lm_sensors libnotify rsync ttf-jetbrains-mono-nerd neovim yazi git base-devel tree-sitter-cli ripgrep fd lazygit fzf zoxide ffmpeg 7zip jq poppler imagemagick udisks2 fastfetch btop fish wezterm spicetify-cli python python-pywalfox
# On the NVIDIA PC:
paru -S --needed nvidia-utils
git clone https://github.com/vijfkebabs/dot-files.git
cd dot-files
```
 
[The wallpaper collection](https://github.com/vijfkebabs/wallpapers.git) is a separate repository and should be available at `~/Documents/wallpapers` for the picker and Waypaper config to work.
 
Install the configs with:
 
```bash
./install.sh
```
 
By default, this symlinks supported configs into `~/.config`, links popup helpers into `~/.local/bin`, and backs up existing targets as `.bak.<timestamp>`. Use `./install.sh --dry-run` to preview, `--copy` to copy instead, or `--move` to move files out of the repo. On NixOS, follow the [NixOS](#nixos) section instead.
 
## Linux desktop
 
### Dependencies
 
Used by the Wayland configs and their keybinds: `hyprland` or `mangowc` (choose one compositor), `awww` (+ `awww-daemon`), `waypaper`, `wallust`, `waybar`, `quickshell` (wallpaper and clipboard pickers, hover popups and notification center), `cliphist`, `wl-clipboard`, `imagemagick` (clipboard image previews), `python` (popup helper scripts), `rofi`, `kitty`, `hyprshot`, `hyprpicker`, `hyprpolkitagent`, `brightnessctl`, `playerctl`, `wpctl` (PipeWire), `nm-applet`, `bluez`/`bluez-utils` (Bluetooth widget), `upower` and `power-profiles-daemon` (battery widget), `lm_sensors` (CPU temperature), `rsync` (config sync), `udiskie`, and `hyprtasking` (via `hyprpm`, Hyprland only). NVIDIA systems also need `nvidia-utils`. Install what you actually use.
 
The font is GohuFont 14 Mono.
 
For the terminal tools ([Neovim](#neovim) and [Yazi](#yazi)): `neovim` (0.11+), `yazi`, `git`, a C compiler (`base-devel`), `tree-sitter-cli`, `ripgrep`, `fd`, `lazygit`, `fzf`, `zoxide`, `ffmpeg`, `7zip`, `jq`, `poppler`, `imagemagick` and `udisks2` (for the Yazi mount plugin).
 
### Hyprland
 
The installer deploys `hypr/`; use a Hyprland version with Lua config support, then reload with `hyprctl reload`.
 
| Path | Purpose |
| --- | --- |
| `hyprland.lua` | Main config: monitor, autostart, general/decoration/animations, input (Belgian + US layout), keybinds and window rules |
| `colors.lua` | **Generated by wallust.** Provides the border colors; `hyprland.lua` falls back to default colors if it is missing |
| `variables.lua`, `scheme/` | Caelestia-style variables and color scheme (`default.lua`, `current.lua`) |
| `hyprland/` | Modular split of the config: `animations`, `autoexecs`, `decoration`, `env`, `execs`, `general`, `gestures`, `group`, `input`, `keybinds`, `misc`, `rules` |
| `utils/` | Helper modules (`functions.lua`, `json.lua`) |
| `scripts/wall.sh` | Sets the wallpaper with awww, runs wallust, then reloads Hyprland |
 
Main keybinds use `SUPER` as the modifier:
 
| Keys | Action |
| --- | --- |
| `SUPER + Space` | Rofi app launcher |
| `SUPER + T` | Terminal (kitty) |
| `SUPER + W` / `SUPER + SHIFT + W` | QuickShell wallpaper picker / random wallpaper |
| `SUPER + C` | Toggle QuickShell clipboard history |
| `SUPER + ALT + O` | Dotfile profile switcher |
| `SUPER + P` / `SUPER + SHIFT + P` | Region screenshot / color picker |
| `SUPER + N` | Toggle QuickShell notification center |
| `SUPER + K` | Switch keyboard layout (be,us) |
| `SUPER + 1-0` (number row) | Switch workspace (`SHIFT` moves the window) |
| `ALT + Tab` | Cycle windows |
 
Keybinds are written like this:
 
```lua
local mainMod = "SUPER"
 
hl.bind(mainMod .. " + space", hl.dsp.exec_cmd("rofi -show drun"))
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("kitty"))
```
 
### MangoWC
 
`mango/` is an alternative compositor configuration based on the Hyprland setup. It uses Mango's built-in overview instead of the Hyprland tasking plugin and shares the Waybar and QuickShell setup. Install MangoWC and the tools you use from the [dependencies](#dependencies) list; the installer deploys the config. Validate it with:
 
```bash
mango -p ~/.config/mango/config.conf
```
 
Choose Mango from your login manager to start the session. Complete bindings are in `mango/keybinds.conf`; startup commands are in `mango/autostart.conf`. The wallpaper and clipboard pickers use dedicated layer namespaces, so both receive Mango's configured open/close fade.
 
### Wallust (dynamic theming)
 
`wallust/wallust.toml` registers one template per app. Running wallust on an image renders each template and writes it to the target.
 
The installer deploys `wallust/`. Change the wallpaper and regenerate colors with:
 
```bash
~/.config/hypr/scripts/wall.sh /path/to/wallpaper.png
```
 
It runs `awww img`, `wallust run` and reloads Hyprland when active. The QuickShell picker also refreshes qutebrowser, VS Code and Pywalfox after changing wallpapers. The QuickShell notification center follows the new colors automatically.
 
After wallust runs:
 
- **Kitty, QuickShell, Rofi, Hyprland:** pick up the new colors on reload or next launch. QuickShell watches the generated Wallust palette.
- **Neovim:** run `:colorscheme wallust` (or restart Neovim) to load the new colors.
- **Vencord:** enable `wallust.theme.css` under Settings => Vencord => Themes.
- **btop:** set `color_theme = "wallust"` in `btop.conf` and restart btop.
- **Spicetify:** run `spicetify apply` to load the new `color.ini`.
 
### Waybar and QuickShell
 
```bash
qs -c wallpaper-picker -d
qs -c clipboard-picker -d
qs -c music-popup -d
```
 
The installer deploys Waybar and QuickShell configs. Waybar shows the status modules, and QuickShell provides their widgets. The wallpaper picker opens with `SUPER + W`; `SUPER + SHIFT + W` applies a random wallpaper. It previews images in a searchable grid, supports sorting by name, date added, file type and size, arrow-key navigation, Enter to apply, and F2 to rename while preserving the extension. Applying a wallpaper updates the background with awww and regenerates Wallust colors. Mango starts the optional transparent clock with the session; launch it manually with `quickshell --config desktop-clock`. It displays the time and date over the wallpaper and follows generated Wallust colors.
 
On Mango, the clipboard picker opens with `SUPER + C` and starts automatically with the clipboard watchers. It searches recent text and image entries, previews images, and supports arrow-key selection, Enter to copy, Delete to remove and `Ctrl + P` to pin or unpin. Pinned entries are kept separately in `~/.local/share/clipboard-pins`, survive history clearing and the 100-item recent-history limit, and are private to your user. Entries marked sensitive by the clipboard source are skipped. Install `cliphist`, `wl-clipboard` and `imagemagick`; the Mango autostart starts the watchers.

QuickShell also runs the notification center. Hovering the Waybar bell opens it and clicking pins it; `SUPER + N` toggles it. Notifications appear as larger popups below the bar and stay in the menu list. Cards support icons, actions and individual dismissal, with Do Not Disturb suppressing non-critical popups while keeping them in the list. Critical notifications remain until dismissed. Do not autostart SwayNC in this session; it would compete with QuickShell for desktop notifications.

### Hover popups
 
Hovering a Waybar module opens its popup, and it closes when the mouse leaves.
 
| Module | Popup |
| --- | --- |
| Media | Cover art on a spinning record, title, artist and playback controls |
| Volume | Volume slider, mute and output device; scroll on the icon to change volume |
| CPU | Usage, temperature, GPU usage and temperature, each with a usage bar; click to open btop |
| RAM | Used / total RAM and disk usage for /, each with a usage bar; click to open btop |
| Battery | Charge, time until full or empty, and power profile switcher |
| Bluetooth | Adapter power, scanning and device connections |
| Wi-Fi | Networks, scanning and password entry |
| Power | Lock, log out, restart and shut down |
| Notifications | QuickShell notification center; hover the bell to open, click to pin, toggle Do Not Disturb or clear all |
 
The music widget is a separate config; the others run with the wallpaper picker. The battery widget needs the power profiles service:
 
```bash
sudo systemctl enable --now power-profiles-daemon
```
 
Waybar has no hover events, so each popup uses an invisible area placed over its module. The positions are tuned to my bar and font. If yours differ, adjust the `hotRight` and `hotWidth` values. These variables tint the areas so you can see them:
 
| Variable | Popup |
| --- | --- |
| `MUSIC_DEBUG=1` | Music (`qs -c music-popup`) |
| `AUDIO_DEBUG=1` | Volume |
| `STATS_DEBUG=1` | CPU / RAM |
| `BATTERY_DEBUG=1` | Battery |
| `POWER_DEBUG=1` | Power |
| `HOVER_DEBUG=1` | Bluetooth and Wi-Fi |
 
The music widget reads its colors from the `music-widget.json` wallust template, registered under `[templates]` in `wallust.toml`:
 
```toml
music = { template = "music-widget.json", target = "~/.cache/wallust/music-widget.json" }
```
 
### Syncing configs back to the repo
 
```bash
fish scripts/sync-dots.fish -n   # preview
fish scripts/sync-dots.fish      # copy
```
 
It copies new and changed files from `~/.config` into the matching repo folders. It never deletes or commits, so review `git status` before committing.
 
### Dotfile profile switcher
 
The installer links the helper scripts in `~/.local/bin`; launch the profile switcher with `SUPER + ALT + O`:
 
```bash
dotfile-switcher
```
 
Add an HTTPS or SSH Git repository, choose only the supported app configs you want to try, then apply them. The switcher keeps the original configs under `~/.local/share/dotfile-switcher/backups`; choose **Restore my original configs** to switch back. It imports repository files without running install scripts and limits changes to selected folders such as `hypr`, `mango`, `waybar`, `kitty`, `nvim`, `fish`, and `rofi` under `~/.config`. Reload the apps you want to try manually. Config files themselves are still untrusted code: only apply and launch configs from repositories you trust. Profiles are kept separately under `~/.local/share/dotfile-switcher/profiles`.
 
### Rofi
 
The installer deploys the Rofi config. Open the launcher with `rofi -show drun`.
 
### kitty
 
The installer deploys the kitty config. Run wallust once to generate `colors-kitty.conf` before the first launch.
 
### qutebrowser
 
The installer deploys the [qutebrowser](https://qutebrowser.org/) config, stylesheet, startpage, bookmarks and userscripts.
 
Credit for the qutebrowser config i used as template: [nathanWorkout](https://github.com/nathanWorkout/Qutebrowser-config).
 
### Neovim
 
The installer deploys `nvim/`, a [LazyVim](https://www.lazyvim.org/) setup. Plugins install on first launch. You need Neovim 0.11 or newer and the tools from the [dependencies](#dependencies) list.
 
```bash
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
 
The installer deploys `yazi/`, the [Yazi](https://yazi-rs.github.io/) file manager config.
 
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
 
Keybinds (vim):
 
| Key | Action |
| --- | --- |
| `l` | `smart-enter`: open files and enter folders with one key |
| `T` | `toggle-pane`: maximize the preview pane |
| `c` | `chmod`: change permissions |
| `r` | `rename`: rename files |
 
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
 
Follow the [Spicetify install instructions](https://spicetify.app/docs/getting-started). The installer deploys this repo's Spicetify config; then apply the theme:
 
```bash
spicetify config current_theme wallust color_scheme wallust
spicetify apply
```
 
Themes: `Ziro`, `caelestia`, `marketplace`, `Sleek` and the wallust-driven `wallust` theme. To use another one, change `current_theme` (and `color_scheme` if the theme has several).
 
> [!WARNING]
> `config-xpui.ini` contains absolute paths from my machine (for example `prefs_path` and `spotify_path`). Don't copy it over your own config. Compare it and keep your paths.
 
### Vencord
 
The installer deploys the Vencord config. Enable `wallust.theme.css` under Settings → Vencord → Themes. Vesktop and Flatpak installs may use different config folders.
 
## NixOS
 
On NixOS the Linux configs are linked by a flake using [Home Manager](https://github.com/nix-community/home-manager). Each program has its own module in `modules/`, and `flake.nix` exposes them together as `homeManagerModules.default`.
 
The modules use `mkOutOfStoreSymlink`, so `~/.config/<name>` points straight at the cloned repo instead of a read-only copy in the Nix store. This is needed because wallust and waypaper write into those folders. Edits to the config files apply immediately, and `home-manager switch` is only needed after changing a `.nix` file.
 
> [!IMPORTANT]
> The modules expect the repo at `~/dot-files`. The Home Manager configuration reads `USER` and `HOME` from the environment, so evaluate it with `--impure` and use your username as the configuration name.
 
### 1. System config
 
Add this to `/etc/nixos/configuration.nix` and run `sudo nixos-rebuild switch`:
 
```nix
{ config, pkgs, ... }:
{
  programs.hyprland.enable = true;
  programs.git.enable = true;
  programs.firefox.enable = true;
 
  # Needed for `nix run`, flakes, discord, vscode, ...
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.config.allowUnfree = true;
 
  fonts.packages = with pkgs; [ nerd-fonts.jetbrains-mono ];
 
  # Makes Electron/Chromium apps use Wayland
  environment.sessionVariables.NIXOS_OZONE_WL = "1";
}
```
 
### 2. Clone and apply
 
```bash
git clone https://github.com/vijfkebabs/dot-files.git ~/dot-files
cd ~/dot-files
git add -A    # flakes only see files tracked by git
nix run --impure home-manager/master -- switch --flake ".#$(id -un)" --impure
```
 
If Home Manager complains that an existing folder "would be clobbered", move or remove the old folder first (for example `rm -rf ~/.config/kitty` after saving anything you need), or use `-b backup` to keep a copy.
 
After the first run, `programs.home-manager.enable = true` provides the command:
 
```bash
home-manager switch --flake ~/dot-files#$(id -un) --impure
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
 
Copy or symlink its files to `~/.config/fastfetch/`.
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

 
## Notes
 
- These configs are tailored to my own setup and preferences. Feel free to fork and adapt them.
- There is no guarantee they will work for everyone since they are only tested on Arch Linux and NixOS, and they may break your setup.
- Use these dotfiles at your own risk.
 

## License

This repository is available under the terms of the [MIT License](LICENSE).
