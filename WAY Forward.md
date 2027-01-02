# WAY Forward — Space Neon Plasma Minimal

> A working roadmap and customization cookbook for this repo.
> The theme already has a clear identity (deep-space black, one neon accent, monochrome icons).
> This document is about (a) fixing the loose ends and (b) the customizations that give the
> most visual return for the least effort.

> **Completion audit (2027-01-02):** Checked against the repository.
> Core desktop theming is now settled and working as intended: color scheme, Plasma desktop
> theme, GTK 3/4 CSS, Rofi launcher (`Meta+Space`, `StartupNotify=false`, Wayland/missing-binary
> guard, interactive `rofi` package install prompt, and neutral pure-black palette), README
> showcase (desktop, launcher, Konsole, SDDM preview, Ember splash, Ice splash), real
> look-and-feel preview assets (`contents/previews/` in both the global and splash packages),
> YAMIS per-app icon overrides, automatic per-user font install (Fontconfig/GTK/GSettings
> sync), the `SpaceNeonPlasmaMinimal` scheme reference fix, consistent display naming ("Space
> Neon Plasma Minimal"), the full Konsole 16-color ANSI palette, a self-contained Qt Quick
> SDDM login theme (see §4.10), the darker button/titlebar palette, `--backup` with
> `uninstall.sh`, deduplicated icon assets (single source per icon, ~50 KB KDE/Plasma logo),
> an aligned GPL-3.0-or-later license with `LICENSE` and `CHANGELOG.md`, an accent audit that
> removed Breeze-blue SVG fallbacks (including `busywidget.svg`, `glowbar.svg`, and the meter
> widgets) with `set-accent.sh` now rewriting `.svg`/`.svgz` assets too, one shared
> install/deploy core in `lib/common.sh` (so `install.sh` and `deploy.sh` can no longer drift),
> and optional Plasma 6 accent-from-wallpaper support via `--accent-from-wallpaper` (off by
> default). Remaining items in §5 and §8 are optional maintenance and future polish (Night
> Color handling, Aurorae testing, wallpaper repo size, and extra app theming).

---

## 1. Where the project is now

| Area | State | Notes |
|---|---|---|
| Color scheme | ✅ Solid | `color-schemes/SpaceNeonPlasmaMinimal.colors`, orange `255,107,0` |
| Plasma desktop theme | ✅ Solid | Full SVG widget/tray set, auto-recolored by the scheme; Breeze-blue fallbacks replaced with accent/currentColor |
| Global look-and-feel | ✅ Solid | `contents/defaults` points at `SpaceNeonPlasmaMinimal`; real previews in `contents/previews/` |
| Splash screen | ✅ Complete | `SpaceNeonSplash` with Ember progress bar; real preview in `contents/previews/splash.png` |
| Aurorae window decoration | ⚠️ Fragile | Committed as "not working for now"; tested on Plasma 6 only |
| GTK 3 / GTK 4 CSS | ✅ Works | GTK 4 / libadwaita only partially respects it |
| Konsole | ✅ Complete | Full 16-color ANSI palette with intense variants |
| SDDM | ✅ Fixed | Self-contained Qt Quick greeter (`Main.qml`); relative `background=background.jpg`; real `preview.jpg` shown in README; installs system-wide to `/usr/share/sddm/themes` (requires sudo) |
| Rofi launcher | ✅ Works | Clean, self-contained, `Meta+Space` bound, `StartupNotify=false`; installer asks before installing the missing `rofi` package |
| Accent from wallpaper | ✅ Optional | `--accent-from-wallpaper` enables the Plasma 6 setting; off by default to keep the fixed orange identity |
| Icons | ✅ Works | YAMIS + per-app icon overrides |
| Font | ✅ Automatic | JetBrainsMono Nerd Font Mono, downloaded at install time |
| Install scripts | ✅ Unified | `install.sh` (remote bootstrap) and `deploy.sh` (local) are thin wrappers over `space_neon_install_main` in `lib/common.sh` |
| Uninstall / backups | ✅ Works | `--backup` snapshot to `~/.local/share/space-neon-backup/`; `uninstall.sh` restores latest and removes theme files |
| Licensing | ✅ Consistent | README and metadata use GPL-3.0-or-later; `LICENSE` added |
| Repo hygiene | ⚠️ Partial | Icons deduplicated; 13 MB of wallpapers still in-repo |

The identity is good. The next phase is **consistency, reproducibility, and a few high-impact
customization hooks** — not a redesign.

---

## 2. Design contract (keep these rules when customizing)

1. **One accent.** Orange (`#FF6B00`) is the only saturated color. Everything else is grayscale.
2. **Black is a color.** Surfaces live between `#0A0A0B` and `#363636`. Avoid pure `#000` for panels.
3. **No blue fallbacks.** Hover/selection/focus must resolve to orange, never to Breeze blue.
4. **Monochrome icons + a single orange highlight.** YAMIS stays grayscale.
5. **No heavyweight engines.** Pure GTK/KDE CSS and SVGs; no pixmap engines, no extra daemons.
6. **Everything reproducible from the repo.** If you change it by hand, port it back into a file here.

---

## 3. Customization map (where to change what)

| I want to change… | Edit this | Reload |
|---|---|---|
| Accent color | `.colors`, `gtk.css` ×2, Konsole, rofi, splash, desktoptheme SVGs, scripts | re-run `deploy.sh` |
| Accent from wallpaper (Plasma 6) | `--accent-from-wallpaper` flag in `lib/common.sh` (`accentColorFromWallpaper`) | re-run `deploy.sh --accent-from-wallpaper` |
| Window/button/view darkness | `color-schemes/*.colors` (`[Colors:*]`) | re-apply scheme |
| Panel / taskbar look | `plasma/desktoptheme/.../widgets/panel-background.svgz` | restart plasmashell |
| Window title bar / buttons | `aurorae/.../SpaceNeonPlasmaMinimalrc`, `decoration.svg`, button SVGs | KWin reconfigure |
| Corners (squircle ↔ sharp) | `gtk.css` radius, Aurorae SVG paths, panel SVG | app restart / KWin |
| Font & sizes | `FONT_*` vars in `lib/common.sh`, `gtk.css`, Konsole profile | logout |
| Icons | `kdeglobals [Icons] Theme`, `icons/` overrides | `kbuildsycoca6` |
| Wallpaper | `wallpapers/`, installer, Plasma settings | instant |
| Splash text/logo/colors | `plasma/look-and-feel/SpaceNeonSplash/contents/splash/Splash.qml` | `ksplashqml` |
| Terminal palette | `konsole/SpaceNeonPlasmaMinimal.colorscheme` | new Konsole window |
| Login screen | `sddm/.../Main.qml`, `theme.conf` | `sddm-greeter --test-mode --theme sddm/...`; re-run `deploy.sh` to reinstall system-wide |
| App launcher | `rofi/config.rasi` | instant |
| Boot experience | Plymouth + GRUB themes (not in repo yet) | reboot |

---

## 4. Customization cookbook

### 4.1 Change the accent color in one sweep

The orange is repeated in **six** places. Change all of them or the theme looks mismatched:

| File | Token |
|---|---|
| `color-schemes/SpaceNeonPlasmaMinimal.colors` | `AccentColor`, `DecorationFocus/Hover`, `Colors:Selection` bg, links |
| `plasma/desktoptheme/.../colors` | same tokens (duplicate of the scheme) |
| `gtk/gtk-3.0/gtk.css`, `gtk/gtk-4.0/gtk.css` | `@define-color accent_color #ff6b00` |
| `konsole/SpaceNeonPlasmaMinimal.colorscheme` | `Color1`, `Color1Intense` |
| `rofi/config.rasi` | `orange: #ff6b00` |
| `plasma/look-and-feel/*/contents/defaults`, `Splash.qml` | `AccentColor`, progress bar |
| `plasma/desktoptheme/SpaceNeonPlasmaMinimal/**/*.svg{,z}` | `.ColorScheme-*` CSS fallbacks and hard-coded accent shapes (`glowbar.svg`, meters, buttons, pager, tray icons) |
| `lib/common.sh` | `255,107,0` in `kwriteconfig` / `sed` calls |

The helper is shipped at `scripts/set-accent.sh`. It rewrites every hard-coded accent token
in the theme files (leaving documentation alone) and reads the current accent from
`color-schemes/SpaceNeonPlasmaMinimal.colors`, so variants can be switched back and forth:

```bash
scripts/set-accent.sh ember        # #FF6B00 (default)
scripts/set-accent.sh ice          # #00D4FF
scripts/set-accent.sh vapor        # #C77DFF
scripts/set-accent.sh matrix       # #38FF8A
scripts/set-accent.sh carbon       # #E5E5E5
scripts/set-accent.sh '#RRGGBB'    # custom colour
scripts/set-accent.sh --dry-run ice
```

Re-run `./deploy.sh` afterwards to apply the new accent to the desktop.

If you prefer Plasma 6 to derive the accent from your wallpaper instead of the fixed orange,
run `./deploy.sh --accent-from-wallpaper`. It is opt-in and off by default, so the one-accent
design contract stays the default behavior.

Ideas worth shipping as built-in variants:

- **Ember** `#FF6B00` (current)
- **Ice** `#00D4FF` — cool, high contrast on black
- **Vapor** `#C77DFF` — synthwave
- **Matrix** `#38FF8A` — terminal green
- **Carbon** `#E5E5E5` — monochrome, zero color

> The script also discovers every `.svg`/`.svgz` under `plasma/desktoptheme/SpaceNeonPlasmaMinimal`
> and `plasma/look-and-feel` that contains the outgoing accent, decompresses/edits/recompresses
> `.svgz` files deterministically, and leaves documentation and preview bitmaps untouched.
> Re-capture screenshots/previews if you want the README gallery and package previews to show
> a non-Ember variant.

### 4.2 Tune the grayscale ladder

The surfaces started uneven — `[Colors:Button]` was `#656565`, much lighter than the
`#0A0A0B` promise. Buttons and the Aurorae titlebar are now darkened; the remaining ladder still
reads lighter than "deep space":

| Surface | Current | Suggested |
|---|---|---|
| Window | `54,54,54` | `30,30,32` |
| View | `36,36,36` | `22,22,24` |
| Header | `54,54,54` | `26,26,28` |
| Button | `58,58,62` (alternate `44,44,48`) ✅ | `58,58,62` |
| Tooltip | `51,51,51` | `32,32,34` |
| Panel | SVG `#23262b` | `#111114` |
| Aurorae titlebar | `#0A0A0B` (inactive `#070708`) ✅ | `#0A0A0B` |

Edit the `[Colors:*]` sections in **both** `.colors` copies, and the `fill=` values in
`aurorae/.../decoration.svg`, then re-run `deploy.sh`. Buttons become less "Breeze gray" and the
whole desktop recedes except the accent.

> **Applied (2026-12-25):** `[Colors:Button]` is now `58,58,62` (alternate `44,44,48`) in both
> color files, and the Aurorae active titlebar is `#0A0A0B` (inactive `#070708`). The other rows
> remain optional refinements.

### 4.3 Corners, borders, density

- **Sharp → squircle in GTK:** change `border-radius: 0px` to `4–6px` in `gtk/gtk-*.css`
  (scrollbar, buttons, entries). Keep it ≤6 px so it still reads minimal.
- **Window title bar:** in `aurorae/.../SpaceNeonPlasmaMinimalrc`:
  ```ini
  TitleHeight=30        # → 26 for a slimmer bar, 36 for touch
  ButtonWidth=30        # → 24 for a compact cluster
  ButtonHeight=30
  ButtonSpacing=0       # → 4 for spaced dots
  RightButtons=IAX      # I=minimize A=maximize X=close; M=menu
  Shadow=true           # → false for an ultra-flat look
  ```
  `M` on the *left* plus `IAX` on the right is the classic minimal layout. Try
  `RightButtons=MIAX` for a single right-hand cluster.
- **Panel corners:** `plasma/desktoptheme/.../widgets/panel-background.svgz` draws the rounded
  panel. Change the `A10 10` arc radii in the `decoration-topleft/topright` paths. Also update the
  `solid/widgets/panel-background.svgz` copy or opaque panels will stay square.
- **Orange focus border:** `decoration.svg` currently uses `#444950` for the border. Setting it to
  `#FF6B00` gives every active window a 1 px neon edge — bold, but very much on-brand.

### 4.4 Panel & desktop layout

- **Fast wins in the GUI:** floating panel, auto-hide, panel height 40–44 px, icon-only task
  manager, remove the pager, pin only the apps you use.
- **Reproducible layout:** add `contents/layout.js` to the look-and-feel package so applying the
  global theme recreates your panel. Export your current layout from
  `~/.config/plasma-org.kde.plasma.desktop-appletsrc` or adapt the Breeze template. Test it in a
  throwaway user account first — `lookandfeeltool -a` can overwrite an existing layout.
- **Panel translucency/blur (Plasma 6):** Plasma style handles transparency; global blur lives in
  `plasmarc` under `[ContrastEffect]` (`enabled`, `contrast`, `intensity`, `saturation`). For a
  glassy panel, lower the fill alpha in `panel-background.svgz` and enable blur in the Plasma
  Style KCM. For a pure matte look, use the `solid/` variant and disable contrast effects.
- **Consistency pass:** with auto-hide + a single icon-only taskbar + system tray (audio,
  network, battery, notifications), the desktop matches the "minimal" name.

### 4.5 Typography

- ✅ Family and sizes live in `FONT_FAMILY`, `FONT_VALUE`, `FONT_TOOLBAR`, `FONT_SMALL` in
  `lib/common.sh`, and the font is installed automatically per-user. Change once, redeploy.
- The current ladder is 10 pt general, 9 pt toolbar, 8 pt small. A common minimal setup is
  10 / 9 / 8.5; going below 8 hurts legibility on 1080p.
- **Font alternatives** with the same Nerd Font coverage: `FiraCode Nerd Font Mono`,
  `CaskaydiaCove Nerd Font Mono`, `Iosevka Nerd Font Mono` (narrower), `Hack Nerd Font Mono`.
  Swap the download URL and the family string together.
- **SDDM/other users:** install system-wide (the installers now do this automatically when the
  SDDM theme is installed with `sudo`):
  ```bash
  sudo cp -r ~/.local/share/fonts/JetBrainsMonoNerdFontMono /usr/local/share/fonts/
  sudo fc-cache -f
  ```
- **Reproducibility:** the installer downloads `releases/latest`. Pin a version and checksum in
  the script so a future Nerd Fonts release can't silently change your desktop.

### 4.6 Icons

- Current: YAMIS (monochrome, follows the theme foreground). Strong alternatives:
  **Papirus-Dark**, **WhiteSur-dark**, **Tela-dark**, **Reversal-dark**.
- If you want icon *highlights* in orange, pick a set with a "dark orange" folder variant, or
  recolor Papirus folders with `papirus-folders -C orange`.
- ✅ **Per-app overrides already exist** for Antigravity and Free Download Manager. Generalize this:
  create `icons/apps/` and a loop in the installer that copies `icons/apps/*.svg` into
  `~/.local/share/icons/hicolor/scalable/apps/` and `~/.local/share/icons/YAMIS/apps/scalable/`.
  Then adding an app icon is a file drop, not a script edit.
- ✅ Deduplicated: one FDM icon and one KDE/Plasma logo source remain in `icons/`, and the
  installers copy them to the alias names at install time. The logo SVG was also reduced from
  twelve duplicate glyph paths to one (~600 KB → ~50 KB), and the two splash packages carry the
  same compact copy of that logo.

### 4.7 Wallpapers

- The repo ships 5 wallpapers (13 MB) but installs only `space-neon-orange-nebula.jpg`. Decide:
  ship one, or add a `--wallpaper` flag and a `wallpapers/README.md` gallery.
- **Accent variants** pair best with matching art: orange nebula, cyan ice field, violet horizon.
  A `wallpapers/<accent>/` layout makes `set-accent.sh` able to pick the matching image.
- Keep the installer's current behavior (never change the user's wallpaper) — it is polite.
- Add a Plasma slideshow config snippet or a `wallpaper` key in `layout.js` if you want the theme
  to set one on a fresh install.
