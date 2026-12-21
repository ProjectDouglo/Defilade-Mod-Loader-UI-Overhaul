@echo off
setlocal
cd /d "%~dp0"
title Defilade Mod Loader - install

set "DLL=libgodotsteam.windows.template_release.x86_64.dll"
set "ORIG=libgodotsteam.original.dll"
set "HOOK=modloader\modhook.dll"

if not exist "Defilade.exe" (
  echo These files need to be in Defilade's game folder, next to Defilade.exe.
  echo In Steam: right-click Defilade, Manage, Browse local files. Drag them in there.
  goto :fail
)
tasklist /fi "imagename eq Defilade.exe" 2>nul | find /i "Defilade.exe" >nul
if not errorlevel 1 (
  echo Defilade is running. Close the game, then run this again.
  goto :fail
)
if not exist "%HOOK%" (
  echo The modloader folder is missing. Copy every file from the download into the game folder.
  goto :fail
)
if not exist "%DLL%" (
  echo This doesn't look like a Defilade game folder: %DLL% is missing.
  goto :fail
)

rem Keep the game's own Steam DLL, unless a mod loader (this or an older one) is already in its place.
findstr /m /c:"hook loaded" "%DLL%" >nul 2>&1
if errorlevel 1 (
  copy /y "%DLL%" "%ORIG%" >nul || goto :copyfail
)
set "BAD="
if not exist "%ORIG%" set "BAD=1"
if exist "%ORIG%" findstr /m /c:"hook loaded" "%ORIG%" >nul 2>&1 && set "BAD=1"
if defined BAD (
  echo The game's own Steam file is missing. In Steam, right-click Defilade, Properties,
  echo Installed Files, Verify integrity of game files. Then run this again.
  goto :fail
)
copy /y "%HOOK%" "%DLL%" >nul || goto :copyfail
if not exist "mods" mkdir "mods"

echo.
echo  The mod loader is installed.
echo.
echo  Start Defilade as usual. MODS is on the main menu and in the Esc menu.
echo  To add a mod, put its .zip in the "mods" folder and start the game,
echo  then switch it on in MODS.
echo.
echo  After a game update, run this file again if MODS has gone.
echo.
pause
exit /b 0

:copyfail
echo Couldn't copy the files. Close Defilade and try again.
:fail
echo.
pause
exit /b 1
