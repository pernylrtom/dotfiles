#!/usr/bin/env bash
# Dotfiles installer for CachyOS + MangoWC + Dux Modular Shell (DMS).
# Installs user dotfiles, optionally packages/services/shell/root configs.
set -Eeuo pipefail

REPO_URL="${DOTFILES_REPO_URL:-https://github.com/pernylrtom/dotfiles.git}"
REPO_BRANCH="${DOTFILES_REPO_BRANCH:-main}"
REPO_ARCHIVE_URL="https://github.com/pernylrtom/dotfiles/archive/refs/heads/${REPO_BRANCH}.tar.gz"
ROOT_DEST="${ROOT_DEST:-/root}"

SCRIPT_DIR=""
if [[ -n "${BASH_SOURCE[0]:-}" ]]; then
  SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
fi

if [[ -n "$SCRIPT_DIR" && -f "$SCRIPT_DIR/home/.zshrc" && -f "$SCRIPT_DIR/install.sh" ]]; then
  REPO_DIR="$SCRIPT_DIR"
else
  REPO_DIR=""
fi

MODE="copy"
DO_PACKAGES=1
DO_SERVICES=1
DO_SHELL=1
DO_DCONF=1
DO_GROUPS=1
DO_ROOT=0
FULL_PACKAGES=0
DRY_RUN=0
ASSUME_YES=0
ALLOW_ROOT=0

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m  + %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33m  ! %s\033[0m\n' "$*" >&2; }
die()  { printf '\033[1;31m  x %s\033[0m\n' "$*" >&2; exit 1; }

ensure_repository() {
  if [[ -n "${REPO_DIR:-}" && -f "$REPO_DIR/home/.zshrc" && -f "$REPO_DIR/install.sh" ]]; then
    return 0
  fi

  REPO_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
  if [[ -f "$REPO_DIR/home/.zshrc" && -f "$REPO_DIR/install.sh" ]]; then
    ok "Using existing repository at $REPO_DIR"
    return 0
  fi

  log "Repository not found locally; fetching into $REPO_DIR"
  if command -v git >/dev/null 2>&1; then
    git clone --depth=1 --branch "$REPO_BRANCH" "$REPO_URL" "$REPO_DIR"
  elif command -v curl >/dev/null 2>&1 && command -v tar >/dev/null 2>&1; then
    local tmp
    tmp="$(mktemp -d)"
    curl -fsSL "$REPO_ARCHIVE_URL" | tar -xz -C "$tmp"
    mv "$tmp/dotfiles-${REPO_BRANCH}" "$REPO_DIR"
    rm -rf "$tmp"
  else
    die "git or curl+tar is required to fetch the repository."
  fi

  [[ -f "$REPO_DIR/home/.zshrc" && -f "$REPO_DIR/install.sh" ]] || die "Failed to fetch repository into $REPO_DIR"
  ok "Repository ready at $REPO_DIR"
}

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Installs the dotfiles from this repository into the current user's $HOME.

One-line install (clones into ~/dotfiles if needed, then runs this script):
  curl -fsSL https://raw.githubusercontent.com/pernylrtom/dotfiles/main/install.sh | bash
  curl -fsSL https://da.gd/polydots | bash
  curl -fsSL https://da.gd/polydots | bash -s -- --no-packages

Modes:
  --copy                 Copy files into $HOME (default, recommended)
  --link                 Symlink files from the repository into $HOME

Sections (all enabled by default):
  --no-packages          Do not install packages
  --full-packages        Install the full explicit package list, not just desktop.txt
  --no-services          Do not enable system services
  --no-shell             Do not change login shell / /etc/shells
  --no-groups            Do not add the user to the reference groups
  --no-dconf             Do not load system/dconf.ini
  --with-root            Also install optional root dotfiles (requires sudo)

Other:
  --dry-run              Show what would be done
  -y, --yes              Do not ask for confirmation
  --allow-root           Testing only: allow running with EUID 0
  -h, --help             Show this help

Examples:
  ./install.sh
  ./install.sh --link --no-services
  ./install.sh --no-packages --no-services --no-shell
  ./install.sh --with-root
EOF
}

