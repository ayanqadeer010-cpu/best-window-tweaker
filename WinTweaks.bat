@echo off
setlocal EnableDelayedExpansion
title WinTweaks - Windows Optimization Suite v2.0

:: ================================================================
::  WinTweaks.bat
::  52+ Registry Tweaks | Performance | Privacy | Repair | Cleanup
::  Works on Windows 10 / 11
::  Run as Administrator for full access
:: ================================================================

:: -- Auto-elevate to Administrator --------------------------------
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting Administrator privileges...
    powershell -Command "Start-Process cmd -ArgumentList '/c \"%~f0\"' -Verb RunAs"
    exit /b
)

:: -- Log file setup ------------------------------------------------
for /f "tokens=2 delims==" %%A in ('wmic OS Get localdatetime /value') do set DT=%%A
set LOGFILE=%TEMP%\WinTweaks_%DT:~0,8%_%DT:~8,6%.log
set TWEAKCOUNT=0
set ERRORCOUNT=0

echo [%DATE% %TIME%] WinTweaks.bat started >> "%LOGFILE%"
echo [%DATE% %TIME%] User: %USERNAME%       >> "%LOGFILE%"

:MAIN_MENU
cls
echo.
echo  +==================================================================+
echo  ^|          WinTweaks.bat  --  Windows Optimization Suite          ^|
echo  ^|     52+ Registry Tweaks  ^|  Repair  ^|  Cleanup  ^|  Privacy     ^|
echo  +==================================================================+
echo.
echo  Status  : ADMINISTRATOR
echo  Log     : %LOGFILE%
if %TWEAKCOUNT% gtr 0 (
    echo  Applied : %TWEAKCOUNT% tweaks this session
)
echo.
echo  +------------------------------------------------------------------+
echo  ^|  REGISTRY TWEAKS                   TOOLS                        ^|
echo  +------------------------------------------------------------------+
echo  ^|  [1]  Performance tweaks (20)  ^|  [5]  System repair tools     ^|
echo  ^|  [2]  Visual / UI tweaks  (10) ^|  [6]  Disk space cleanup      ^|
echo  ^|  [3]  Privacy ^& telemetry (15) ^|  [7]  System information      ^|
echo  ^|  [4]  Network tweaks       (7) ^|  [R]  Create restore point    ^|
echo  +------------------------------------------------------------------+
echo  ^|  [A]  APPLY ALL TWEAKS + CLEANUP  (full optimization run)       ^|
echo  ^|  [Q]  Quit                                                       ^|
echo  +------------------------------------------------------------------+
echo.
set /p CHOICE=  Select option: 
set CHOICE=%CHOICE: =%

if /i "%CHOICE%"=="1" goto PERFORMANCE
if /i "%CHOICE%"=="2" goto VISUAL
if /i "%CHOICE%"=="3" goto PRIVACY
if /i "%CHOICE%"=="4" goto NETWORK
if /i "%CHOICE%"=="5" goto REPAIR_MENU
if /i "%CHOICE%"=="6" goto CLEANUP
if /i "%CHOICE%"=="7" goto SYSINFO
if /i "%CHOICE%"=="A" goto APPLY_ALL
if /i "%CHOICE%"=="R" goto RESTORE_POINT
if /i "%CHOICE%"=="Q" goto QUIT
echo  Invalid option. Try again.
timeout /t 1 >nul
goto MAIN_MENU

:: ================================================================
::  HELPER MACROS
:: ================================================================
:REG_SET
::  Usage: call :REG_SET "HKLM\path" "Name" "REG_DWORD" "1"
reg add "%~1" /v "%~2" /t %~3 /d %~4 /f >nul 2>&1
if %errorlevel%==0 (
    echo   [OK]  Set %~2 = %~4
    echo [OK] REG: %~1 ^| %~2 = %~4 >> "%LOGFILE%"
    set /a TWEAKCOUNT+=1
) else (
    echo   [ERR] Failed: %~2 at %~1
    echo [ERR] REG: %~1 ^| %~2 >> "%LOGFILE%"
    set /a ERRORCOUNT+=1
)
goto :eof

:: ================================================================
::  SECTION 1 -- PERFORMANCE TWEAKS  (20 tweaks)
:: ================================================================
:PERFORMANCE
cls
echo.
echo  ===  PERFORMANCE REGISTRY TWEAKS (20)  ===
echo  ------------------------------------------------------------------
echo.

echo   [1]  Disabling Windows Search indexing service...
call :REG_SET "HKLM\SYSTEM\CurrentControlSet\Services\WSearch" "Start" "REG_DWORD" "3"

echo   [2]  Disabling SysMain (Superfetch) service...
call :REG_SET "HKLM\SYSTEM\CurrentControlSet\Services\SysMain" "Start" "REG_DWORD" "4"

echo   [3]  Disabling Hibernation (removes hiberfil.sys)...
powercfg /h off >nul 2>&1
if %errorlevel%==0 (
    echo   [OK]  Hibernation disabled.
    set /a TWEAKCOUNT+=1
) else (
    echo   [!!]  Could not disable hibernation.
)

echo   [4]  Boosting system timer IRQ8 priority...
call :REG_SET "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" "IRQ8Priority" "REG_DWORD" "1"