- Compress: `orange_Flipper_Devices_wallpaper.png` is 10 MB; WebP/JPEG at Q90 would be <1 MB.
  Consider Git LFS if the gallery grows.

### 4.8 Splash screen

`plasma/look-and-feel/SpaceNeonSplash/contents/splash/Splash.qml` is the most personal piece:

- **Text:** `"MUHAIMIN.DEV OS"` → your brand or nothing. Letter-spacing 4 is what sells it.
- ✅ **Accent:** the progress bar is now `#FF6B00` (switched from white) and follows
  `set-accent.sh`; the Ice variant is captured in `screenshots/accent-ice-splash.png`.
- ✅ **Logo:** `images/logo_monochrome.png` + the 1 px ring already present. Keep the monochrome source so it works on
  black; a colored logo will fight the theme.
- ✅ **Preview:** real Ember capture at `contents/previews/splash.png` (both the global and splash packages) and `screenshots/splash-ember.png` in the README.
- **Extras:** a small stage label (`"Loading services…"`) or a version string at the bottom looks
  intentional. Preview with `ksplashqml --test SpaceNeonSplash`.

### 4.9 Konsole

✅ The scheme now ships the full 16-color ANSI palette plus intense variants (colors 2, 4, 5, 6,
8–15 were added). Palette used:

