#!/usr/bin/env bash
# Space Neon Plasma Minimal - shared helpers.
# Sourced by install.sh, deploy.sh, and uninstall.sh.

# Overridable for testing.
SPACE_NEON_BACKUP_ROOT="${SPACE_NEON_BACKUP_ROOT:-$HOME/.local/share/space-neon-backup}"
SPACE_NEON_SDDM_THEME="${SPACE_NEON_SDDM_THEME:-/usr/share/sddm/themes/SpaceNeonPlasmaMinimal}"
SPACE_NEON_SYSTEM_FONT_DIR="${SPACE_NEON_SYSTEM_FONT_DIR:-/usr/local/share/fonts/JetBrainsMonoNerdFontMono}"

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

# Bind space-neon-launcher to Meta+Space in KDE's global shortcut system.
# The launcher .desktop file carries X-KDE-Shortcuts, and the explicit
# kglobalshortcutsrc entry makes the binding active immediately on Plasma 5.27
# and Plasma 6 (whose KWin picks up new command shortcuts at startup).
space_neon_bind_launcher_shortcut() {
    local applications_dir="$HOME/.local/share/applications"
    local desktop_file="$applications_dir/space-neon-launcher.desktop"
    local writeconfig=""

    [ -f "$desktop_file" ] || return 0

    if command -v kwriteconfig6 >/dev/null 2>&1; then
        writeconfig="kwriteconfig6"
    elif command -v kwriteconfig5 >/dev/null 2>&1; then
        writeconfig="kwriteconfig5"
    fi

    if [ -n "$writeconfig" ]; then
        "$writeconfig" --file kglobalshortcutsrc \
            --group "space-neon-launcher.desktop" \
            --key "_launch" "Meta+Space,Meta+Space,Space Neon Launcher"
        "$writeconfig" --file kglobalshortcutsrc \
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
