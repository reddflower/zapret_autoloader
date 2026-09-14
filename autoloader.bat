@echo off
set "LOCAL_VERSION=1.1b"
set "GITHUB_VERSION_URL=https://reddflower.github.io/autoloader_version.html"
set "GITHUB_DOWNLOAD_URL=https://github.com/reddflower/zapret_autoloader/releases/latest"
chcp 437 > nul
setlocal enableDelayedExpansion
cd /d "%~dp0"

color 0F

if exist "%~dp0autodivert.bat" set "autodivert=1"

if not exist "%~dp0service.bat" set "no-zapret=0"

if "%no-zapret%"=="0" (
    echo.
    call :PrintRed "Zapret not found"
    echo.
    call :PrintYellow "Push AUTOLOADER.bat in Zapret folder"
    echo.
    pause
    exit
)

powershell -NoProfile -Command "$file='service.bat'; $old='Get-ChildItem -LiteralPath ''.'' -Filter ''*.bat'' | Where-Object { $_.Name -notlike ''service*'' } | Sort-Object { [Regex]::Replace($_.Name, ''(\d+)'', { $args[0].Value.PadLeft(8, ''0'') }) } | ForEach-Object { $_.Name }'; $new='Get-ChildItem -LiteralPath ''.'' -Filter ''general*.bat'' | Sort-Object { [Regex]::Replace($_.Name, ''(\d+)'', { $args[0].Value.PadLeft(8, ''0'') }) } | ForEach-Object { $_.Name }'; $content=Get-Content $file -Raw; $content=$content.Replace($old, $new); Set-Content $file -Value $content -Encoding OEM"

if errorlevel 1 (
    call :PrintRed "Unknown error"

) else (
    goto menu
)

:: MENU ===========================================================

:menu
title AutoLoader v!LOCAL_VERSION!
cls
set "menu_choice=null"

call :silent_check

:: Get the latest version from GitHub
for /f "delims=" %%A in ('powershell -NoProfile -Command "(Invoke-WebRequest -Uri \"%GITHUB_VERSION_URL%\" -Headers @{\"Cache-Control\"=\"no-cache\"} -UseBasicParsing -TimeoutSec 5).Content.Trim()" 2^>nul') do set "GITHUB_VERSION=%%A"

echo.
if "%LOCAL_VERSION%"=="%GITHUB_VERSION%" (
echo      ZAPRET AUTOLOADER v!LOCAL_VERSION!
) else ( 
set "new_version=avaible"
call :PrintWhiteGreen "     ZAPRET AUTOLOADER v!LOCAL_VERSION!" " [new - %GITHUB_VERSION%]"
)
echo   ----------------------------------------
echo.
if !status_count! equ 0 (
call :PrintWhiteRed "     1. Toggle Autoloader " "[!status_count! / !all_count!]"
) else (
if !all_count! equ !status_count! (
call :PrintWhiteGreen "     1. Toggle Autoloader " "[!status_count! / !all_count!]"
) else (
call :PrintWhiteYellow "     1. Toggle Autoloader " "[!status_count! / !all_count!]"
	)
)
echo.
echo      2. Open Zapret Service
echo.
echo      3. Fixs menu
echo.
echo      0. Exit
if "%autodivert%"=="1" call :PrintWhiteGreen "     AD. " "Open AutoDivert menu"
echo.
if "%new_version%"=="avaible" call :PrintGreen "     upd. For update %GITHUB_VERSION%"
echo   ----------------------------------------
echo.

set /p menu_choice=   Select option (1-3): 


if "%menu_choice%"=="1" (
    if "%status_count%"=="%all_count%" (
        call :service_uninstall
    ) else if "%status_count%"=="0" (
        call :service_updater
    ) else call :service_uninstall
)
if "%menu_choice%"=="2" goto zapret_menu
if "%menu_choice%"=="3" goto fixs_menu
if "%menu_choice%"=="0" exit /b
if /i "%menu_choice%"=="upd" start "" "%GITHUB_DOWNLOAD_URL%"
if /i "%menu_choice%"=="update" start "" "%GITHUB_DOWNLOAD_URL%"

if /i "%menu_choice%"=="ad" (
    if "%autodivert%"=="1" (
        call autodivert.bat
	exit
    )
)

goto menu

:: FIXS MENU ===========================================================

:fixs_menu
cls
set "fixs_choice=null"

echo.
echo      Fixs menu
echo.
echo   ----------------------------------------
echo.
echo      1. Roblox Images [HOST]
echo.
echo      2. Geometry Dash music [HOST]
echo.
echo      3. Spotify [HOST]
echo.
echo      4. Minecraft (25565 port) [GENERALS]
echo.
echo      0. exit
if "%autodivert%"=="1" call :PrintWhiteGreen "     AD. " "Open AutoDivert hosts.txt"
echo.
echo   ----------------------------------------
echo.

set /p fixs_choice=   Select fix: 



if "%fixs_choice%"=="test" call :host_fix "https://raw.githubusercontent.com/Flowseal/zapret-discord-youtube/refs/heads/main/.service/hosts"