```ini
[Color2]
Color=80,180,120
[Color2Intense]
Color=120,220,150

[Color4]
Color=90,140,230
[Color4Intense]
Color=130,180,255

[Color5]
Color=190,120,230
[Color5Intense]
Color=220,160,255

[Color6]
Color=70,190,200
[Color6Intense]
Color=120,220,230

[Color8]
Color=90,90,95
[Color8Intense]
Color=130,130,135

[Color9]
Color=255,107,0
[Color9Intense]
Color=255,150,60

[Color10]
Color=120,220,150
[Color10Intense]
Color=160,240,180

[Color11]
Color=255,185,50
[Color11Intense]
Color=255,210,100

[Color12]
Color=130,180,255
[Color12Intense]
Color=170,205,255

[Color13]
Color=220,160,255
[Color13Intense]
Color=240,190,255

[Color14]
Color=120,220,230
[Color14Intense]
Color=160,240,245

[Color15]
Color=255,255,255
[Color15Intense]
Color=255,255,255
```

Other easy wins:

- `Opacity=0.95` → `0.90` + Konsole blur for a glass terminal.
- Orange cursor: add `[Cursor] Color=255,107,0`.
- **Auto-select the profile:** ship a `SpaceNeon.profile` with
  `ColorScheme=SpaceNeonPlasmaMinimal` and point `konsolerc` at it via
  `kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile "SpaceNeon.profile"`.

