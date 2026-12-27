#!/usr/bin/env bash
# Space Neon Plasma Minimal - uninstaller.
# Removes installed theme files and restores the latest --backup snapshot,
# if one exists.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"

GREEN='\033[0;32m'
ORANGE='\033[0;33m'
NC='\033[0m'

DRY_RUN=false
ASSUME_YES=false
RESTORE=true
BACKUP_DIR=""
LIST_BACKUPS=false
SUDO=""
SYSTEM_CHANGED=false

usage() {
    cat <<'EOF'
Usage: ./uninstall.sh [options]

Removes Space Neon Plasma Minimal from the current user account. If a backup
created with `install.sh --backup` or `deploy.sh --backup` exists, the newest
one is restored first; otherwise theme files are removed and theme keys unset.

Options:
  --backup-dir DIR   Restore from a specific backup directory
  --no-restore       Skip restoring the backup; only remove theme files
  --list-backups     List available backups and exit
  --dry-run          Show what would be removed/restored without changing anything
  -y, --yes          Do not ask for confirmation
  -h, --help         Show this help
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        --dry-run) DRY_RUN=true ;;
        -y|--yes) ASSUME_YES=true ;;
        --no-restore) RESTORE=false ;;
        --list-backups) LIST_BACKUPS=true ;;
        --backup-dir)
            shift
            if [ $# -eq 0 ]; then
                echo "Error: --backup-dir requires a directory." >&2
                exit 1
            fi
            BACKUP_DIR="$1"
            ;;
        --backup-dir=*) BACKUP_DIR="${1#*=}" ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Error: unknown option: $1" >&2; usage >&2; exit 1 ;;
    esac
    shift
done

