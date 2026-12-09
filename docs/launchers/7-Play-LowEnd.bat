@echo off
setlocal
title LarpCity - Low-end (4-6 GB VRAM, weak CPU, 8-16 GB RAM)
set "LARP_ROOT=%~dp0"
if "%LARP_ROOT:~-1%"=="\" set "LARP_ROOT=%LARP_ROOT:~0,-1%"

rem ---------------------------------------------------------------------------
rem Low-end preset. Everything below is a documented switch (docs/environment-
rem variables.md); nothing here changes the translation of shaders or the
rem title's own assets. What each line buys:
rem
rem   LARP_RESOLUTION=1280x720          smallest output size the layer patches
rem                                     the title's UI pool for
rem   LARP_UPSCALER_SCALE=balanced      render size as a part of that output
rem                                     (~742x417); swap for "quality",
rem                                     "performance" or "ultra performance"
rem                                     (0.333) if it still is not enough
rem   LARP_TEXTURE_DETAIL=2             streamed textures two mip levels
rem                                     coarser than the title asks for, at
rem                                     every distance ("1" = one level)
rem   LARP_KEPT_MIPS_MB=128             smallest unused-mip cache the layer
rem                                     allows (default is card-sized, up to
rem                                     512 MB)
rem   LARP_FRAME_RATE=30                frame-rate the title aims for; on a
rem                                     weak card a steady 30 beats 40-50 that
rem                                     dip. Set 40 or 60 if the card can hold
rem                                     it
rem   LARP_PRELOAD_THREADS=low          a quarter of the logical CPUs for
rem                                     shader compilation: each worker adds
rem                                     ~0.5 GB of RAM, and this preset targets
rem                                     8-16 GB. Compilation is slower; the
rem                                     first start of a new cache can spend
rem                                     longer at the counter
rem   LARP_SKIP_INTRO=1                 skips the 3840x2160, 450-frame intro
rem   LARP_SKIP_BINK=1                  skips the one-shot Bink movies (logos)
rem   --stream-budget 1500              streamed-texture/geometry pool cap.
rem                                     1500 MB is the guide's 6 GB value;
rem                                     for 4 GB use 1024, for 5-6 GB 1500
rem                                     is already tight
rem
rem Kept at their defaults on purpose: --card-budget (the driver's real budget
rem tracks desktop and other processes; capping below it is what turns VRAM
rem pressure into a device removal), LARP_KEEP_GRAPHICS_PIPELINES and
rem LARP_QUAD_PREWARM (both cost RAM, and default off), frame generation
rem (optional, see the commented lines below).
rem ---------------------------------------------------------------------------

if not exist "%LARP_ROOT%\game-dir.txt" (
    echo ERROR: game-dir.txt not found!
    echo Please run 1-Select-Game-Folder.bat first to choose your game folder.
    pause
    exit /b 1
)

rem game-dir.txt is UTF-8 (written by 1-Select-Game-Folder.bat): read it with code page 65001, then restore.
set "LARP_OLD_CP="
for /f "tokens=2 delims=:." %%c in ('chcp') do set /a "LARP_OLD_CP=%%c"
chcp 65001 >nul
set /p "LARP_GAME_DIR="<"%LARP_ROOT%\game-dir.txt"
if defined LARP_OLD_CP chcp %LARP_OLD_CP% >nul
set "LARP_GAME_DIR=%LARP_GAME_DIR:"=%"
if "%LARP_GAME_DIR:~-1%"=="\" set "LARP_GAME_DIR=%LARP_GAME_DIR:~0,-1%"
set "LARP_GAME_EXE=%LARP_GAME_DIR%\game_scarlett_master.exe"

if not exist "%LARP_GAME_EXE%" (
    echo ERROR: game_scarlett_master.exe not found at:
    echo   %LARP_GAME_EXE%
    echo Please re-run 1-Select-Game-Folder.bat and pick the correct folder.
    pause
    exit /b 1
)

if not exist "%LARP_ROOT%\cache" mkdir "%LARP_ROOT%\cache"
if not exist "%LARP_ROOT%\data" mkdir "%LARP_ROOT%\data"
if not exist "%LARP_ROOT%\logs" mkdir "%LARP_ROOT%\logs"
if not exist "%LARP_ROOT%\mods" mkdir "%LARP_ROOT%\mods"

set "LARP_CACHE_DIR=%LARP_ROOT%\cache"
set "LARP_DATA_DIR=%LARP_ROOT%\data"
set "LARP_DLSS_PATH=%LARP_ROOT%\bin\dlss"
set "LARP_FSR_PATH=%LARP_ROOT%\bin\fsr"
set "LARP_SHADER_REPLACE=%LARP_ROOT%\bin\shader-replace"
set "LARP_CONTROLS=mnk"
set "LARP_CONTROLS_INI=%LARP_ROOT%\controls.ini"
set "LARP_PROMPTS=keys"
set "LARP_MOUSE_CAMERA=direct"
set "LARP_KEYBOARD_DRIVING=1"
set "LARP_VEHICLE_AUTO_CENTER=0"
set "LARP_DISPLAY_MODE=borderless"

rem --- the low-end switches ---
set "LARP_RESOLUTION=1280x720"
set "LARP_UPSCALER_SCALE=balanced"
set "LARP_TEXTURE_DETAIL=2"
set "LARP_KEPT_MIPS_MB=128"
set "LARP_FRAME_RATE=30"
set "LARP_PRELOAD_THREADS=low"
set "LARP_SKIP_INTRO=1"
set "LARP_SKIP_BINK=1"

rem --- optional smoother picture at the cost of GPU time and VRAM ---
rem Frame generation between the title's frames: 30 fps becomes 60 shown frames.
rem "mvfg" is the layer's own generator and works on any card; "fsr" and "dlss"
rem are the vendors'. Remove the "rem " in front of both lines to try it.
rem set "LARP_FRAME_GENERATION=2x"
rem set "LARP_FRAME_GENERATOR=mvfg"

rem --- optional: a 4 GB card whose log reports a card budget above its memory ---
rem There is no LARP_ environment switch for it: add " --card-budget 4096" to the
rem larp.exe run line below (or pick 4096 MB in F10). Only do it after the log's
rem budget line shows one higher than the card has; a cap below what the driver
rem really grants is what ends a run in DXGI_ERROR_DEVICE_REMOVED.

echo Starting Larp (low-end preset: 4-6 GB VRAM, weak CPU)...
echo Game:     %LARP_GAME_DIR%
echo Picture:  1280x720 output, balanced upscale, textures 2 levels down, 30 fps
echo Memory:   stream_budget = 1500 MB, unused-mip cache = 128 MB
echo Data:     %LARP_DATA_DIR%
echo Cache:    %LARP_CACHE_DIR%
echo In-game:  F10 = Settings (+ Graphics preset = performance), F9 = Overlay, Alt+Enter = Fullscreen
echo.

pushd "%LARP_ROOT%"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$log = Join-Path (Join-Path $env:LARP_ROOT 'logs') ('larp-lowend-{0:yyyyMMdd-HHmmss}.log' -f (Get-Date)); Write-Host ('Log: ' + $log); & (Join-Path $env:LARP_ROOT 'bin\larp.exe') run $env:LARP_GAME_EXE --console series-s --stream-budget 1500 --execute 2>&1 | Tee-Object -LiteralPath $log; exit $LASTEXITCODE"
set "RC=%ERRORLEVEL%"
popd
if not "%RC%"=="0" pause
exit /b %RC%