if "%fixs_choice%"=="1" call :host_fix "https://raw.githubusercontent.com/reddflower/zapret_autoloader/refs/heads/main/fix_list/roblox_images"
if "%fixs_choice%"=="2" call :host_fix "https://raw.githubusercontent.com/reddflower/zapret_autoloader/refs/heads/main/fix_list/geometrydash_music"
if "%fixs_choice%"=="3" call :host_fix "https://raw.githubusercontent.com/reddflower/zapret_autoloader/refs/heads/main/fix_list/spotify"
if "%fixs_choice%"=="4" goto minecraft_fix
if "%fixs_choice%"=="0" goto menu

if /i "%fixs_choice%"=="ad" (
    if "%autodivert%"=="1" (
	explorer /select,"%SystemRoot%\System32\drivers\etc\hosts"
        start "" notepad %~dp0/AutoDivert/hosts.txt
	goto fixs_menu
    )
)

goto fixs_menu

:: HOST FIX ========================================================

:host_fix
chcp 437 > nul
cls

set "hostsFile=%SystemRoot%\System32\drivers\etc\hosts"
set "hostsUrl=%~1"
set "tempFile=%TEMP%\zapret_hosts.txt"
set "needsUpdate=0"

set "cacheBuster=%RANDOM%%RANDOM%%RANDOM%"
set "requestUrl=%hostsUrl%?t=%cacheBuster%"

echo Checking hosts file...
echo Url: %~1

if exist "%SystemRoot%\System32\curl.exe" (
    curl -L -m 10 -o "%tempFile%" "%requestUrl%"
) else (
    powershell -NoProfile -Command ^
        "$url = '%requestUrl%';" ^
        "$out = '%tempFile%';" ^
        "$res = Invoke-WebRequest -Uri $url -TimeoutSec 10 -UseBasicParsing;" ^
        "if ($res.StatusCode -eq 200) { $res.Content | Out-File -FilePath $out -Encoding UTF8 } else { exit 1 }"
)
if not exist "%tempFile%" (
    call :PrintRed "Failed to download hosts file from repository"
    call :PrintYellow "Copy hosts file manually from %hostsUrl%"
    set "OPEN_WEB="
    set /p "OPEN_WEB=Do you want to open the fix's web page? (Y/N) (default: Y) "
    if "!OPEN_WEB!"=="" set "OPEN_WEB=Y"
    if "!OPEN_WEB!"=="y" set "OPEN_WEB=Y"

    if /i "!OPEN_WEB!"=="Y" ( 
    start "" "%~1"
    explorer /select,"%hostsFile%"
    )
    pause
    goto fixs_menu
)

set "firstLine="
set "lastLine="
for /f "usebackq delims=" %%a in ("%tempFile%") do (
    if not defined firstLine (
        set "firstLine=%%a"
    )
    set "lastLine=%%a"
)

findstr /C:"!firstLine!" "%hostsFile%" >nul 2>&1
if !errorlevel! neq 0 (
    echo First line from repository not found in hosts file
    set "needsUpdate=1"
)

findstr /C:"!lastLine!" "%hostsFile%" >nul 2>&1
if !errorlevel! neq 0 (
    echo Last line from repository not found in hosts file
    set "needsUpdate=1"
)

if "%needsUpdate%"=="1" (
    echo:
    call :PrintYellow "Hosts file needs to be updated"
    call :PrintYellow "Please manually copy the content from the downloaded file to your hosts file"
    
    start notepad "%tempFile%"
    explorer /select,"%hostsFile%"
) else (
    call :PrintGreen "Hosts file is up to date"
    if exist "%tempFile%" del /f /q "%tempFile%"
)

echo:
pause
goto fixs_menu

:: Minecraft fix ========================================================

:minecraft_fix
cls

echo The following files will be updated (minecraft fix 25565):
echo.
set "count=0"

for /f "delims=" %%F in ('powershell -NoProfile -Command "Get-ChildItem -LiteralPath '.' -Filter 'general*.bat' | Where-Object { $_.Name -notlike 'service*' } | Where-Object { $_.Name -notlike 'hello_world*' } | Sort-Object { [Regex]::Replace($_.Name, '(\d+)', { $args[0].Value.PadLeft(8, '0') }) } | ForEach-Object { $_.Name }"') do (
    set /a count+=1
    call :PrintWhiteGreen "!count!. " "%%F"
)
echo.

if !count! equ 0 (
    echo.
    call :PrintRed "Generals not found"
    echo.
    pause
    goto menu
)

pause

echo Install 25565 port and script...
echo.

