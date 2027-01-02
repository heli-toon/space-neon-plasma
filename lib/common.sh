#!/usr/bin/env bash
# Space Neon Plasma Minimal - shared helpers and install/deploy core.
# Sourced by install.sh, deploy.sh, and uninstall.sh.

# Color definitions for output
GREEN='\033[0;32m'
ORANGE='\033[0;33m'
NC='\033[0m' # No Color

# Overridable for testing.
SPACE_NEON_BACKUP_ROOT="${SPACE_NEON_BACKUP_ROOT:-$HOME/.local/share/space-neon-backup}"
SPACE_NEON_SDDM_THEME="${SPACE_NEON_SDDM_THEME:-/usr/share/sddm/themes/SpaceNeonPlasmaMinimal}"
SPACE_NEON_SYSTEM_FONT_DIR="${SPACE_NEON_SYSTEM_FONT_DIR:-/usr/local/share/fonts/JetBrainsMonoNerdFontMono}"

# Target directories and shared configuration for the installer.
COLOR_DIR="$HOME/.local/share/color-schemes"
GTK3_DIR="$HOME/.config/gtk-3.0"
GTK4_DIR="$HOME/.config/gtk-4.0"
KONSOLE_DIR="$HOME/.local/share/konsole"
PLASMA_THEME_DIR="$HOME/.local/share/plasma/desktoptheme"
PLASMA_LOOKANDFEEL_DIR="$HOME/.local/share/plasma/look-and-feel"
WALLPAPER_DIR="$HOME/.local/share/wallpapers/SpaceNeonPlasmaMinimal/contents/images"
SDDM_THEME_NAME="SpaceNeonPlasmaMinimal"
SDDM_SYSTEM_THEME_DIR="/usr/share/sddm/themes"
ICON_DIR="$HOME/.local/share/icons"
ROFI_DIR="$HOME/.config/rofi"
BIN_DIR="$HOME/.local/bin"
APPLICATIONS_DIR="$HOME/.local/share/applications"
FONT_VALUE="JetBrainsMono Nerd Font Mono,10,-1,5,50,0,0,0,0,0"
FONT_TOOLBAR="JetBrainsMono Nerd Font Mono,9,-1,5,50,0,0,0,0,0"
FONT_SMALL="JetBrainsMono Nerd Font Mono,8,-1,5,50,0,0,0,0,0"
SCALABLE_ICON_DIR="$HOME/.local/share/icons/hicolor/scalable/apps"
REPO_OWNER="${SPACE_NEON_REPO_OWNER:-heli-toon}"
REPO_NAME="${SPACE_NEON_REPO_NAME:-space-neon-plasma}"
REPO_BRANCH="${SPACE_NEON_REPO_BRANCH:-master}"

# Font setup — the theme's fonts only work when the family is actually installed.
FONT_FAMILY="JetBrainsMono Nerd Font Mono"
FONT_URL="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip"
FONT_DIR="$HOME/.local/share/fonts/JetBrainsMonoNerdFontMono"
FONTCONF_DIR="$HOME/.config/fontconfig/conf.d"

# CLI options (populated by space_neon_parse_args).
BACKUP=false
FORCE_GTK=false
ACCENT_FROM_WALLPAPER=false
ROFI_MODE="ask"

space_neon_usage() {
    local prog="${1:-install.sh}"
    cat <<EOF
Usage: ./$prog [options]

  --backup                  Snapshot files the installer will touch into
                            ~/.local/share/space-neon-backup/<date>/ first
  --force-gtk               Deploy GTK CSS even outside a KDE Plasma session
  --accent-from-wallpaper   Use Plasma 6's accent-from-wallpaper setting
                            (off by default; keeps the fixed orange accent)
  --install-rofi            Install the rofi package without asking if missing
  --no-rofi                 Do not ask to install rofi; only warn if missing
  -h, --help                Show this help
EOF
}

space_neon_parse_args() {
    local prog="$1"
    shift

    BACKUP=false
    FORCE_GTK=false
    ACCENT_FROM_WALLPAPER=false
    ROFI_MODE="ask"

    while [ $# -gt 0 ]; do
        case "$1" in
            --backup) BACKUP=true ;;
            --force-gtk) FORCE_GTK=true ;;
            --accent-from-wallpaper) ACCENT_FROM_WALLPAPER=true ;;
            --install-rofi) ROFI_MODE="yes" ;;
            --no-rofi|--no-install-rofi) ROFI_MODE="no" ;;
            -h|--help) space_neon_usage "$prog"; exit 0 ;;
            *) echo "Error: unknown option: $1" >&2; space_neon_usage "$prog" >&2; exit 1 ;;
        esac
        shift
    done
}

