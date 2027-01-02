#!/usr/bin/env bash
# Space Neon Plasma Minimal - Local Deploy Script
# Use this when you already have the repo cloned/copied locally and just
# want to (re)apply the theme without going through GitHub at all.

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"

space_neon_parse_args "deploy.sh" "$@"
space_neon_install_main "deploy"
