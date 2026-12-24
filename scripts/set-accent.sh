#!/usr/bin/env bash
# Space Neon Plasma Minimal - accent colour switcher.
#
# Rewrites every accent token in the repository so the theme stays
# reproducible from source. Re-run ./deploy.sh afterwards to apply.
#
# Usage:
#   scripts/set-accent.sh ember        # #FF6B00 (default)
#   scripts/set-accent.sh ice          # #00D4FF
#   scripts/set-accent.sh vapor        # #C77DFF
#   scripts/set-accent.sh matrix       # #38FF8A
#   scripts/set-accent.sh carbon       # #E5E5E5
#   scripts/set-accent.sh '#00D4FF'    # any RRGGBB value
#   scripts/set-accent.sh --dry-run ice
#   scripts/set-accent.sh --list
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

declare -A VARIANTS=(
    [ember]="FF6B00"
    [ice]="00D4FF"
    [vapor]="C77DFF"
    [matrix]="38FF8A"
    [carbon]="E5E5E5"
)

# Files that carry hard-coded accent colours. Documentation is intentionally
# left alone; it describes the default Ember palette.
TARGETS=(
    "color-schemes/SpaceNeonPlasmaMinimal.colors"
    "plasma/desktoptheme/SpaceNeonPlasmaMinimal/colors"
    "plasma/look-and-feel/SpaceNeonPlasmaMinimal/contents/defaults"
    "plasma/look-and-feel/SpaceNeonPlasmaMinimal/contents/splash/Splash.qml"
    "plasma/look-and-feel/SpaceNeonSplash/contents/splash/Splash.qml"
    "gtk/gtk-3.0/gtk.css"
    "gtk/gtk-4.0/gtk.css"
    "konsole/SpaceNeonPlasmaMinimal.colorscheme"
    "rofi/config.rasi"
    "sddm/SpaceNeonSDDM/themes/SpaceNeonPlasmaMinimal/Main.qml"
    "install.sh"
    "deploy.sh"
)

usage() {
    cat <<'EOF'
Usage:
  scripts/set-accent.sh ember        # #FF6B00 (default)
  scripts/set-accent.sh ice          # #00D4FF
  scripts/set-accent.sh vapor        # #C77DFF
  scripts/set-accent.sh matrix       # #38FF8A
  scripts/set-accent.sh carbon       # #E5E5E5
  scripts/set-accent.sh '#00D4FF'    # any RRGGBB value
  scripts/set-accent.sh --dry-run ice
  scripts/set-accent.sh --list
EOF
}

list_variants() {
    echo "Built-in accent variants:"
    for name in ember ice vapor matrix carbon; do
        printf '  %-8s #%s\n' "$name" "${VARIANTS[$name]}"
    done
}

DRY_RUN=false
if [[ "${1:-}" == "--dry-run" ]]; then
    DRY_RUN=true
    shift
fi

case "${1:-}" in
    ""|-h|--help)
        usage
        exit 0
        ;;
    --list)
        list_variants
        exit 0
        ;;
esac

arg="$1"
key="${arg,,}"
if [[ -n "${VARIANTS[$key]:-}" ]]; then
    hex="${VARIANTS[$key]}"
    label="variant '$key'"
else
    hex="${arg#\#}"
    hex="${hex// /}"
    label="custom"
fi

if [[ ! "$hex" =~ ^[0-9A-Fa-f]{6}$ ]]; then
    echo "Error: '$arg' is not a built-in variant or a 6-digit RRGGBB hex colour." >&2
    echo >&2
    list_variants >&2
    echo >&2
    echo "Custom example: scripts/set-accent.sh '#00D4FF'" >&2
    exit 1
fi

hex_lower="${hex,,}"
hex_upper="${hex^^}"
r=$((16#${hex_upper:0:2}))
g=$((16#${hex_upper:2:2}))
b=$((16#${hex_upper:4:2}))
rgb="$r,$g,$b"

# Read the current accent from the source of truth so repeated runs can find
# and replace whichever variant is active right now.
colors_file="$REPO_DIR/color-schemes/SpaceNeonPlasmaMinimal.colors"
old_rgb="$(sed -n 's/^AccentColor=\([0-9][0-9]*,[0-9][0-9]*,[0-9][0-9]*\).*/\1/p' "$colors_file" | head -n 1)"
if [[ -z "$old_rgb" ]]; then
    echo "Error: could not read the current AccentColor from $colors_file" >&2
    exit 1
fi
IFS=, read -r old_r old_g old_b <<< "$old_rgb"
old_hex="$(printf '%02X%02X%02X' "$((10#$old_r))" "$((10#$old_g))" "$((10#$old_b))")"

if [[ "$old_rgb" == "$rgb" ]]; then
    echo "Accent is already #$hex_lower ($rgb)."
    exit 0
fi

echo "Switching accent $label: #$old_hex ($old_rgb) -> #$hex_lower ($rgb)"
updated=0
for rel in "${TARGETS[@]}"; do
    file="$REPO_DIR/$rel"
    if [[ ! -f "$file" ]]; then
        echo "  warning: missing file, skipped: $rel" >&2
        continue
    fi
    if ! grep -qiE "(#${old_hex}|${old_rgb})" "$file"; then
        continue
    fi
    if $DRY_RUN; then
        echo "  would update: $rel"
    else
        case "$rel" in
            sddm/*) new_hex="#${hex_upper}" ;;
            *)      new_hex="#${hex_lower}" ;;
        esac
        sed -i -e "s/${old_rgb}/${rgb}/g" -e "s/#${old_hex}/${new_hex}/gI" "$file"
        echo "  updated: $rel"
    fi
    updated=$((updated + 1))
done

if $DRY_RUN; then
    echo "Dry run: $updated file(s) would be updated. No files changed."
else
    echo "Updated $updated file(s). Re-run ./deploy.sh to apply to your desktop."
fi
