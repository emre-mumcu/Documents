
@echo off
setlocal

echo =====================================
echo       SANDBOX SOFTWARE INSTALLER
echo =====================================

set "BASE=C:\Sandbox"

echo.
echo [1/2] Installing Google Chrome...

if exist "%BASE%\googlechromestandaloneenterprise64.msi" (
    start /wait msiexec.exe /i "%BASE%\googlechromestandaloneenterprise64.msi" /qn /norestart
) else (
    echo Chrome installer not found!
)

echo.
echo [2/2] Installing IDM...

if exist "%BASE%\idman643build18.exe" (
    start /wait "" "%BASE%\idman643build18.exe" /skipdlgs
) else (
    echo IDM installer not found!
)

echo.
echo =====================================
echo       INSTALLATION COMPLETED
echo =====================================

start "" "chrome.exe"

exit /b 0
