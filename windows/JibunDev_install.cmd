@echo off
rem JibunDev installer (a thin wrapper on the Windows side)
rem   0. Show the price and terms briefly (OK and Cancel only)
rem   1. Check that the Linux feature of Windows (WSL 2) works; if not, enable it (needs administrator and a restart)
rem   2. Create a dedicated Linux environment, "JibunDev" (existing environments are not touched)
rem   3. Get the repository inside it and run make build (when run again: update it, keeping what the user changed)
rem   4. Put a "JibunDev" shortcut with an icon on the desktop
rem usage: JibunDev_install.cmd [repo]   (without repo, the public repository is used; a path to a git bundle also works, for testing)
rem exit code: 0 success / 1 failure / 2 administrator rights or a restart needed / 3 canceled
setlocal EnableExtensions
set "DISTRO=JibunDev"
set "LINUX_USER=jibun"
set "REPO=https://github.com/takamitsu-ishioka/jibundev.git"
if not "%~1"=="" set "REPO=%~1"
set "BASE=%LOCALAPPDATA%\JibunDev"
set "IMAGE_DIR=https://releases.ubuntu.com/noble"
set "WSL=%SystemRoot%\System32\wsl.exe"

rem ---- 0. Price and terms (a screen with only OK and Cancel, no check boxes. Details: docs/terms.en.md) ----
set "NOTICE=%TEMP%\jibundev_notice.vbs"
> "%NOTICE%" echo t = "If you try JibunDev and find it useful, please pay 9,800 yen." ^& vbCrLf ^& "If it isn't useful to you, it's free. There is no time limit and no feature limit." ^& vbCrLf ^& "Payments will be accepted starting April 1, 2027." ^& vbCrLf ^& vbCrLf
>> "%NOTICE%" echo t = t ^& "The fee for the AI (Claude) is separate: you need a paid Claude plan." ^& vbCrLf ^& vbCrLf
>> "%NOTICE%" echo t = t ^& "You are free to modify and redistribute it. Please keep the credit (Author: Kisaburo Yamada)." ^& vbCrLf ^& vbCrLf
>> "%NOTICE%" echo t = t ^& "From the author: 'JibunDev is about as dangerous as Windows Update. If you're worried, install it on a dedicated PC.'" ^& vbCrLf ^& vbCrLf
>> "%NOTICE%" echo t = t ^& "To learn more, ask Claude Code."
rem 1 = OK, 2 = Cancel (the close button also counts as Cancel)
>> "%NOTICE%" echo WScript.Quit MsgBox(t, 65, "JibunDev")
cscript //nologo "%NOTICE%"
set "ANSWER=%errorlevel%"
del "%NOTICE%" >nul 2>&1
if not "%ANSWER%"=="1" (
  echo Canceled. Nothing was changed.
  exit /b 3
)

echo.
echo ==== Installing JibunDev ====
echo This downloads the necessary parts from the internet and sets them up. It takes about 10 to 20 minutes.
echo.

if /i not "%PROCESSOR_ARCHITECTURE%"=="AMD64" (
  echo [Stopped] This type of PC, %PROCESSOR_ARCHITECTURE%, is not supported yet.
  exit /b 1
)

rem ---- 1. WSL 2 ----
"%WSL%" --status >nul 2>&1
rem wsl.exe may return a negative value (-1) on failure, which "if errorlevel 1" does not catch
if not "%errorlevel%"=="0" (
  net session >nul 2>&1
  if errorlevel 1 (
    echo [Action needed] A Windows feature has to be enabled, just this once.
    echo Right-click this file, choose "Run as administrator", and run it again.
    pause
    exit /b 2
  )
  echo [1/4] Enabling the Windows feature...
  "%WSL%" --install --no-distribution
  echo.
  echo [Action needed] Restart your PC, then run this file again.
  pause
  exit /b 2
)
echo [1/4] Windows feature: OK

