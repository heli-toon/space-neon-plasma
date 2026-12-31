#!/usr/bin/env bash
# Space Neon Plasma Minimal - Automated KDE Plasma Installer

set -e

# Color definitions for output
GREEN='\033[0;32m'
ORANGE='\033[0;33m'
NC='\033[0m' # No Color

BACKUP=false
FORCE_GTK=false

usage() {
    cat <<'EOF'
Usage: ./install.sh [--backup] [--force-gtk]

  --backup      Snapshot files the installer will touch into
                ~/.local/share/space-neon-backup/<date>/ first
  --force-gtk   Deploy GTK CSS even outside a KDE Plasma session
  -h, --help    Show this help
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        --backup) BACKUP=true ;;
        --force-gtk) FORCE_GTK=true ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Error: unknown option: $1" >&2; usage >&2; exit 1 ;;
    esac
    shift
done

echo -e "${ORANGE}========================================${NC}"
echo -e "${ORANGE} Installing Space Neon Plasma Minimal Theme... ${NC}"
echo -e "${ORANGE}========================================${NC}"

# Define target directories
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

# Get current script directory. If the script is being executed directly from a
# raw GitHub URL, bootstrap the repo into a temp directory first so the theme
# assets are still available.
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
if [ ! -f "$SCRIPT_DIR/color-schemes/SpaceNeonPlasmaMinimal.colors" ]; then
    echo -e "${ORANGE}[~] Bootstrapping theme files from GitHub...${NC}"
    TMP_REPO_DIR="$(mktemp -d)"

    if command -v git >/dev/null 2>&1; then
        if git clone --depth 1 --branch "$REPO_BRANCH" "https://github.com/${REPO_OWNER}/${REPO_NAME}.git" "$TMP_REPO_DIR" >/dev/null 2>&1; then
            SCRIPT_DIR="$TMP_REPO_DIR"
        else
            rm -rf "$TMP_REPO_DIR"
            TMP_REPO_DIR=""
        fi
    fi

    if [ -z "$TMP_REPO_DIR" ] || [ ! -f "$TMP_REPO_DIR/color-schemes/SpaceNeonPlasmaMinimal.colors" ]; then
        TMP_REPO_DIR="$(mktemp -d)"
        if command -v curl >/dev/null 2>&1; then
            ARCHIVE_URL="https://github.com/${REPO_OWNER}/${REPO_NAME}/archive/refs/heads/${REPO_BRANCH}.tar.gz"
            ARCHIVE_PATH="$(mktemp)"
            curl -fsSL "$ARCHIVE_URL" -o "$ARCHIVE_PATH"
            tar -xzf "$ARCHIVE_PATH" -C "$TMP_REPO_DIR" --strip-components=1
            rm -f "$ARCHIVE_PATH"
        elif command -v wget >/dev/null 2>&1; then
            ARCHIVE_URL="https://github.com/${REPO_OWNER}/${REPO_NAME}/archive/refs/heads/${REPO_BRANCH}.tar.gz"
            ARCHIVE_PATH="$(mktemp)"
            wget -qO "$ARCHIVE_PATH" "$ARCHIVE_URL"
            tar -xzf "$ARCHIVE_PATH" -C "$TMP_REPO_DIR" --strip-components=1
            rm -f "$ARCHIVE_PATH"
        else
            echo -e "${ORANGE}[!] Neither git, curl, nor wget is available to bootstrap the theme repo.${NC}"
            exit 1
        fi

        if [ ! -f "$TMP_REPO_DIR/color-schemes/SpaceNeonPlasmaMinimal.colors" ]; then
            echo -e "${ORANGE}[!] Unable to download the theme repo. Clone the repo locally and run ./install.sh from there.${NC}"
            exit 1
        fi
        SCRIPT_DIR="$TMP_REPO_DIR"
    fi
fi

# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"

if $BACKUP; then
    space_neon_backup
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
_CURRENT_DE="${XDG_CURRENT_DESKTOP:-${DESKTOP_SESSION:-unknown}}"
_IS_KDE=false
case "${_CURRENT_DE,,}" in
    *kde*|*plasma*) _IS_KDE=true ;;
esac
if $FORCE_GTK; then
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
if ! command -v rofi >/dev/null 2>&1 && ! command -v rofi-wayland >/dev/null 2>&1; then
    echo "  Warning: rofi is not installed; Meta+Space launcher will not open until you install rofi (e.g. sudo apt install rofi)"
fi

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
if command -v kwriteconfig6 &> /dev/null; then
    kwriteconfig6 --file kdeglobals --group General --key ColorScheme "SpaceNeonPlasmaMinimal"
    kwriteconfig6 --file kdeglobals --group General --key AccentColor "255,107,0"
    kwriteconfig6 --file kdeglobals --group General --key accentColorFromWallpaper "false"
    kwriteconfig6 --file kdeglobals --group General --key font "$FONT_VALUE"
    kwriteconfig6 --file kdeglobals --group General --key fixed "$FONT_VALUE"
    kwriteconfig6 --file kdeglobals --group General --key menuFont "$FONT_VALUE"
    kwriteconfig6 --file kdeglobals --group General --key toolBarFont "$FONT_TOOLBAR"
    kwriteconfig6 --file kdeglobals --group General --key toolbarFont "$FONT_TOOLBAR"
    kwriteconfig6 --file kdeglobals --group General --key activeFont "$FONT_VALUE"
    kwriteconfig6 --file kdeglobals --group General --key smallFont "$FONT_SMALL"
    kwriteconfig6 --file kdeglobals --group General --key smallestReadableFont "$FONT_SMALL"
    kwriteconfig6 --file kdeglobals --group General --key desktopFont "$FONT_VALUE"
    kwriteconfig6 --file kdeglobals --group WM --key activeFont "$FONT_VALUE"
    kwriteconfig6 --file kdeglobals --group WM --key inactiveFont "$FONT_VALUE"
    kwriteconfig6 --file ksplashrc --group KSplash --key Theme "SpaceNeonSplash"
    kwriteconfig6 --file ksplashrc --group KSplash --key Engine "KSplashQML"
