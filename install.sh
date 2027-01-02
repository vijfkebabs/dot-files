#!/usr/bin/env bash

# Usage:
#   ./install.sh               # symlink everything (default, recommended)
#   ./install.sh --copy        # copy files instead of symlinking
#   ./install.sh --move        # move files out of the repo (destructive to the repo!)
#   ./install.sh --dry-run     # test what would happen, change nothing
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOT_FILES_DIR="${DOT_FILES_DIR:-$SCRIPT_DIR}"

MODE="symlink"   # symlink | copy | move
DRY_RUN=0

# ---------------------------------------------------------------------------
# What gets deployed where: ["item in repo"]="destination relative to $HOME"
# ---------------------------------------------------------------------------
declare -A CONFIG_MAP=(
  ["btop"]=".config/btop"
  ["fastfetch"]=".config/fastfetch"
  ["fish"]=".config/fish"
  ["gtk-3.0"]=".config/gtk-3.0"
  ["gtk-4.0"]=".config/gtk-4.0"
  ["hypr"]=".config/hypr"
  ["kitty"]=".config/kitty"
  ["librewolf"]=".config/librewolf"
  ["mango"]=".config/mango"
  ["nvim"]=".config/nvim"
  ["quickshell"]=".config/quickshell"
  ["qutebrowser"]=".config/qutebrowser"
  ["rofi"]=".config/rofi"
  ["scripts"]=".config/scripts"
  ["spicetify"]=".config/spicetify"
  ["swaync"]=".config/swaync"
  ["Vencord"]=".config/Vencord"
  ["wallust"]=".config/wallust"
  ["waybar"]=".config/waybar"
  ["waypaper"]=".config/waypaper"
  ["yazi"]=".config/yazi"
)

LOCAL_BIN_SCRIPTS=(
  "audio-control"
  "bluetooth-control"
  "clipboard-control"
  "dotfile-switcher"
  "list-wallpapers"
  "rename-wallpaper"
  "toggle-audio-menu"
  "toggle-bluetooth-menu"
  "toggle-power-menu"
  "toggle-wifi-menu"
  "wifi-control"
)

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
log_info() { printf '\033[1;34m[INFO ]\033[0m %s\n' "$*"; }
log_ok()   { printf '\033[1;32m[ OK  ]\033[0m %s\n' "$*"; }
log_warn() { printf '\033[1;33m[WARN ]\033[0m %s\n' "$*"; }
log_err()  { printf '\033[1;31m[ERR  ]\033[0m %s\n' "$*" >&2; }

usage() {
  sed -n '2,15p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

# Run a command, or just print it in dry-run mode.
run() {
  if (( DRY_RUN )); then
    printf '         (dry-run) %s\n' "$*"
  else
    "$@"
  fi
}

backup() {
  local target="$1"
  if [[ -e "$target" || -L "$target" ]]; then
    local stamp backup_path
    stamp="$(date +%Y%m%d-%H%M%S)"
    backup_path="${target}.bak.${stamp}"
    log_warn "Backing up existing $target -> $backup_path"
    run mv "$target" "$backup_path" || return 1
  fi
}

# Return codes: 0 = deployed, 2 = skipped, anything else = failed.
deploy_item() {
  local name="$1" dest_rel="$2"
  local source="$DOT_FILES_DIR/$name"
  local target="$HOME/$dest_rel"

  if [[ ! -e "$source" ]]; then
    log_warn "Source not found, skipping: $source"
    return 2
  fi

  # Already linked? Nothing to do.
  if [[ "$MODE" == symlink && -L "$target" \
        && "$(readlink -f "$target")" == "$(readlink -f "$source")" ]]; then
    log_info "already linked  $dest_rel"
    return 2
  fi

  run mkdir -p "$(dirname "$target")" || return 1
  backup "$target" || return 1

  case "$MODE" in
    symlink)
      run ln -sfn "$source" "$target" || return 1
      log_ok "linked   $dest_rel  <-  $name"
      ;;
    copy)
      run cp -r "$source" "$target" || return 1
      log_ok "copied   $name  ->  $dest_rel"
      ;;
    move)
      run mv "$source" "$target" || return 1
      log_ok "moved    $name  ->  $dest_rel"
      ;;
  esac
}

deploy_local_helper() {
  local name="$1"
  local source="$HOME/.config/scripts/$name"
  local target="$HOME/.local/bin/$name"
  local link="../../.config/scripts/$name"

  if (( ! DRY_RUN )) && [[ ! -e "$source" ]]; then
    log_warn "Installed helper not found, skipping: $source"
    return 2
  fi

  if [[ -L "$target" && "$(readlink "$target")" == "$link" ]]; then
    log_info "already linked  .local/bin/$name"
    return 2
  fi

  run mkdir -p "$(dirname "$target")" || return 1
  backup "$target" || return 1
  run ln -sfn "$link" "$target" || return 1
  log_ok "linked   .local/bin/$name  ->  .config/scripts/$name"
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
main() {
  local arg
  for arg in "$@"; do
    case "$arg" in
      --symlink|--link|symlink|links|ln) MODE="symlink" ;;
      --copy|copy|cp)                    MODE="copy"    ;;
      --move|move|mv)                    MODE="move"    ;;
      --dry-run|-n)                      DRY_RUN=1      ;;
      -h|--help)                         usage; exit 0  ;;
      *)
        log_err "Unknown option: $arg"
        usage
        exit 1
        ;;
    esac
  done

  if [[ ! -d "$DOT_FILES_DIR" ]]; then
    log_err "Dot-files directory not found: $DOT_FILES_DIR"
    exit 1
  fi

  log_info "Dot-files dir : $DOT_FILES_DIR"
  log_info "Home          : $HOME"
  log_info "Mode          : $MODE$( (( DRY_RUN )) && echo ' (dry-run)' )"
  if [[ "$MODE" == move ]]; then
    log_warn "move mode takes files OUT of the repo; a second run will find nothing."
  fi
  echo

  local deployed=0 skipped=0 failed=0 name rc

  # Sorted so output is the same on every run.
  while IFS= read -r name; do
    rc=0
    deploy_item "$name" "${CONFIG_MAP[$name]}" || rc=$?
    case "$rc" in
      0) deployed=$((deployed + 1)) ;;
      2) skipped=$((skipped + 1))   ;;
      *) failed=$((failed + 1)); log_err "Failed: $name" ;;
    esac
  done < <(printf '%s\n' "${!CONFIG_MAP[@]}" | sort)

  for name in "${LOCAL_BIN_SCRIPTS[@]}"; do
    rc=0
    deploy_local_helper "$name" || rc=$?
    case "$rc" in
      0) deployed=$((deployed + 1)) ;;
      2) skipped=$((skipped + 1))   ;;
      *) failed=$((failed + 1)); log_err "Failed helper: $name" ;;
    esac
  done

  echo
  log_info "Done. Deployed: $deployed, Skipped: $skipped, Failed: $failed"

  (( failed == 0 ))
}

main "$@"