@echo off
REM ============================================================================
REM  switch_to_web.bat
REM  Swaps pubspec.yaml with pubspec_web.yaml so you can run flutter build web.
REM  Run switch_to_native.bat to restore the original.
REM ============================================================================
setlocal enabledelayedexpansion

echo -------------------------------------------
echo  Khetify - Switching to WEB configuration
echo -------------------------------------------

if not exist pubspec.yaml (
    echo ERROR: pubspec.yaml not found!
    exit /b 1
)
if not exist pubspec_web.yaml (
    echo ERROR: pubspec_web.yaml not found!
    exit /b 1
)

REM Backup the current pubspec.yaml
copy /y pubspec.yaml pubspec_native.bak >nul
if %errorlevel% neq 0 (
    echo ERROR: Failed to backup pubspec.yaml
    exit /b 1
)

REM Swap in the web version
copy /y pubspec_web.yaml pubspec.yaml >nul
if %errorlevel% neq 0 (
    echo ERROR: Failed to copy pubspec_web.yaml
    REM Restore backup
    copy /y pubspec_native.bak pubspec.yaml >nul
    exit /b 1
)

echo.
echo  ✓ Swapped to web configuration.
echo  ✓ Native config saved as pubspec_native.bak
echo.
echo  Now run:
echo    flutter pub get
echo    flutter build web
echo.
echo  After building, run switch_to_native.bat to restore.
echo -------------------------------------------