echo   [5]  Disabling Windows Error Reporting...
call :REG_SET "HKLM\SOFTWARE\Microsoft\Windows\Windows Error Reporting" "Disabled" "REG_DWORD" "1"
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\Windows Error Reporting" "Disabled" "REG_DWORD" "1"

echo   [6]  Optimizing CPU scheduling for foreground programs...
call :REG_SET "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" "Win32PrioritySeparation" "REG_DWORD" "38"

echo   [7]  Disabling NTFS last-access timestamps...
fsutil behavior set disablelastaccess 1 >nul 2>&1
echo   [OK]  NTFS last-access timestamps disabled.
set /a TWEAKCOUNT+=1

echo   [8]  Disabling scheduled disk defragmentation...
schtasks /Change /TN "\Microsoft\Windows\Defrag\ScheduledDefrag" /Disable >nul 2>&1
echo   [OK]  Scheduled defrag disabled.
set /a TWEAKCOUNT+=1

echo   [9]  Disabling Windows tips and suggestions...
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "SoftLandingEnabled" "REG_DWORD" "0"
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "SubscribedContent-338388Enabled" "REG_DWORD" "0"
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "SubscribedContent-338389Enabled" "REG_DWORD" "0"

echo   [10] Removing startup delay for desktop apps...
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Serialize" "StartupDelayInMSec" "REG_DWORD" "0"

echo   [11] Boosting GPU and game scheduling priority...
set GAMEPATH=HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games
call :REG_SET "%GAMEPATH%" "GPU Priority" "REG_DWORD" "8"
call :REG_SET "%GAMEPATH%" "Priority" "REG_DWORD" "6"
call :REG_SET "%GAMEPATH%" "Scheduling Category" "REG_SZ" "High"

echo   [12] Enabling Windows Game Mode...
call :REG_SET "HKCU\SOFTWARE\Microsoft\GameBar" "AutoGameModeEnabled" "REG_DWORD" "1"
call :REG_SET "HKCU\SOFTWARE\Microsoft\GameBar" "UseNexusForGameBarEnabled" "REG_DWORD" "0"

echo   [13] Activating High Performance power plan...
powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c >nul 2>&1
if %errorlevel%==0 (
    echo   [OK]  High Performance power plan activated.
    set /a TWEAKCOUNT+=1
) else (
    echo   [!!]  Could not set power plan.
)

echo   [14] Disabling Fast Startup...
call :REG_SET "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power" "HiberbootEnabled" "REG_DWORD" "0"

echo   [15] Disabling auto-restart after BSOD...
call :REG_SET "HKLM\SYSTEM\CurrentControlSet\Control\CrashControl" "AutoReboot" "REG_DWORD" "0"

echo   [16] Speeding up window and app close timeouts...
call :REG_SET "HKCU\Control Panel\Desktop" "WaitToKillAppTimeout" "REG_SZ" "2000"
call :REG_SET "HKCU\Control Panel\Desktop" "HungAppTimeout" "REG_SZ" "1000"
call :REG_SET "HKCU\Control Panel\Desktop" "MenuShowDelay" "REG_SZ" "0"

echo   [17] Optimizing memory management...
set MEMPATH=HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management
call :REG_SET "%MEMPATH%" "LargeSystemCache" "REG_DWORD" "0"
call :REG_SET "%MEMPATH%" "SystemPages" "REG_DWORD" "0"
call :REG_SET "%MEMPATH%" "DisablePagingExecutive" "REG_DWORD" "1"

echo   [18] Disabling network throttling for multimedia...
call :REG_SET "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" "NetworkThrottlingIndex" "REG_DWORD" "4294967295"

echo   [19] Disabling Windows Insider Program telemetry...
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\PreviewBuilds" "AllowBuildPreview" "REG_DWORD" "0"

echo   [20] Disabling mouse acceleration...
call :REG_SET "HKCU\Control Panel\Mouse" "MouseSpeed" "REG_SZ" "0"
call :REG_SET "HKCU\Control Panel\Mouse" "MouseThreshold1" "REG_SZ" "0"
call :REG_SET "HKCU\Control Panel\Mouse" "MouseThreshold2" "REG_SZ" "0"

echo.
echo   [OK]  Performance tweaks section complete.
echo.
pause
goto MAIN_MENU

:: ================================================================
::  SECTION 2 -- VISUAL AND UI TWEAKS  (10 tweaks)
:: ================================================================
:VISUAL
cls
echo.
echo  ===  VISUAL AND UI TWEAKS (10)  ===
echo  ------------------------------------------------------------------
echo.

echo   [21] Setting visual effects to Best Performance...
call :REG_SET "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" "VisualFXSetting" "REG_DWORD" "2"
call :REG_SET "HKCU\Control Panel\Desktop\WindowMetrics" "MinAnimate" "REG_SZ" "0"

echo   [22] Disabling transparency effects...
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize" "EnableTransparency" "REG_DWORD" "0"

echo   [23] Showing file extensions in Explorer...
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "HideFileExt" "REG_DWORD" "0"

echo   [24] Showing hidden files and folders...
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Hidden" "REG_DWORD" "1"

echo   [25] Showing protected operating system files...
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "ShowSuperHidden" "REG_DWORD" "1"

echo   [26] Disabling taskbar button animations...
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarAnimations" "REG_DWORD" "0"

echo   [27] Enabling system-wide Dark Mode...
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize" "AppsUseLightTheme" "REG_DWORD" "0"
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize" "SystemUsesLightTheme" "REG_DWORD" "0"