# Paths owned by the theme: the installer creates or replaces these, so an
# uninstall removes them unless a backup needs to be restored first.
space_neon_home_paths() {
    cat <<EOF
$HOME/.local/share/color-schemes/SpaceNeonPlasmaMinimal.colors
$HOME/.config/gtk-3.0/gtk.css
$HOME/.config/gtk-4.0/gtk.css
$HOME/.local/share/konsole/SpaceNeonPlasmaMinimal.colorscheme
$HOME/.local/share/plasma/desktoptheme/SpaceNeonPlasmaMinimal
$HOME/.local/share/plasma/look-and-feel/SpaceNeonPlasmaMinimal
$HOME/.local/share/plasma/look-and-feel/SpaceNeonSplash
$HOME/.local/share/wallpapers/SpaceNeonPlasmaMinimal
$HOME/.local/share/aurorae/themes/SpaceNeonPlasmaMinimal
$HOME/.config/rofi/config.rasi
$HOME/.local/bin/space-neon-launcher
$HOME/.local/share/applications/space-neon-launcher.desktop
$HOME/.local/share/icons/hicolor/scalable/apps/antigravity.svg
$HOME/.local/share/icons/hicolor/scalable/apps/antigravity-ide.svg
$HOME/.local/share/icons/hicolor/scalable/apps/com.antigravity.svg
$HOME/.local/share/icons/hicolor/scalable/apps/freedownloadmanager.svg
$HOME/.local/share/icons/hicolor/scalable/apps/fdm.svg
$HOME/.local/share/icons/hicolor/scalable/apps/start-here-kde.svg
$HOME/.local/share/icons/hicolor/scalable/apps/start-here.svg
$HOME/.local/share/icons/hicolor/scalable/apps/kde.svg
$HOME/.local/share/icons/antigravity.svg
$HOME/.local/share/icons/antigravity-ide.svg
$HOME/.local/share/icons/com.antigravity.svg
$HOME/.local/share/icons/freedownloadmanager.svg
$HOME/.local/share/icons/fdm.svg
$HOME/.local/share/icons/start-here-kde.svg
$HOME/.local/share/icons/start-here.svg
$HOME/.local/share/icons/kde.svg
$HOME/.local/share/icons/YAMIS/apps/scalable/freedownloadmanager.svg
$HOME/.local/share/icons/YAMIS/apps/scalable/fdm.svg
$HOME/.local/share/icons/YAMIS/places/scalable/start-here-kde.svg
$HOME/.local/share/icons/YAMIS/places/scalable/start-here.svg
$HOME/.local/share/icons/YAMIS/places/scalable/kde.svg
$HOME/.local/share/fonts/JetBrainsMonoNerdFontMono
$HOME/.config/fontconfig/conf.d/99-space-neon-fonts.conf
EOF
}

# Files the installer edits in place. They are backed up and restored, but
# deleted only through targeted cleanup when no backup is available.
space_neon_modified_home_paths() {
    cat <<EOF
$HOME/.config/kdeglobals
$HOME/.config/kglobalshortcutsrc
$HOME/.config/ksplashrc
$HOME/.config/plasmarc
$HOME/.config/kwinrc
$HOME/.config/gtk-3.0/settings.ini
$HOME/.config/gtk-4.0/settings.ini
EOF
}

# System-wide files copied by the installer (SDDM theme and greeter font).
space_neon_system_paths() {
    printf '%s\n' "$SPACE_NEON_SDDM_THEME" "$SPACE_NEON_SYSTEM_FONT_DIR"
}

_space_neon_backup_home_entry() {
    local backup_dir="$1"
    local path="$2"
    local manifest="$backup_dir/manifest.tsv"
    local rel dest

    [ -e "$path" ] || [ -L "$path" ] || return 0
    rel="${path#"$HOME"/}"
    [ "$rel" != "$path" ] || return 0
    dest="$backup_dir/home/$rel"
    if [ -e "$dest" ] || [ -L "$dest" ]; then
        return 0
    fi

    mkdir -p "$(dirname "$dest")"
    cp -a -- "$path" "$dest"
    printf 'home\t%s\n' "$rel" >> "$manifest"
}

_space_neon_backup_system_entry() {
    local backup_dir="$1"
    local path="$2"
    local manifest="$backup_dir/manifest.tsv"
    local rel dest

    [ -e "$path" ] || [ -L "$path" ] || return 0
    rel="${path#/}"
    dest="$backup_dir/system/$rel"
    if [ -e "$dest" ] || [ -L "$dest" ]; then
        return 0
    fi

    mkdir -p "$(dirname "$dest")"
    if cp -R -- "$path" "$dest" 2>/dev/null; then
        printf 'system\t%s\n' "$rel" >> "$manifest"
    else
        rm -rf -- "$dest"
        echo "  warning: could not back up $path (insufficient permissions)" >&2
    fi
}