elif command -v kwriteconfig5 &> /dev/null; then
    kwriteconfig5 --file kdeglobals --group General --key ColorScheme "SpaceNeonPlasmaMinimal"
    kwriteconfig5 --file kdeglobals --group General --key AccentColor "255,107,0"
    kwriteconfig5 --file kdeglobals --group General --key accentColorFromWallpaper "false"
    kwriteconfig5 --file kdeglobals --group General --key font "$FONT_VALUE"
    kwriteconfig5 --file kdeglobals --group General --key fixed "$FONT_VALUE"
    kwriteconfig5 --file kdeglobals --group General --key menuFont "$FONT_VALUE"
    kwriteconfig5 --file kdeglobals --group General --key toolBarFont "$FONT_TOOLBAR"
    kwriteconfig5 --file kdeglobals --group General --key toolbarFont "$FONT_TOOLBAR"
    kwriteconfig5 --file kdeglobals --group General --key activeFont "$FONT_VALUE"
    kwriteconfig5 --file kdeglobals --group General --key smallFont "$FONT_SMALL"
    kwriteconfig5 --file kdeglobals --group General --key smallestReadableFont "$FONT_SMALL"
    kwriteconfig5 --file kdeglobals --group General --key desktopFont "$FONT_VALUE"
    kwriteconfig5 --file kdeglobals --group WM --key activeFont "$FONT_VALUE"
    kwriteconfig5 --file kdeglobals --group WM --key inactiveFont "$FONT_VALUE"
    kwriteconfig5 --file ksplashrc --group KSplash --key Theme "SpaceNeonSplash"
    kwriteconfig5 --file ksplashrc --group KSplash --key Engine "KSplashQML"
else
    echo "[!] kwriteconfig5/6 not found — color scheme file was copied but not auto-applied."
fi

# YAMIS icon theme selection
if [ -f "$ICON_DIR/YAMIS/index.theme" ]; then
    if command -v kwriteconfig6 &> /dev/null; then
        kwriteconfig6 --file kdeglobals --group Icons --key Theme "YAMIS"
    elif command -v kwriteconfig5 &> /dev/null; then
        kwriteconfig5 --file kdeglobals --group Icons --key Theme "YAMIS"
    fi
else
    echo "[!] YAMIS is not installed. Install it from System Settings → Icons → Get New…, then re-run this script."
fi

# Apply SpaceNeonPlasmaMinimal Plasma theme, Global theme & Aurorae window decoration
if command -v kwriteconfig6 &> /dev/null; then
    kwriteconfig6 --file plasmarc --group Theme --key name "SpaceNeonPlasmaMinimal"
    kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key library "org.kde.kwin.aurorae"
    kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme "__aurorae__svg__SpaceNeonPlasmaMinimal"
elif command -v kwriteconfig5 &> /dev/null; then
    kwriteconfig5 --file plasmarc --group Theme --key name "SpaceNeonPlasmaMinimal"
    kwriteconfig5 --file kwinrc --group org.kde.kdecoration2 --key library "org.kde.kwin.aurorae"
    kwriteconfig5 --file kwinrc --group org.kde.kdecoration2 --key theme "__aurorae__svg__SpaceNeonPlasmaMinimal"
fi

if command -v lookandfeeltool &> /dev/null; then
    lookandfeeltool -a SpaceNeonPlasmaMinimal 2>/dev/null || true
fi

# Reload KWin to apply instantly
echo -e "${GREEN}[+] Reloading window manager...${NC}"
if command -v qdbus6 &> /dev/null; then
    qdbus6 org.kde.KWin /KWin org.kde.KWin.reconfigure 2>/dev/null || true
elif command -v qdbus &> /dev/null; then
    qdbus org.kde.KWin /KWin org.kde.KWin.reconfigure 2>/dev/null || true
fi

# Refresh Plasma so it re-reads the font configuration
if command -v qdbus6 &> /dev/null; then
    qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.refreshCurrentShell 2>/dev/null || true
elif command -v qdbus &> /dev/null; then
    qdbus org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.refreshCurrentShell 2>/dev/null || true
fi

echo -e "${ORANGE}========================================${NC}"
echo -e "${GREEN} Success! SpaceNeonPlasmaMinimal installed and applied. ${NC}"
echo -e "${ORANGE}========================================${NC}"
echo "Note: some apps (GTK, Konsole profile selection) may need a restart to pick up the new theme.
To use the SDDM login theme, go to System Settings > Startup and Shutdown > Login Screen (SDDM) and select 'Space Neon Plasma Minimal'."