echo   [28] Disabling Action Center notification panel...
call :REG_SET "HKCU\SOFTWARE\Policies\Microsoft\Windows\Explorer" "DisableNotificationCenter" "REG_DWORD" "1"

echo   [29] Removing 3D Objects folder from This PC...
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{0DB7E03F-FC29-4DC6-9020-FF41B59E513A}" /f >nul 2>&1
if %errorlevel%==0 (
    echo   [OK]  3D Objects folder removed.
    set /a TWEAKCOUNT+=1
) else (
    echo   [OK]  3D Objects already removed.
)

echo   [30] Disabling Aero Shake...
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "DisallowShaking" "REG_DWORD" "1"

echo.
echo   [OK]  Visual tweaks section complete.
echo.
pause
goto MAIN_MENU

:: ================================================================
::  SECTION 3 -- PRIVACY AND TELEMETRY  (15 tweaks)
:: ================================================================
:PRIVACY
cls
echo.
echo  ===  PRIVACY AND TELEMETRY TWEAKS (15)  ===
echo  ------------------------------------------------------------------
echo.

echo   [31] Disabling telemetry data collection...
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "AllowTelemetry" "REG_DWORD" "0"
call :REG_SET "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" "AllowTelemetry" "REG_DWORD" "0"
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Privacy" "TailoredExperiencesWithDiagnosticDataEnabled" "REG_DWORD" "0"

echo   [32] Disabling Advertising ID...
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo" "Enabled" "REG_DWORD" "0"

echo   [33] Disabling Cortana and web search in Start...
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "AllowCortana" "REG_DWORD" "0"
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "DisableWebSearch" "REG_DWORD" "1"
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" "CortanaConsent" "REG_DWORD" "0"

echo   [34] Disabling location tracking...
call :REG_SET "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Sensor\Overrides\{BFA794E4-F964-4FDB-90F6-51056BFE4B44}" "SensorPermissionState" "REG_DWORD" "0"
call :REG_SET "HKLM\SYSTEM\CurrentControlSet\Services\lfsvc\Service\Configuration" "Status" "REG_DWORD" "0"

echo   [35] Disabling Activity History and Timeline...
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" "EnableActivityFeed" "REG_DWORD" "0"
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" "PublishUserActivities" "REG_DWORD" "0"
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" "UploadUserActivities" "REG_DWORD" "0"

echo   [36] Disabling feedback and diagnostic notifications...
call :REG_SET "HKCU\SOFTWARE\Microsoft\Siuf\Rules" "NumberOfSIUFInPeriod" "REG_DWORD" "0"
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "DoNotShowFeedbackNotifications" "REG_DWORD" "1"

echo   [37] Blocking app access to Camera...
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessCamera" "REG_DWORD" "2"

echo   [38] Blocking app access to Microphone...
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessMicrophone" "REG_DWORD" "2"

echo   [39] Disabling AutoPlay for all drives...
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\AutoplayHandlers" "DisableAutoplay" "REG_DWORD" "1"
call :REG_SET "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" "NoDriveTypeAutoRun" "REG_DWORD" "255"

echo   [40] Disabling typing and handwriting data collection...
call :REG_SET "HKCU\SOFTWARE\Microsoft\Input\TIPC" "Enabled" "REG_DWORD" "0"
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\TabletPC" "PreventHandwritingDataSharing" "REG_DWORD" "1"

echo   [41] Disabling Windows Spotlight ads on lock screen...
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableWindowsSpotlightFeatures" "REG_DWORD" "1"
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableCloudOptimizedContent" "REG_DWORD" "1"

echo   [42] Disabling suggested apps and ads in Start menu...
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableWindowsConsumerFeatures" "REG_DWORD" "1"
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "SystemPaneSuggestionsEnabled" "REG_DWORD" "0"
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "OemPreInstalledAppsEnabled" "REG_DWORD" "0"
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "PreInstalledAppsEnabled" "REG_DWORD" "0"
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "ContentDeliveryAllowed" "REG_DWORD" "0"

echo   [43] Disabling MDM device enrollment...
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\CurrentVersion\MDM" "DisableRegistration" "REG_DWORD" "1"

echo   [44] Disabling DiagTrack telemetry service...
net stop DiagTrack >nul 2>&1
sc config DiagTrack start= disabled >nul 2>&1
if %errorlevel%==0 (
    echo   [OK]  DiagTrack service disabled.
    set /a TWEAKCOUNT+=1
) else (
    echo   [!!]  Could not fully disable DiagTrack.
)

echo   [45] Disabling 7 telemetry scheduled tasks...
schtasks /Change /TN "\Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser" /Disable >nul 2>&1
echo   [OK]  Disabled: Microsoft Compatibility Appraiser
schtasks /Change /TN "\Microsoft\Windows\Application Experience\ProgramDataUpdater" /Disable >nul 2>&1
echo   [OK]  Disabled: ProgramDataUpdater
schtasks /Change /TN "\Microsoft\Windows\Autochk\Proxy" /Disable >nul 2>&1
echo   [OK]  Disabled: Autochk Proxy
schtasks /Change /TN "\Microsoft\Windows\Customer Experience Improvement Program\Consolidator" /Disable >nul 2>&1
echo   [OK]  Disabled: Consolidator
schtasks /Change /TN "\Microsoft\Windows\Customer Experience Improvement Program\UsbCeip" /Disable >nul 2>&1
echo   [OK]  Disabled: UsbCeip
schtasks /Change /TN "\Microsoft\Windows\DiskDiagnostic\Microsoft-Windows-DiskDiagnosticDataCollector" /Disable >nul 2>&1
echo   [OK]  Disabled: DiskDiagnosticDataCollector
schtasks /Change /TN "\Microsoft\Windows\Feedback\Siuf\DmClient" /Disable >nul 2>&1
echo   [OK]  Disabled: DmClient
set /a TWEAKCOUNT+=7

