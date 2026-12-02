# autil-sway

A plain black sway setup with one bar along the top. Square corners, thin borders, a near-white accent and small icons.

![autil-sway](assets/screenshot.png)

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/grangedevgroup-code/autil-sway/main/install.sh | bash
```

Or from a clone:

```sh
git clone https://github.com/grangedevgroup-code/autil-sway
cd autil-sway
./install.sh
```

The installer:

- installs the packages with dnf, pacman, apt or zypper (Fedora, Arch, Debian, Ubuntu, openSUSE)
- moves any existing sway, waybar, foot, mako, wofi and swaylock configs to `~/.config/autil-sway-backup/<date>/`
- copies the new configs into `~/.config`
- turns on power profiles (power-profiles-daemon, or tuned-ppd on Fedora)
- reloads sway if you run it from inside a sway session

On Arch it runs `pacman -Syu`, so the system gets updated first, because Arch does not support installing against an old package database.

Run it as your normal user. It asks for sudo when it installs packages. Use `./install.sh --no-packages` to copy only the configs.

On atomic systems (Fedora Sway Atomic and other ostree systems) the installer skips packages and lists any missing commands so you can add them with `rpm-ostree install`.

Log out and pick Sway at the login screen, or run `sway` from a TTY.

## What you get

| Part | Config |
| --- | --- |
| Sway | Window management, key bindings, 2px square borders, small gaps, idle lock, touchpad setup |
| Waybar | One bar along the top with icons |
| Foot | Opaque black terminal |
| Mako | Notifications in the same colors |
| Wofi | App launcher on `Super+D` |
| Swaylock | Lock screen over the wallpaper |
| Swaynag | Confirmation bar before logging out or powering off |
| Wallpaper | Black SVG with a faint grid, mark and key list on the left |

The bar shows, left to right: a home button that opens the app launcher, workspaces, sway mode, scratchpad, window title, then power profile, CPU load and temperature, memory, GPU, disk, network speed, Wi-Fi or wired network, Bluetooth, speaker volume, microphone volume, brightness, battery, tray, date and time with seconds, and three buttons: screen lock on/off, log out and power off. Brightness, battery and Bluetooth hide on machines that have none.

GPU load comes from `nvidia-smi` on NVIDIA, `gpu_busy_percent` on AMD, and the current clock on Intel.

Clicks on the bar:

- power profile: click to cycle, right click for a menu
- CPU: opens `top`
- Wi-Fi or network: click to pick a network, right click for connection settings
- Bluetooth: click for devices, right click to turn it on or off
- speaker and microphone: click to mute, scroll to change, right click for pavucontrol. Both keep showing their level while muted, with the icon turned amber.
- brightness: scroll to change
- clock: hover for a calendar
- cup: turns the idle lock and screen blanking off until you click it again, for videos or presentations
- log out and power off buttons ask first. Right click power off to lock, suspend or reboot. `Super+Escape` locks.

Icons come from the Nerd Fonts symbols font, which is included in `assets/fonts` with its MIT license and installed to `~/.local/share/fonts/autil-sway`.

## Touchpad and mouse

Touchpads work like they do in GNOME and Fedora: tap to click, two finger tap for right click, three finger tap for middle click, tap and drag, natural two finger scrolling, two finger click for right click, and the touchpad is ignored while you type. Swipe left or right with three fingers to change workspace. The cursor is Adwaita at size 24 in every app.

To change any of this, add your own `input` block in `~/.config/sway/config.d/`. `swaymsg -t get_inputs` lists your devices.

## Extra programs

Besides sway and its tools, the installer adds:

- Firefox, unless it is already installed (Firefox ESR on Debian)
- Thunar file manager with USB mounting, trash and thumbnails (gvfs, tumbler)
- imv image viewer and mpv video player
- wdisplays for screen layout and resolution
- clipboard history (cliphist, or clipman on Fedora)
- gnome-keyring for saved Wi-Fi and browser passwords
- upower for battery status
- blueman and bluez for Bluetooth
- pavucontrol for audio devices
- color emoji font, JetBrains Mono and Xwayland for older X11 apps

## Colors

| Use | Color |
| --- | --- |
| Background | `#050505` |
| Surfaces | `#0A0A0A` |
| Borders | `#303030` |
| Text | `#D5D8DC` |
| Accent | `#E8EAED` |
| Warning | `#D5A64A` |

## Keys

`Super` is the mod key. `Super+Shift+/` shows every binding in a searchable list.

| Keys | Action |
| --- | --- |
| `Super+Enter` | Terminal |
| `Super+D` | App launcher |
| `Super+Shift+Q` | Close window |
| `Super+H J K L` or arrows | Move focus |
| `Super+Shift+H J K L` or arrows | Move window |
| `Super+1` to `0` | Go to workspace |
| `Super+Shift+1` to `0` | Move window to workspace |
| `Super+Tab` | Previous workspace |
| `Super+B` / `Super+V` | Split horizontally / vertically |
| `Super+S` / `W` / `E` | Stacked / tabbed / toggle split layout |
| `Super+F` | Fullscreen |
| `Super+Shift+Space` | Toggle floating |
| `Super+Space` | Switch focus between tiled and floating |
| `Super+R` | Resize mode |
| `Super+-` / `Super+Shift+-` | Show / send to scratchpad |
| `Super+Shift+P` | Power profile menu |
| `Super+Shift+F` | File manager |
| `Super+Shift+W` | Web browser |
| `Super+P` | Display settings |
| `Super+Shift+V` | Clipboard history |
| `Super+Shift+E` | Power menu |
| `Super+Escape` | Lock |
| `Super+N` / `Super+Shift+N` | Dismiss one / all notifications |
| `Super+Shift+C` | Reload sway |
| `Print` | Screenshot of the screen |
| `Shift+Print` | Screenshot of an area |
| `Super+Print` | Screenshot of the focused window |

Volume, mute, media and brightness keys work too. Screenshots go to `~/Pictures/Screenshots` and the clipboard.

The screen locks after 5 minutes idle and turns off after 10.

## Local changes

Put your own sway settings (outputs, keyboard layout, extra bindings) in `~/.config/sway/config.d/`. Every file there is loaded last, and the installer keeps that folder when you reinstall. For example:

```
# ~/.config/sway/config.d/local.conf
output DP-1 mode 2560x1440@144Hz
input type:keyboard xkb_layout us
```

## Update

Run the install command again. Your previous configs go to a new backup folder each time.

## Uninstall

```sh
~/.local/share/autil-sway/uninstall.sh
```

Or `./uninstall.sh` from a clone. It removes these configs and restores the newest backup. Packages stay installed.
