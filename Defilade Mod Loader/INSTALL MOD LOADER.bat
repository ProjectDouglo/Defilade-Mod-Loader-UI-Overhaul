@echo off
setlocal
cd /d "%~dp0"
title Defilade Mod Loader - install

set "DLLNAME=libgodotsteam.windows.template_release.x86_64.dll"
set "HOOK=modloader\modhook.dll"

rem This folder sits in the game folder, or its files were put straight into it, or it is
rem anywhere else and Steam knows where the game is.
set "GAME="
if exist "Defilade.exe" set "GAME=%CD%"
if not defined GAME if exist "..\Defilade.exe" for %%I in ("..") do set "GAME=%%~fI"
if not defined GAME for /f "usebackq delims=" %%I in (`powershell -NoProfile -ExecutionPolicy Bypass -Command ". '.\modloader\find_game.ps1'; Find-DefiladeFolder"`) do set "GAME=%%I"
if not defined GAME (
  echo Couldn't find Defilade through Steam. Put the whole "Defilade Mod Loader" folder in Defilade's game folder, the one
  echo with Defilade.exe in it, then run this again.
  echo In Steam: right-click Defilade, Manage, Browse local files.
  goto :fail
)
set "DLL=%GAME%\%DLLNAME%"
set "ORIG=%GAME%\libgodotsteam.original.dll"

"%SystemRoot%\System32\tasklist.exe" /fi "imagename eq Defilade.exe" 2>nul | "%SystemRoot%\System32\find.exe" /i "Defilade.exe" >nul
if not errorlevel 1 (
  echo Defilade is running. Close the game, then run this again.
  goto :fail
)
if not exist "%HOOK%" (
  echo The modloader folder is missing. Copy the whole folder from the download again.
  goto :fail
)
if not exist "%DLL%" (
  echo This doesn't look like a Defilade game folder: %DLLNAME% is missing.
  goto :fail
)

rem Keep the game's own Steam DLL, unless a mod loader (this or an older one) is already in its place.
"%SystemRoot%\System32\findstr.exe" /m /c:"hook loaded" "%DLL%" >nul 2>&1
if errorlevel 1 (
  copy /y "%DLL%" "%ORIG%" >nul || goto :copyfail
)
set "BAD="
if not exist "%ORIG%" set "BAD=1"
if exist "%ORIG%" "%SystemRoot%\System32\findstr.exe" /m /c:"hook loaded" "%ORIG%" >nul 2>&1 && set "BAD=1"
if defined BAD (
  echo The game's own Steam file is missing. In Steam, right-click Defilade, Properties,
  echo Installed Files, Verify integrity of game files. Then run this again.
  goto :fail
)

rem The mods, leaving anything newer that the mod loader has downloaded since.
if /i not "%GAME%"=="%CD%" (
  "%SystemRoot%\System32\robocopy.exe" "mods" "%GAME%\mods" /E /XO /R:2 /W:1 >nul
  if errorlevel 8 goto :copyfail
)
copy /y "%HOOK%" "%DLL%" >nul || goto :copyfail

echo.
echo  The mod loader is installed, with its mods, in:
echo  %GAME%
echo.
echo  Start Defilade as usual, open MODS on the main menu and switch on the mods you want.
echo  Mods update by themselves from GitHub when the game starts. UPDATES in there switches that off.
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