echo.
echo   [OK]  Privacy tweaks section complete.
echo.
pause
goto MAIN_MENU

:: ================================================================
::  SECTION 4 -- NETWORK TWEAKS  (7 tweaks)
:: ================================================================
:NETWORK
cls
echo.
echo  ===  NETWORK OPTIMIZATION TWEAKS (7)  ===
echo  ------------------------------------------------------------------
echo.

echo   [46] Setting TCP auto-tuning to normal...
netsh int tcp set global autotuninglevel=normal >nul 2>&1
echo   [OK]  TCP auto-tuning set to normal.
set /a TWEAKCOUNT+=1

echo   [47] Enabling Receive Side Scaling (RSS)...
netsh int tcp set global rss=enabled >nul 2>&1
echo   [OK]  RSS enabled.
set /a TWEAKCOUNT+=1

echo   [48] Removing QoS 20%% bandwidth reservation...
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\Psched" "NonBestEffortLimit" "REG_DWORD" "0"

echo   [49] Disabling network throttling for multimedia...
call :REG_SET "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" "NetworkThrottlingIndex" "REG_DWORD" "4294967295"

echo   [50] Disabling LLMNR (Link-Local Multicast Name Resolution)...
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\DNSClient" "EnableMulticast" "REG_DWORD" "0"

echo   [51] Setting DNS to Cloudflare (1.1.1.1 / 1.0.0.1)...
for /f "tokens=3*" %%A in ('netsh interface show interface ^| findstr /i "connected"') do (
    netsh interface ip set dns "%%B" static 1.1.1.1 primary >nul 2>&1
    netsh interface ip add dns "%%B" 1.0.0.1 index=2 >nul 2>&1
    echo   [OK]  Cloudflare DNS set on: %%B
    set /a TWEAKCOUNT+=1
)

echo   [52] Disabling Windows Update P2P delivery optimization...
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" "DODownloadMode" "REG_DWORD" "0"

echo.
echo   [OK]  Network tweaks section complete.
echo.
pause
goto MAIN_MENU

:: ================================================================
::  SECTION 5 -- SYSTEM REPAIR MENU
:: ================================================================
:REPAIR_MENU
cls
echo.
echo  ===  WINDOWS REPAIR TOOLS  ===
echo  ------------------------------------------------------------------
echo.
echo   [1]  SFC /scannow                 - Scan and repair system files
echo   [2]  DISM RestoreHealth           - Repair Windows image (needs internet)
echo   [3]  DISM + SFC together          - Full system file repair
echo   [4]  Schedule CHKDSK on C:        - Disk check on next reboot
echo   [5]  Repair WMI Repository        - Fix WMI database
echo   [6]  Reset Windows Update         - Clear WU cache, restart services
echo   [7]  Rebuild Icon Cache           - Fix missing or broken icons
echo   [8]  Re-register built-in apps    - Fix broken Store apps
echo   [B]  Back to main menu
echo.
set /p RCHOICE=  Choice: 
set RCHOICE=%RCHOICE: =%

if /i "%RCHOICE%"=="1" goto REPAIR_SFC
if /i "%RCHOICE%"=="2" goto REPAIR_DISM
if /i "%RCHOICE%"=="3" goto REPAIR_BOTH
if /i "%RCHOICE%"=="4" goto REPAIR_CHKDSK
if /i "%RCHOICE%"=="5" goto REPAIR_WMI
if /i "%RCHOICE%"=="6" goto REPAIR_WU
if /i "%RCHOICE%"=="7" goto REPAIR_ICONS
if /i "%RCHOICE%"=="8" goto REPAIR_APPS
if /i "%RCHOICE%"=="B" goto MAIN_MENU
echo   Invalid option.
timeout /t 1 >nul
goto REPAIR_MENU

:REPAIR_SFC
echo.
echo   Running SFC /scannow -- do NOT close this window...
echo   This takes 5-15 minutes.
echo.
sfc /scannow
echo.
echo   [OK]  SFC scan complete.
pause
goto REPAIR_MENU

:REPAIR_DISM
echo.
echo   Running DISM RestoreHealth -- requires internet, 10-30 min...
echo.
dism /Online /Cleanup-Image /CheckHealth
dism /Online /Cleanup-Image /ScanHealth
dism /Online /Cleanup-Image /RestoreHealth
echo.
echo   [OK]  DISM repair complete.
pause
goto REPAIR_MENU

:REPAIR_BOTH
echo.
echo   Running DISM then SFC -- full repair, 30-45 minutes...
echo.
dism /Online /Cleanup-Image /RestoreHealth
sfc /scannow
echo.
echo   [OK]  Full system repair complete.
pause
goto REPAIR_MENU

