# NitroSense UI (Linux)

Acer Nitro AN515-55 uchun NitroSense ko'rinishidagi norasmiy Linux ilovasi (PySide6 + Qt 6 QML):
fan boshqaruvi, quvvat rejimi, harorat va yuklanish grafiklari, klaviatura yoritgichi.

> Acer bilan bog'liq emas. "Acer" va "NitroSense" Acer Inc. savdo belgilari.
> Faqat AN515-55 da sinalgan.

## Talablar

- Python 3 (`python3-venv` bilan)
- [Div-Acer-Manager-Max](https://github.com/PXDiv/Div-Acer-Manager-Max) (DAMX): demon (`/run/DAMX.sock`)
  va `linuwu_sense` yadro moduli (Div-Linuwu-Sense v25.701 bilan sinalgan)
- `power-profiles-daemon`; NVIDIA GPU ma'lumoti uchun `nvidia-smi`

Drayversiz ham interfeysni ko'rish mumkin (`--backend=fake`).

## O'rnatish

```bash
bash install.sh
```

O'rnatmasdan sinash:

```bash
python3 -m venv .venv && .venv/bin/pip install -r requirements.txt
.venv/bin/python3 -m app --backend=fake     # soxta ma'lumot bilan
.venv/bin/python3 -m app --backend=driver   # haqiqiy qurilma
```

Masshtab: `NITROSENSE_SCALE=1 nitrosense` (standart 1.25).

## AN515-55 uchun qo'shimchalar

| Fayl | Nima uchun | Qayerga |
|---|---|---|
| `system/linuwu-sense.conf` | modul parametrlari | `/etc/modprobe.d/` |
| `system/90-nitro-key.hwdb` | N tugmasi | `/etc/udev/hwdb.d/`, keyin `systemd-hwdb update` |
| `system/ppd-nitrosense.conf` | quvvat rejimi tuzatishi | `/etc/systemd/system/power-profiles-daemon.service.d/` |
| `driver-patch/an515-55-kb.patch` | klaviatura chirog'i qotishini tuzatadi | Div-Linuwu-Sense v25.701 manbasida `patch -p1` |

Patch faqat Div-Linuwu-Sense v25.701 ga tushadi, asl
[Linuwu-Sense](https://github.com/0x7375646F/Linuwu-Sense) (GPL-3.0) ga tushmaydi; yoritgich ketma-ketligi
[ImKydo/Linuwu-Sense-AN515-55-Patch](https://github.com/ImKydo/Linuwu-Sense-AN515-55-Patch) dan olingan.

## Ishlab chiqish

- `app/qml/` interfeys, `app/backend/` drayver bilan aloqa ([BACKEND.md](BACKEND.md))
- Testlar: `NITRO_BACKEND=fake python3 tools/itest.py`

## Litsenziya

Dastur kodi: GNU GPL v3 (`GPL-3.0-only`), to'liq matni [LICENSE](LICENSE) faylida.

GPL quyidagilarga taalluqli emas:

- Acer'ga tegishli grafika: `app/assets/` va `desktop/icons/` dagi rasmlar hamda QML ichidagi
  NitroSense'dan olingan belgi va logotip chizmalari. Huquqlar Acer Inc. da.
- Selawik shrifti: SIL OFL (`app/assets/fonts/OFL-Selawik.txt`).
- `driver-patch/`: Linuwu-Sense hosilasi, o'sha loyiha litsenziyasi (GPL-3.0) amal qiladi.