while (($#)); do
  case "$1" in
    --copy)          MODE="copy" ;;
    --link)          MODE="link" ;;
    --no-packages)   DO_PACKAGES=0 ;;
    --full-packages) FULL_PACKAGES=1 ;;
    --no-services)   DO_SERVICES=0 ;;
    --no-shell)      DO_SHELL=0 ;;
    --no-groups)     DO_GROUPS=0 ;;
    --no-dconf)      DO_DCONF=0 ;;
    --with-root)     DO_ROOT=1 ;;
    --dry-run)       DRY_RUN=1 ;;
    -y|--yes)        ASSUME_YES=1 ;;
    --allow-root)    ALLOW_ROOT=1 ;;
    -h|--help)       usage; exit 0 ;;
    *)               die "Unknown option: $1 (try --help)" ;;
  esac
  shift
done

if (( EUID == 0 && ALLOW_ROOT == 0 )); then
  die "Do not run this script as root. Run it as your normal user; sudo is used where needed."
fi

[[ -n "${HOME:-}" ]] || die "HOME is not set."
ensure_repository
HOME_SRC="$REPO_DIR/home"
ROOT_SRC="$REPO_DIR/root"
PKG_DIR="$REPO_DIR/packages"
SYS_DIR="$REPO_DIR/system"
[[ -d "$HOME_SRC" ]] || die "home/ directory not found in $REPO_DIR"

CURRENT_USER="$(id -un)"
if [[ "$CURRENT_USER" == "root" ]]; then
  warn "Running as root with --allow-root. Files will be installed into $HOME."
fi

if ! grep -qiE '^(ID=cachyos|ID_LIKE=.*arch)' /etc/os-release 2>/dev/null; then
  warn "This repository targets CachyOS/Arch, but another OS was detected. Continuing."
fi

if (( DO_SERVICES || DO_PACKAGES || DO_SHELL || DO_GROUPS || DO_ROOT )); then
  if ! command -v sudo >/dev/null 2>&1 && (( EUID != 0 )); then
    die "sudo is required for packages/services/shell changes. Use --no-* flags to skip them."
  fi
fi

if (( DO_PACKAGES )) && ! command -v pacman >/dev/null 2>&1; then
  die "pacman not found. Use --no-packages or install on Arch/CachyOS."
fi

if (( ! ASSUME_YES )); then
  cat <<EOF
This will install dotfiles into:
  $HOME

Mode: $MODE
Packages: $([[ $DO_PACKAGES == 1 ]] && echo "yes ($([[ $FULL_PACKAGES == 1 ]] && echo full || echo desktop) + AUR)" || echo "no")
System services: $([[ $DO_SERVICES == 1 ]] && echo "yes" || echo "no")
Shell/groups: $([[ $DO_SHELL == 1 ]] && echo "yes" || echo "no") / $([[ $DO_GROUPS == 1 ]] && echo "yes" || echo "no")
dconf: $([[ $DO_DCONF == 1 ]] && echo "yes" || echo "no")
Root dotfiles: $([[ $DO_ROOT == 1 ]] && echo "yes" || echo "no")

Existing files are backed up under:
  ${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles-backup/
EOF
  if (( DRY_RUN )); then
    echo "Dry run: no changes will be made."
  fi
  answer=""
  if { : </dev/tty; } 2>/dev/null; then
    # Works both for ./install.sh and for `curl ... | bash`.
    read -r -p "Continue? [Y/n] " answer </dev/tty || answer=""
  else
    warn "No TTY available; continuing automatically."
    answer="y"
  fi
  case "${answer:-y}" in
    y|Y|yes|YES) ;;
    *) echo "Aborted."; exit 0 ;;
  esac
fi

run() {
  if (( DRY_RUN )); then
    printf '  [dry-run] %s\n' "$*"
  else
    "$@"
  fi
}

BACKUP_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

backup_item() {
  local dst="$1" rel="$2"
  [[ -e "$dst" || -L "$dst" ]] || return 0
  local target="$BACKUP_DIR/$rel"
  if (( DRY_RUN )); then
    printf '  [dry-run] backup %s -> %s\n' "$dst" "$target"
    return 0
  fi
  mkdir -p "$(dirname "$target")"
  cp -a -- "$dst" "$target"
}

