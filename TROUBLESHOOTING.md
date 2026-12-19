# Retroid Pocket 6 — Troubleshooting & Gotchas

Every one of these cost real debugging time on a full build. If something isn't working,
it's probably in here.

---

## SD card

**The card gets rejected / asks to be formatted.**
A Windows-formatted exFAT card is refused by the RP6. Format it **on the device**:
Settings → Storage → Format → **Portable storage** (never internal/adoptable — that
encrypts it and Windows can't write to it). If Windows won't give the card a drive letter
afterward, assign one with `diskpart`: `select disk N` → `select partition 1` →
`assign letter=G`.

---

## Frontend (ES-DE)

**ES-DE hangs on a black screen at startup.**
It needs All-files access, which Android won't grant automatically:
```
adb shell appops set org.es_de.frontend MANAGE_EXTERNAL_STORAGE allow
```

**Box art won't scrape / stops partway.**
Use a free **ScreenScraper.fr** account (Menu → Scraper → Account settings). Without it
you're on a shared anonymous quota that runs dry long before a large library finishes.
Set the region to match your games for correct box art. Scraped media can be tens of GB
and lands on **internal** storage — ES-DE can relocate its media directory to the card.

**Avoid the stock Retroid launcher.** It's a beta that crashes on games without art
(`NullPointerException: gameLogoA must not be null`), mislabels games, and stores art in a
private cache keyed by each ROM's MD5 — so no PC scraper (Skraper/Skyscraper) can populate
it. Its own scraper tops out around ~58% and must be run per-system. ES-DE reaches near-100%
in one pass.

**Per-system emulator/core choice won't stick when set over ADB.**
ES-DE rewrites its gamelists and drops externally-injected `<alternativeEmulator>` edits.
The alternative emulator **must be set in ES-DE's UI** (Menu → Other Settings → Alternative
Emulators), not by editing files.

---

## Switch (Eden)

**Games load, apply patches, then die — the single most common Switch failure.**
Log shows repeated:
```
Render.Vulkan <Error> vulkan_device.cpp:749:GetSupportedFormat:
Format=44 ... host hardware does not support it
```
The stock Qualcomm driver (Vulkan 1.3.x) lacks required formats. Fix: install a current
**Mesa Turnip** driver (Vulkan 1.4.x) for the Adreno 740 from
<https://github.com/K11MCH1/AdrenoToolsDrivers/releases>.

- **Install it through Eden's UI** (Settings → Graphics → GPU Driver → Install). Copying the
  zip into Eden's folder sets `driver_path` but does **not** register the driver — Eden
  silently falls back to Qualcomm with no error.
- Older Turnip builds can silently fail to load on the Adreno 740 — use a recent one.

**If a newer build makes a game worse**, switch back to the last working driver
in Eden. Keep that ZIP and compare the same scene with the same emulator version
before changing any other settings.

If you're trying several builds, [Driver Driver](https://github.com/chosen-man/driver-driver#first-download)
is an optional way to download the ZIPs on the RP6. In **My drivers → Log test**,
save the game, Eden version and result against the archive. You still install
and select the driver in Eden as above.

**Eden won't save settings** (`Config file could not be saved!` in the log).
Happens if `config.ini` was pushed over ADB — the file ends up owned by `shell` and Eden
can't write it. Set values in the UI, or `chmod 666` the config.

**Tuning that worked (Mario Kart 8 as reference):** Resolution 1x, **Async shaders ON**,
GPU accuracy Normal, CPU accuracy Auto, AA off, bilinear filter. Early stutter is the
**shader cache filling** — it settles over the first hour. Don't panic-revert settings
during that window; change one thing at a time.

---

## PlayStation 2 (NetherSX2 / ARMSX2)

**Games launched from ES-DE won't boot (but work when launched inside the emulator).**
ES-DE hands the emulator the game as a Storage Access Framework `content://` URI. NetherSX2
can only read it if it holds a **persistent folder grant** to that folder. Fix: in
NetherSX2's own UI, add your `ROMs/ps2` folder as a game directory (the folder-picker grant
is what matters). After that, ES-DE launches work.