### 4.10 SDDM login screen

**Decided: fix it (Option A — real QML theme).** The component at
`sddm/SpaceNeonSDDM/themes/SpaceNeonPlasmaMinimal/` is now a self-contained Qt Quick 5 greeter:

```text
Main.qml          # clock, user, password, session picker, power actions, opt-in virtual keyboard
theme.conf        # background=background.jpg (relative), Name, Font, Foreground, full user model
metadata.desktop  # SddmGreeterTheme metadata (Theme-API 2.0)
background.jpg    # 4K orange-nebula wallpaper
preview.jpg       # KCM screenshot
```

- Background uses a **relative** path (`background.jpg`); QML resolves it against the theme folder
  and falls back to the bundled image. No `/usr/share/sddm/themes/SpaceNeon/...` hard-coding remains.
- Install **system-wide** to `/usr/share/sddm/themes/SpaceNeonPlasmaMinimal/` — SDDM does not read
  `~/.local/share/sddm/themes` by default. `install.sh` / `deploy.sh` now copy the theme there with
  `sudo` when available and also copy the font to `/usr/local/share/fonts/` so the greeter can use
  `JetBrainsMono Nerd Font Mono`; if `sudo` is unavailable they print the manual copy commands.
- Activate it in **System Settings → Startup and Shutdown → Login Screen (SDDM)** → **Space Neon
  Plasma Minimal**, or via `/etc/sddm.conf.d/space-neon.conf`:
  ```ini
  [Theme]
  Current=SpaceNeonPlasmaMinimal
  ```
