@echo off
setlocal EnableDelayedExpansion

for /F "tokens=1 delims=#" %%a in ('"prompt #$E# & echo on & for %%b in (1) do rem"') do set "ESC=%%a"
set "Cyan=%ESC%[36m"
set "Green=%ESC%[92m"
set "Red=%ESC%[91m"
set "Reset=%ESC%[0m"

set "ROOT_DIR=%CD%"
set "BINS_DIR=%ROOT_DIR%\bins"
set "RECOVERY_DIR=%ROOT_DIR%\recovery"

:: -- full path to esp-idf -- 
set "IDF_PATH=G:/Espressif/frameworks/esp-idf-v5.5"

if not exist "%BINS_DIR%" mkdir "%BINS_DIR%"

:: ---------------- version ----------------
if "%1"=="version" goto show_version
if "%1"=="build" goto build_project

echo Usage: %0 {version^|build [--secureboot:^<file^>]}
exit /b 1


:show_version
if not exist release.json (
    echo %Red%release.json was not found%Reset%
    exit /b 1
)

for /f "usebackq tokens=*" %%a in (`
    python -c "import json; r=json.load(open('release.json')); print(r['version'], r['commit'], r['date'])"
`) do set VERINFO=%%a

echo !VERINFO!
exit /b 0


:: ---------------- build ----------------
:build_project
set "SECUREBOOT="
shift

:parse_args
if "%~1"=="" goto args_done
echo %~1 | findstr /b "--secureboot:" >nul && set "SECUREBOOT=%~1"
shift
goto parse_args

:args_done
if not "%SECUREBOOT%"=="" (
    set "SECURE_BOOT_SIGNING_KEY=%SECUREBOOT:~13%"
    echo %Cyan%Secure boot enabled: %SECURE_BOOT_SIGNING_KEY%%Reset%
)

echo.
echo %Cyan%[INFO] Building system and bootloader...%Reset%

call idf.py clean >nul 2>&1
call idf.py build
if errorlevel 1 (
    echo.
    echo %Red%[ERROR] Error while building System!%Reset%
    exit /b 1
)
echo %Green%[OK] System builded sucessfully.%Reset%

echo.
echo %Cyan%[INFO] Building Recovery...%Reset%

cd /d "%RECOVERY_DIR%"
call idf.py clean >nul 2>&1
call idf.py build
if errorlevel 1 (
    cd /d "%ROOT_DIR%"
    echo.
    echo %Red%[ERROR] Error while building Recovery!%Reset%
    exit /b 1
)

echo %Green%[OK] Recovery builded sucessfully.%Reset%

echo.
echo %Cyan%[INFO] Copying files to bins...%Reset%

copy build\quietos_recovery.bin "%BINS_DIR%\" >nul
cd /d "%ROOT_DIR%"
copy build\bootloader\bootloader.bin "%BINS_DIR%\" >nul
copy build\partition_table\partition-table.bin "%BINS_DIR%\" >nul
copy build\quietos_system.bin "%BINS_DIR%\" >nul

if errorlevel 1 (
    echo %Red%[ERROR] Error while copying!%Reset%
    exit /b 1
)

echo.
echo %Green%[SUCCESS] Done! All files in: %BINS_DIR%%Reset%
exit /b 0
