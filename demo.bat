@echo off
rem Double-click to demo the OfferUp Android smoke flows with Maestro on a visible emulator.
title OfferUp Android demo - Maestro
cd /d "%~dp0"
if "%JAVA_HOME%"=="" set "JAVA_HOME=%LOCALAPPDATA%\Programs\Java\jdk-21.0.13.1+2"
if "%ANDROID_HOME%"=="" set "ANDROID_HOME=%LOCALAPPDATA%\Android\Sdk"
set MAESTRO_CLI_NO_ANALYTICS=1
set MAESTRO_CLI_ANALYSIS_NOTIFICATION_DISABLED=true
set "PATH=%JAVA_HOME%\bin;%ANDROID_HOME%\platform-tools;%ANDROID_HOME%\emulator;C:\maestro\bin;%PATH%"

echo.
echo  OfferUp Android smoke demo - Maestro + Android emulator
echo  =======================================================
echo   01  App launches to the home feed
echo   02  Browse Electronics and Media - Video games and Consoles
echo   03  Search for "PlayStation 5" and verify the results
echo   04  Open a PlayStation 5 listing and view its details
echo   05  Listing shows an asking price
echo.

where adb >nul 2>&1 || (echo  ERROR: Android tools not found under %ANDROID_HOME% & goto end)
where maestro >nul 2>&1 || (echo  ERROR: Maestro not found in C:\maestro\bin & goto end)

set FREEMB=9999
for /f %%m in ('powershell -NoProfile -Command "[int]((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory/1024)"') do set FREEMB=%%m
if %FREEMB% LSS 3000 echo  WARNING: only %FREEMB% MB of memory free. Close other apps if the emulator is slow or closes.

adb get-state >nul 2>&1
if not errorlevel 1 goto ready
echo  Starting the Android emulator (about a minute)...
start "" /min emulator -avd Pixel_Play_API_36 -no-boot-anim
set /a TRIES=0
:boot
set BOOTED=
for /f %%b in ('adb shell getprop sys.boot_completed 2^>nul') do set BOOTED=%%b
if "%BOOTED%"=="1" goto booted
set /a TRIES+=1
if %TRIES% GEQ 80 (echo  ERROR: the emulator did not finish starting within 4 minutes. & goto end)
ping -n 4 127.0.0.1 >nul
goto boot
:booted
echo  Emulator started.

:ready
rem Android keeps working for a minute or more after boot (Play services, scans).
rem Wait until the 1-minute load average is below 2, or 3 minutes at most.
set /a TRIES=0
:settle
set LOAD=9
for /f "tokens=1 delims=. " %%a in ('adb shell cat /proc/loadavg 2^>nul') do set LOAD=%%a
if %LOAD% LSS 2 goto settled
if %TRIES%==0 echo  Waiting for Android to finish its start-up work...
set /a TRIES+=1
if %TRIES% GEQ 60 (echo  Android is still busy; starting anyway. & goto settled)
ping -n 4 127.0.0.1 >nul
goto settle
:settled
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\show_emulator.ps1"
if exist reports rmdir /s /q reports
echo  Running the flows - watch the emulator window.
echo.
call maestro test --no-ansi --format HTML-DETAILED --output reports\maestro-report.html --test-output-dir reports\artifacts --test-suite-name "OfferUp Android smoke" . < nul
if errorlevel 1 (
  echo.
  echo  DEMO FINISHED WITH FAILURES - see the report. A "device offline" error usually passes on a rerun.
) else (
  echo.
  echo  DEMO PASSED - opening the Maestro report.
)
if exist reports\maestro-report.html start "" "%~dp0reports\maestro-report.html"

:end
echo.
echo  The emulator stays open. Close its window when you're done.
pause