list_backups() {
    local backup_dir found=false
    if [ -d "$SPACE_NEON_BACKUP_ROOT" ]; then
        for backup_dir in "$SPACE_NEON_BACKUP_ROOT"/*; do
            [ -d "$backup_dir" ] || continue
            [ -f "$backup_dir/manifest.tsv" ] || continue
            printf '%s\n' "$backup_dir"
            found=true
        done
    fi
    if [ "$found" = false ]; then
        echo "No backups found in $SPACE_NEON_BACKUP_ROOT."
    fi
}

if $LIST_BACKUPS; then
    list_backups
    exit 0
fi

if [ "$RESTORE" = false ]; then
    BACKUP_DIR=""
elif [ -n "$BACKUP_DIR" ]; then
    BACKUP_DIR="${BACKUP_DIR%/}"
    if [ ! -f "$BACKUP_DIR/manifest.tsv" ]; then
        echo "Error: $BACKUP_DIR is not a Space Neon backup (manifest.tsv missing)." >&2
        exit 1
    fi
else
    BACKUP_DIR="$(space_neon_latest_backup || true)"
fi

if [ -z "$BACKUP_DIR" ]; then
    echo -e "${ORANGE}[!] No backup found in $SPACE_NEON_BACKUP_ROOT.${NC}"
    echo "    Theme files will be removed and theme keys unset, but files that"
    echo "    were overwritten during installation cannot be restored."
fi

if ! $DRY_RUN && ! $ASSUME_YES && [ -t 0 ]; then
    echo "This will remove Space Neon Plasma Minimal from this user account."
    if [ -n "$BACKUP_DIR" ]; then
        echo "Existing files will be restored from: $BACKUP_DIR"
    fi
    read -r -p "Continue? [y/N] " answer
    case "$answer" in
        y|Y|yes|YES) ;;
        *) echo "Aborted."; exit 0 ;;
    esac
fi

declare -A IN_BACKUP=()

backup_has() {
    local kind="$1" rel="$2"
    [ -n "${IN_BACKUP["$kind:$rel"]:-}" ]
}

if [ -n "$BACKUP_DIR" ]; then
    while IFS=$'\t' read -r kind rel; do
        [ -n "${kind:-}" ] || continue
        [ -n "${rel:-}" ] || continue
        IN_BACKUP["$kind:$rel"]=1
    done < "$BACKUP_DIR/manifest.tsv"
fi

ensure_sudo() {
    local path="$1"

    if [ "$(id -u)" -eq 0 ] || [ -w "$(dirname "$path")" ]; then
        SUDO=""
        return 0
    fi
    if [ -n "$SUDO" ]; then
        return 0
    fi
    if command -v sudo >/dev/null 2>&1; then
        if sudo -n true 2>/dev/null; then
            SUDO="sudo"
            return 0
        fi
        if [ -t 0 ]; then
            echo -e "${ORANGE}[~] System-wide SDDM/font cleanup needs sudo.${NC}"
            if sudo -v; then
                SUDO="sudo"
                return 0
            fi
        fi
    fi
    return 1
}

restore_home_entry() {
    local rel="$1"
    local src="$BACKUP_DIR/home/$rel"
    local dest="$HOME/$rel"

    if [ ! -e "$src" ] && [ ! -L "$src" ]; then
        echo "  warning: backup entry missing, skipped: $src" >&2
        return 0
    fi
    echo -e "${GREEN}[+] Restoring $dest${NC}"
    if $DRY_RUN; then
        return 0
    fi
    rm -rf -- "$dest"
    mkdir -p -- "$(dirname "$dest")"
    cp -a -- "$src" "$dest"
}

restore_system_entry() {
    local rel="$1"
    local src="$BACKUP_DIR/system/$rel"
    local dest="/$rel"

    if [ ! -e "$src" ] && [ ! -L "$src" ]; then
        echo "  warning: backup entry missing, skipped: $src" >&2
        return 0
    fi
    echo -e "${GREEN}[+] Restoring $dest${NC}"
    if $DRY_RUN; then
        return 0
    fi
    if ! ensure_sudo "$dest"; then
        echo -e "${ORANGE}[!] sudo unavailable; restore manually:${NC}"
        echo "    sudo rm -rf -- '$dest' && sudo mkdir -p '$(dirname "$dest")' && sudo cp -a -- '$src' '$dest'"
        return 0
    fi
    $SUDO rm -rf -- "$dest"
    $SUDO mkdir -p -- "$(dirname "$dest")"
    $SUDO cp -a -- "$src" "$dest"
    SYSTEM_CHANGED=true
}

remove_home_path() {
    local path="$1"
    if [ ! -e "$path" ] && [ ! -L "$path" ]; then
        return 0
    fi
    echo -e "${ORANGE}[-] Removing $path${NC}"
    if ! $DRY_RUN; then
        rm -rf -- "$path"
    fi
}

delete_kde_key() {
    local file="$1" group="$2" key="$3"
    local bin=""

    [ -f "$file" ] || return 0
    if command -v kwriteconfig6 >/dev/null 2>&1; then
        bin="kwriteconfig6"
    elif command -v kwriteconfig5 >/dev/null 2>&1; then
        bin="kwriteconfig5"
    else
        return 0
    fi
    if $DRY_RUN; then
        echo "    would unset [$group] $key in $(basename "$file")"
    else
        "$bin" --file "$file" --group "$group" --key "$key" --delete 2>/dev/null || true
    fi
}

# Restore every item recorded in the backup manifest.
if [ -n "$BACKUP_DIR" ]; then
    echo -e "${GREEN}[+] Restoring files from $BACKUP_DIR${NC}"
    while IFS=$'\t' read -r kind rel; do
        [ -n "${kind:-}" ] || continue
        [ -n "${rel:-}" ] || continue
        case "$kind" in
            home) restore_home_entry "$rel" ;;
            system) restore_system_entry "$rel" ;;
        esac
    done < "$BACKUP_DIR/manifest.tsv"
fi

# Remove theme-owned user files that did not exist before the backup (or all
# of them when no restore is happening).
while IFS= read -r path; do
    [ -n "$path" ] || continue
    rel="${path#"$HOME"/}"
    if backup_has home "$rel"; then
        continue
    fi
    remove_home_path "$path"
done < <(space_neon_home_paths)

# Remove system-wide theme files not restored from a backup.
while IFS= read -r path; do
    [ -n "$path" ] || continue
    rel="${path#/}"
    if backup_has system "$rel"; then
        continue
    fi
    if [ ! -e "$path" ] && [ ! -L "$path" ]; then
        continue
    fi
    echo -e "${ORANGE}[-] Removing $path${NC}"
    if $DRY_RUN; then
        continue
    fi
    if ! ensure_sudo "$path"; then
        echo -e "${ORANGE}[!] sudo unavailable; remove manually:${NC}"
        echo "    sudo rm -rf -- '$path'"
        continue
    fi
    $SUDO rm -rf -- "$path"
    SYSTEM_CHANGED=true
done < <(space_neon_system_paths)

# Unset theme keys from KDE config files that were not restored from backup.
for rel in .config/kdeglobals .config/ksplashrc .config/plasmarc .config/kwinrc .config/kglobalshortcutsrc; do
    if backup_has home "$rel"; then
        continue
    fi
    path="$HOME/$rel"
    [ -f "$path" ] || continue
    case "$rel" in
        .config/kglobalshortcutsrc)
            delete_kde_key "$path" "space-neon-launcher.desktop" _launch
            delete_kde_key "$path" "space-neon-launcher.desktop" _k_friendly_name
            ;;
        .config/kdeglobals)
            for key in ColorScheme AccentColor accentColorFromWallpaper \
                       font fixed menuFont toolBarFont toolbarFont activeFont \
                       smallFont smallestReadableFont desktopFont; do
                delete_kde_key "$path" General "$key"
            done
            delete_kde_key "$path" WM activeFont
            delete_kde_key "$path" WM inactiveFont
            delete_kde_key "$path" Icons Theme
            ;;
        .config/ksplashrc)
            delete_kde_key "$path" KSplash Theme
            delete_kde_key "$path" KSplash Engine
            ;;
        .config/plasmarc)
            delete_kde_key "$path" Theme name
            ;;
        .config/kwinrc)
            delete_kde_key "$path" org.kde.kdecoration2 library
            delete_kde_key "$path" org.kde.kdecoration2 theme
            ;;
    esac
done

# Remove the GTK font override if settings.ini was not restored from backup.
for rel in .config/gtk-3.0/settings.ini .config/gtk-4.0/settings.ini; do
    if backup_has home "$rel"; then
        continue
    fi
    path="$HOME/$rel"
    [ -f "$path" ] || continue
    if grep -q '^gtk-font-name=JetBrainsMono Nerd Font Mono' "$path"; then
        echo -e "${ORANGE}[-] Removing theme font override from $path${NC}"
        if ! $DRY_RUN; then
            sed -i '/^gtk-font-name=JetBrainsMono Nerd Font Mono/d' "$path"
        fi
    fi
done

if $DRY_RUN; then
    echo -e "${ORANGE}Dry run complete. No changes were made.${NC}"
    exit 0
fi

echo -e "${GREEN}[+] Refreshing desktop caches...${NC}"
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    [ -d "$HOME/.local/share/icons/hicolor" ] && gtk-update-icon-cache -f -t "$HOME/.local/share/icons/hicolor" >/dev/null 2>&1 || true
    [ -d "$HOME/.local/share/icons/YAMIS" ] && gtk-update-icon-cache -f -t "$HOME/.local/share/icons/YAMIS" >/dev/null 2>&1 || true
fi
kbuildsycoca6 --noincremental >/dev/null 2>&1 || kbuildsycoca5 --noincremental >/dev/null 2>&1 || true
fc-cache -f >/dev/null 2>&1 || true
if [ "$SYSTEM_CHANGED" = true ] && command -v fc-cache >/dev/null 2>&1; then
    if [ "$(id -u)" -eq 0 ]; then
        fc-cache -f >/dev/null 2>&1 || true
    elif [ -n "$SUDO" ]; then
        $SUDO fc-cache -f >/dev/null 2>&1 || true
    fi
fi
if command -v qdbus6 >/dev/null 2>&1; then
    qdbus6 org.kde.KWin /KWin org.kde.KWin.reconfigure >/dev/null 2>&1 || true
    qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.refreshCurrentShell >/dev/null 2>&1 || true
elif command -v qdbus >/dev/null 2>&1; then
    qdbus org.kde.KWin /KWin org.kde.KWin.reconfigure >/dev/null 2>&1 || true
    qdbus org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.refreshCurrentShell >/dev/null 2>&1 || true
fi

echo -e "${ORANGE}========================================${NC}"
echo -e "${GREEN} Space Neon Plasma Minimal uninstalled. ${NC}"
echo -e "${ORANGE}========================================${NC}"
if [ -n "$BACKUP_DIR" ]; then
    echo "Restored previous files from: $BACKUP_DIR"
    echo "The backup was kept; delete it manually if it is no longer needed."
fi
echo "Log out and back in so applications pick up the restored theme."
echo "If the Space Neon wallpaper or SDDM login theme was selected, choose another one in System Settings."