# Snapshot the current state of every managed path before installing.
space_neon_backup() {
    local stamp backup_dir manifest path count suffix=1

    stamp="$(date +%Y-%m-%d_%H-%M-%S)"
    backup_dir="$SPACE_NEON_BACKUP_ROOT/$stamp"
    while [ -e "$backup_dir" ]; do
        backup_dir="$SPACE_NEON_BACKUP_ROOT/${stamp}_${suffix}"
        suffix=$((suffix + 1))
    done

    mkdir -p "$backup_dir/home" "$backup_dir/system"
    manifest="$backup_dir/manifest.tsv"
    : > "$manifest"

    while IFS= read -r path; do
        [ -n "$path" ] || continue
        _space_neon_backup_home_entry "$backup_dir" "$path"
    done < <(space_neon_home_paths; space_neon_modified_home_paths)

    for path in "$HOME"/.local/share/applications/antigravity*.desktop \
                "$HOME"/.local/share/applications/freedownloadmanager*.desktop \
                "$HOME"/.local/share/applications/fdm*.desktop; do
        _space_neon_backup_home_entry "$backup_dir" "$path"
    done

    while IFS= read -r path; do
        [ -n "$path" ] || continue
        _space_neon_backup_system_entry "$backup_dir" "$path"
    done < <(space_neon_system_paths)

    count="$(wc -l < "$manifest" | tr -d ' ')"
    printf 'created=%s\n' "$(date -Iseconds)" > "$backup_dir/info.txt"

    echo "[+] Backup created: $backup_dir"
    echo "    $count existing item(s) saved. Restore with ./uninstall.sh"
}

space_neon_have_kwriteconfig() {
    command -v kwriteconfig6 >/dev/null 2>&1 || command -v kwriteconfig5 >/dev/null 2>&1
}

space_neon_kwriteconfig() {
    if command -v kwriteconfig6 >/dev/null 2>&1; then
        kwriteconfig6 "$@"
    elif command -v kwriteconfig5 >/dev/null 2>&1; then
        kwriteconfig5 "$@"
    else
        return 1
    fi
}

# Bind space-neon-launcher to Meta+Space in KDE's global shortcut system.
# The launcher .desktop file carries X-KDE-Shortcuts, and the explicit
# kglobalshortcutsrc entry makes the binding active immediately on Plasma 5.27
# and Plasma 6 (whose KWin picks up new command shortcuts at startup).
space_neon_bind_launcher_shortcut() {
    local applications_dir="$HOME/.local/share/applications"
    local desktop_file="$applications_dir/space-neon-launcher.desktop"

    [ -f "$desktop_file" ] || return 0

    if space_neon_have_kwriteconfig; then
        space_neon_kwriteconfig --file kglobalshortcutsrc \
            --group "space-neon-launcher.desktop" \
            --key "_launch" "Meta+Space,Meta+Space,Space Neon Launcher"
        space_neon_kwriteconfig --file kglobalshortcutsrc \
            --group "space-neon-launcher.desktop" \
            --key "_k_friendly_name" "Space Neon Launcher"
    fi

    kbuildsycoca6 --noincremental >/dev/null 2>&1 || kbuildsycoca5 --noincremental >/dev/null 2>&1 || true

    # On Plasma 5 the kglobalaccel5 daemon only reads new bindings on startup.
    # Plasma 6 runs KGlobalAccel inside KWin, where a relogin activates them.
    if command -v kglobalaccel5 >/dev/null 2>&1 && pgrep -x kglobalaccel5 >/dev/null 2>&1; then
        pkill -x kglobalaccel5 2>/dev/null || true
        sleep 0.5
        setsid kglobalaccel5 >/dev/null 2>&1 &
    fi

    echo "  Bound space-neon-launcher to Meta+Space"
}

