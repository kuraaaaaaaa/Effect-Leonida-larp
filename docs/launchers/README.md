# Windows Launcher Templates (KB+M, Xbox, PlayStation)

Ready-to-use, pure-ASCII `.bat` launchers for the root of a LarpCity `Larp\` runtime folder (next to `bin\`, `controls.ini`, `cache\`, and `data\`).

Each launcher pairs the right input mode (`LARP_CONTROLS`) with matching on-screen button prompts (`LARP_PROMPTS`) and writes timestamped logs under `logs\`. The console window of each play launcher is titled `LarpCity - Series S/X (...)`; folder, file and `LARP_*` variable names are unchanged.

## Quick Usage

Copy the `.bat` files from this folder into the root of your `Larp\` folder, then:

1. **`1-Select-Game-Folder.bat`** — opens a folder picker for the directory containing `game_scarlett_master.exe` and writes `game-dir.txt`.
   - *Creating `game-dir.txt` by hand:* put the full path of the game folder on the first line and save the file as UTF-8 without a BOM (Notepad: **UTF-8**, not *UTF-8 with BOM* or *ANSI*), the same way the folder picker writes it. With another encoding, letters outside English (e.g. Cyrillic) can be misread, and older copies of these launchers reject any path saved with a BOM.
2. **`2-Fix-NVIDIA-ShaderHeap-RunAsAdmin.bat`** *(NVIDIA GPUs only, run once as Administrator)* — sets the NVIDIA driver shader heap (`2048 MiB` for 12 GB+ VRAM or `1024 MiB` for 8–10 GB VRAM) via `larp.exe nv-profile`.
   - *Optional:* **`2b-Optional-Defender-Exclusion-RunAsAdmin.bat`** *(run as Administrator)* - excludes only `cache\pipelines` from Windows Defender real-time scanning, or removes that exclusion again. The first start writes about 75,000 small files there; Defender used about 4.5% of all processor time during a measured first compilation, so the gain is a few percent at most.
3. **Launch normally (NOT as Administrator)** using the file that matches your console profile and controller:

| Launcher | Profile | Input Mode | On-Screen Prompts | Notes |
|---|---|---|---|---|
| `3-Play-SeriesS-KBM.bat` / `3-Play-SeriesX-KBM.bat` | Series S / X | `LARP_CONTROLS=mnk` | PC key caps (`LARP_PROMPTS=keys`) | Direct 1:1 mouse (`LARP_MOUSE_CAMERA=direct`), `LARP_KEYBOARD_DRIVING=1`, `LARP_VEHICLE_AUTO_CENTER=0`, uses `controls.ini` |
| `4-Play-SeriesS-Gamepad-Xbox.bat` / `4-Play-SeriesX-Gamepad-Xbox.bat` | Series S / X | `LARP_CONTROLS=pad` | Xbox (`A/B/X/Y`, `LARP_PROMPTS=xbox`) | Pure gamepad mode, mouse cursor stays free |
| `5-Play-SeriesS-Gamepad-PS.bat` / `5-Play-SeriesX-Gamepad-PS.bat` | Series S / X | `LARP_CONTROLS=pad` | PlayStation (`LARP_PROMPTS=playstation`) | Native DualSense / DualShock 4 over USB & Bluetooth (no DS4Windows needed) + `LARP_DS_TRIGGERS=1` adaptive triggers |
| `6-Play-SeriesS-8GB.bat` | Series S | `LARP_CONTROLS=mnk` | PC key caps (`LARP_PROMPTS=keys`) | 8 GB VRAM preset: `--stream-budget 2500`, fixed `1920x1080`, `LARP_SKIP_INTRO=1`, `--card-budget` left to the driver. See below |
| `7-Play-LowEnd.bat` | Series S | `LARP_CONTROLS=mnk` | PC key caps (`LARP_PROMPTS=keys`) | Low-end preset (4-6 GB VRAM, weak CPU, 8-16 GB RAM): `1280x720` + `balanced`, textures 2 levels down, `--stream-budget 1500`, 30 fps cap, `LARP_PRELOAD_THREADS=low`. See below |

## 8 GB VRAM preset (`6-Play-SeriesS-8GB.bat`)

For 8-10 GB cards (RTX 3070 / 3070 Ti / 3080 10 GB / 4060 Ti 8 GB, RX 6600 XT-7600 class), and the starting point for 6 GB cards.

It differs from `3-Play-SeriesS-KBM.bat` in four places only:

- `--stream-budget 2500` — caps the title's streamed-texture and geometry pool at 2500 MB, which is what the [setup guide](../setup-and-quickstart.md#step-4--choose-series-scmd-or-series-xcmd-by-vram) recommends for 8-10 GB. Under 10 GiB of dedicated memory the layer would already ask for about a third of the card (`auto_stream_budget` in `crates/larp-gpu/src/pager.rs`); the explicit value makes it deterministic. The title then thins the lowest-priority owners of a category that goes over its budget instead of streaming past what the card holds.
- `LARP_RESOLUTION=1920x1080` — pinned, so the Series S output never drifts to a size that inflates the UI render-target pool.
- `LARP_SKIP_INTRO=1` — skips the 3840x2160, 450-frame intro movie.
- No `--card-budget` — the layer keeps following the driver's real budget for the card, which already reflects other processes and desktop memory. Capping it by hand below what the driver reports is what turns VRAM pressure into a device removal.

Then, in game (`F10`): **Upscaler** DLSS/FSR **Quality**, **Frame Gen** 2x, **Texture detail** Default or `-1`, and **RT local shadows** Low if shadows are the pressure point.

Same preset without the launcher: `options.ini` -> `[menu]` -> `stream_budget = 2500`, and launch `series-s.cmd`.

A 6 GB card: `--stream-budget 1500`, `LARP_RESOLUTION=1664x936` (or `1280x720`), **Upscaler** Performance, **Texture detail** `-2`.

> [!NOTE]
> None of these knobs make the layer reinterpret or shrink the game's own textures: texture resolution is the title's, set in its own (and `larp`'s `F10`) graphics menu; the budget only decides how much of it may be resident and streamed at once. First-launch shader compilation, RAM page-file pressure, and the driver are outside all of it.

## Low-end preset (`7-Play-LowEnd.bat`)

For 4-6 GB cards and older CPUs with 8-16 GB of RAM. It is the same launcher as above with every documented `LARP_*` switch that lowers work actually turned on:

| Setting | Value | What it lowers |
|---|---|---|
| `LARP_RESOLUTION` | `1280x720` | Output size, and so the UI render-target pool and the swap chain |
| `LARP_UPSCALER_SCALE` | `balanced` (0.58) | Render size to ~742x417 behind the upscaler; `performance` (0.5) or `ultra performance` (0.333) go lower |
| `LARP_TEXTURE_DETAIL` | `2` | Streamed textures **two mip levels coarser** than the title asks for, at every distance — the closest thing to "lower the game's textures" the layer offers |
| `LARP_KEPT_MIPS_MB` | `128` | Unused-mip cache, from a card-sized default (up to 512 MB) to the 128 MB floor |
| `--stream-budget` | `1500` | Streamed-texture and geometry pool (`1024` for a 4 GB card) |
| `LARP_FRAME_RATE` | `30` | What the title aims for: a steady 30 on a card that cannot hold 60 beats 40-50 with dips |
| `LARP_PRELOAD_THREADS` | `low` | Compilation workers to a quarter of the logical CPUs; each one costs ~0.5 GB of RAM, which is what 8-16 GB cannot spare |
| `LARP_SKIP_INTRO` / `LARP_SKIP_BINK` | `1` | The 3840x2160 intro movie and the one-shot Bink movies |

Left at its default on purpose: **`--card-budget`**. The driver's budget already follows the desktop and every other process; a number below it is what produces `DXGI_ERROR_DEVICE_REMOVED`. Add `--card-budget 4096` only if the log's budget line reports more than the card actually has.

Also off by default, and best kept that way on low-end: `LARP_KEEP_GRAPHICS_PIPELINES` and `LARP_QUAD_PREWARM` (both cost system RAM), and `LARP_WALK_KEY`-style extras. Frame generation is commented out in the launcher: `LARP_FRAME_GENERATION=2x` with `LARP_FRAME_GENERATOR=mvfg` turns 30 into 60 shown frames on any card, at the cost of GPU time and some VRAM.

Two more things outside the launcher:

- **Run `2b-Optional-Defender-Exclusion-RunAsAdmin.bat`** once. The first start writes ~75,000 small pipeline files; Defender's real-time scan of them is a few percent of the first compilation (measured, see the launcher's own description). It does not affect play.
- **`F10` -> Graphics preset -> performance.** The layer's own preset row, applied on top of all of the above, and the fastest way to undo a setting you do not like without editing files.

> [!NOTE]
> No switch here re-encodes, downsamples or drops the title's texture files. `LARP_TEXTURE_DETAIL` makes the pager *ask for* coarser mips it already has; texture resolution itself is the title's. RAM, the page file, the driver and the shader cache are outside all of it.

## Optional: External MFG Unlocker (RTX 20/30)

RTX 40 (Ada) and RTX 50 (Blackwell) GPUs use `larp`'s built-in MFG unlocker (`LARP_MFG_UNLOCKER=1` or `F10` -> **MFG Unlocker**) without any external DLL.

If you use a third-party `MFGUnlocker.dll` or `winmm.dll` (for example on RTX 20/30 alongside NVIDIA Streamline DLLs in `bin\streamline\`):

1. **Auto-discovery (recommended):** Place `MFGUnlocker.dll` or `winmm.dll` in `Larp\mfg\`, `Larp\bin\mfg\`, or `%LOCALAPPDATA%\larp\mfg-unlocker\`, and enable `LARP_MFG_UNLOCKER=1` (or `F10` -> **MFG Unlocker**).
2. **Custom folder via `LARP_MFG_UNLOCKER_DLL`:** If you place the DLL at `Larp\bin\mfg-unlocker\MFGUnlocker.dll`, use a launcher-relative path rather than a hardcoded drive letter:
   - In `bin\launch.ps1`:
     ```powershell
     $env:LARP_MFG_UNLOCKER = '1'
     $env:LARP_MFG_UNLOCKER_DLL = Join-Path $bin 'mfg-unlocker\MFGUnlocker.dll'
     ```
   - In any `.bat` launcher from this folder (before `pushd "%LARP_ROOT%"`):
     ```bat
     set "LARP_MFG_UNLOCKER=1"
     set "LARP_MFG_UNLOCKER_DLL=%LARP_ROOT%\bin\mfg-unlocker\MFGUnlocker.dll"
     ```

> [!NOTE]
> On RTX 20/30, an external unlocker's NGX detours can break DLSS SuperSampling (`0xBAD00004`, `#818`/`#1080`) while Streamline Frame Generation continues to work; see [docs/environment-variables.md](../environment-variables.md) for details.