- Test without logging out:
  `sddm-greeter --test-mode --theme sddm/SpaceNeonSDDM/themes/SpaceNeonPlasmaMinimal`
  (use `sddm-greeter-qt6` on Qt 6 distros).
- Virtual keyboard is **opt-in** via the bottom-left **KEYBOARD** button (SDDM's default
  `InputMethod=qtvirtualkeyboard` otherwise opens it automatically over the password form). When
  opened, the clock collapses and the form moves above the keyboard.
- **“Multiple login screens” diagnosis:** the first photo is the SDDM boot greeter (WhiteSur-dark);
  the second is Plasma's **Screen Locking** (`kscreenlocker`) after idle/resume — two separate
  components, not duplicate SDDM instances. On this machine SDDM is the only active display manager
  (`lightdm` is installed but not running). The boot greeter is now themed by this repo; tune or
  disable auto-lock under **System Settings → Screen Locking** if a second password prompt is not
  wanted (security trade-off).

### 4.11 Rofi launcher

- ✅ **Shortcut & launch behavior:** `install.sh` / `deploy.sh` bind `space-neon-launcher` to
  `Meta+Space` via `rofi/space-neon-launcher.desktop` (`X-KDE-Shortcuts=Meta+Space`,
  `StartupNotify=false` so Plasma does not flash a taskbar entry) plus a
  `[space-neon-launcher.desktop]` entry in `~/.config/kglobalshortcutsrc`; Plasma 5 reloads
  `kglobalaccel5`, Plasma 6 picks it up on login. Rebind or clear it in
  **System Settings → Shortcuts**. (`Alt+Space` is usually KRunner; either is fine.)
- **Wayland & missing binary guard:** `rofi/space-neon-launcher` automatically prefers
  `rofi-wayland` on Wayland sessions when installed, falls back to `rofi` (or default config if
  `~/.config/rofi/config.rasi` is missing), and shows a desktop notification if neither `rofi` nor
  `rofi-wayland` is installed (e.g. `sudo apt install rofi`). Both `install.sh` and `deploy.sh`
  also warn if `rofi` is missing.
