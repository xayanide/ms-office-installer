@echo off
set "APP_AUTHOR=xayanide"
set "APP_NAME=Portable MS Office Offline Installer"
set "APP_VERSION=v1.20261215.0"
set "XML_2024=config-ms-office-ltsc-proplus2024.xml"
set "XML_O365=config-ms-office-365proplus.xml"

title %APP_AUTHOR%'s %APP_NAME% %APP_VERSION%
cd /d "%~dp0"

net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting administrator privileges...
    powershell -NoProfile -Command "Start-Process -FilePath \"%~f0\" -Verb RunAs"
    exit /b
)

:main
cls
echo %APP_AUTHOR%'s %APP_NAME% %APP_VERSION%
echo ===================================================
echo  [1] Configure and Install: MS Office LTSC Pro Plus 2024 (uses downloaded cache)
echo  [2] Configure and Install: MS Office 365 Pro Plus (uses downloaded cache)
echo  [3] Download Update      : MS Office LTSC Pro Plus 2024 (requires internet)
echo  [4] Download Update      : MS Office 365 Pro Plus (requires internet)
echo  [5] Exit
echo ===================================================
set "choice="
set /p "choice=Select an option (1-5): "

if "%choice%"=="1" goto install_2024
if "%choice%"=="2" goto install_o365
if "%choice%"=="3" goto download_2024
if "%choice%"=="4" goto download_o365
if "%choice%"=="5" exit /b
goto main

:install_o365
if not exist "%~dp0cache-ms-office-365proplus\Office\Data\v64.cab" (
    echo.
    echo [WARNING] Offline cache for MS Office 365 Pro Plus was not found!
    echo Please run option [4] first while connected to the internet.
    echo.
    pause
    goto main
)
echo Starting MS Office 365 Pro Plus offline installation (uses downloaded cache)...
"%~dp0setup.exe" /configure "%~dp0%XML_O365%"
call :check_status %errorlevel% "Installation"
pause
goto main

:install_2024
if not exist "%~dp0cache-ms-office-ltsc-proplus2024\Office\Data\v64.cab" (
    echo.
    echo [WARNING] Offline cache for MS Office LTSC Pro Plus 2024 was not found!
    echo Please run option [3] first while connected to the internet.
    echo.
    pause
    goto main
)
echo Starting MS Office LTSC Pro Plus 2024 offline installation (uses downloaded cache)...
"%~dp0setup.exe" /configure "%~dp0%XML_2024%"
call :check_status %errorlevel% "Installation"
pause
goto main

:download_o365
echo Updating MS Office 365 Pro Plus offline cache files (requires internet)...
"%~dp0setup.exe" /download "%~dp0%XML_O365%"
call :check_status %errorlevel% "Cache download"
pause
goto main

:download_2024
echo Updating MS Office LTSC Pro Plus 2024 offline cache files (requires internet)...
"%~dp0setup.exe" /download "%~dp0%XML_2024%"
call :check_status %errorlevel% "Cache download"
pause
goto main

:check_status
set "ERR=%~1"
set "ACTION=%~2"
echo.
echo ---------------------------------------------------
if "%ERR%"=="0" (
    echo [SUCCESS] %ACTION% completed cleanly!
) else if "%ERR%"=="3010" (
    echo [SUCCESS] %ACTION% completed, please restart your PC to finish setup.
) else if "%ERR%"=="17002" (
    echo [ERROR %ERR%] Missing or invalid XML configuration file, or missing offline cache files.
) else if "%ERR%"=="17004" (
    echo [ERROR %ERR%] Invalid XML syntax or unsupported product/channel combination.
) else if "%ERR%"=="30015" (
    echo [ERROR %ERR%] Setup failed, a previous or corrupted Office installation is blocking it.
) else if "%ERR%"=="30088" (
    echo [ERROR %ERR%] Setup was canceled or interrupted before finishing.
) else if "%ERR%"=="9009" (
    echo [ERROR %ERR%] setup.exe was not found in the script folder.
) else (
    echo [FAILED] %ACTION% stopped with error code: %ERR%
    echo Check %%TEMP%% for the Office Setup log file for more details.
)
echo ---------------------------------------------------
exit /b
