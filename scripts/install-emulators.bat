@echo off
setlocal enabledelayedexpansion
title RP6 Emulator Installer

echo.
echo  ============================================
echo   Retroid Pocket 6 - Emulator Installer
echo  ============================================
echo.

set ADB=adb\platform-tools\adb.exe

if not exist "%ADB%" (
    echo  [!] adb not found.
    echo      Unzip adb\platform-tools.zip into adb\ first,
    echo      so that %ADB% exists.
    echo.
    pause
    exit /b 1
)

echo  Checking device connection...
"%ADB%" devices | findstr /r /c:"device$" >nul
if errorlevel 1 (
    echo.
    echo  [!] No device found ^(or it says "unauthorized"^).
    echo.
    echo      1. Enable USB debugging on the RP6:
    echo         Settings - About device - tap Build number 7x
    echo         Settings - System - Developer options - USB debugging ON
    echo      2. Plug it in with a USB cable.
    echo      3. Tap "Allow" on the popup on the device screen.
    echo.
    "%ADB%" devices
    pause
    exit /b 1
)

echo  Device found.
echo.
echo  Installing 9 emulators - this takes a few minutes...
echo.

set FAILED=
for %%F in (emulators\*.apk) do (
    echo  [*] %%~nxF
    "%ADB%" install -r "%%F" >nul 2>&1
    if errorlevel 1 (
        echo      FAILED
        set FAILED=!FAILED! %%~nxF
    ) else (
        echo      ok
    )
)

echo.
echo  ============================================
if "!FAILED!"=="" (
    echo   All emulators installed successfully.
) else (
    echo   Some failed:!FAILED!
    echo   Try installing those manually:
    echo   %ADB% install -r "emulators\NAME.apk"
)
echo  ============================================
echo.
echo  NEXT STEPS - see README.md:
echo.
echo   * Switch/Eden needs the Turnip driver installed
echo     through Eden's UI ^(gpu-driver folder^) or games
echo     will NOT boot. This is not optional.
echo.
echo   * BIOS files, Switch keys/firmware and games are
echo     not included - you supply those.
echo.
echo   * ES-DE frontend is a paid app ^(~5 EUR via Patreon^),
echo     strongly recommended over the stock launcher.
echo.
pause