- ✅ **Package install prompt:** if `rofi` is missing, the installer asks whether to install the
  `rofi` package before continuing (using the detected `apt`/`dnf`/`pacman`/`zypper`/`apk`/
  `eopkg`/`xbps` package manager). Use `--install-rofi` to install without asking or
  `--no-rofi` to skip the prompt in non-interactive runs.
- Add modes worth having:
  - `powermenu` — lock / logout / suspend / reboot / shutdown via `loginctl` and `systemctl`
  - `clipboard` — `greenclip` or `cliphist`
  - `combi` — apps + windows + run in one list (`-show combi`)
- **Theme variants:** duplicate `config.rasi` as `config-ice.rasi`, `config-light.rasi` and switch
  with `rofi -config …` or a `--theme` flag in the launcher. Keep the 2 px border and square
  corners; that is the signature.
- Minor polish: `lines: 7` → `9` on large screens, `element-icon size: 20px` → `24px`, and add a
  `hint` row at the bottom with the current mode.

### 4.12 Beyond the desktop (app-level consistency)

The theme stops at the Plasma/GTK boundary. Optional extras, in order of impact:

- **Qt apps (Kvantum):** create a `SpaceNeon` Kvantum theme (dark, orange focus) for apps that
  don't follow the color scheme well.
- **GTK4 / libadwaita:** install `adw-gtk3-dark` + **Gradience**, and export your palette; bare
  `gtk.css` cannot override libadwaita fully.
- **Flatpak:** `flatpak override --user --filesystem=xdg-config/gtk-3.0:ro` (and `gtk-4.0`), or set
  `GTK_THEME` per app. The portal won't pick up your CSS otherwise.
- **Firefox:** generate a `userChrome.css` with the same background/accent and enable
  `toolkit.legacyUserProfileCustomizations.stylesheets`.
- **Editor/terminal ecosystem:** VS Code theme, Neovim colorscheme, `btop`, `fastfetch`, `bat`,
  `fzf` colors. A single accent hex in each config goes a long way.
- Ship these as `extras/` with an opt-in `./install.sh --with-extras` so the core stays lean.

### 4.13 Boot chain (optional showpiece)

A coherent boot sequence is the difference between "a theme" and "a distro":

1. **GRUB** — dark background, orange selection, same monospace font (`grub-mkconfig` after
   editing `/etc/default/grub` and a `theme.txt`).
2. **Plymouth** — logo + spinner matching `busywidget.svg`; install to
   `/usr/share/plymouth/themes/space-neon/` and run `plymouth-set-default-theme -R space-neon`.
3. **SDDM** — the screen described above.
4. **Plasma splash** — already covered.

Use the **same logo source** (one SVG → PNG at the sizes each stage needs) so the mark never
changes shape between stages.

### 4.14 Variants & accessibility

- **Light variant** (`Space Neon Daylight`): invert background values, keep orange accents, darken
  the orange slightly for contrast on white (`#D95A00`).
- **High contrast:** pure white text, `contrast=7` in `[KDE]`, 2 px focus rings, no translucency.
- **Colorblind check:** orange-on-black is safe; orange vs green status dots are not. Differentiate
  success/error with icons as well as color.
- **Reduced motion:** avoid long fades in `Splash.qml` for users who set reduced motion; keep
  `Behavior` durations short.
- **Both variants = same structure**, only palette files differ. Generate them, don't fork the repo.

---

## 5. Fix list (highest value first)

