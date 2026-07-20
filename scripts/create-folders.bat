@echo off
setlocal enabledelayedexpansion
title RP6 - Create Folder Structure

echo.
echo  ============================================
echo   RP6 - Create SD card folder structure
echo  ============================================
echo.
echo  Creates the ES-DE folder layout on the SD card:
echo    ROMs\^<system^>   for games
echo    BIOS\PS2, BIOS\SWITCH
echo.

set ADB=adb\platform-tools\adb.exe

if not exist "%ADB%" (
    echo  [!] adb not found - unzip adb\platform-tools.zip into adb\ first.
    pause
    exit /b 1
)

"%ADB%" devices | findstr /r /c:"device$" >nul
if errorlevel 1 (
    echo  [!] No device found, or unauthorized.
    echo      Enable USB debugging and tap Allow on the device.
    pause
    exit /b 1
)

echo  Finding SD card...
for /f "delims=" %%V in ('"%ADB%" shell "ls /storage | grep -E ^^[0-9A-F]{4}-[0-9A-F]{4}$"') do set UUID=%%V
set UUID=%UUID: =%

if "%UUID%"=="" (
    echo.
    echo  [!] No SD card found.
    echo      Make sure a card is inserted and formatted as PORTABLE storage
    echo      ^(format it ON the RP6, not in Windows^).
    pause
    exit /b 1
)

set CARD=/storage/%UUID%
echo  Found SD card: %CARD%
echo.

set SYSTEMS=arcade atari2600 atarilynx dreamcast gamegear gb gba gbc gc mastersystem megadrive n3ds n64 nds neogeo neogeocd nes ngp pcengine pcenginecd ps2 psp psx sega32x segacd snes switch wii

echo  Creating ROMs folders...
for %%S in (%SYSTEMS%) do (
    "%ADB%" shell "mkdir -p '%CARD%/ROMs/%%S'"
    echo    ROMs\%%S
)

echo.
echo  Creating BIOS folders...
"%ADB%" shell "mkdir -p '%CARD%/BIOS/PS2'"
"%ADB%" shell "mkdir -p '%CARD%/BIOS/SWITCH'"
echo    BIOS\PS2
echo    BIOS\SWITCH

echo.
echo  Creating RetroArch system folder ^(internal storage^)...
"%ADB%" shell "mkdir -p /storage/emulated/0/RetroArch/system/neocd"
echo    RetroArch\system\neocd

echo.
echo  ============================================
echo   Done.
echo  ============================================
echo.
echo  Now:
echo    * Put games in %CARD%/ROMs/^<system^>
echo    * BIOS files - see BIOS-CHECKLIST.md for what goes where
echo    * Point ES-DE's ROM directory at %CARD%/ROMs
echo.
pause