rem ---- 2. The dedicated environment ----
"%WSL%" -d %DISTRO% -u root -- true >nul 2>&1
if "%errorlevel%"=="0" (
  echo [2/4] Dedicated environment: already exists. To rebuild it, run uninstall.cmd first.
  goto :build
)
echo [2/4] Creating the dedicated environment...
if not exist "%BASE%" mkdir "%BASE%"
curl.exe -fsSL -o "%BASE%\SHA256SUMS" "%IMAGE_DIR%/SHA256SUMS" || goto :fail_download
set "IMAGE="
set "SUM="
rem Lines end with LF only, so $ in findstr does not work. The last line (the latest version) remains
for /f "tokens=1,2" %%a in ('findstr /c:"wsl-amd64.wsl" "%BASE%\SHA256SUMS"') do (
  set "SUM=%%a"
  set "IMAGE=%%b"
)
if not defined IMAGE goto :fail_download
set "IMAGE=%IMAGE:~1%"
echo       Downloading: %IMAGE%
curl.exe -fL --progress-bar -o "%BASE%\%IMAGE%" "%IMAGE_DIR%/%IMAGE%" || goto :fail_download
set "GOT="
for /f "skip=1 delims=" %%h in ('certutil -hashfile "%BASE%\%IMAGE%" SHA256') do if not defined GOT set "GOT=%%h"
set "GOT=%GOT: =%"
if /i not "%GOT%"=="%SUM%" (
  echo [Stopped] The downloaded file is broken: its checksum does not match. Please run this again.
  del "%BASE%\%IMAGE%"
  exit /b 1
)
"%WSL%" --import %DISTRO% "%BASE%\disk" "%BASE%\%IMAGE%" --version 2 || goto :fail
del "%BASE%\%IMAGE%"
"%WSL%" -d %DISTRO% -u root -- sh -c "id %LINUX_USER% >/dev/null 2>&1 || useradd -m -s /bin/bash -G sudo %LINUX_USER%; echo '%LINUX_USER% ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/%LINUX_USER%; chmod 440 /etc/sudoers.d/%LINUX_USER%; grep -q '^default=%LINUX_USER%' /etc/wsl.conf 2>/dev/null || printf '[user]\ndefault=%LINUX_USER%\n' >> /etc/wsl.conf" || goto :fail
"%WSL%" --terminate %DISTRO% >nul 2>&1

:build
rem ---- 3. Build the contents ----
rem wsl.exe passes what follows -- through the default shell again, so $0 and the like expand outside. Embed values as cmd variables
echo [3/4] Building the contents...
"%WSL%" -d %DISTRO% -u %LINUX_USER% --cd ~ -- bash -c "{ command -v git >/dev/null && command -v make >/dev/null; } || { sudo apt-get update -qq && sudo apt-get install -y -qq git make; } && { [ -d ~/jibundev/.git ] || git clone -q %REPO% ~/jibundev; } && cd ~/jibundev && if [ -x bin/jibundev_update.sh ]; then bin/jibundev_update.sh .; else git pull -q --ff-only && make build; fi" || goto :fail