| Priority | Issue | Fix |
|---|---|---|
| **P0** | ✅ Fixed: SDDM theme had no `Main.qml`; background path pointed to `/usr/share/sddm/themes/SpaceNeon/`; installed to `~/.local/share/sddm/themes` | Added self-contained QML greeter, relative `background=background.jpg`, system-wide install via `sudo` with font sync, and updated docs/test command (see 4.10) |
| **P0** | ✅ Fixed: `contents/defaults` now sets `ColorScheme=SpaceNeonPlasmaMinimal` | Also updated the same key in `desktoptheme/colors` |
| **P0** | ✅ Fixed: Rofi launcher flashed in taskbar and closed when `rofi` was missing | Added `StartupNotify=false` to `rofi/space-neon-launcher.desktop`, `rofi-wayland`/missing-binary notification guard in `rofi/space-neon-launcher`, and missing-`rofi` warning in `install.sh`/`deploy.sh`; installer now asks before installing the `rofi` package |
| **P1** | ✅ Fixed: Konsole scheme now has the full 16-color ANSI palette with intense variants | See 4.9 |
| **P1** | ✅ Fixed: `install.sh` and `deploy.sh` drifted (warnings, YAMIS guard, output) | Extracted the shared flow and helpers into `lib/common.sh`; `install.sh` only bootstraps from GitHub and `deploy.sh` is a local wrapper, both calling `space_neon_install_main` with shared flag parsing |
| **P1** | ✅ Fixed: no opt-in for Plasma 6 dynamic accent | Added `--accent-from-wallpaper` (off by default, writes `accentColorFromWallpaper=true`; default writes `false`) and documented it in README/INSTALL |
| **P1** | ✅ Fixed: `--backup` snapshots managed files to `~/.local/share/space-neon-backup/<date>/`; `uninstall.sh` restores the newest backup or removes theme files | Backup helpers live in `lib/common.sh`; preview with `./uninstall.sh --dry-run` |
| **P2** | `lookandfeeltool -a` silently disables Night Color (`[kwinrc][NightColor] Active=false`) | Remove it or make it an explicit choice |
| **P2** | ✅ Fixed: README, INSTALL, scripts, Konsole, desktop theme, and SDDM now use "Space Neon Plasma Minimal" | Display names aligned with `SpaceNeonPlasmaMinimal` IDs |
| **P2** | ✅ Fixed: licensing was inconsistent (README MIT, metadata GPL-3.0/GPLv3, no `LICENSE`) | Unified on GPL-3.0-or-later; added full `LICENSE` and updated metadata + README |
| **P2** | ✅ Fixed (icons): 4 identical 600 KB logos + 3 identical FDM icons | Single icon sources in `icons/`, aliases copied at install time; logo SVG shrunk to ~50 KB. 13 MB wallpapers still open |
| **P3** | Aurorae decoration "not working" | Test on Plasma 5.27 + 6.x; if unreliable, document Breeze fallback or ship a KWin script alternative |

---

## 6. Tooling & developer experience

These turn a personal rice into a maintainable project:

1. **Shared library** — ✅ `lib/common.sh` now holds the managed-path/backup helpers, font
   install/config, SDDM install, rofi prompt/install, KDE config writes, and the entire shared
   `space_neon_install_main` flow plus flag parsing. `install.sh` and `deploy.sh` are thin
   entrypoints that differ only in how they locate `SCRIPT_DIR`.
2. **Flags** — `--dry-run`, `--backup`, `--uninstall`, `--no-font`, `--no-icons`,
   `--force-gtk` (✅ already implemented), `--accent=#RRGGBB`, `--font="Family"`, `--wallpaper=file`. Print what will change.
3. **`scripts/validate.sh`** — `shellcheck`, `desktop-file-validate`, `xmllint` on SVGs,
   `python -m json.tool` on every `metadata.json`, and a check that each `.colors` has the required
   sections and no `Blue` fallback.
4. **`Makefile`** — `make install`, `make deploy`, `make accent HEX=#00E5FF`, `make preview`,
   `make uninstall`, `make release`.
5. **CI** — GitHub Actions: shellcheck + validation + a KDE Neon container that runs
   `kpackagetool6 --type Plasma/Theme --install …` and `lookandfeeltool` smoke tests.
6. **Preview script** — `scripts/screenshot.sh` that captures desktop, window, and splash for the
   README gallery (spectacle + `ksplashqml`).
7. **Versioned releases** — tag `v1.0.0` and point the one-liner at the tag, not `master`, so
   installs are reproducible.

---

## 7. Release & distribution

- **KDE Store / Pling** — upload the look-and-feel + desktop theme packages; this is where most
  users find KDE themes.
- **AUR** — `space-neon-plasma-git` PKGBUILD (Arch/Manjaro audience is large for this aesthetic).
- **README showcase** — ✅ full screenshot gallery lives in the repo: desktop (`preview.png`),
  Rofi launcher (`screenshots/launcher.png`), Konsole (`screenshots/konsole.png`), SDDM login
  (`sddm/.../preview.jpg`), default Ember splash (`screenshots/splash-ember.png`), and the Ice
  accent splash (`screenshots/accent-ice-splash.png`). A short GIF of `install.sh` running
  would still help.
- **Launch post** — r/unixporn, r/kde, KDE Discuss. Lead with the boot-to-desktop consistency and
  the "no blue fallback" detail; those are the differentiators.
- **Changelog + issues** — `CHANGELOG.md` and issue templates keep contributions manageable.