install_tree() {
  local src_root="$1" dst_root="$2" src rel dst
  while IFS= read -r -d '' src; do
    rel="${src#"$src_root"/}"
    [[ "$(basename -- "$rel")" == ".gitkeep" ]] && continue
    dst="$dst_root/$rel"

    if [[ -d "$src" && ! -L "$src" ]]; then
      if (( DRY_RUN )); then
        printf '  [dry-run] mkdir -p %s\n' "$dst"
      else
        mkdir -p -- "$dst"
        chmod --reference="$src" -- "$dst" 2>/dev/null || true
      fi
      continue
    fi

    backup_item "$dst" "$rel"

    if (( DRY_RUN )); then
      printf '  [dry-run] install %s -> %s (%s)\n' "$src" "$dst" "$MODE"
      continue
    fi

    mkdir -p -- "$(dirname -- "$dst")"
    rm -rf -- "$dst"
    if [[ -L "$src" ]]; then
      # Preserve systemd/package symlinks as links, regardless of mode.
      cp -a -- "$src" "$dst"
    elif [[ "$MODE" == "link" ]]; then
      ln -s -- "$src" "$dst"
    else
      cp -a -- "$src" "$dst"
    fi
    ok "$rel"
  done < <(find "$src_root" -mindepth 1 -print0 | sort -z)
}

