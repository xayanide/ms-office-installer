@echo off
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting administrator privileges...
    powershell -NoProfile -Command "Start-Process -FilePath \"%~f0\" -Verb RunAs"
    exit /b
)

echo Cleaning up Office Deployment and Click-to-Run processes...
taskkill /f /im setup.exe /t >nul 2>&1
taskkill /f /im OfficeClickToRun.exe /t >nul 2>&1
taskkill /f /im OfficeC2RClient.exe /t >nul 2>&1
net stop ClickToRunSvc >nul 2>&1
echo Cleanup complete.
timeout /t 2 >nul
exit /b
