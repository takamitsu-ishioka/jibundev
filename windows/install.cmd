@echo off
rem JibunDev インストーラー（Windows 側の薄いラッパー）
rem   0. 料金と利用条件を短く示す（OK とキャンセルだけ）
rem   1. Windows の Linux 機能（WSL 2）が使えるか確かめ、無ければ有効にする（管理者・再起動が要る）
rem   2. 専用の Linux 環境「JibunDev」を作る（既存の環境には触れない）
rem   3. その中でリポジトリを取得し、make build を実行する
rem   4. デスクトップにアイコン付きのショートカット「JibunDev」を置く
rem usage: install.cmd [repo]   （repo を省くと公開リポジトリを使う。試験用に git bundle のパスも可）
rem exit code: 0 成功 / 1 失敗 / 2 管理者での実行か再起動が必要 / 3 取りやめた
setlocal EnableExtensions
set "DISTRO=JibunDev"
set "LINUX_USER=jibun"
set "REPO=https://github.com/takamitsu-ishioka/jibundev.git"
if not "%~1"=="" set "REPO=%~1"
set "BASE=%LOCALAPPDATA%\JibunDev"
set "IMAGE_DIR=https://releases.ubuntu.com/noble"
set "WSL=%SystemRoot%\System32\wsl.exe"

rem ---- 0. 料金と利用条件（OK とキャンセルだけの画面。チェックボックスは無い。詳しくは docs/terms.md）----
set "NOTICE=%TEMP%\jibundev_notice.vbs"
> "%NOTICE%" echo t = "JibunDev は、使ってみて役に立ったと思ったら 9,800 円をお支払いください。" ^& vbCrLf ^& "役に立たなければ無料です。期限も機能の制限もありません。" ^& vbCrLf ^& "代金の受け付けは 2027 年 4 月 1 日からです。" ^& vbCrLf ^& vbCrLf
>> "%NOTICE%" echo t = t ^& "AI（Claude）の利用料は別で、Claude の有料プランが必要です。" ^& vbCrLf ^& vbCrLf
>> "%NOTICE%" echo t = t ^& "改変・再配布は自由です。クレジット（作者: 山田喜三郎）を残してください。" ^& vbCrLf ^& vbCrLf
>> "%NOTICE%" echo t = t ^& "作者の言葉:「JibunDev は、Windows Update と同程度に危険です。心配な方は専用の PC に入れてください。」" ^& vbCrLf ^& vbCrLf
>> "%NOTICE%" echo t = t ^& "詳しく知りたい方は Claude Code に質問してください。"
rem 1 = OK、2 = キャンセル（閉じるボタンもキャンセル扱い）
>> "%NOTICE%" echo WScript.Quit MsgBox(t, 65, "JibunDev")
cscript //nologo "%NOTICE%"
set "ANSWER=%errorlevel%"
del "%NOTICE%" >nul 2>&1
if not "%ANSWER%"=="1" (
  echo 取りやめました。何も変更していません。
  exit /b 3
)

echo.
echo ==== JibunDev のインストール ====
echo 必要な部品をインターネットから取得して組み立てます。10～20 分ほどかかります。
echo.

if /i not "%PROCESSOR_ARCHITECTURE%"=="AMD64" (
  echo [中止] このパソコンの種類（%PROCESSOR_ARCHITECTURE%）には、まだ対応していません。
  exit /b 1
)

rem ---- 1. WSL 2 ----
"%WSL%" --status >nul 2>&1
rem wsl.exe は失敗時に負の値（-1）を返すことがあり、if errorlevel 1 では拾えない
if not "%errorlevel%"=="0" (
  net session >nul 2>&1
  if errorlevel 1 (
    echo [お願い] 最初の 1 回だけ、Windows の機能を有効にする必要があります。
    echo このファイルを右クリックして「管理者として実行」を選び、もう一度実行してください。
    pause
    exit /b 2
  )
  echo [1/4] Windows の機能を有効にしています...
  "%WSL%" --install --no-distribution
  echo.
  echo [お願い] パソコンを再起動してから、このファイルをもう一度実行してください。
  pause
  exit /b 2
)
echo [1/4] Windows の機能: OK