install_packages_from() {
  local list="$1" mode="$2"
  [[ -f "$list" ]] || { warn "Package list not found: $list"; return 0; }

  local pkgs=() p
  mapfile -t pkgs < <(grep -vE '^[[:space:]]*(#|$)' "$list")
  ((${#pkgs[@]})) || return 0

  local missing=()
  for p in "${pkgs[@]}"; do
    if ! pacman -Qq "$p" >/dev/null 2>&1; then
      missing+=("$p")
    fi
  done

  if ((${#missing[@]} == 0)); then
    ok "All packages from $(basename "$list") are already installed"
    return 0
  fi

  log "Installing ${#missing[@]} package(s) from $(basename "$list")"
  printf '  %s\n' "${missing[*]}"

  if (( DRY_RUN )); then
    printf '  [dry-run] %s %s\n' "$mode" "${missing[*]}"
    return 0
  fi

  case "$mode" in
    pacman)
      sudo pacman -S --needed --noconfirm "${missing[@]}"
      ;;
    yay)
      if ! command -v yay >/dev/null 2>&1; then
        warn "yay not found. Install yay, then run: yay -S --needed --noconfirm ${missing[*]}"
        return 0
      fi
      yay -S --needed --noconfirm "${missing[@]}"
      ;;
    *) warn "Unknown package manager: $mode" ;;
  esac
}

install_packages() {
  log "Installing packages"
  if (( FULL_PACKAGES )); then
    install_packages_from "$PKG_DIR/pacman-explicit.txt" pacman
  else
    install_packages_from "$PKG_DIR/desktop.txt" pacman
  fi
  install_packages_from "$PKG_DIR/aur.txt" yay
}

enable_system_services() {
  local list="$SYS_DIR/services-system.txt"
  [[ -f "$list" ]] || return 0

  log "Enabling system services"
  local unit
  while IFS= read -r unit; do
    unit="${unit%%#*}"
    unit="$(xargs <<<"$unit" 2>/dev/null || true)"
    [[ -n "$unit" ]] || continue

    local load_state
    load_state="$(systemctl show "$unit" --property=LoadState --value 2>/dev/null || true)"
    if [[ "$load_state" != "loaded" ]]; then
      warn "Unit not found (skipped): $unit"
      continue
    fi

    if systemctl is-enabled --quiet "$unit" 2>/dev/null; then
      ok "$unit already enabled"
    else
      run sudo systemctl enable --now "$unit" || warn "Failed to enable $unit"
    fi
  done < "$list"
}

setup_user_dirs() {
  local dir
  for dir in Desktop Documents Downloads Music Pictures Public Templates Videos Projects; do
    run mkdir -p -- "$HOME/$dir"
  done
}

load_dconf() {
  [[ -f "$SYS_DIR/dconf.ini" ]] || return 0
  if ! command -v dconf >/dev/null 2>&1; then
    warn "dconf not found; skipping dconf.ini"
    return 0
  fi
  log "Loading dconf settings"
  if (( DRY_RUN )); then
    printf '  [dry-run] dconf load / < %s\n' "$SYS_DIR/dconf.ini"
    return 0
  fi
  if ! dconf load / < "$SYS_DIR/dconf.ini"; then
    warn "dconf load failed (is a user D-Bus session running?). Load it manually later:"
    warn "  dconf load / < $SYS_DIR/dconf.ini"
  fi
}

setup_groups() {
  [[ -f "$SYS_DIR/groups.txt" ]] || return 0
  log "Checking supplementary groups"
  local group current_groups
  current_groups=" $(id -nG) "
  while IFS= read -r group; do
    group="${group%%#*}"
    group="$(xargs <<<"$group" 2>/dev/null || true)"
    [[ -n "$group" ]] || continue
    getent group "$group" >/dev/null 2>&1 || continue
    if [[ "$current_groups" == *" $group "* ]]; then
      ok "Group already present: $group"
    else
      run sudo usermod -aG "$group" "$CURRENT_USER" || warn "Failed to add group $group"
    fi
  done < "$SYS_DIR/groups.txt"
}

setup_shell() {
  local zsh="/usr/sbin/zsh"
  [[ -x "$zsh" ]] || zsh="$(command -v zsh || true)"
  if [[ -z "$zsh" || ! -x "$zsh" ]]; then
    warn "zsh not found; skipping shell setup"
    return 0
  fi

  log "Setting login shell to $zsh"
  if ! grep -qx -- "$zsh" /etc/shells 2>/dev/null; then
    run sh -c "printf '%s\n' '$zsh' | sudo tee -a /etc/shells >/dev/null"
  else
    ok "$zsh is already in /etc/shells"
  fi

  local current_shell
  current_shell="$(getent passwd "$CURRENT_USER" | cut -d: -f7)"
  if [[ "$current_shell" == "$zsh" ]]; then
    ok "Login shell is already $zsh"
  else
    run sudo chsh -s "$zsh" "$CURRENT_USER" || warn "chsh failed; change the shell manually"
  fi
}

install_root_configs() {
  [[ -d "$ROOT_SRC" ]] || return 0
  log "Installing optional root dotfiles"

  if (( DRY_RUN )); then
    printf '  [dry-run] copy %s/. -> %s/\n' "$ROOT_SRC" "$ROOT_DEST"
    printf '  [dry-run] clone powerlevel10k into %s/powerlevel10k if missing\n' "$ROOT_DEST"
    return 0
  fi

  local ts backup
  ts="$(date +%Y%m%d-%H%M%S)"
  backup="$ROOT_DEST/.dotfiles-backup/$ts"
  sudo mkdir -p "$backup"
  local f
  for f in .zshrc .p10k.zsh .zshenv; do
    if sudo test -e "$ROOT_DEST/$f"; then
      sudo cp -a -- "$ROOT_DEST/$f" "$backup/$f" || true
    fi
  done

  sudo mkdir -p "$ROOT_DEST/.config/fuzzel" "$ROOT_DEST/.local/bin"
  sudo cp -a -- "$ROOT_SRC/." "$ROOT_DEST/"
  sudo chown root:root "$ROOT_DEST/.config" "$ROOT_DEST/.local"
  sudo chown -R root:root "$ROOT_DEST/.config/fuzzel" "$ROOT_DEST/.local/bin"
  sudo chown root:root "$ROOT_DEST/.zshrc" "$ROOT_DEST/.p10k.zsh" "$ROOT_DEST/.zshenv"

  if [[ ! -d "$ROOT_DEST/powerlevel10k" ]]; then
    if command -v git >/dev/null 2>&1; then
      sudo git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$ROOT_DEST/powerlevel10k" || \
        warn "Could not clone powerlevel10k for root"
    else
      warn "git not found; install it and clone powerlevel10k into $ROOT_DEST/powerlevel10k"
    fi
  else
    ok "Root powerlevel10k already exists"
  fi
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

log "Installing home dotfiles into $HOME ($MODE mode)"
install_tree "$HOME_SRC" "$HOME"

setup_user_dirs

if (( DO_DCONF )); then
  load_dconf
fi

if (( DO_PACKAGES )); then
  install_packages
fi

if (( DO_SERVICES )); then
  enable_system_services
  ok "User services: dms.service and xdg-desktop-autostart.target are enabled through ~/.config/systemd/user"
fi

if (( DO_GROUPS )); then
  setup_groups
fi

if (( DO_SHELL )); then
  setup_shell
fi

if (( DO_ROOT )); then
  install_root_configs
fi

if (( DRY_RUN )); then
  log "Dry run finished. Nothing was changed."
  exit 0
fi

log "Done."
cat <<EOF

Backups (if any): $BACKUP_DIR

Next steps:
  1. Log out and log back in (or reboot) so ly/DMS/Mango pick up the configs.
  2. If ly@tty2.service is enabled, the graphical login will start on tty2.
     Otherwise start the compositor manually: mango
  3. Clash Verge subscriptions, Brave profile, SSH/GPG keys are not stored in
     this repository. Restore them manually. See docs/post-install.md.
EOF
