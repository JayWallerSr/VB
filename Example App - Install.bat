@echo off
setlocal EnableDelayedExpansion

rem | ******************************| This project was created by Joseph Waller Sr - 08/19/2026 |*************************** |
rem | *********|---------------------------------------------------------------------------------------------------|******** |
rem | *********|    Lead Developer  |      Project Name         |         Email Address         |   Phone Number   |******** |
rem | *********|   Joseph Waller Sr | Custom Solution Installer | JosephWallerSr@Hotmail.com    |  (904) 333-4133  |******** |
rem | *********|---------------------------------------------------------------------------------------------------|******** |
rem | *********| Description: Batch installer to facilitate end-user deployment of a custom-developed solution.    |******** |
rem | ********************************************************************************************************************** |

rem Set up source file and folder variables
set "strUncFldr=C:\Users\Josep\Documents\VBS\UAT - Testing\VBS - BAT Files\App Installations"
set "strFileBaseNm=Sample App"
set "strFileExt=.accdb"
set "strUncFullFileNm="

rem Set up Local installation folder and file variables
set "strTeamFldrNm=TAS-Apps"
set "strInstallDir=%LOCALAPPDATA%\!strTeamFldrNm!\"
set "strLocalFileNm="
set "strShortcutNm="

rem Make sure the source folder that has the current version exists
if not exist "%strUncFldr%\." (
    echo Solution Source Storage Folder not found, please contact support if needed.
    echo !strUncFldr!
    pause Press any key to exit...
    exit /b 1
)

rem Find the newest matching front end found in the source folder
for /f "usebackq delims=" %%F in (`
    powershell -NoProfile -Command "Get-ChildItem -LiteralPath $env:strUncFldr -File | Where-Object { $_.Name -like ('*' + $env:strFileBaseNm + '*') -and [IO.Path]::GetExtension($_.Name) -ieq $env:strFileExt } | Sort-Object CreationTime -Descending | Select-Object -First 1 -ExpandProperty FullName"
`) do (
    set "strUncFullFileNm=%%F"
)

rem Make sure we have found a matching fe, if not throw err trap
if not defined strUncFullFileNm (
    echo No matching front end was found.
    exit /b 1
)

for %%A in ("!strUncFullFileNm!") do set "strLocalFileNm=!strInstallDir!\%%~nxA"
set "strShortcutNm=%USERPROFILE%\Desktop\!strFileBaseNm!.lnk"

echo Newest front end found:
echo !strUncFullFileNm!
echo(

rem Warn the user before closing Access
echo Microsoft Access will need to close before installation can occur.
echo Please save any open Access work, and press any key to continue...
timeout /t 5 /nobreak >nul

rem Close Access processes for the current user using powershell
powershell -NoProfile -Command ^
    "Get-Process -Name MSACCESS -ErrorAction SilentlyContinue | Stop-Process -Force"

rem Allow time for file locks to be released
timeout /t 5 /nobreak >nul

rem Create the local installation folder if needed
if not exist "!strInstallDir!\." (
    mkdir "!strInstallDir!"
)

rem Remove previous local front-end versions
powershell -NoProfile -Command ^
    "Get-ChildItem -LiteralPath $env:strInstallDir -File -ErrorAction SilentlyContinue | Where-Object { $_.Extension -ieq $env:strFileExt -and $_.BaseName -like ($env:strFileBaseNm + '*') } | Remove-Item -Force"

if errorlevel 1 (
    echo Failed to remove a previous front end version.
    exit /b 1
)

rem Copy the newest front end locally
copy /Y "!strUncFullFileNm!" "!strLocalFileNm!" >nul

if errorlevel 1 (
    echo Failed to copy the front end.
    exit /b 1
)

rem Create or replace the desktop shortcut
powershell -NoProfile -Command ^
    "$ws = New-Object -ComObject WScript.Shell; $shortcut = $ws.CreateShortcut($env:strShortcutNm); $shortcut.TargetPath = $env:strLocalFileNm; $shortcut.WorkingDirectory = $env:strInstallDir; $shortcut.Description = $env:strFileBaseNm; $shortcut.Save()"

if errorlevel 1 (
    echo Failed to create the desktop shortcut.
    exit /b 1
)

echo(
echo Installation completed successfully.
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