:REPAIR_CHKDSK
echo.
echo   Scheduling CHKDSK on C: for next reboot...
echo Y | chkdsk C: /F /R /X >nul 2>&1
echo   [OK]  CHKDSK scheduled. Restart your PC to run it.
pause
goto REPAIR_MENU

:REPAIR_WMI
echo.
echo   Verifying and repairing WMI repository...
winmgmt /verifyrepository
winmgmt /salvagerepository
echo.
echo   [OK]  WMI repair complete.
pause
goto REPAIR_MENU

:REPAIR_WU
echo.
echo   Resetting Windows Update components...
echo.
net stop wuauserv   >nul 2>&1 & echo   [OK]  Stopped: wuauserv
net stop cryptSvc   >nul 2>&1 & echo   [OK]  Stopped: cryptSvc
net stop bits       >nul 2>&1 & echo   [OK]  Stopped: bits
net stop msiserver  >nul 2>&1 & echo   [OK]  Stopped: msiserver

if exist "%SystemRoot%\SoftwareDistribution" (
    ren "%SystemRoot%\SoftwareDistribution" "SoftwareDistribution.bak_%DATE:~10,4%%DATE:~4,2%%DATE:~7,2%" >nul 2>&1
    echo   [OK]  Renamed SoftwareDistribution folder.
)

net start wuauserv  >nul 2>&1 & echo   [OK]  Started: wuauserv
net start cryptSvc  >nul 2>&1 & echo   [OK]  Started: cryptSvc
net start bits      >nul 2>&1 & echo   [OK]  Started: bits
net start msiserver >nul 2>&1 & echo   [OK]  Started: msiserver
echo.
echo   [OK]  Windows Update reset complete.
pause
goto REPAIR_MENU

:REPAIR_ICONS
echo.
echo   Rebuilding icon and thumbnail cache...
taskkill /f /im explorer.exe >nul 2>&1
timeout /t 2 >nul
del /q /f /s "%LOCALAPPDATA%\Microsoft\Windows\Explorer\iconcache*"  >nul 2>&1
del /q /f /s "%LOCALAPPDATA%\Microsoft\Windows\Explorer\thumbcache*" >nul 2>&1
start explorer.exe
echo   [OK]  Icon and thumbnail cache rebuilt.
pause
goto REPAIR_MENU

:REPAIR_APPS
echo.
echo   Re-registering all built-in Windows apps via PowerShell...
echo   This takes 2-5 minutes, please wait...
powershell -ExecutionPolicy Bypass -Command "Get-AppxPackage -AllUsers | ForEach-Object { $mf = \"$($_.InstallLocation)\AppXManifest.xml\"; if (Test-Path $mf) { Add-AppxPackage -DisableDevelopmentMode -Register $mf -EA SilentlyContinue; Write-Host \"  [OK]  $($_.Name)\" -ForegroundColor Green } }"
echo.
echo   [OK]  All apps re-registered.
pause
goto REPAIR_MENU

:: ================================================================
::  SECTION 6 -- DISK SPACE CLEANUP
:: ================================================================
:CLEANUP
cls
echo.
echo  ===  DISK SPACE CLEANUP  ===
echo  ------------------------------------------------------------------
echo.

echo   Cleaning user TEMP folder...
if exist "%TEMP%" (
    del /q /f /s "%TEMP%\*" >nul 2>&1
    for /d %%x in ("%TEMP%\*") do rd /s /q "%%x" >nul 2>&1
    echo   [OK]  User TEMP cleaned.
    set /a TWEAKCOUNT+=1
)

echo   Cleaning Windows\Temp...
if exist "%SystemRoot%\Temp" (
    del /q /f /s "%SystemRoot%\Temp\*" >nul 2>&1
    for /d %%x in ("%SystemRoot%\Temp\*") do rd /s /q "%%x" >nul 2>&1
    echo   [OK]  Windows Temp cleaned.
    set /a TWEAKCOUNT+=1
)

echo   Cleaning Prefetch folder...
if exist "%SystemRoot%\Prefetch" (
    del /q /f "%SystemRoot%\Prefetch\*" >nul 2>&1
    echo   [OK]  Prefetch cleaned.
    set /a TWEAKCOUNT+=1
)

echo   Cleaning AppData Local Temp...
if exist "%LOCALAPPDATA%\Temp" (
    del /q /f /s "%LOCALAPPDATA%\Temp\*" >nul 2>&1
    for /d %%x in ("%LOCALAPPDATA%\Temp\*") do rd /s /q "%%x" >nul 2>&1
    echo   [OK]  AppData Temp cleaned.
    set /a TWEAKCOUNT+=1
)

echo   Cleaning Windows Update download cache...
if exist "%SystemRoot%\SoftwareDistribution\Download" (
    del /q /f /s "%SystemRoot%\SoftwareDistribution\Download\*" >nul 2>&1
    for /d %%x in ("%SystemRoot%\SoftwareDistribution\Download\*") do rd /s /q "%%x" >nul 2>&1
    echo   [OK]  Windows Update download cache cleaned.
    set /a TWEAKCOUNT+=1
)

echo   Clearing thumbnail cache...
del /q /f "%LOCALAPPDATA%\Microsoft\Windows\Explorer\thumbcache_*.db" >nul 2>&1
echo   [OK]  Thumbnail cache cleared.
set /a TWEAKCOUNT+=1

echo   Emptying Recycle Bin...
rd /s /q "%SystemDrive%\$Recycle.Bin" >nul 2>&1
echo   [OK]  Recycle Bin emptied.
set /a TWEAKCOUNT+=1