---

## 8. Suggested roadmap

| When | Work | Effort | Impact |
|---|---|---|---|
| **Now** | ✅ Done: fix `SpaceNeonOrange` → real scheme ID; finish SDDM; add Konsole colors; fix Rofi launcher | — | High (correctness) |
| **Now** | ✅ Done: deduplicate assets, add `LICENSE`, align docs | — | Medium |
| **Next** | ✅ `scripts/set-accent.sh` + 5 accent variants; palette audit (`svg`/`svgz` included) | — | High (signature feature) |
| **Next** | ✅ `uninstall.sh` + `--backup` (backup helpers in `lib/common.sh`); shared-lib extraction complete | — | High (trust) |
| **Next** | ✅ Deduplicated `install.sh`/`deploy.sh` into `lib/common.sh`; added rofi install prompt and optional `--accent-from-wallpaper` (off by default) | — | High (maintainability) |
| **Next** | GTK/Kvantum/libadwaita extras + rofi powermenu | 4–6 h | Medium |
| **Later** | `layout.js` default panel; Plymouth/GRUB themes; ✅ screenshot/preview set | 1–2 days | High (polish) |
| **Later** | CI, KDE Store/AUR packaging, pinned font version | 1–2 days | Medium (growth) |
| **Later** | Light/high-contrast variants generated from one palette | 1–2 days | Medium (reach) |

---

## 9. Weekend checklist

> Audited 2026-12-27. All weekend checklist items complete.

- [x] Change `SpaceNeonOrange` → `SpaceNeonPlasmaMinimal` in `look-and-feel/.../defaults`
- [x] Add the missing Konsole ANSI colors
- [x] Decide: fix or remove SDDM; fix the background path either way
- [x] Switch the splash progress bar to orange
- [x] Try one accent variant (Ice `#00D4FF`) via `set-accent.sh` and screenshot it
  (`screenshots/accent-ice-splash.png`; repo restored to Ember afterwards)
- [x] Darken `[Colors:Button]` and the Aurorae titlebar to match the black identity
- [x] Add `--backup` and an `uninstall.sh`
- [x] Deduplicate the 600 KB logos and the 3 FDM icons
- [x] Add `LICENSE` (GPL-3.0) and a `CHANGELOG.md`
- [x] Bind `space-neon-launcher` to `Meta+Space`
  (desktop entry + `kglobalshortcutsrc` in `lib/common.sh`, called by both installers and cleaned up by `uninstall.sh`)
- [x] Capture real screenshots and previews for the README and theme packages
  (`preview.png` desktop, `screenshots/launcher.png`, `screenshots/konsole.png`,
  SDDM `preview.jpg`, Ember `screenshots/splash-ember.png`, and
  `contents/previews/` assets in both look-and-feel packages; old placeholder previews removed)
- [x] Remove the remaining Breeze-blue accent fallbacks from the desktop theme SVGs
  (`busywidget.svg`, `glowbar.svg`, meters, buttons, pager, tray icons) and teach
  `set-accent.sh` to rewrite `.svg`/`.svgz` assets
- [x] Unify `install.sh` and `deploy.sh` into one shared implementation in `lib/common.sh`
  (and point `set-accent.sh` at `lib/common.sh` for accent tokens)
- [x] Add optional Plasma 6 accent-from-wallpaper support via `--accent-from-wallpaper`
  (off by default so the orange identity stays the default)
- [x] Ask before installing the `rofi` package when it is missing
  (`--install-rofi` / `--no-rofi` for non-interactive runs)

---

## 10. Open decisions

1. **Plasma 5 support** — keep the dual `kwriteconfig5/6` paths, or target Plasma 6 only and simplify?
2. **Name** — ✅ Decided: "Space Neon Plasma Minimal" for display name, `SpaceNeonPlasmaMinimal` for IDs.
3. **License** — ✅ Decided: GPL-3.0-or-later (see `LICENSE`).
4. **SDDM** — ✅ Decided: keep and finish the real QML theme (see §4.10).
5. **Repo size** — keep full-resolution wallpapers in-repo, move them to releases, or use LFS?
6. **Dynamic color** — ✅ Decided: keep the fixed orange identity by default, but offer Plasma 6's
   "accent from wallpaper" as an opt-in via `./install.sh --accent-from-wallpaper` (or
   `./deploy.sh --accent-from-wallpaper`). The default writes `accentColorFromWallpaper=false`.

---

*Keep the accent rare, the blacks deep, and every change reproducible from this repo. That is the
whole theme.*