rem ---- 2. 専用の環境 ----
"%WSL%" -d %DISTRO% -u root -- true >nul 2>&1
if "%errorlevel%"=="0" (
  echo [2/4] 専用の環境: 作成済み（作り直すときは、先に uninstall.cmd を実行してください）
  goto :build
)
echo [2/4] 専用の環境を作っています...
if not exist "%BASE%" mkdir "%BASE%"
curl.exe -fsSL -o "%BASE%\SHA256SUMS" "%IMAGE_DIR%/SHA256SUMS" || goto :fail_download
set "IMAGE="
set "SUM="
rem 行末は LF だけなので、findstr の $ は使えない。最後の行（最新の版）が残る
for /f "tokens=1,2" %%a in ('findstr /c:"wsl-amd64.wsl" "%BASE%\SHA256SUMS"') do (
  set "SUM=%%a"
  set "IMAGE=%%b"
)
if not defined IMAGE goto :fail_download
set "IMAGE=%IMAGE:~1%"
echo       取得: %IMAGE%
curl.exe -fL --progress-bar -o "%BASE%\%IMAGE%" "%IMAGE_DIR%/%IMAGE%" || goto :fail_download
set "GOT="
for /f "skip=1 delims=" %%h in ('certutil -hashfile "%BASE%\%IMAGE%" SHA256') do if not defined GOT set "GOT=%%h"
set "GOT=%GOT: =%"
if /i not "%GOT%"=="%SUM%" (
  echo [中止] 取得したファイルが壊れています（照合値が一致しません）。もう一度実行してください。
  del "%BASE%\%IMAGE%"
  exit /b 1
)
"%WSL%" --import %DISTRO% "%BASE%\disk" "%BASE%\%IMAGE%" --version 2 || goto :fail
del "%BASE%\%IMAGE%"
"%WSL%" -d %DISTRO% -u root -- sh -c "id %LINUX_USER% >/dev/null 2>&1 || useradd -m -s /bin/bash -G sudo %LINUX_USER%; echo '%LINUX_USER% ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/%LINUX_USER%; chmod 440 /etc/sudoers.d/%LINUX_USER%; grep -q '^default=%LINUX_USER%' /etc/wsl.conf 2>/dev/null || printf '[user]\ndefault=%LINUX_USER%\n' >> /etc/wsl.conf" || goto :fail
"%WSL%" --terminate %DISTRO% >nul 2>&1

:build
rem ---- 3. 中身を組み立てる ----
rem wsl.exe は -- の後ろを既定のシェルで解釈し直すので、$0 などは外側で展開されてしまう。値は cmd の変数で埋め込む
echo [3/4] 中身を組み立てています...
"%WSL%" -d %DISTRO% -u %LINUX_USER% --cd ~ -- bash -c "{ command -v git >/dev/null && command -v make >/dev/null; } || { sudo apt-get update -qq && sudo apt-get install -y -qq git make; } && { [ -d ~/jibundev/.git ] || git clone -q %REPO% ~/jibundev; } && cd ~/jibundev && git pull -q --ff-only && make build" || goto :fail

