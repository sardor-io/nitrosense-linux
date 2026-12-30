# NitroSense UI for Linux

An unofficial Linux app that recreates the look of Acer NitroSense for the **Acer Nitro AN515-55**,
built with PySide6 and Qt 6 QML.

![Main window: fan control, power plan and monitoring](screenshots/main.png)

![Keyboard lighting with four color zones](screenshots/keyboard-lighting.png)

*Screenshots use demo data.*

> This project is not affiliated with or endorsed by Acer. "Acer" and "NitroSense" are trademarks of Acer Inc.
> It has only been tested on the AN515-55.

## Features

- **Fan control:** Auto, Max and Custom modes with live CPU and GPU fan speed
- **Power plan:** Power Saver, Balance and High-Performance, set separately for AC and battery
- **Monitoring:** CPU and GPU temperature and load graphs
- **Keyboard lighting:** four color zones, brightness and dynamic effects

CoolBoost, Sticky Keys, the Win/Menu key switch and sound modes have no Linux equivalent yet:
the app remembers these settings, but they do not change the hardware.

## Requirements

- Python 3 with `venv` (`python3-venv` on Debian and Ubuntu)
- [Div-Acer-Manager-Max](https://github.com/PXDiv/Div-Acer-Manager-Max) (DAMX): its daemon (`/run/DAMX.sock`)
  and the `linuwu_sense` kernel module (tested with Div-Linuwu-Sense v25.701)
- `power-profiles-daemon` for power plans
- `nvidia-smi` for NVIDIA GPU readings

## Installation

```bash
git clone https://github.com/sardor-io/Nitrosense-linux-.git
cd Nitrosense-linux-
bash install.sh
```

Run it without `sudo`. The app runs from this folder, so do not move the folder after installing.

### Try it without installing

The `fake` backend uses demo data and needs no driver:

```bash
python3 -m venv .venv && .venv/bin/pip install -r requirements.txt
.venv/bin/python3 -m app --backend=fake
```

Use `--backend=driver` to control real hardware.

The default window scale is 1.25. To change it: `NITROSENSE_SCALE=1 nitrosense`.

## Extras for the AN515-55

`install.sh` does not install these files. Copy them yourself if you need them.

| File | Purpose | Destination |
|---|---|---|
| `system/linuwu-sense.conf` | Kernel module options | `/etc/modprobe.d/` |
| `system/90-nitro-key.hwdb` | Makes the N key usable | `/etc/udev/hwdb.d/`, then run `systemd-hwdb update` |
| `system/ppd-nitrosense.conf` | Fixes power plan switching | `/etc/systemd/system/power-profiles-daemon.service.d/` |
| `driver-patch/an515-55-kb.patch` | Fixes the keyboard backlight freezing | Apply with `patch -p1` in the Div-Linuwu-Sense v25.701 source |

The patch only applies to Div-Linuwu-Sense v25.701, not to the original
[Linuwu-Sense](https://github.com/0x7375646F/Linuwu-Sense). Its lighting sequence comes from
[ImKydo/Linuwu-Sense-AN515-55-Patch](https://github.com/ImKydo/Linuwu-Sense-AN515-55-Patch).

## Development

- `app/qml/`: user interface
- `app/backend/`: communication with the driver, described in [BACKEND.md](BACKEND.md) (in Uzbek)
- Run the tests: `NITRO_BACKEND=fake .venv/bin/python3 tools/itest.py`

Code comments are in Uzbek.

## License

The source code is licensed under the GNU GPL v3 (`GPL-3.0-only`). See [LICENSE](LICENSE).

The GPL does not cover:

- **Acer artwork:** images in `app/assets/`, `desktop/icons/` and `screenshots/`, and the icon and logo shapes
  in the QML files that come from NitroSense. All rights belong to Acer Inc.
- **Selawik font:** SIL Open Font License (`app/assets/fonts/OFL-Selawik.txt`).
- **`driver-patch/`:** derived from Linuwu-Sense and covered by that project's license (GPL-3.0).
