@echo off
rem JibunDev uninstaller: deletes the dedicated Linux environment "JibunDev" and every file in it.
rem It does not touch the Windows feature (WSL) or any other Linux environment.
rem exit code: 0 deleted / 1 failure / 3 canceled
setlocal EnableExtensions
set "DISTRO=JibunDev"
set "BASE=%LOCALAPPDATA%\JibunDev"
set "WSL=%SystemRoot%\System32\wsl.exe"
set "UNKEY=HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\JibunDev"
rem When started from "Installed apps", this file is inside %BASE%. That folder is deleted at the end,
rem so hand over to a copy in the temporary folder (no call, so control does not come back here)
if /i not "%~dp0"=="%BASE%\" goto :main
copy /y "%~f0" "%TEMP%\jibundev_uninstall.cmd" >nul
"%TEMP%\jibundev_uninstall.cmd"
:main
echo This will delete JibunDev. Every file you made inside JibunDev will be deleted too.
echo If there are files you want to keep, copy them somewhere else first.
choice /c YN /m "Really delete it"
if errorlevel 2 (
  echo Canceled.
  exit /b 3
)
"%WSL%" -d %DISTRO% -u root -- true >nul 2>&1
if "%errorlevel%"=="0" "%WSL%" --unregister %DISTRO% || exit /b 1
if exist "%BASE%" rmdir /s /q "%BASE%"
rem The registration in "Installed apps"
reg delete "%UNKEY%" /f >nul 2>&1
rem The Windows Terminal settings (font and tab icon)
if exist "%LOCALAPPDATA%\Microsoft\Windows Terminal\Fragments\JibunDev" rmdir /s /q "%LOCALAPPDATA%\Microsoft\Windows Terminal\Fragments\JibunDev"
set "DESKTOP="
for /f "tokens=2,*" %%a in ('reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders" /v Desktop 2^>nul ^| findstr /i "Desktop"') do call set "DESKTOP=%%b"
if not defined DESKTOP set "DESKTOP=%USERPROFILE%\Desktop"
if exist "%DESKTOP%\JibunDev.lnk" del "%DESKTOP%\JibunDev.lnk"
rem Older versions put a .cmd directly on the desktop
if exist "%DESKTOP%\JibunDev.cmd" del "%DESKTOP%\JibunDev.cmd"
echo Deleted.
pause
rem If this is the copy in the temporary folder, delete itself last ((goto) ends reading the file, then del runs)
if /i "%~f0"=="%TEMP%\jibundev_uninstall.cmd" (goto) 2>nul & del "%~f0"
exit /b 0
