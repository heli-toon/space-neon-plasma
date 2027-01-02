# Space Neon Plasma Minimal — KDE Plasma Theme

An ultra-minimal, high-contrast dark theme for KDE Plasma designed for performance and aesthetic clarity. Deep space blacks (`#0A0A0B`), grayscale hierarchy, and vibrant neon orange (`#FF6B00`) accents.

![Space Neon Plasma Minimal desktop](preview.png)

## Features

- **Ultra-low resource overhead** — pure GTK and KDE color definitions, no heavy third-party engines.
- **Deep space palette** — pitch black base, dark grays for UI elements, white for text legibility.
- **Neon orange accents** — precise highlight colors for borders, buttons, and selections.
- **Optional dynamic accent** — supports Plasma 6's "accent from wallpaper" setting via `--accent-from-wallpaper`; off by default so the fixed orange identity stays intact.
- **Orange-only interaction states** — hover, selected items, task-manager buttons, radio controls, and scrollbars no longer fall back to blue.
- **Complete theme previews** — real desktop, splash, and SDDM preview images ship with the theme; no placeholder preview art remains.
- **Monochrome icons** — Yet Another Monochrome Icon Set (YAMIS) follows the Plasma foreground colour, keeping iconography grayscale.
- **JetBrainsMono Nerd Font Mono** — applied comprehensively across Plasma (menu, toolbar, window titles, small fonts, fixed, general) and GTK.
- **High-contrast checkbutton readability** — checkbox labels remain crisp white (`#F0F0F0`) on hover/selection while accentuating the indicator box.
- **Custom System Tray SVGs** — minimalistic, high-precision Plasma system tray icons (`systemtray`, `audio`, `network`, `battery`, `notifications`, `bluetooth`).
- **Custom Antigravity IDE Icon** — sleek deep space dark & neon orange vector icon (`icons/antigravity.svg`).
- **Darker panel palette** — the panel and button surfaces sit below the window background for a more deliberate contrast.
- **Multi-version support** — works on KDE Plasma 5 and Plasma 6.
- **Matching Konsole theme** included for a consistent terminal look.
- **Matching SDDM login screen** — self-contained Qt Quick greeter using the same orange-nebula wallpaper and orange accent.

## Screenshots

![Rofi launcher](screenshots/launcher.png)

![Konsole with the Space Neon palette](screenshots/konsole.png)

![Space Neon SDDM login screen](sddm/SpaceNeonSDDM/themes/SpaceNeonPlasmaMinimal/preview.jpg)

Default Ember splash screen:

![Space Neon Ember splash screen](screenshots/splash-ember.png)

## One-Line Quick Install

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/heli-toon/space-neon-plasma/master/install.sh)"
```

> Replace `heli-toon` with your GitHub username once you've pushed the repo.

## Manual Installation

```bash
git clone https://github.com/heli-toon/space-neon-plasma.git
cd space-neon-plasma
chmod +x install.sh
./install.sh
```

## After Installing

1. Open **System Settings → Appearance → Colors** and select **Space Neon Plasma Minimal**.
2. Restart GTK apps (Firefox, GIMP, etc.) to pick up the new `gtk.css`.
3. In Konsole, go to **Settings → Edit Current Profile → Appearance** and select **Space Neon Plasma Minimal**.
4. Install **Yet Another Monochrome Icon Set (YAMIS)** from **System Settings → Icons → Get New…**, then re-run the deployer. It selects the actual icon-theme key: `YAMIS`.
5. **JetBrainsMono Nerd Font Mono** is installed automatically into `~/.local/share/fonts` and wired into Plasma, GTK, and Fontconfig. When the SDDM theme is installed with `sudo`, the font is also copied system-wide to `/usr/local/share/fonts/` so the greeter can use it.
6. The **Space Neon SDDM login screen** is installed to `/usr/share/sddm/themes/SpaceNeonPlasmaMinimal/` (the installer asks for `sudo` when available; otherwise it prints the manual copy command). Select **Space Neon Plasma Minimal** in **System Settings → Startup and Shutdown → Login Screen (SDDM)**. The boot greeter is SDDM; a lock screen after idle/suspend is Plasma's separate **Screen Locking** feature.
7. The included 4K orange-nebula wallpaper is installed for optional manual selection; the installer never changes your current wallpaper.
8. The installer checks for `rofi` and asks whether to install the `rofi` package if it is missing. It binds `space-neon-launcher` to `Meta+Space` automatically (via KDE global shortcuts); you can change the binding in **System Settings → Shortcuts**. On Plasma 6, log out and back in if the shortcut is not active yet.

## Installer Options

`install.sh` and `deploy.sh` share the same implementation in `lib/common.sh` and accept the same flags:

| Option | Effect |
|---|---|
| `--backup` | Snapshot files the installer will touch into `~/.local/share/space-neon-backup/<date>/` first |
| `--force-gtk` | Deploy GTK CSS even outside a KDE Plasma session |
| `--accent-from-wallpaper` | Enable Plasma 6's accent-from-wallpaper setting (off by default; keeps the fixed orange accent) |
| `--install-rofi` | Install the `rofi` package if missing without asking |
| `--no-rofi` | Do not prompt to install `rofi`; only warn if it is missing |

## Backups & Uninstall

Snapshot files the installer would overwrite before installing:

```bash
./install.sh --backup    # or: ./deploy.sh --backup
```

Backups are written to `~/.local/share/space-neon-backup/<date>/`. To remove the theme and restore the newest backup:

```bash
./uninstall.sh
```

Use `./uninstall.sh --dry-run` to preview, `--list-backups` to inspect snapshots, `--backup-dir DIR` to choose one, `--no-restore` to remove files without restoring, or `--yes` to skip confirmation. See [INSTALL.md](INSTALL.md) for details.

## Accent Variants

The default accent is Ember orange (`#FF6B00`). Switch every theme file at once with the included script, then redeploy:

