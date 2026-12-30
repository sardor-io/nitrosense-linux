# Backend API

UI ma'lumotni **faqat** `backend` kontekst obyektidan oladi va unga faqat shu yerdagi metodlar orqali yozadi.
Uchta amalga oshirish bor, API'lari bir xil:

| `--backend=` | Nima | Fayl |
|---|---|---|
| `mock` (standart) | QML'dagi soxta backend — skrinshotdagi holat, kichik tasodifiy o'zgarishlar | `app/qml/MockBackend.qml` |
| `fake` | Python `DriverBackend` + xotiradagi `FakeDriverClient` — drayversiz tekshirish | `app/backend/` |
| `driver` | Python `DriverBackend` + `DamxClient` — haqiqiy drayver (DAMX demoni + sysfs) | `app/backend/` |

Tanlov: `python3 -m app --backend=fake` yoki `NITRO_BACKEND=fake`. API mosligi testi:
`NITRO_BACKEND=fake python3 tools/itest.py` (55 ta test ikkala backend'da o'tadi).

## Drayverni ulash

1. `app/backend/client.py` dagi `DriverClient` dan meros oling va metodlarni amalga oshiring
   (`read_fans`, `read_sensors`, `read_power_source`, `read_state`, `set_*`). Har metodning docstring'ida
   kirish/chiqish birliklari va diapazoni yozilgan. Amalga oshirilmagan metod `NotImplementedError` ko'tarsa,
   `DriverBackend` uni jim o'tkazib yuboradi (UI ishlayveradi).
2. `app/backend/__init__.py` dagi `make_client("driver")` da o'z mijozingizni qaytaring.
3. `python3 -m app --backend=driver` bilan ishga tushiring.

`DriverBackend` o'zi bajaradi: RPM har 5 s, sensorlar va grafik har 4 s (720 nuqta), CPU/GPU Min/Max,
Power Plan tanlovi (`powerPlan`), drayver xatolarini yutish. Faqat UI ga tegishli holat —
`temperatureUnit`, `recentColors`, `lcdReminderDismissed` — `QSettings` da saqlanadi (drayverga bormaydi).

## Xususiyatlar

Har xususiyatning `<nom>Changed` signali bor. Qiymatlar UI birliklarida (RPM, °C, %).

| Xususiyat | Tur | Standart |
|---|---|---|
| `frozen` | bool | `False` |
| `fanMode` | str | `auto` |
| `coolBoost` | bool | `False` |
| `cpuFanRpm` | int | `0` |
| `gpuFanRpm` | int | `0` |
| `cpuFanAuto` | bool | `True` |
| `gpuFanAuto` | bool | `True` |
| `cpuFanLevel` | int | `4` |
| `gpuFanLevel` | int | `4` |
| `cpuFanMaxRpm` | int | `4918` |
| `gpuFanMaxRpm` | int | `5769` |
| `cpuFanIdleRpm` | int | `1554` |
| `gpuFanIdleRpm` | int | `1851` |
| `gfeInstalled` | bool | `False` |
| `stickyKeys` | bool | `False` |
| `winMenuKey` | bool | `True` |
| `lcdOverdriveSupported` | bool | `True` |
| `lcdOverdrive` | bool | `False` |
| `lcdReminderDismissed` | bool | `False` |
| `backlightTimeout` | bool | `True` |
| `lightingMode` | str | `static` |
| `keyboardBrightness` | int | `5` |
| `zoneColors` | QVariantList | `['#ff0000', '#ff0000', '#ff0000', '#ff0000']` |
| `zoneEnabled` | QVariantList | `[True, True, True, True]` |
| `lightEffect` | str | `wave` |
| `lightSpeed` | int | `5` |
| `lightDirection` | str | `left` |
| `dynamicColor` | QColor | `#ff0000` |
| `recentColors` | QVariantList | `[]` |
| `soundMode` | str | `shooter` |
| `temperatureUnit` | str | `C` |
| `cpuTemp` | int | `0` |
| `cpuTempMin` | int | `0` |
| `cpuTempMax` | int | `0` |
| `cpuLoad` | int | `0` |
| `gpuIdle` | bool | `True` |
| `gpuTemp` | QVariant | `None` |
| `gpuTempMin` | QVariant | `None` |
| `gpuTempMax` | QVariant | `None` |
| `gpuLoad` | QVariant | `None` |
| `historyLength` | int | `720` |
| `cpuTempHistory` | QVariantList | `[]` |
| `cpuLoadHistory` | QVariantList | `[]` |
| `gpuTempHistory` | QVariantList | `[]` |
| `gpuLoadHistory` | QVariantList | `[]` |
| `lastSampleTime` | float | `0.0` |
| `powerSource` | str | `ac` |
| `powerPlanAc` | str | `balance` |
| `powerPlanBattery` | str | `balance` |
| `powerPlan` | str | `balance` |

Qiymatlar: `fanMode` — `auto|max|custom`; `cpuFanLevel/gpuFanLevel` — 0–10 (×10%);
`powerSource` — `ac|battery`; `powerPlan*` — `saver|balance|performance`; `lightingMode` — `static|dynamic`;
`keyboardBrightness` — 1–5 (1 = o'chiq); `lightEffect` — `breathing|wave|zoom|shifting|neon`; `lightSpeed` — 1–9;
`lightDirection` — `left|right`; `zoneColors` — 4× `#rrggbb`; `soundMode` —
`shooter|rpg|strategy|movies|music|voice|automatic|custom`; `temperatureUnit` — `C|F` (UI °F ni o'zi hisoblaydi);
`gpuTemp/gpuLoad` — `gpuIdle` da `null`; tarixlar — eng ko'pi 720 nuqta, eskisi boshida; `lastSampleTime` — ms.
`frozen` — taymerlarni to'xtatadi (faqat `grab.py` va testlar uchun).

## Metodlar (QML chaqiradi)

| Metod | Ta'sir |
|---|---|
| `setFanMode(mode)` | rejim; `auto` → CoolBoost yoqiladi, `max` → o'chadi |
| `setCoolBoost(on)` | CoolBoost (faqat Auto rejimda faol) |
| `setCpuFanAuto(on)`, `setGpuFanAuto(on)` | Custom rejimdagi Auto tumbleri |
| `setCpuFanLevel(n)`, `setGpuFanLevel(n)` | Custom slayder, 0–10 |
| `setPowerSource(src)`, `setPowerPlan(src, plan)` | quvvat manbai / rejimi (har manba alohida) |
| `setTemperatureUnit(u)` | `C` yoki `F` |
| `setStickyKeys`, `setWinMenuKey`, `setLcdOverdrive`, `setBacklightTimeout` (bool) | sozlamalar |
| `setLcdReminderDismissed(on)` | "Don't remind me again" |
| `setSoundMode(mode)` | DTS ovoz rejimi |
| `setLightingMode`, `setKeyboardBrightness`, `setZoneColor(i, c)`, `setZoneEnabled(i, on)`, `setLightEffect`, `setLightSpeed`, `setLightDirection`, `setDynamicColor(c)` | yoritgich (Python backend har o'zgarishda to'liq holatni `set_lighting` ga yuboradi) |
| `addRecentColor(c)` | "Recent colors" (eng ko'pi 9, yangisi boshida) |