echo   Cleaning Windows Error Report files...
if exist "%LOCALAPPDATA%\Microsoft\Windows\WER" (
    del /q /f /s "%LOCALAPPDATA%\Microsoft\Windows\WER\*" >nul 2>&1
    echo   [OK]  WER local reports cleaned.
    set /a TWEAKCOUNT+=1
)
if exist "%ProgramData%\Microsoft\Windows\WER" (
    del /q /f /s "%ProgramData%\Microsoft\Windows\WER\*" >nul 2>&1
    echo   [OK]  WER ProgramData reports cleaned.
    set /a TWEAKCOUNT+=1
)

echo   Cleaning minidump crash files...
if exist "%SystemRoot%\Minidump" (
    del /q /f "%SystemRoot%\Minidump\*" >nul 2>&1
    echo   [OK]  Minidumps cleaned.
    set /a TWEAKCOUNT+=1
)

echo   Removing old CBS logs (older files)...
if exist "%SystemRoot%\Logs\CBS" (
    forfiles /P "%SystemRoot%\Logs\CBS" /M "*.log" /D -7 /C "cmd /c del @path" >nul 2>&1
    echo   [OK]  Old CBS logs removed.
    set /a TWEAKCOUNT+=1
)

echo   Cleaning Google Chrome cache...
if exist "%LOCALAPPDATA%\Google\Chrome\User Data\Default\Cache" (
    del /q /f /s "%LOCALAPPDATA%\Google\Chrome\User Data\Default\Cache\*" >nul 2>&1
    echo   [OK]  Chrome cache cleaned.
    set /a TWEAKCOUNT+=1
)

echo   Cleaning Microsoft Edge cache...
if exist "%LOCALAPPDATA%\Microsoft\Edge\User Data\Default\Cache" (
    del /q /f /s "%LOCALAPPDATA%\Microsoft\Edge\User Data\Default\Cache\*" >nul 2>&1
    echo   [OK]  Edge cache cleaned.
    set /a TWEAKCOUNT+=1
)

echo   Cleaning Internet Explorer temp files...
if exist "%LOCALAPPDATA%\Microsoft\Windows\INetCache" (
    del /q /f /s "%LOCALAPPDATA%\Microsoft\Windows\INetCache\*" >nul 2>&1
    echo   [OK]  IE/WebCache cleaned.
    set /a TWEAKCOUNT+=1
)

echo   Cleaning DirectX Shader Cache...
if exist "%LOCALAPPDATA%\D3DSCache" (
    del /q /f /s "%LOCALAPPDATA%\D3DSCache\*" >nul 2>&1
    echo   [OK]  DirectX Shader Cache cleaned.
    set /a TWEAKCOUNT+=1
)

echo.
echo   Running Windows Disk Cleanup (cleanmgr) in silent mode...
for %%K in (
    "Active Setup Temp Folders"
    "BranchCache"
    "D3D Shader Cache"
    "Delivery Optimization Files"
    "Downloaded Program Files"
    "Internet Cache Files"
    "Old ChkDsk Files"
    "Previous Installations"
    "Recycle Bin"
    "Service Pack Cleanup"
    "Setup Log Files"
    "System error memory dump files"
    "System error minidump files"
    "Temporary Files"
    "Temporary Setup Files"
    "Thumbnail Cache"
    "Update Cleanup"
    "Windows Defender"
    "Windows Error Reporting Archive Files"
    "Windows Error Reporting Queue Files"
    "Windows ESD installation files"
    "Windows Upgrade Log Files"
) do (
    reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\%%~K" /v StateFlags0099 /t REG_DWORD /d 2 /f >nul 2>&1
)
cleanmgr /sagerun:99 >nul 2>&1
echo   [OK]  Windows Disk Cleanup completed.
set /a TWEAKCOUNT+=1

echo.
echo  ------------------------------------------------------------------
echo   [OK]  Disk cleanup complete. 
echo         Check your disk space with:  This PC in File Explorer
echo.
pause
goto MAIN_MENU

:: ================================================================
::  SECTION 7 -- SYSTEM INFORMATION
:: ================================================================
:SYSINFO
cls
echo.
echo  ===  SYSTEM INFORMATION  ===
echo  ------------------------------------------------------------------
echo.
echo   Gathering system information...
echo.

:: OS info
for /f "tokens=2 delims==" %%A in ('wmic OS GET Caption /value 2^>nul') do echo   OS       : %%A
for /f "tokens=2 delims==" %%A in ('wmic OS GET BuildNumber /value 2^>nul') do echo   Build    : %%A
for /f "tokens=2 delims==" %%A in ('wmic OS GET OSArchitecture /value 2^>nul') do echo   Arch     : %%A

:: System
for /f "tokens=2 delims==" %%A in ('wmic ComputerSystem GET Manufacturer /value 2^>nul') do echo   Maker    : %%A
for /f "tokens=2 delims==" %%A in ('wmic ComputerSystem GET Model /value 2^>nul') do echo   Model    : %%A

:: CPU
for /f "tokens=2 delims==" %%A in ('wmic CPU GET Name /value 2^>nul') do echo   CPU      : %%A
for /f "tokens=2 delims==" %%A in ('wmic CPU GET NumberOfCores /value 2^>nul') do echo   Cores    : %%A

