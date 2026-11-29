@echo off
setlocal EnableExtensions EnableDelayedExpansion
set "PRIVATE_REPO=Damirinho9/spiderman2-recovery"
set "PRIVATE_REF=6d4d6b6a6fe8d2a3582f279e8413e580d168de1a"
set "AUTO_BLOB=7527ec7afe771fa5931e4cf093a9e3ad9d61d0d6"
set "GH_URL=https://github.com/cli/cli/releases/download/v2.106.0/gh_2.106.0_windows_amd64.zip"
set "GH_SHA256=d406f442ca0baa3d3e9c695e9cded1aa48e67dad3294b8947e5ab84f980b4844"

if /I "%~1"=="--self-test" goto selftest

if /I not "%SystemDrive%"=="X:" (
  echo BOOTSTRAP=REFUSED
  echo STOP_REASON=SYSTEMDRIVE_NOT_X
  exit /b 20
)

set "RAMROOT=X:\sm2bootstrap"
set "GHROOT=%RAMROOT%\gh"
set "GHZIP=%RAMROOT%\gh.zip"
set "GH_CONFIG_DIR=X:\gh-config"
md "%RAMROOT%" 2>nul
md "%GHROOT%" 2>nul

call :find_windows_root
if errorlevel 1 exit /b %errorlevel%

set "CURL=%OSROOT%\System32\curl.exe"
set "TAR=%OSROOT%\System32\tar.exe"
set "CERTUTIL=%OSROOT%\System32\certutil.exe"

if not exist "%CURL%" call :fail 22 CURL_NOT_FOUND
if not exist "%TAR%" call :fail 23 TAR_NOT_FOUND
if not exist "%CERTUTIL%" call :fail 24 CERTUTIL_NOT_FOUND

echo BOOTSTRAP_WINDOWS_ROOT=%OSROOT%
echo BOOTSTRAP_NETWORK=STARTING
wpeinit >nul 2>&1
call :network_test
if errorlevel 1 (
  call :load_ethernet_driver
  wpeinit >nul 2>&1
  ipconfig /renew >nul 2>&1
  call :network_test
)
if errorlevel 1 call :fail 25 NETWORK_UNAVAILABLE_CONNECT_ETHERNET
echo BOOTSTRAP_NETWORK=PASS

"%CURL%" -fL --retry 2 --connect-timeout 20 "%GH_URL%" -o "%GHZIP%"
if errorlevel 1 call :fail 31 GH_DOWNLOAD_FAILED

"%CERTUTIL%" -hashfile "%GHZIP%" SHA256 | find /I "%GH_SHA256%" >nul
if errorlevel 1 (
  del "%GHZIP%" >nul 2>&1
  call :fail 32 GH_SHA256_MISMATCH
)
echo GH_SHA256=PASS

"%TAR%" -xf "%GHZIP%" -C "%GHROOT%"
if errorlevel 1 call :fail 33 GH_EXTRACT_FAILED

set "GH_EXE="
for /f "delims=" %%G in ('dir /s /b "%GHROOT%\gh.exe" 2^>nul') do if not defined GH_EXE set "GH_EXE=%%G"
if not defined GH_EXE call :fail 34 GH_EXE_NOT_FOUND

"%GH_EXE%" auth status -h github.com >nul 2>&1
if errorlevel 1 (
  echo.
  echo ============================================================
  echo ONE HUMAN CONFIRMATION MAY BE REQUIRED
  echo GitHub CLI will show a one-time device code.
  echo Open the shown GitHub URL on your phone and approve the code.
  echo Credentials remain only under X:\gh-config in RAM.
  echo ============================================================
  echo.
  echo.| "%GH_EXE%" auth login --hostname github.com --git-protocol https --web --scopes repo --insecure-storage --skip-ssh-key
  if errorlevel 1 call :fail 35 GITHUB_DEVICE_AUTH_FAILED
)
"%GH_EXE%" auth status -h github.com >nul 2>&1
if errorlevel 1 call :fail 36 GITHUB_AUTH_NOT_ACTIVE
echo GITHUB_AUTH=PASS

