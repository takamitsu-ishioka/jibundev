@echo off
rem JibunDev アンインストーラー: 専用の Linux 環境「JibunDev」と、その中のファイルをすべて消す。
rem Windows の機能（WSL）と、ほかの Linux 環境には触れない。
rem exit code: 0 削除した / 1 失敗 / 3 取りやめた
setlocal EnableExtensions
set "DISTRO=JibunDev"
set "BASE=%LOCALAPPDATA%\JibunDev"
set "WSL=%SystemRoot%\System32\wsl.exe"
set "UNKEY=HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\JibunDev"
rem 「インストールされているアプリ」から動くと、自分は %BASE% の中にいる。最後にそのフォルダーを消すので、
rem 一時フォルダーに写した自分に引き継ぐ（call を付けないので、ここへは戻らない）
if /i not "%~dp0"=="%BASE%\" goto :main
copy /y "%~f0" "%TEMP%\jibundev_uninstall.cmd" >nul
"%TEMP%\jibundev_uninstall.cmd"
:main
echo JibunDev を削除します。JibunDev の中で作ったファイルも、すべて消えます。
echo 残したいファイルがあれば、先に別の場所へコピーしてください。
choice /c YN /m "本当に削除しますか"
if errorlevel 2 (
  echo 取りやめました。
  exit /b 3
)
"%WSL%" -d %DISTRO% -u root -- true >nul 2>&1
if "%errorlevel%"=="0" "%WSL%" --unregister %DISTRO% || exit /b 1
if exist "%BASE%" rmdir /s /q "%BASE%"
rem 「インストールされているアプリ」の登録
reg delete "%UNKEY%" /f >nul 2>&1
rem Windows ターミナルの追加設定（フォント・タブのアイコン）
if exist "%LOCALAPPDATA%\Microsoft\Windows Terminal\Fragments\JibunDev" rmdir /s /q "%LOCALAPPDATA%\Microsoft\Windows Terminal\Fragments\JibunDev"
set "DESKTOP="
for /f "tokens=2,*" %%a in ('reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders" /v Desktop 2^>nul ^| findstr /i "Desktop"') do call set "DESKTOP=%%b"
if not defined DESKTOP set "DESKTOP=%USERPROFILE%\Desktop"
if exist "%DESKTOP%\JibunDev.lnk" del "%DESKTOP%\JibunDev.lnk"
rem 以前の版はデスクトップに .cmd を直接置いていた
if exist "%DESKTOP%\JibunDev.cmd" del "%DESKTOP%\JibunDev.cmd"
echo 削除しました。
pause
rem 一時フォルダーに写した自分なら、最後に自分を消す（(goto) で読み込みを終えてから del が動く）
if /i "%~f0"=="%TEMP%\jibundev_uninstall.cmd" (goto) 2>nul & del "%~f0"
exit /b 0