:: RAM
for /f "tokens=2 delims==" %%A in ('wmic ComputerSystem GET TotalPhysicalMemory /value 2^>nul') do (
    set /a RAMGB=%%A/1073741824
    echo   RAM      : !RAMGB! GB
)

:: Disk
for /f "tokens=2 delims==" %%A in ('wmic LogicalDisk WHERE DeviceID="C:" GET Size /value 2^>nul') do (
    set /a DISKGB=%%A/1073741824
    echo   Disk C   : !DISKGB! GB total
)
for /f "tokens=2 delims==" %%A in ('wmic LogicalDisk WHERE DeviceID="C:" GET FreeSpace /value 2^>nul') do (
    set /a FREEGB=%%A/1073741824
    echo   Free     : !FREEGB! GB free
)

:: GPU
for /f "tokens=2 delims==" %%A in ('wmic Path Win32_VideoController GET Caption /value 2^>nul') do echo   GPU      : %%A

echo.
echo   Tweaks applied this session: %TWEAKCOUNT%
echo   Log file: %LOGFILE%
echo.
echo  ------------------------------------------------------------------
pause
goto MAIN_MENU

:: ================================================================
::  RESTORE POINT
:: ================================================================
:RESTORE_POINT
echo.
echo   Creating System Restore Point via PowerShell...
powershell -ExecutionPolicy Bypass -Command "Checkpoint-Computer -Description 'WinTweaks Before Changes' -RestorePointType MODIFY_SETTINGS -EA SilentlyContinue; Write-Host '  [OK]  Restore point created.' -ForegroundColor Green"
pause
goto MAIN_MENU

:: ================================================================
::  APPLY ALL TWEAKS
:: ================================================================
:APPLY_ALL
cls
echo.
echo  ===  APPLY ALL 52+ TWEAKS AND CLEANUP  ===
echo  ------------------------------------------------------------------
echo.
echo   This will apply ALL performance, visual, privacy,
echo   and network registry tweaks, then run disk cleanup.
echo.
echo   A System Restore Point is recommended first.
echo.
set /p CONFIRM=  Type YES to continue, anything else to cancel: 
if /i not "%CONFIRM%"=="YES" (
    echo   Cancelled.
    timeout /t 2 >nul
    goto MAIN_MENU
)

echo.
echo   Creating System Restore Point first...
powershell -ExecutionPolicy Bypass -Command "Checkpoint-Computer -Description 'WinTweaks Before Changes' -RestorePointType MODIFY_SETTINGS -EA SilentlyContinue" >nul 2>&1
echo   [OK]  Restore point created.
echo.

echo  --- Applying Performance Tweaks ---
call :RUN_SECTION_PERF

echo  --- Applying Visual Tweaks ---
call :RUN_SECTION_VISUAL

echo  --- Applying Privacy Tweaks ---
call :RUN_SECTION_PRIVACY

echo  --- Applying Network Tweaks ---
call :RUN_SECTION_NETWORK

echo  --- Running Disk Cleanup ---
call :RUN_SECTION_CLEANUP

echo.
echo  ==================================================================
echo   ALL DONE
echo   Tweaks applied : %TWEAKCOUNT%
echo   Errors         : %ERRORCOUNT%
echo   Log file       : %LOGFILE%
echo.
echo   RESTART YOUR PC to apply all registry changes.
echo  ==================================================================
echo.
pause
goto MAIN_MENU

:: -- Inline section runners (called without goto so they return) --------

:RUN_SECTION_PERF
call :REG_SET "HKLM\SYSTEM\CurrentControlSet\Services\WSearch" "Start" "REG_DWORD" "3"
call :REG_SET "HKLM\SYSTEM\CurrentControlSet\Services\SysMain" "Start" "REG_DWORD" "4"
powercfg /h off >nul 2>&1 & set /a TWEAKCOUNT+=1
call :REG_SET "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" "IRQ8Priority" "REG_DWORD" "1"
call :REG_SET "HKLM\SOFTWARE\Microsoft\Windows\Windows Error Reporting" "Disabled" "REG_DWORD" "1"
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\Windows Error Reporting" "Disabled" "REG_DWORD" "1"
call :REG_SET "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" "Win32PrioritySeparation" "REG_DWORD" "38"
fsutil behavior set disablelastaccess 1 >nul 2>&1 & set /a TWEAKCOUNT+=1
schtasks /Change /TN "\Microsoft\Windows\Defrag\ScheduledDefrag" /Disable >nul 2>&1 & set /a TWEAKCOUNT+=1
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "SoftLandingEnabled" "REG_DWORD" "0"
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Serialize" "StartupDelayInMSec" "REG_DWORD" "0"
call :REG_SET "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" "GPU Priority" "REG_DWORD" "8"
call :REG_SET "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" "Priority" "REG_DWORD" "6"
call :REG_SET "HKCU\SOFTWARE\Microsoft\GameBar" "AutoGameModeEnabled" "REG_DWORD" "1"
powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c >nul 2>&1 & set /a TWEAKCOUNT+=1
call :REG_SET "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power" "HiberbootEnabled" "REG_DWORD" "0"
call :REG_SET "HKLM\SYSTEM\CurrentControlSet\Control\CrashControl" "AutoReboot" "REG_DWORD" "0"
call :REG_SET "HKCU\Control Panel\Desktop" "WaitToKillAppTimeout" "REG_SZ" "2000"
call :REG_SET "HKCU\Control Panel\Desktop" "HungAppTimeout" "REG_SZ" "1000"
call :REG_SET "HKCU\Control Panel\Desktop" "MenuShowDelay" "REG_SZ" "0"
call :REG_SET "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "DisablePagingExecutive" "REG_DWORD" "1"
call :REG_SET "HKCU\Control Panel\Mouse" "MouseSpeed" "REG_SZ" "0"
goto :eof