# Print the newest backup directory containing a manifest, if any.
space_neon_latest_backup() {
    local backup_dir latest=""

    [ -d "$SPACE_NEON_BACKUP_ROOT" ] || return 1
    for backup_dir in "$SPACE_NEON_BACKUP_ROOT"/*; do
        [ -d "$backup_dir" ] || continue
        [ -f "$backup_dir/manifest.tsv" ] || continue
        latest="$backup_dir"
    done
    [ -n "$latest" ] || return 1
    printf '%s\n' "$latest"
}

install_font() {
    if fc-list 2>/dev/null | grep -qi "JetBrainsMono Nerd Font Mono"; then
        return 0
    fi
    echo -e "${GREEN}[+] Installing $FONT_FAMILY...${NC}"
    if ! command -v curl >/dev/null 2>&1 || ! command -v unzip >/dev/null 2>&1; then
        echo -e "${ORANGE}[!] curl and unzip are required to install the font; skipping.${NC}"
        return 0
    fi
    mkdir -p "$FONT_DIR"
    local tmp_zip
    tmp_zip="$(mktemp)"
    if curl -fsSL "$FONT_URL" -o "$tmp_zip"; then
        unzip -o -j "$tmp_zip" 'JetBrainsMonoNerdFontMono-*.ttf' -d "$FONT_DIR" >/dev/null 2>&1 || true
        chmod 644 "$FONT_DIR"/*.ttf 2>/dev/null || true
        fc-cache -f "$HOME/.local/share/fonts" >/dev/null 2>&1 || true
    else
        echo -e "${ORANGE}[!] Could not download the font; UI text will keep its fallback font.${NC}"
    fi
    rm -f "$tmp_zip"
}

configure_fonts() {
    mkdir -p "$FONTCONF_DIR"
    cat > "$FONTCONF_DIR/99-space-neon-fonts.conf" <<'FONTCONF'
<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
<fontconfig>
  <alias><family>sans-serif</family><prefer><family>JetBrainsMono Nerd Font Mono</family></prefer></alias>
  <alias><family>serif</family><prefer><family>JetBrainsMono Nerd Font Mono</family></prefer></alias>
  <alias><family>monospace</family><prefer><family>JetBrainsMono Nerd Font Mono</family></prefer></alias>
</fontconfig>
FONTCONF
    fc-cache -f >/dev/null 2>&1 || true

    if command -v gsettings >/dev/null 2>&1; then
        gsettings set org.gnome.desktop.interface font-name "$FONT_FAMILY,  10" 2>/dev/null || true
        gsettings set org.gnome.desktop.interface document-font-name "$FONT_FAMILY,  10" 2>/dev/null || true
        gsettings set org.gnome.desktop.interface monospace-font-name "$FONT_FAMILY 10" 2>/dev/null || true
    fi

    # Keep GTK apps in sync, but only touch GTK config inside a Plasma session.
    if [ "${_IS_KDE:-false}" = true ]; then
        local gtk_settings
        for gtk_settings in "$GTK3_DIR/settings.ini" "$GTK4_DIR/settings.ini"; do
            [ -f "$gtk_settings" ] || continue
            if grep -q '^gtk-font-name=' "$gtk_settings"; then
                sed -i "s|^gtk-font-name=.*|gtk-font-name=$FONT_FAMILY,  10|" "$gtk_settings" || true
            else
                printf '\ngtk-font-name=%s,  10\n' "$FONT_FAMILY" >> "$gtk_settings"
            fi
        done
    fi
}

install_sddm_theme() {
    local src="$SCRIPT_DIR/sddm/SpaceNeonSDDM/themes/$SDDM_THEME_NAME"
    local dest_dir="$SDDM_SYSTEM_THEME_DIR"
    local dest="$dest_dir/$SDDM_THEME_NAME"
    local sudo_cmd=""
    local font_dest="/usr/local/share/fonts/JetBrainsMonoNerdFontMono"

    [ -d "$src" ] || return 0

    if [ "$(id -u)" -eq 0 ] || [ -w "$dest_dir" ]; then
        sudo_cmd=""
    elif command -v sudo >/dev/null 2>&1 && [ -t 0 ]; then
        echo -e "${ORANGE}[~] SDDM reads themes from $dest_dir, so installing the login theme needs sudo.${NC}"
        if sudo -v; then
            sudo_cmd="sudo"
        else
            echo -e "${ORANGE}[!] sudo authentication failed; skipping SDDM theme install.${NC}"
            return 0
        fi
    else
        echo -e "${ORANGE}[!] SDDM theme not installed (need root or an interactive sudo prompt).${NC}"
        echo "    sudo mkdir -p $dest_dir && sudo rm -rf $dest && sudo cp -rf \"$src\" $dest_dir/"
        return 0
    fi

    $sudo_cmd mkdir -p "$dest_dir"
    $sudo_cmd rm -rf "$dest"
    $sudo_cmd cp -rf "$src" "$dest_dir/"
    echo -e "${GREEN}[+] Installed SDDM theme to $dest${NC}"

    # The greeter runs as the sddm user, which may not see ~/.local/share/fonts.
    if [ -d "$FONT_DIR" ]; then
        if [ "$(id -u)" -eq 0 ] || [ -w "/usr/local/share/fonts" ] || [ -n "$sudo_cmd" ]; then
            $sudo_cmd mkdir -p /usr/local/share/fonts
            $sudo_cmd rm -rf "$font_dest"
            $sudo_cmd cp -rf "$FONT_DIR" "$font_dest"
            $sudo_cmd fc-cache -f >/dev/null 2>&1 || true
            echo -e "${GREEN}[+] Installed $FONT_FAMILY system-wide for SDDM${NC}"
        fi
    fi

    echo "    Select 'Space Neon Plasma Minimal' in System Settings > Startup and Shutdown > Login Screen (SDDM)."
}

space_neon_install_rofi_package() {
    local sudo_cmd=""

    if [ "$(id -u)" -ne 0 ]; then
        if command -v sudo >/dev/null 2>&1; then
            sudo_cmd="sudo"
        else
            echo -e "${ORANGE}[!] sudo is required to install the rofi package.${NC}"
            return 1
        fi
    fi

    if command -v apt-get >/dev/null 2>&1; then
        $sudo_cmd apt-get install -y rofi
    elif command -v dnf >/dev/null 2>&1; then
        $sudo_cmd dnf install -y rofi
    elif command -v yum >/dev/null 2>&1; then
        $sudo_cmd yum install -y rofi
    elif command -v pacman >/dev/null 2>&1; then
        $sudo_cmd pacman -S --noconfirm rofi
    elif command -v zypper >/dev/null 2>&1; then
        $sudo_cmd zypper --non-interactive install rofi
    elif command -v apk >/dev/null 2>&1; then
        $sudo_cmd apk add rofi
    elif command -v eopkg >/dev/null 2>&1; then
        $sudo_cmd eopkg install -y rofi
    elif command -v xbps-install >/dev/null 2>&1; then
        $sudo_cmd xbps-install -Sy rofi
    else
        echo -e "${ORANGE}[!] No supported package manager found to install rofi.${NC}"
        return 1
    fi
}

space_neon_ensure_rofi() {
    if command -v rofi >/dev/null 2>&1 || command -v rofi-wayland >/dev/null 2>&1; then
        return 0
    fi

    local mode="${ROFI_MODE:-ask}"
    local answer=""

    if [ "$mode" = "ask" ]; then
        if [ -t 0 ]; then
            echo -e "${ORANGE}[~] The Meta+Space launcher uses rofi, which is not installed.${NC}"
            read -r -p "  Install the rofi package now? [y/N] " answer || answer=""
            case "$answer" in
                y|Y|yes|YES) mode="yes" ;;
                *) mode="no" ;;
            esac
        else
            mode="no"
        fi
    fi

    if [ "$mode" = "yes" ]; then
        echo -e "${GREEN}[+] Installing the rofi package...${NC}"
        if space_neon_install_rofi_package; then
            if command -v rofi >/dev/null 2>&1 || command -v rofi-wayland >/dev/null 2>&1; then
                echo -e "${GREEN}[+] rofi installed.${NC}"
                return 0
            fi
        fi
        echo -e "${ORANGE}[!] Could not install rofi automatically.${NC}"
    fi

    echo "  Warning: rofi is not installed; Meta+Space launcher will not open until you install rofi (e.g. sudo apt install rofi)"
}

# Shared install/deploy flow. The only difference between install.sh and
# deploy.sh is how SCRIPT_DIR is located (remote bootstrap vs local wrapper).
space_neon_install_main() {
    local mode="${1:-install}"
    local accent_from_wallpaper="false"

    if [ "$mode" = "deploy" ]; then
        echo -e "${ORANGE}Deploying SpaceNeonPlasmaMinimal (local mode)...${NC}"
    else
        echo -e "${ORANGE}========================================${NC}"
        echo -e "${ORANGE} Installing Space Neon Plasma Minimal Theme... ${NC}"
        echo -e "${ORANGE}========================================${NC}"
    fi

    if [ "${BACKUP:-false}" = true ]; then
        space_neon_backup
    fi

    if [ "${ACCENT_FROM_WALLPAPER:-false}" = true ]; then
        accent_from_wallpaper="true"
    fi

    # Create directories if they don't exist
    mkdir -p "$COLOR_DIR" "$GTK3_DIR" "$GTK4_DIR" "$KONSOLE_DIR" "$PLASMA_THEME_DIR" "$PLASMA_LOOKANDFEEL_DIR" "$WALLPAPER_DIR" "$ICON_DIR" "$SCALABLE_ICON_DIR" "$ROFI_DIR" "$BIN_DIR" "$APPLICATIONS_DIR"

    # Copy configurations
    echo -e "${GREEN}[+] Copying color schemes, Plasma themes, icons...${NC}"
    cp -f "$SCRIPT_DIR/color-schemes/SpaceNeonPlasmaMinimal.colors" "$COLOR_DIR/"

    # GTK CSS files are session-global — they are read by every GTK app regardless
    # of which desktop environment is active. Only deploy them inside a KDE Plasma
    # session to avoid bleeding Space Neon colours into Xfce, Cinnamon, etc.
    # Pass --force-gtk to override this guard explicitly.
    local _CURRENT_DE _IS_KDE=false
    _CURRENT_DE="${XDG_CURRENT_DESKTOP:-${DESKTOP_SESSION:-unknown}}"
    case "${_CURRENT_DE,,}" in
        *kde*|*plasma*) _IS_KDE=true ;;
    esac
    if [ "${FORCE_GTK:-false}" = true ]; then
        _IS_KDE=true
    fi

    if $_IS_KDE; then
        echo -e "${GREEN}[+] Applying GTK overrides (KDE Plasma session detected)...${NC}"
        cp -f "$SCRIPT_DIR/gtk/gtk-3.0/gtk.css" "$GTK3_DIR/"
        cp -f "$SCRIPT_DIR/gtk/gtk-4.0/gtk.css" "$GTK4_DIR/"
    else
        echo -e "${ORANGE}[~] Skipping GTK CSS — not running inside KDE Plasma.${NC}"
        echo -e "${ORANGE}    Your Xfce/Cinnamon GTK theme is untouched.${NC}"
        echo -e "${ORANGE}    Re-run with --force-gtk to override this guard.${NC}"
    fi

    # Install the theme font and sync it to Fontconfig/GTK
    install_font
    configure_fonts

    [ -f "$SCRIPT_DIR/konsole/SpaceNeonPlasmaMinimal.colorscheme" ] && cp -f "$SCRIPT_DIR/konsole/SpaceNeonPlasmaMinimal.colorscheme" "$KONSOLE_DIR/"
    if [ -d "$SCRIPT_DIR/plasma/desktoptheme/SpaceNeonPlasmaMinimal" ]; then
        rm -rf "$PLASMA_THEME_DIR/SpaceNeonPlasmaMinimal"
        cp -rf "$SCRIPT_DIR/plasma/desktoptheme/SpaceNeonPlasmaMinimal" "$PLASMA_THEME_DIR/"
    fi
    if [ -d "$SCRIPT_DIR/plasma/look-and-feel/SpaceNeonPlasmaMinimal" ]; then
        rm -rf "$PLASMA_LOOKANDFEEL_DIR/SpaceNeonPlasmaMinimal"
        cp -rf "$SCRIPT_DIR/plasma/look-and-feel/SpaceNeonPlasmaMinimal" "$PLASMA_LOOKANDFEEL_DIR/"
    fi
    if [ -d "$SCRIPT_DIR/plasma/look-and-feel/SpaceNeonSplash" ]; then
        rm -rf "$PLASMA_LOOKANDFEEL_DIR/SpaceNeonSplash"
        cp -rf "$SCRIPT_DIR/plasma/look-and-feel/SpaceNeonSplash" "$PLASMA_LOOKANDFEEL_DIR/"
    fi
    [ -f "$SCRIPT_DIR/wallpapers/space-neon-orange-nebula.jpg" ] && cp -f "$SCRIPT_DIR/wallpapers/space-neon-orange-nebula.jpg" "$WALLPAPER_DIR/"
    install_sddm_theme
    if [ -d "$SCRIPT_DIR/aurorae/themes/SpaceNeonPlasmaMinimal" ]; then
        mkdir -p "$HOME/.local/share/aurorae/themes"
        rm -rf "$HOME/.local/share/aurorae/themes/SpaceNeonPlasmaMinimal"
        cp -rf "$SCRIPT_DIR/aurorae/themes/SpaceNeonPlasmaMinimal" "$HOME/.local/share/aurorae/themes/"
    fi
    [ -f "$SCRIPT_DIR/rofi/config.rasi" ] && cp -f "$SCRIPT_DIR/rofi/config.rasi" "$ROFI_DIR/config.rasi"
    [ -f "$SCRIPT_DIR/rofi/space-neon-launcher" ] && install -m 755 "$SCRIPT_DIR/rofi/space-neon-launcher" "$BIN_DIR/space-neon-launcher"
    [ -f "$SCRIPT_DIR/rofi/space-neon-launcher.desktop" ] && cp -f "$SCRIPT_DIR/rofi/space-neon-launcher.desktop" "$APPLICATIONS_DIR/"
    space_neon_bind_launcher_shortcut
    space_neon_ensure_rofi

    # Antigravity & Start Menu icon installation
    if [ -f "$SCRIPT_DIR/icons/antigravity.svg" ]; then
        cp -f "$SCRIPT_DIR/icons/antigravity.svg" "$SCALABLE_ICON_DIR/antigravity.svg"
        cp -f "$SCRIPT_DIR/icons/antigravity.svg" "$SCALABLE_ICON_DIR/antigravity-ide.svg"
        cp -f "$SCRIPT_DIR/icons/antigravity.svg" "$SCALABLE_ICON_DIR/com.antigravity.svg"
        cp -f "$SCRIPT_DIR/icons/antigravity.svg" "$ICON_DIR/antigravity.svg"
        cp -f "$SCRIPT_DIR/icons/antigravity.svg" "$ICON_DIR/antigravity-ide.svg"
        cp -f "$SCRIPT_DIR/icons/antigravity.svg" "$ICON_DIR/com.antigravity.svg"
    fi

    if [ -f "$SCRIPT_DIR/icons/freedownloadmanager.svg" ]; then
        cp -f "$SCRIPT_DIR/icons/freedownloadmanager.svg" "$SCALABLE_ICON_DIR/freedownloadmanager.svg"
        cp -f "$SCRIPT_DIR/icons/freedownloadmanager.svg" "$SCALABLE_ICON_DIR/fdm.svg"
        cp -f "$SCRIPT_DIR/icons/freedownloadmanager.svg" "$ICON_DIR/freedownloadmanager.svg"
        cp -f "$SCRIPT_DIR/icons/freedownloadmanager.svg" "$ICON_DIR/fdm.svg"
        [ -d "$ICON_DIR/YAMIS/apps/scalable" ] && cp -f "$SCRIPT_DIR/icons/freedownloadmanager.svg" "$ICON_DIR/YAMIS/apps/scalable/freedownloadmanager.svg"
        [ -d "$ICON_DIR/YAMIS/apps/scalable" ] && cp -f "$SCRIPT_DIR/icons/freedownloadmanager.svg" "$ICON_DIR/YAMIS/apps/scalable/fdm.svg"
    fi

    if [ -f "$SCRIPT_DIR/icons/start-here-kde.svg" ]; then
        cp -f "$SCRIPT_DIR/icons/start-here-kde.svg" "$SCALABLE_ICON_DIR/start-here-kde.svg"
        cp -f "$SCRIPT_DIR/icons/start-here-kde.svg" "$SCALABLE_ICON_DIR/start-here.svg"
        cp -f "$SCRIPT_DIR/icons/start-here-kde.svg" "$SCALABLE_ICON_DIR/kde.svg"
        cp -f "$SCRIPT_DIR/icons/start-here-kde.svg" "$ICON_DIR/start-here-kde.svg"
        cp -f "$SCRIPT_DIR/icons/start-here-kde.svg" "$ICON_DIR/start-here.svg"
        cp -f "$SCRIPT_DIR/icons/start-here-kde.svg" "$ICON_DIR/kde.svg"
        [ -d "$ICON_DIR/YAMIS/places/scalable" ] && cp -f "$SCRIPT_DIR/icons/start-here-kde.svg" "$ICON_DIR/YAMIS/places/scalable/start-here-kde.svg"
        [ -d "$ICON_DIR/YAMIS/places/scalable" ] && cp -f "$SCRIPT_DIR/icons/start-here-kde.svg" "$ICON_DIR/YAMIS/places/scalable/start-here.svg"
        [ -d "$ICON_DIR/YAMIS/places/scalable" ] && cp -f "$SCRIPT_DIR/icons/start-here-kde.svg" "$ICON_DIR/YAMIS/places/scalable/kde.svg"
    fi

    # Update desktop shortcuts for Antigravity and Free Download Manager if they exist
    local desktop_file user_desktop
    for desktop_file in "$APPLICATIONS_DIR"/antigravity*.desktop /usr/share/applications/antigravity*.desktop; do
        if [ -f "$desktop_file" ] && [ -w "$desktop_file" ]; then
            sed -i 's|^Icon=.*|Icon=antigravity|' "$desktop_file" 2>/dev/null || true
        fi
    done

    for desktop_file in "$APPLICATIONS_DIR"/freedownloadmanager*.desktop "$APPLICATIONS_DIR"/fdm*.desktop /usr/share/applications/freedownloadmanager*.desktop /usr/share/applications/fdm*.desktop; do
        if [ -f "$desktop_file" ]; then
            user_desktop="$APPLICATIONS_DIR/$(basename "$desktop_file")"
            if [ ! -f "$user_desktop" ]; then
                cp -f "$desktop_file" "$user_desktop" 2>/dev/null || true
            fi
            if [ -w "$user_desktop" ]; then
                sed -i 's|^Icon=.*|Icon=freedownloadmanager|' "$user_desktop" 2>/dev/null || true
            fi
        fi
    done

    # Update GTK & KDE icon caches
    gtk-update-icon-cache -f -t "$HOME/.local/share/icons/hicolor" 2>/dev/null || true
    gtk-update-icon-cache -f -t "$HOME/.local/share/icons/YAMIS" 2>/dev/null || true
    kbuildsycoca6 --noincremental 2>/dev/null || kbuildsycoca5 --noincremental 2>/dev/null || true

    # Apply KDE Color Scheme, Accent Color & Fonts programmatically (supports Plasma 5 & Plasma 6)
    echo -e "${GREEN}[+] Applying Space Neon Plasma Minimal Color Scheme, Orange Accent Color (255,107,0), and Fonts...${NC}"
    if space_neon_have_kwriteconfig; then
        space_neon_kwriteconfig --file kdeglobals --group General --key ColorScheme "SpaceNeonPlasmaMinimal"
        space_neon_kwriteconfig --file kdeglobals --group General --key AccentColor "255,107,0"
        space_neon_kwriteconfig --file kdeglobals --group General --key accentColorFromWallpaper "$accent_from_wallpaper"
        space_neon_kwriteconfig --file kdeglobals --group General --key font "$FONT_VALUE"
        space_neon_kwriteconfig --file kdeglobals --group General --key fixed "$FONT_VALUE"
        space_neon_kwriteconfig --file kdeglobals --group General --key menuFont "$FONT_VALUE"
        space_neon_kwriteconfig --file kdeglobals --group General --key toolBarFont "$FONT_TOOLBAR"
        space_neon_kwriteconfig --file kdeglobals --group General --key toolbarFont "$FONT_TOOLBAR"
        space_neon_kwriteconfig --file kdeglobals --group General --key activeFont "$FONT_VALUE"
        space_neon_kwriteconfig --file kdeglobals --group General --key smallFont "$FONT_SMALL"
        space_neon_kwriteconfig --file kdeglobals --group General --key smallestReadableFont "$FONT_SMALL"
        space_neon_kwriteconfig --file kdeglobals --group General --key desktopFont "$FONT_VALUE"
        space_neon_kwriteconfig --file kdeglobals --group WM --key activeFont "$FONT_VALUE"
        space_neon_kwriteconfig --file kdeglobals --group WM --key inactiveFont "$FONT_VALUE"
        space_neon_kwriteconfig --file ksplashrc --group KSplash --key Theme "SpaceNeonSplash"
        space_neon_kwriteconfig --file ksplashrc --group KSplash --key Engine "KSplashQML"
        if [ "$accent_from_wallpaper" = "true" ]; then
            echo "    Accent from wallpaper: enabled (Plasma 6 setting; off by default)."
        fi
    else
        echo "[!] kwriteconfig5/6 not found — color scheme file was copied but not auto-applied."
    fi

    # YAMIS icon theme selection
    if [ -f "$ICON_DIR/YAMIS/index.theme" ]; then
        if space_neon_have_kwriteconfig; then
            space_neon_kwriteconfig --file kdeglobals --group Icons --key Theme "YAMIS"
        fi
    else
        echo "[!] YAMIS is not installed. Install it from System Settings → Icons → Get New…, then re-run this script."
    fi

    # Apply SpaceNeonPlasmaMinimal Plasma theme, Global theme & Aurorae window decoration
    if space_neon_have_kwriteconfig; then
        space_neon_kwriteconfig --file plasmarc --group Theme --key name "SpaceNeonPlasmaMinimal"
        space_neon_kwriteconfig --file kwinrc --group org.kde.kdecoration2 --key library "org.kde.kwin.aurorae"
        space_neon_kwriteconfig --file kwinrc --group org.kde.kdecoration2 --key theme "__aurorae__svg__SpaceNeonPlasmaMinimal"
    fi

    if command -v lookandfeeltool >/dev/null 2>&1; then
        lookandfeeltool -a SpaceNeonPlasmaMinimal 2>/dev/null || true
    fi

    # Reload KWin to apply instantly
    echo -e "${GREEN}[+] Reloading window manager...${NC}"
    if command -v qdbus6 >/dev/null 2>&1; then
        qdbus6 org.kde.KWin /KWin org.kde.KWin.reconfigure 2>/dev/null || true
    elif command -v qdbus >/dev/null 2>&1; then
        qdbus org.kde.KWin /KWin org.kde.KWin.reconfigure 2>/dev/null || true
    fi

    # Refresh Plasma so it re-reads the font configuration
    if command -v qdbus6 >/dev/null 2>&1; then
        qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.refreshCurrentShell 2>/dev/null || true
    elif command -v qdbus >/dev/null 2>&1; then
        qdbus org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.refreshCurrentShell 2>/dev/null || true
    fi

    if [ "$mode" = "deploy" ]; then
        echo -e "${GREEN}Done. Space Neon Plasma Minimal theme deployed locally.${NC}"
        echo "To use the SDDM login theme, select 'Space Neon Plasma Minimal' in System Settings > Startup and Shutdown > Login Screen (SDDM)."
    else
        echo -e "${ORANGE}========================================${NC}"
        echo -e "${GREEN} Success! SpaceNeonPlasmaMinimal installed and applied. ${NC}"
        echo -e "${ORANGE}========================================${NC}"
        echo "Note: some apps (GTK, Konsole profile selection) may need a restart to pick up the new theme.
To use the SDDM login theme, go to System Settings > Startup and Shutdown > Login Screen (SDDM) and select 'Space Neon Plasma Minimal'."
    fi
}
