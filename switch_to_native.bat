@echo off
REM ============================================================================
REM  switch_to_native.bat
REM  Restores the original pubspec.yaml from the backup created by
REM  switch_to_web.bat.
REM ============================================================================

echo -------------------------------------------
echo  Khetify - Switching back to NATIVE config
echo -------------------------------------------

if not exist pubspec_native.bak (
    echo ERROR: pubspec_native.bak not found.
    echo Run switch_to_web.bat first to create the backup.
    exit /b 1
)

REM Restore the native pubspec
copy /y pubspec_native.bak pubspec.yaml >nul
if %errorlevel% neq 0 (
    echo ERROR: Failed to restore pubspec.yaml
    exit /b 1
)

del pubspec_native.bak >nul

echo.
echo  ✓ Restored native pubspec.yaml
echo.
echo  Now run:
echo    flutter pub get
echo    flutter run
echo -------------------------------------------