rem ---- 4. 起動用のファイルとアイコン ----
rem 端末と Claude Code は別のソフトウェアなので束ねない。ショートカットは ~/work の端末を開くだけ
rem 起動用の .cmd には絵を付けられないので、本体は %BASE% に置き、デスクトップにはアイコン付きのショートカット（.lnk）を置く
rem .lnk はバッチだけでは作れないので、Windows に最初から入っている VBScript（cscript）に作らせる
set "DESKTOP="
for /f "tokens=2,*" %%a in ('reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders" /v Desktop 2^>nul ^| findstr /i "Desktop"') do call set "DESKTOP=%%b"
if not defined DESKTOP set "DESKTOP=%USERPROFILE%\Desktop"
if not exist "%BASE%" mkdir "%BASE%"
(
  echo @echo off
  echo rem JibunDev の端末を開く（Claude Code は端末の中で claude_launch.sh で起動する）
  echo "%WSL%" -d %DISTRO% --cd ~/work
) > "%BASE%\JibunDev.cmd"
rem アイコンはリポジトリの中にある。取れなければ cmd の絵で代用する（起動には影響しない）
set "ICON=%BASE%\JibunDev.ico"
copy /y "\\wsl$\%DISTRO%\home\%LINUX_USER%\jibundev\windows\JibunDev.ico" "%ICON%" >nul 2>&1 || set "ICON=%SystemRoot%\System32\cmd.exe"
rem Windows ターミナルがあれば、JibunDev の設定（フォント・タブのアイコン）で開く
rem 設定は利用者の settings.json を書き換えず、追加設定（fragment）として置く。中身は UTF-8 なのでリポジトリから複写する
rem JibunDev の環境の識別子は、名前「JibunDev」から計算で決まる（どの PC でも同じ）
set "WT_PROFILE={f3222918-c339-5bdc-bf33-d2692b7ff553}"
set "WT_FRAGMENT=%LOCALAPPDATA%\Microsoft\Windows Terminal\Fragments\JibunDev"
set "LNK_TARGET=%BASE%\JibunDev.cmd"
set "LNK_ARGS="
set "WT="
for /f "delims=" %%w in ('where wt.exe 2^>nul') do if not defined WT set "WT=%%w"
rem PATH に WindowsApps が無い起動のしかた（WSL から実行した等）でも見つける
if not defined WT if exist "%LOCALAPPDATA%\Microsoft\WindowsApps\wt.exe" set "WT=%LOCALAPPDATA%\Microsoft\WindowsApps\wt.exe"
if defined WT (
  if not exist "%WT_FRAGMENT%" mkdir "%WT_FRAGMENT%"
  copy /y "\\wsl$\%DISTRO%\home\%LINUX_USER%\jibundev\windows\terminal_fragment.json" "%WT_FRAGMENT%\jibundev.json" >nul 2>&1
  set "LNK_TARGET=%WT%"
  rem 引数は VBScript へ 1 つの値として渡すので、中に引用符を入れない（識別子と wsl.exe のパスに空白は無い）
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
rem 以前の版はデスクトップに .cmd を直接置いていた
if exist "%DESKTOP%\JibunDev.cmd" del "%DESKTOP%\JibunDev.cmd"
rem Windows の「インストールされているアプリ」に登録する（その人の分だけ。管理者の許可は要らない）
rem アンインストーラーは %BASE% に写しておき、一覧の「アンインストール」から動くようにする
copy /y "\\wsl$\%DISTRO%\home\%LINUX_USER%\jibundev\windows\uninstall.cmd" "%BASE%\uninstall.cmd" >nul 2>&1 || goto :fail
set "VER=unknown"
for /f "delims=" %%v in ('"%WSL%" -d %DISTRO% -u %LINUX_USER% -- git -C /home/%LINUX_USER%/jibundev rev-parse --short HEAD 2^>nul') do set "VER=%%v"
set "UNKEY=HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\JibunDev"
reg add "%UNKEY%" /f /v DisplayName /t REG_SZ /d "JibunDev" >nul || goto :fail
reg add "%UNKEY%" /f /v DisplayIcon /t REG_SZ /d "%ICON%" >nul
reg add "%UNKEY%" /f /v DisplayVersion /t REG_SZ /d "%VER%" >nul
reg add "%UNKEY%" /f /v Publisher /t REG_SZ /d "山田喜三郎（石岡隆光）" >nul
reg add "%UNKEY%" /f /v URLInfoAbout /t REG_SZ /d "https://takamitsu-ishioka.github.io/jibundev/" >nul
reg add "%UNKEY%" /f /v InstallLocation /t REG_SZ /d "%BASE%" >nul
reg add "%UNKEY%" /f /v UninstallString /t REG_SZ /d "\"%BASE%\uninstall.cmd\"" >nul || goto :fail
reg add "%UNKEY%" /f /v NoModify /t REG_DWORD /d 1 >nul
reg add "%UNKEY%" /f /v NoRepair /t REG_DWORD /d 1 >nul
echo [4/4] デスクトップに「JibunDev」を置きました。
echo.
echo ==== 完了 ====
echo デスクトップの「JibunDev」をダブルクリックすると、端末が開きます。
echo 端末で  claude_launch.sh today  と打つと、AI（Claude Code）との対話が始まります。
echo 最初の 1 回だけ、ブラウザで Claude へのログインを求められます（Claude の有料プランが必要です）。
echo やめるときは、Windows の「設定 → アプリ → インストールされているアプリ → JibunDev」からアンインストールできます。
pause
exit /b 0

:fail_download
echo [中止] インターネットから部品を取得できませんでした。接続を確かめて、もう一度実行してください。
pause
exit /b 1

:fail
echo [中止] 組み立ての途中で失敗しました。もう一度実行すると、続きから再開します。
echo 直らなければ、この画面の写真を添えてお問い合わせください。
pause
exit /b 1