- **All-files access can't be given to NetherSX2** — it declares no storage permissions
  (it's SAF-only by design), so `appops` no-ops.
- If a specific game hangs at startup with a `FileHelper.findFiles` crash, the emulator has
  a **stale game directory** pointing at a folder that no longer exists — fix the directory
  in its settings.

**Black borders in games.** In the emulator: Graphics → Aspect Ratio **16:9** + **Enable
Widescreen Patches**, *and* turn widescreen on in the game's own options. All three are
needed — 16:9 alone just stretches the image.

---

## RetroArch (all the retro systems)

**RetroArch ships with almost no cores.** Each system's core must be downloaded:
RetroArch → Online Updater → **Core Downloader**. Cores install to protected app-private
storage, so they can't be sideloaded over ADB — use the in-app downloader.

Default cores per system: NES `mesen`, SNES `snes9x`, GB/GBC `gambatte`, GBA `mgba`,
Genesis/MS/GG/Sega CD `genesis_plus_gx` (one core, four systems — pick plain "Genesis Plus
GX", *not* "GX Wide" or PicoDrive), 32X `picodrive`, PC Engine `mednafen_pce`, PS1
`mednafen_psx`, Neo Geo `fbneo`, Neo Geo CD `neocd`, NGP `mednafen_ngp`, Atari 2600
`stella`, Lynx `handy`.

**PS1 graphics are a corrupted, color-noise mess.**
Beetle PSX's hardware renderer on the OpenGL driver produces garbage on Adreno. Fix — for a
crisp, glitch-free, upscaled picture:
- RetroArch → Settings → Drivers → **Video: vulkan**
- Beetle PSX core option: **Renderer = hardware** (becomes hardware_vk on the Vulkan driver)
- Internal resolution: 4x (or higher)

(A "software" renderer also renders correctly at full speed, just without upscaling.)

**Arcade games error with "required files missing" / romset errors.**
Arcade ROMs are locked to a specific emulator version. Modern MAME and current FBNeo are
strict and reject older sets. Identify your set (look at the ROM filenames inside a zip) and
use the **matching core**:
- Old-style names like `41_09.rom`, `41_gfx1.rom` (merged regions) → a **MAME 0.78-era** set
  → use **MAME 2003-Plus**.
- Set the arcade core in ES-DE's UI (Alternative Emulators), same as PS2.
- Skip the MAME startup disclaimer with the core options
  `mame2003-plus_skip_disclaimer` / `_skip_warnings = "enabled"`.
- Neo Geo arcade games need the Neo Geo BIOS (`neogeo.zip`) in the same folder; individual
  games may still mismatch — play those via the dedicated Neo Geo core instead.

---

## Controller

**In-game shows on-screen touch controls instead of using the physical buttons.**
Turn off RetroArch's overlay: Settings → On-Screen Display → On-Screen Overlay → **Display
Overlay: Off** (or config `input_overlay_enable = "false"`). If the physical pad still isn't
mapped, download controller profiles: Online Updater → **Update Controller Profiles**.

---

## Boot straight into ES-DE (console feel)

ES-DE can be the Android home launcher (it has a `MainActivityHomeApp`):
```
adb shell cmd package set-home-activity 'org.es_de.frontend/org.es_de.frontend.MainActivityHomeApp'
```
Trade-off: reaching other apps then needs the Recents/app-switcher. Revert with the stock
launcher's component, or Settings → Apps → Default apps → Home app.

---

## Handy ADB diagnostics

Launch a RetroArch game manually (raw path, so no SAF permission issues) and read the log:
```
adb shell am start -n com.retroarch.aarch64/com.retroarch.browser.retroactivity.RetroActivityFuture \
  --es ROM "<rom path>" --es LIBRETRO "<core .so path>" --es CONFIGFILE "<retroarch.cfg path>"
adb logcat -d | grep -i retroarch
```
Set `log_verbosity = "true"` in `retroarch.cfg` for detailed core/content lines. A missing
core logs `is not a file ... init_libretro_symbols()` regardless of verbosity.