rem ---- 4. Launch files and icon ----
rem The terminal and Claude Code are separate software, so they are not bundled. The shortcut only opens a terminal in ~/work
rem A .cmd cannot have its own icon, so the real file goes in %BASE% and the desktop gets a shortcut (.lnk) with an icon
rem A batch file alone cannot make a .lnk, so let VBScript (cscript), which comes with Windows, make it
set "DESKTOP="
for /f "tokens=2,*" %%a in ('reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders" /v Desktop 2^>nul ^| findstr /i "Desktop"') do call set "DESKTOP=%%b"
if not defined DESKTOP set "DESKTOP=%USERPROFILE%\Desktop"
if not exist "%BASE%" mkdir "%BASE%"
(
  echo @echo off
  echo rem Opens the JibunDev terminal. Start Claude Code inside it with claude_launch.sh
  echo "%WSL%" -d %DISTRO% --cd ~/work
) > "%BASE%\JibunDev.cmd"
rem The icon is in the repository. If it cannot be copied, use the cmd icon instead (launching still works)
set "ICON=%BASE%\JibunDev.ico"
copy /y "\\wsl$\%DISTRO%\home\%LINUX_USER%\jibundev\windows\JibunDev.ico" "%ICON%" >nul 2>&1 || set "ICON=%SystemRoot%\System32\cmd.exe"
rem If Windows Terminal exists, open it with the JibunDev settings (font and tab icon)
rem The user's settings.json is not edited; the settings are added as a fragment. It is UTF-8, so copy it from the repository
rem The identifier of the JibunDev environment is computed from the name "JibunDev" (the same on every PC)
set "WT_PROFILE={f3222918-c339-5bdc-bf33-d2692b7ff553}"
set "WT_FRAGMENT=%LOCALAPPDATA%\Microsoft\Windows Terminal\Fragments\JibunDev"
set "LNK_TARGET=%BASE%\JibunDev.cmd"
set "LNK_ARGS="
set "WT="
for /f "delims=" %%w in ('where wt.exe 2^>nul') do if not defined WT set "WT=%%w"
rem Find it even when WindowsApps is not in PATH (for example, when run from WSL)
if not defined WT if exist "%LOCALAPPDATA%\Microsoft\WindowsApps\wt.exe" set "WT=%LOCALAPPDATA%\Microsoft\WindowsApps\wt.exe"
if defined WT (
  if not exist "%WT_FRAGMENT%" mkdir "%WT_FRAGMENT%"
  copy /y "\\wsl$\%DISTRO%\home\%LINUX_USER%\jibundev\windows\terminal_fragment.json" "%WT_FRAGMENT%\jibundev.json" >nul 2>&1
  set "LNK_TARGET=%WT%"
  rem The arguments go to VBScript as one value, so put no quotes inside. The identifier and the path of wsl.exe have no spaces
  set "LNK_ARGS=-p %WT_PROFILE% %WSL% -d %DISTRO% --cd ~/work"
)
> "%BASE%\shortcut.vbs" echo Set a = WScript.Arguments
>> "%BASE%\shortcut.vbs" echo Set l = CreateObject("WScript.Shell").CreateShortcut(a(0))
>> "%BASE%\shortcut.vbs" echo l.TargetPath = a(1)
>> "%BASE%\shortcut.vbs" echo l.IconLocation = a(2)
>> "%BASE%\shortcut.vbs" echo l.WorkingDirectory = a(3)
>> "%BASE%\shortcut.vbs" echo l.Arguments = a(4)
>> "%BASE%\shortcut.vbs" echo l.Description = "JibunDev"
>> "%BASE%\shortcut.vbs" echo l.Save
cscript //nologo "%BASE%\shortcut.vbs" "%DESKTOP%\JibunDev.lnk" "%LNK_TARGET%" "%ICON%,0" "%BASE%" "%LNK_ARGS%" || goto :fail
del "%BASE%\shortcut.vbs"
rem Older versions put a .cmd directly on the desktop
if exist "%DESKTOP%\JibunDev.cmd" del "%DESKTOP%\JibunDev.cmd"
rem Register in "Installed apps" of Windows (for this user only; no administrator rights needed)
rem Keep a copy of the uninstaller in %BASE% so that "Uninstall" in the list works
copy /y "\\wsl$\%DISTRO%\home\%LINUX_USER%\jibundev\windows\uninstall.cmd" "%BASE%\uninstall.cmd" >nul 2>&1 || goto :fail
set "VER=unknown"
for /f "delims=" %%v in ('"%WSL%" -d %DISTRO% -u %LINUX_USER% -- git -C /home/%LINUX_USER%/jibundev rev-parse --short HEAD 2^>nul') do set "VER=%%v"
set "UNKEY=HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\JibunDev"
reg add "%UNKEY%" /f /v DisplayName /t REG_SZ /d "JibunDev" >nul || goto :fail
reg add "%UNKEY%" /f /v DisplayIcon /t REG_SZ /d "%ICON%" >nul
reg add "%UNKEY%" /f /v DisplayVersion /t REG_SZ /d "%VER%" >nul
reg add "%UNKEY%" /f /v Publisher /t REG_SZ /d "Kisaburo Yamada (Takamitsu Ishioka)" >nul
reg add "%UNKEY%" /f /v URLInfoAbout /t REG_SZ /d "https://jibundev.starship.jp/" >nul
reg add "%UNKEY%" /f /v InstallLocation /t REG_SZ /d "%BASE%" >nul
reg add "%UNKEY%" /f /v UninstallString /t REG_SZ /d "\"%BASE%\uninstall.cmd\"" >nul || goto :fail
reg add "%UNKEY%" /f /v NoModify /t REG_DWORD /d 1 >nul
reg add "%UNKEY%" /f /v NoRepair /t REG_DWORD /d 1 >nul
echo [4/4] Put "JibunDev" on your desktop.
echo.
echo ==== Done ====
echo Double-click "JibunDev" on your desktop to open a terminal.
echo In the terminal, type  claude_launch.sh today  to start talking with the AI (Claude Code), in any language you like.
echo The first time only, your browser will ask you to log in to Claude (a paid Claude plan is required).
echo To remove it, open Windows Settings, then Apps, Installed apps, JibunDev, and choose Uninstall.
pause
exit /b 0

:fail_download
echo [Stopped] Could not download the parts from the internet. Check your connection and run this again.
pause
exit /b 1

:fail
echo [Stopped] Something failed partway through. Run this again to continue from where it stopped.
echo If that does not help, contact us with a photo of this screen.
pause
exit /b 1
