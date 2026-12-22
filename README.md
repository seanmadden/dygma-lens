# dygma-lens

Bazecor's Layer Lens as a real overlay on Wayland, for KDE Plasma and other
compositors that support layer-shell.

[Bazecor](https://github.com/Dygmalab/Bazecor)'s Layer Lens draws the current
keyboard layer on screen. Its overlay is an ordinary Electron window that asks
to stay on top, sit at a fixed spot and appear without taking focus. On
Wayland a normal window can ask for none of these, so on Plasma the Lens opens
wherever the compositor puts it, drops behind the window you click, and may
take your typing each time it appears.

dygma-lens shows the same picture in a layer-shell surface, the Wayland
protocol meant for overlays and panels. The overlay stays on top, takes no
focus and passes every click through. Bazecor does not need to be running.

## How it works

- **Layer changes** come from the keyboard's vendor HID report, the one
  Bazecor listens to. hidraw can be shared, so Bazecor can run at the same
  time.
- **The keymap** comes from the newest Bazecor backup of the keyboard, and
  is reloaded when Bazecor writes a new one.
- **The drawing** is Bazecor's own Lens page. It is taken from your installed
  Bazecor AppImage the first time dygma-lens runs, and again after Bazecor is
  updated. No Bazecor code is in this repository.

## Requirements

- A Dygma keyboard with Layer Lens support (Defy, Raise 2 or Sonsei) on
  firmware that sends layer changes. Only the Defy over USB has been tried.
- Bazecor 1.14 or newer, installed so that `bazecor` is on your `PATH`, and
  opened once with the keyboard connected so that a backup exists.
- A Wayland compositor with layer-shell: KDE Plasma, Sway, Hyprland and
  others. GNOME does not have it.
- Python 3.11 or newer with PyGObject and pycairo, GTK 3, gtk-layer-shell and
  WebKitGTK 4.1. On Arch:

  ```bash
  sudo pacman -S python-gobject python-cairo gtk3 gtk-layer-shell webkit2gtk-4.1
  ```

- Read access to the keyboard's hidraw device. Bazecor's udev rules already
  give you that.

## Install

```bash
git clone https://github.com/seanmadden/dygma-lens
cd dygma-lens
./install.sh
```

This copies `dygma-lens` to `~/.local/bin`, installs a systemd user service
and starts it. To remove it:

```bash
systemctl --user disable --now dygma-lens
rm ~/.local/bin/dygma-lens ~/.config/systemd/user/dygma-lens.service
rm -r ~/.config/dygma-lens ~/.cache/dygma-lens
```

## Using it

| On the keyboard | The overlay |
|---|---|
| Switch to another layer | Shows that layer for a few seconds |
| Return to the default layer | Hides |
| Tap a Lens key | Stays up until you tap it again |
| Hold a Lens key | Shows while the key is held |

The Lens keys are the ones in Bazecor's key picker. `pkill -USR1 -f
bin/dygma-lens` does the same as a tap, if you would like to bind a desktop
shortcut to it.

## Settings

Settings live in `~/.config/dygma-lens/config.toml`. Every key is optional.
Restart the service after a change: `systemctl --user restart dygma-lens`.

| Key | Default | Meaning |
|---|---|---|
| `position` | `"bottom"` | `top`, `bottom`, `center`, or a corner such as `"bottom-right"` |
| `margin` | `48` | Gap to the screen edge, in pixels |
| `width` | `1100` | Width in pixels; the height follows the keyboard's shape |
| `monitor` | unset | Screen number, or part of the monitor's model name. Unset lets the compositor choose |
| `opacity` | from Bazecor | 0.1 to 1 |
| `hide_after_ms` | from Bazecor | How long a layer change keeps the overlay up. `0` keeps it up for as long as the layer is on |
| `auto_show` | from Bazecor | Show when the layer changes |
| `show_underglow` | from Bazecor | Draw the underglow LEDs |
| `layout` | from Bazecor | Keyboard language for key labels, such as `"en-US"` |
| `product` | unset | Keyboard to prefer when several are connected: `Defy`, `Raise2` or `Sonsei` |
| `renderer_dir` | unset | Folder holding Bazecor's `lens_window/index.js`, if Bazecor is not an AppImage on your `PATH` |

"From Bazecor" means the value in Bazecor's own Layer Lens settings, which
dygma-lens reads from `~/.config/Bazecor/config.json` and never writes.

## Troubleshooting

- `dygma-lens --watch-hid` prints the packets the keyboard sends. If changing
  layers prints nothing, the firmware is not sending them.
- `dygma-lens --preview 2` shows layer 2 straight away. Stop the service
  first, or you will see two overlays.
- `journalctl --user -u dygma-lens` has the log. Add `-v` to the command in
  the service file for more.

## Limits

- It relies on the inside of Bazecor: the Lens page's interface and the HID
  packet format, as of Bazecor 1.14. A Bazecor update can break it.
- The keyboard's hidraw device also carries ordinary key reports. dygma-lens
  reads them because it has to, looks only at Lens packets and drops the
  rest.
- The WebKit view uses a few hundred MB of memory.

## License

GPL-3.0-only, the same as Bazecor. This project is not affiliated with Dygma.