for %%i in (general*.bat) do (
    echo Processing: %%i
    powershell -Command "$file='%%i'; $content=Get-Content $file -Raw; $already=$content -match '--filter-tcp=25565'; if (-not $already) { $content=$content -replace '--wf-tcp=80,443,2053,2083,2087,2096,8443,%%GameFilterTCP%%', '--wf-tcp=80,443,2053,2083,2087,2096,8443,25565,%%GameFilterTCP%%'; $content=$content -replace '--dpi-desync-cutoff=n([2-4])\s*$', ('--dpi-desync-cutoff=n$1 --new ^' + [Environment]::NewLine + '--filter-tcp=25565 --ipset-exclude=\"' + [char]37 + 'LISTS' + [char]37 + 'ipset-exclude.txt\" --dpi-desync-any-protocol=1 --dpi-desync-cutoff=n5 --dpi-desync=multisplit --dpi-desync-split-seqovl=582 --dpi-desync-split-pos=1 --dpi-desync-split-seqovl-pattern=\"' + [char]37 + 'BIN' + [char]37 + 'tls_clienthello_4pda_to.bin\"'); Set-Content $file -Value $content -Encoding OEM; Write-Host 'Applied' -ForegroundColor Green } else { Write-Host 'Already patched, skipped' -ForegroundColor Red }"
    echo.
)

pause
goto menu

:: ZAPRET MENU ========================================================

:zapret_menu
cls

echo.
echo Starting Zapret...:
start service.bat

goto menu


:: ========================================================
:: for menu indicator

:silent_check

set "status_count=0"
set "all_count=0"

for %%f in (general*.bat) do (
    set /a all_count+=1
    findstr /c:"--hostlist-auto=" "%%f" >nul 2>&1
    if !errorlevel! equ 0 (
        findstr /c:"%%LISTS%%" "%%f" >nul 2>&1
        if !errorlevel! equ 0 (
            set /a status_count+=1
        )
    )
)
exit /b

:: UPDATE ========================================================

:service_updater
cls

echo.
call :PrintGreen "The following files will be updated and sent to backups (generals_copy):"
set "count=0"

for /f "delims=" %%F in ('powershell -NoProfile -Command "Get-ChildItem -LiteralPath '.' -Filter 'general*.bat' | Where-Object { $_.Name -notlike 'service*' } | Where-Object { $_.Name -notlike 'hello_world*' } | Sort-Object { [Regex]::Replace($_.Name, '(\d+)', { $args[0].Value.PadLeft(8, '0') }) } | ForEach-Object { $_.Name }"') do (
    set /a count+=1
    echo !count!. %%F
)
echo.
pause

if !count! equ 0 (
echo.
call :PrintRed "Generals not found"
echo.
pause
goto menu
)

if exist "generals_copy\" echo.
md generals_copy
copy "general*.bat" "./generals_copy" 

echo.
for %%i in (general*.bat) do (
    call :PrintWhiteGreen "Processing: " "%%i"
    powershell -Command "& { (Get-Content '%%i') | ForEach-Object { $_.Replace('--hostlist=\"%%LISTS%%list-general-user.txt\"', '--hostlist-auto=\"%%LISTS%%list-general-user.txt\"') } | Set-Content '%%i' }"
)

pause

goto menu


:: UNINSTALL ========================================================

:service_uninstall
cls



echo.
call :PrintRed "The update will be deleted from the following files:"
set "count=0"

for /f "delims=" %%F in ('powershell -NoProfile -Command "Get-ChildItem -LiteralPath '.' -Filter 'general*.bat' | Where-Object { $_.Name -notlike 'service*' } | Where-Object { $_.Name -notlike 'hello_world*' } | Sort-Object { [Regex]::Replace($_.Name, '(\d+)', { $args[0].Value.PadLeft(8, '0') }) } | ForEach-Object { $_.Name }"') do (
    set /a count+=1
    echo !count!. %%F
)

if !count! equ 0 (
echo.
call :PrintRed "Generals not found"
echo.
pause
goto menu
)

pause

echo.
for %%i in (general*.bat) do (
    call :PrintWhiteRed "Processing: " "%%i"
    powershell -Command "& { (Get-Content '%%i') | ForEach-Object { $_.Replace('--hostlist-auto=\"%%LISTS%%list-general-user.txt\"', '--hostlist=\"%%LISTS%%list-general-user.txt\"') } | Set-Content '%%i' }"
)

pause

goto menu

:: COLORA ============================================

:PrintGreen
powershell -NoProfile -Command "Write-Host \"%~1\" -ForegroundColor Green"
exit /b

:PrintRed
powershell -NoProfile -Command "Write-Host \"%~1\" -ForegroundColor Red"
exit /b

:PrintYellow
powershell -NoProfile -Command "Write-Host \"%~1\" -ForegroundColor Yellow"
exit /b

:PrintWhiteGreen
powershell -NoProfile -Command "Write-Host '%~1' -ForegroundColor White -NoNewline; Write-Host '%~2' -ForegroundColor Green"
exit /b

:PrintWhiteRed
powershell -NoProfile -Command "Write-Host '%~1' -ForegroundColor White -NoNewline; Write-Host '%~2' -ForegroundColor Red"
exit /b

:PrintWhiteYellow
powershell -NoProfile -Command "Write-Host '%~1' -ForegroundColor White -NoNewline; Write-Host '%~2' -ForegroundColor Yellow"
exit /b




:: "winws.exe" ^ DONT. INSTALL. AUTOLOADER. FROM. INSTALL SERVICE. FROM SERVICE.BAT. run autoloader.bat yourself, dolbaeb