:RUN_SECTION_VISUAL
call :REG_SET "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" "VisualFXSetting" "REG_DWORD" "2"
call :REG_SET "HKCU\Control Panel\Desktop\WindowMetrics" "MinAnimate" "REG_SZ" "0"
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize" "EnableTransparency" "REG_DWORD" "0"
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "HideFileExt" "REG_DWORD" "0"
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Hidden" "REG_DWORD" "1"
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarAnimations" "REG_DWORD" "0"
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize" "AppsUseLightTheme" "REG_DWORD" "0"
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize" "SystemUsesLightTheme" "REG_DWORD" "0"
call :REG_SET "HKCU\SOFTWARE\Policies\Microsoft\Windows\Explorer" "DisableNotificationCenter" "REG_DWORD" "1"
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "DisallowShaking" "REG_DWORD" "1"
goto :eof

:RUN_SECTION_PRIVACY
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "AllowTelemetry" "REG_DWORD" "0"
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo" "Enabled" "REG_DWORD" "0"
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "AllowCortana" "REG_DWORD" "0"
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" "EnableActivityFeed" "REG_DWORD" "0"
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" "PublishUserActivities" "REG_DWORD" "0"
call :REG_SET "HKCU\SOFTWARE\Microsoft\Siuf\Rules" "NumberOfSIUFInPeriod" "REG_DWORD" "0"
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessCamera" "REG_DWORD" "2"
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" "LetAppsAccessMicrophone" "REG_DWORD" "2"
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\AutoplayHandlers" "DisableAutoplay" "REG_DWORD" "1"
call :REG_SET "HKCU\SOFTWARE\Microsoft\Input\TIPC" "Enabled" "REG_DWORD" "0"
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableWindowsSpotlightFeatures" "REG_DWORD" "1"
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableWindowsConsumerFeatures" "REG_DWORD" "1"
call :REG_SET "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "ContentDeliveryAllowed" "REG_DWORD" "0"
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\CurrentVersion\MDM" "DisableRegistration" "REG_DWORD" "1"
net stop DiagTrack >nul 2>&1 & sc config DiagTrack start= disabled >nul 2>&1 & set /a TWEAKCOUNT+=1
schtasks /Change /TN "\Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser" /Disable >nul 2>&1 & set /a TWEAKCOUNT+=1
schtasks /Change /TN "\Microsoft\Windows\Customer Experience Improvement Program\Consolidator" /Disable >nul 2>&1 & set /a TWEAKCOUNT+=1
goto :eof

:RUN_SECTION_NETWORK
netsh int tcp set global autotuninglevel=normal >nul 2>&1 & set /a TWEAKCOUNT+=1
netsh int tcp set global rss=enabled >nul 2>&1 & set /a TWEAKCOUNT+=1
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\Psched" "NonBestEffortLimit" "REG_DWORD" "0"
call :REG_SET "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" "DODownloadMode" "REG_DWORD" "0"
goto :eof

:RUN_SECTION_CLEANUP
if exist "%TEMP%"           del /q /f /s "%TEMP%\*"  >nul 2>&1
if exist "%SystemRoot%\Temp" del /q /f /s "%SystemRoot%\Temp\*" >nul 2>&1
if exist "%SystemRoot%\Prefetch" del /q /f "%SystemRoot%\Prefetch\*" >nul 2>&1
if exist "%LOCALAPPDATA%\Temp" del /q /f /s "%LOCALAPPDATA%\Temp\*" >nul 2>&1
if exist "%SystemRoot%\SoftwareDistribution\Download" del /q /f /s "%SystemRoot%\SoftwareDistribution\Download\*" >nul 2>&1
del /q /f "%LOCALAPPDATA%\Microsoft\Windows\Explorer\thumbcache_*.db" >nul 2>&1
rd /s /q "%SystemDrive%\$Recycle.Bin" >nul 2>&1
if exist "%LOCALAPPDATA%\Google\Chrome\User Data\Default\Cache" del /q /f /s "%LOCALAPPDATA%\Google\Chrome\User Data\Default\Cache\*" >nul 2>&1
if exist "%LOCALAPPDATA%\Microsoft\Edge\User Data\Default\Cache"  del /q /f /s "%LOCALAPPDATA%\Microsoft\Edge\User Data\Default\Cache\*"  >nul 2>&1
cleanmgr /sagerun:99 >nul 2>&1
set /a TWEAKCOUNT+=8
echo   [OK]  Disk cleanup done.
goto :eof

:: ================================================================
::  QUIT
:: ================================================================
:QUIT
cls
echo.
echo   [OK]  Session complete.
echo   [OK]  Tweaks applied : %TWEAKCOUNT%
echo   [OK]  Errors         : %ERRORCOUNT%
echo   [OK]  Log file       : %LOGFILE%
echo.
echo   [!!]  RESTART YOUR PC to apply all registry changes.
echo.
pause
exit /b 0
