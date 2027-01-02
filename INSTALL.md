# Installing Space Neon Plasma Minimal

Two ways to install: **remote** (from GitHub, one line) or **local** (you already have the folder). Both end with the same result.

---

## Option A — Remote install (from GitHub)

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/heli-toon/space-neon-plasma/master/install.sh)"
```

This downloads and runs `install.sh` directly. If the script is not already sitting inside a checked-out repo, it bootstraps the theme assets from GitHub automatically before applying the theme.

If you prefer the explicit local flow, you can still do this instead:

```bash
git clone https://github.com/heli-toon/space-neon-plasma.git
cd space-neon-plasma
chmod +x install.sh
./install.sh
```

---

## Option B — Local install (you already have the folder, e.g. this zip)

1. **Unzip and enter the folder:**
   ```bash
   unzip space-neon-plasma.zip
   cd space-neon-plasma
   ```

2. **Make the scripts executable** (the zip preserves this, but if it doesn't survive a transfer):
   ```bash
   chmod +x install.sh deploy.sh uninstall.sh
   ```

3. **Run the installer:**
   ```bash
   ./install.sh
   ```
   or, if you just want to (re)apply the theme without any of the install-script framing/output:
   ```bash
   ./deploy.sh
   ```
   Both scripts do the same core work through the shared implementation in `lib/common.sh` — `deploy.sh` is the quieter, local-only entrypoint meant for repeat use on a machine you already set up once.

### Options

`install.sh` and `deploy.sh` accept the same options:

```bash
./install.sh --backup                  # snapshot files before changing them
./install.sh --force-gtk               # deploy GTK CSS outside a KDE session
./install.sh --accent-from-wallpaper   # enable Plasma 6 accent-from-wallpaper (off by default)
./install.sh --install-rofi            # install the rofi package if missing, without asking
./install.sh --no-rofi                 # don't prompt about rofi; only warn if missing
```

### Backups

Before installing, snapshot the files the installer would overwrite or edit:

```bash
./install.sh --backup
# or
./deploy.sh --backup
```

Backups go to `~/.local/share/space-neon-backup/<date>/` and include a `manifest.tsv` recording every saved file. They cover copied theme assets, KDE/GTK/Rofi config files, icon overrides, the font and Fontconfig files, and system-wide SDDM/font files when they are readable.

---

## What the script actually does

| Step | Action |
|---|---|
| 1 | Creates `~/.local/share/color-schemes`, `~/.config/gtk-3.0`, `~/.config/gtk-4.0`, `~/.local/share/konsole`, `~/.local/share/plasma/desktoptheme` if missing |
| 2 | Copies `SpaceNeonPlasmaMinimal.colors`, `gtk.css` (x2), the Konsole scheme, Aurorae window decoration, and the Plasma theme metadata into those folders |
| 3 | Installs `JetBrainsMono Nerd Font Mono` into `~/.local/share/fonts` if it is missing, adds a Fontconfig alias for `sans-serif`/`serif`/`monospace`, and sets the KDE, GTK, and GSettings font keys (including `toolBarFont`, `menuFont`, `smallFont`, `smallestReadableFont`, and active/inactive window-title fonts) |
| 4 | Runs `kwriteconfig6`/`kwriteconfig5` to set the KDE color scheme to `SpaceNeonPlasmaMinimal` and the Aurorae window decoration to `SpaceNeonPlasmaMinimal`; `accentColorFromWallpaper` is set to `false` unless `--accent-from-wallpaper` is passed |
| 5 | Installs the Space Neon SDDM theme to `/usr/share/sddm/themes/SpaceNeonPlasmaMinimal/` using `sudo` when available, and copies the greeter font to `/usr/local/share/fonts/` |
| 6 | If `rofi` (or `rofi-wayland`) is missing, asks whether to install the `rofi` package before continuing, then binds `space-neon-launcher` to `Meta+Space` |
| 7 | Reloads KWin and refreshes Plasma via `qdbus6`/`qdbus` so borders and fonts update without a logout |

Everything else lands in your `$HOME`. The only system-wide writes are the SDDM login theme and its font; the script uses `sudo` when run from an interactive terminal. If `sudo` is unavailable, no system files are touched and the script prints the exact copy commands to run manually.

---

## Applying the rest manually

The script sets the **color scheme** automatically, but a few pieces are opt-in through the GUI:

1. **Confirm the color scheme:**
   System Settings → **Appearance → Colors** → select **Space Neon Plasma Minimal**. (Should already be selected after the script runs — this is just to verify.)

2. **Pick up the GTK CSS:**
   Restart GTK apps (Firefox, GIMP, file managers, etc.). GTK apps read `gtk.css` on launch, not live.

3. **Enable the Konsole theme:**
   Konsole → **Settings → Edit Current Profile → Appearance** → select **Space Neon Plasma Minimal** as the color scheme.

4. **Select the SDDM login screen:**
   System Settings → **Startup and Shutdown → Login Screen (SDDM)** → select **Space Neon Plasma Minimal**. If it is not listed, confirm the theme folder exists at `/usr/share/sddm/themes/SpaceNeonPlasmaMinimal/` (SDDM does not read `~/.local/share/sddm/themes`).

5. **Rofi launcher (optional):**
   During install, if `rofi` is missing the script asks whether to install the `rofi` package for you (answer `y` to install, or pass `--install-rofi`/`--no-rofi` for non-interactive runs). The installer binds `space-neon-launcher` to `Meta+Space`; on Plasma 6, log out and back in if the shortcut is not active yet. You can rebind or remove it in System Settings → **Shortcuts**.
   To use Plasma 6's **Accent color from wallpaper** instead of the fixed orange, re-run with `--accent-from-wallpaper` (off by default).

6. **Go ultra-minimal (optional):**
   - Right-click the Plasma panel → **Enter Edit Mode** → set panel to **Auto-Hide**, remove default widgets you don't need.
   - Use `Alt+Space` for KRunner, or the Rofi launcher on `Meta+Space`, instead of a full app menu.

---

## Troubleshooting

- **`kwriteconfig5: command not found` and `kwriteconfig6: command not found`**
  You're likely not on a KDE Plasma session, or the KDE CLI utils package isn't installed. On Debian/Ubuntu: `sudo apt install kde-cli-tools`. The color scheme file is still copied even if this step is skipped — you can select it manually in System Settings.

- **Colors don't change after running the script**
  Log out and back in, or run `qdbus6 org.kde.KWin /KWin org.kde.KWin.reconfigure` (or the `qdbus` equivalent) manually.

- **GTK apps still look default**
  Confirm `~/.config/gtk-3.0/gtk.css` and `~/.config/gtk-4.0/gtk.css` exist and aren't being overridden by a GTK theme (e.g. Breeze-GTK) that sets its own rules with higher specificity. You may need to also set the GTK theme itself to something minimal in System Settings → **Appearance → Application Style → GNOME/GTK Application Style**.

- **Some menus, title bars, or widgets still use the default font**
  Confirm the font is actually registered: `fc-list | grep -i "JetBrainsMono Nerd Font Mono"`. If it prints nothing, re-run `./deploy.sh` (or copy the font folder to `~/.local/share/fonts` and run `fc-cache -f`). Then restart the Plasma shell and any already-open apps:
  `systemctl --user restart plasma-plasmashell.service`
  GUI apps only pick up a new font on launch, so log out and back in if a specific app still shows the old font.

- **Konsole scheme not showing up in the list**
  Konsole reads schemes on startup — fully quit and relaunch Konsole (not just open a new tab/window).

- **SDDM theme not showing up in Login Screen settings**
  SDDM only reads themes from `/usr/share/sddm/themes/`. Install it system-wide:
  ```bash
  sudo mkdir -p /usr/share/sddm/themes
  sudo cp -rf sddm/SpaceNeonSDDM/themes/SpaceNeonPlasmaMinimal /usr/share/sddm/themes/
  ```
  You can preview it without logging out with
  `sddm-greeter --test-mode --theme /usr/share/sddm/themes/SpaceNeonPlasmaMinimal`
  (or `sddm-greeter-qt6` on Qt 6 systems).

- **Two different login-looking screens**
  The boot greeter is **SDDM** (themed by this repo). The screen shown after idle, resume, or lid close is Plasma's **Screen Locking** (`kscreenlocker`) and uses its own theme. They are separate components — change the lock screen under System Settings → **Screen Locking** (and disable auto-lock there if you do not want a second password prompt).

## Uninstalling

Run the uninstaller from the repo:

```bash
./uninstall.sh
```

If a backup created with `--backup` exists, the newest one is restored first. Files the installer created are removed, files that existed before the backup are restored, and theme keys are unset from KDE config files. Without a backup, theme files are still removed and theme keys unset, but files that were overwritten during installation (for example `~/.config/rofi/config.rasi`) cannot be recovered.

Options:

```bash
./uninstall.sh --dry-run            # show what would be restored/removed
./uninstall.sh --list-backups       # list backups in ~/.local/share/space-neon-backup
./uninstall.sh --backup-dir DIR     # restore a specific backup instead of the newest
./uninstall.sh --no-restore         # remove theme files only; leave backups untouched
./uninstall.sh --yes                # skip the confirmation prompt
```

System-wide files (`/usr/share/sddm/themes/SpaceNeonPlasmaMinimal` and the greeter font in `/usr/local/share/fonts/`) are removed with `sudo` when possible; otherwise the script prints the manual commands. Backups are kept after uninstalling — delete `~/.local/share/space-neon-backup/` manually once you no longer need them. If you selected the Space Neon wallpaper or SDDM login theme, pick replacements in System Settings, then log out and back in.
