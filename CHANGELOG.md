# Changelog

All notable changes to Space Neon Plasma Minimal are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- `LICENSE` with the GNU General Public License v3.0 text and unified
  `GPL-3.0-or-later` metadata across the Aurorae, Plasma, Splash, and SDDM
  components.
- `CHANGELOG.md`.
- Automatic `Meta+Space` binding for `space-neon-launcher` on install/deploy
  (via `X-KDE-Shortcuts`, `kglobalshortcutsrc`, and a Plasma 5 `kglobalaccel5`
  reload), with cleanup in `uninstall.sh`.
- Real README screenshots: desktop (`preview.png`), Rofi launcher
  (`screenshots/launcher.png`), and Konsole (`screenshots/konsole.png`).

### Changed

- Replaced the placeholder `preview.png` with a real desktop screenshot and
  documented the automatic launcher shortcut in README and INSTALL.
- Deduplicated icon assets: removed the extra copies of the Free Download
  Manager and KDE Plasma logo icons; the installers copy the single
  `icons/start-here-kde.svg` to the `start-here`, `start-here-kde`, and `kde`
  icon names, and to the `kde`, `plasma`, and `start-here` variants in
  `icons/`.
- Shrank the KDE/Plasma logo SVG (`icons/start-here-kde.svg` and the two splash
  copies) from ~600 KB to ~50 KB by removing the twelve duplicate copies of the
  same glyph path, and removed the unused `splash/images/logo.svg` files.
- Updated the README license section from MIT to GPL-3.0-or-later.

## [1.0.0] - 2026-12-25

### Added

- Deep-space dark color scheme (`SpaceNeonPlasmaMinimal`) with orange
  (`#FF6B00`) as the single accent.
- Full Plasma desktop theme with SVG widgets and a darker panel/toolbar palette.
- Global look-and-feel package (`SpaceNeonPlasmaMinimal`) with a matching
  splash screen (`SpaceNeonSplash`).
- Squircle Aurorae window decoration with a darkened titlebar.
- GTK 3 and GTK 4 CSS overrides and per-app icon overrides for Antigravity and
  Free Download Manager.
- Complete Konsole 16-color ANSI palette with intense variants.
- Self-contained Qt Quick SDDM login theme with relative background path,
  system-wide install, and font sync.
- Rofi launcher configuration and `space-neon-launcher` helper.
- Automatic per-user JetBrainsMono Nerd Font Mono download and
  Fontconfig/GTK/GSettings sync, plus system-wide font install for SDDM.
- `scripts/set-accent.sh` with Ember, Ice, Vapor, Matrix, and Carbon variants
  (and custom `#RRGGBB` values), plus an Ice accent splash screenshot.
- `--backup` snapshots in `~/.local/share/space-neon-backup/` and an
  `uninstall.sh` that restores the latest backup or removes theme files.
- Shared helpers in `lib/common.sh` for backup and managed-path handling.

### Fixed

- Renamed the stray `SpaceNeonOrange` scheme reference to
  `SpaceNeonPlasmaMinimal`.
- Unified display naming to "Space Neon Plasma Minimal" across docs, scripts,
  Konsole, desktop theme, and SDDM.
- Corrected the SDDM theme background path and installation location.
- Darkened `[Colors:Button]` and the Aurorae titlebar to match the black
  identity.
- Made the splash progress bar use the configured accent color.
