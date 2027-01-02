#!/usr/bin/env bash
# Space Neon Plasma Minimal - Automated KDE Plasma Installer

set -e

REPO_OWNER="${SPACE_NEON_REPO_OWNER:-heli-toon}"
REPO_NAME="${SPACE_NEON_REPO_NAME:-space-neon-plasma}"
REPO_BRANCH="${SPACE_NEON_REPO_BRANCH:-master}"

# Get current script directory. If the script is being executed directly from a
# raw GitHub URL, bootstrap the repo into a temp directory first so the theme
# assets are still available.
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
if [ ! -f "$SCRIPT_DIR/color-schemes/SpaceNeonPlasmaMinimal.colors" ]; then
    echo -e "\033[0;33m[~] Bootstrapping theme files from GitHub...\033[0m"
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
            echo -e "\033[0;33m[!] Neither git, curl, nor wget is available to bootstrap the theme repo.\033[0m"
            exit 1
        fi

        if [ ! -f "$TMP_REPO_DIR/color-schemes/SpaceNeonPlasmaMinimal.colors" ]; then
            echo -e "\033[0;33m[!] Unable to download the theme repo. Clone the repo locally and run ./install.sh from there.\033[0m"
            exit 1
        fi
        SCRIPT_DIR="$TMP_REPO_DIR"
    fi
fi

# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"

space_neon_parse_args "install.sh" "$@"
space_neon_install_main "install"