```bash
./scripts/set-accent.sh ice      # #00D4FF
./scripts/set-accent.sh ember    # restore the default orange
./deploy.sh
```

Built-ins: **Ember** `#FF6B00`, **Ice** `#00D4FF`, **Vapor** `#C77DFF`, **Matrix** `#38FF8A`, **Carbon** `#E5E5E5`, or pass any custom `#RRGGBB`. Use `--list` to see the palette and `--dry-run` to preview changes.

![Ice accent splash](screenshots/accent-ice-splash.png)

## Included Components

| Component | Path |
|---|---|
| KDE color scheme | `color-schemes/SpaceNeonPlasmaMinimal.colors` |
| GTK 3/4 CSS overrides | `gtk/gtk-3.0/gtk.css`, `gtk/gtk-4.0/gtk.css` |
| Konsole theme | `konsole/SpaceNeonPlasmaMinimal.colorscheme` |
| Aurorae window decoration (squircle) | `aurorae/themes/SpaceNeonPlasmaMinimal/` |
| Plasma desktop theme, squircle UI & tray icons | `plasma/desktoptheme/SpaceNeonPlasmaMinimal/` |
| Global look-and-feel theme | `plasma/look-and-feel/SpaceNeonPlasmaMinimal/` |
| Splash screen package | `plasma/look-and-feel/SpaceNeonSplash/` |
| Theme package previews | `plasma/look-and-feel/SpaceNeonPlasmaMinimal/contents/previews/`, `plasma/look-and-feel/SpaceNeonSplash/contents/previews/` |
| Antigravity application icon | `icons/antigravity.svg` |
| SDDM login theme | `sddm/SpaceNeonSDDM/themes/SpaceNeonPlasmaMinimal/` |
| 4K matching wallpaper | `wallpapers/space-neon-orange-nebula.jpg` |
| Rofi launcher | `rofi/config.rasi`, `rofi/space-neon-launcher`, `rofi/space-neon-launcher.desktop` |
| Screenshots | `preview.png`, `screenshots/` |
| Accent switcher | `scripts/set-accent.sh` |
| Shared installer core, backup helpers & uninstaller | `lib/common.sh`, `uninstall.sh` |

## Repository Structure

```text
space-neon-plasma/
├── install.sh
├── deploy.sh
├── uninstall.sh
├── lib/
│   └── common.sh
├── scripts/
│   └── set-accent.sh
├── README.md
├── INSTALL.md
├── CHANGELOG.md
├── LICENSE
├── preview.png
├── screenshots/
│   ├── launcher.png
│   ├── konsole.png
│   ├── splash-ember.png
│   └── accent-ice-splash.png
├── color-schemes/
│   └── SpaceNeonPlasmaMinimal.colors
├── gtk/
│   ├── gtk-3.0/gtk.css
│   └── gtk-4.0/gtk.css
├── aurorae/
│   └── themes/SpaceNeonPlasmaMinimal/
├── plasma/
│   ├── desktoptheme/SpaceNeonPlasmaMinimal/
│   └── look-and-feel/
│       ├── SpaceNeonPlasmaMinimal/
│       │   ├── contents/
│       │   │   ├── defaults
│       │   │   ├── previews/
│       │   │   │   ├── preview.png
│       │   │   │   ├── fullscreenpreview.jpg
│       │   │   │   └── splash.png
│       │   │   └── splash/
│       │   └── metadata.json
│       └── SpaceNeonSplash/
│           ├── contents/
│           │   ├── previews/splash.png
│           │   └── splash/
│           └── metadata.json
├── konsole/
│   └── SpaceNeonPlasmaMinimal.colorscheme
└── sddm/
    └── SpaceNeonSDDM/themes/SpaceNeonPlasmaMinimal/
        ├── Main.qml
        ├── theme.conf
        ├── metadata.desktop
        ├── background.jpg
        └── preview.jpg
```

## Publishing to GitHub

```bash
git init
git add .
git commit -m "Initial commit: Space Neon Plasma Minimal KDE theme"
git branch -M master
git remote add origin https://github.com/heli-toon/space-neon-plasma.git
git push -u origin master
```

Screenshots live at `preview.png` (desktop) and in `screenshots/` (launcher, Konsole, Ember splash, and the Ice accent splash). The SDDM preview lives with the theme at `sddm/SpaceNeonSDDM/themes/SpaceNeonPlasmaMinimal/preview.jpg`. Update them whenever the theme changes.

## License

Space Neon Plasma Minimal is licensed under the GNU General Public License v3.0 or later (GPL-3.0-or-later). See [LICENSE](LICENSE) for the full text.
