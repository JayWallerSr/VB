@echo off
setlocal EnableDelayedExpansion

rem | ******************************| This project was created by Joseph Waller Sr - 08/19/2026 |************************** |
rem | *********|--------------------------------------------------------------------------------------------------|******** |
rem | *********|    Lead Developer  |        Project Name         |         Email Address      |   Phone Number   |******** |
rem | *********|   Joseph Waller Sr | Custom Solution Uninstaller | JosephWallerSr@Hotmail.com |  (904) 333-4133  |******** |
rem | *********|--------------------------------------------------------------------------------------------------|******** |
rem | *********| Description: Batch uninstaller to remove the locally deployed custom-developed solution.         |******** |
rem | ********************************************************************************************************************* |

rem Set up application naming and local installation variables
set "strFileBaseNm=Sample App"
set "strFileExt=.accdb"
set "strTeamFldrNm=TAS-Apps"
set "strInstallDir=%LOCALAPPDATA%\!strTeamFldrNm!\"
set "strShortcutNm=%USERPROFILE%\Desktop\!strFileBaseNm!.lnk"

rem Warn the user before closing Access
echo Microsoft Access will need to close before uninstallation can occur.
echo Please save any open Access work, and press any key to continue...
timeout /t 5 /nobreak >nul

rem Close Access processes for the current user using powershell
powershell -NoProfile -Command ^
    "Get-Process -Name MSACCESS -ErrorAction SilentlyContinue | Stop-Process -Force"

rem Allow time for file locks to be released
timeout /t 5 /nobreak >nul

rem Remove local front-end versions matching the configured base name and extension
if exist "!strInstallDir!\." (
    powershell -NoProfile -Command ^
        "Get-ChildItem -LiteralPath $env:strInstallDir -File -ErrorAction SilentlyContinue | Where-Object { $_.Extension -ieq $env:strFileExt -and $_.BaseName -like ($env:strFileBaseNm + '*') } | Remove-Item -Force"

    if errorlevel 1 (
        echo Failed to remove one or more local front end versions.
        exit /b 1
    )
)

rem Remove the corresponding desktop shortcut if it exists
if exist "!strShortcutNm!" (
    del /F /Q "!strShortcutNm!" >nul

    if errorlevel 1 (
        echo Failed to remove the desktop shortcut.
        exit /b 1
    )
)

echo(
echo Uninstallation completed successfully.
echo(

rem Countdown on one line
for /f "delims=" %%E in ('echo prompt $E^| cmd') do set "strEsc=%%E"

for /l %%N in (5,-1,1) do (
    <nul set /p "=!strEsc![2K!strEsc![0GClosing in %%N seconds..."
    timeout /t 1 /nobreak >nul
)

<nul set /p "=!strEsc![2K!strEsc![0GClosing..."
timeout /t 1 /nobreak >nul

endlocal
exit /b 0