set "REMOTE_BLOB="
for /f "delims=" %%S in ('"%GH_EXE%" api "repos/%PRIVATE_REPO%/contents/winre/auto-recovery.cmd?ref=%PRIVATE_REF%" --jq .sha') do set "REMOTE_BLOB=%%S"
if /I not "%REMOTE_BLOB%"=="%AUTO_BLOB%" call :fail 37 PRIVATE_ENTRYPOINT_BLOB_MISMATCH

"%GH_EXE%" api "repos/%PRIVATE_REPO%/contents/winre/auto-recovery.cmd?ref=%PRIVATE_REF%" -H "Accept: application/vnd.github.raw+json" > "%RAMROOT%\auto-recovery.cmd"
if errorlevel 1 call :fail 38 PRIVATE_ENTRYPOINT_DOWNLOAD_FAILED
if not exist "%RAMROOT%\auto-recovery.cmd" call :fail 39 PRIVATE_ENTRYPOINT_MISSING

echo PRIVATE_ENTRYPOINT=PINNED_AND_DOWNLOADED
echo HANDOFF=STARTING_AUTO_RECOVERY
set "RECOVERY_REF=%PRIVATE_REF%"
call "%RAMROOT%\auto-recovery.cmd"
set "RC=%errorlevel%"
if not "%RC%"=="0" (
  echo AUTO_RECOVERY_EXIT_CODE=%RC%
  exit /b %RC%
)
exit /b 0

:find_windows_root
set "OSROOT="
set /a OSCOUNT=0
for %%D in (C D E F G H I J K L M N O P Q R S T U V W Y Z) do (
  if exist "%%D:\Windows\System32\cmd.exe" if exist "%%D:\Windows\System32\curl.exe" (
    set /a OSCOUNT+=1
    set "OSROOT=%%D:\Windows"
  )
)
if "%OSCOUNT%"=="0" (
  call :fail 21 WINDOWS_ROOT_NOT_FOUND
  exit /b 21
)
if not "%OSCOUNT%"=="1" (
  call :fail 21 WINDOWS_ROOT_AMBIGUOUS
  exit /b 21
)
exit /b 0

:network_test
"%CURL%" -fsS --connect-timeout 12 https://api.github.com/zen > "%RAMROOT%\network.txt" 2>nul
exit /b %errorlevel%

:load_ethernet_driver
set "DRV=%OSROOT%\System32\DriverStore\FileRepository\rt640x64.inf_amd64_75f1e5bfb338f142\rt640x64.inf"
if not exist "%DRV%" exit /b 1
md X:\drivers 2>nul
xcopy "%OSROOT%\System32\DriverStore\FileRepository\rt640x64.inf_amd64_75f1e5bfb338f142" X:\drivers\ /E /I /H /Y >nul 2>&1
if errorlevel 1 exit /b 1
drvload X:\drivers\rt640x64.inf >nul 2>&1
exit /b %errorlevel%

:fail
echo.
echo BOOTSTRAP=FAIL
echo STOP_CODE=%~1
echo STOP_REASON=%~2
echo No recovery scan was started.
echo This is a hard STOP. No further bootstrap commands will run.
pause
exit %~1

:selftest
echo BOOTSTRAP_SELF_TEST=PASS
echo PRIVATE_REPO=%PRIVATE_REPO%
echo PRIVATE_REF=%PRIVATE_REF%
echo AUTO_BLOB=%AUTO_BLOB%
echo GH_VERSION=2.106.0
echo GUARDS=WINRE_X_RAM_ONLY_PUBLIC_BOOTSTRAP_PINNED_PRIVATE_ENTRYPOINT_NO_TOKEN_ON_SOURCE
exit /b 0
