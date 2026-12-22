@echo off
setlocal
cd /d "%~dp0"
title Defilade Mod Loader - uninstall

set "GAME=%CD%"
if not exist "Defilade.exe" if exist "..\Defilade.exe" for %%I in ("..") do set "GAME=%%~fI"
if not exist "%GAME%\Defilade.exe" for /f "usebackq delims=" %%I in (`powershell -NoProfile -ExecutionPolicy Bypass -Command ". '.\modloader\find_game.ps1'; Find-DefiladeFolder"`) do set "GAME=%%I"
set "DLL=%GAME%\libgodotsteam.windows.template_release.x86_64.dll"
set "ORIG=%GAME%\libgodotsteam.original.dll"

"%SystemRoot%\System32\tasklist.exe" /fi "imagename eq Defilade.exe" 2>nul | "%SystemRoot%\System32\find.exe" /i "Defilade.exe" >nul
if not errorlevel 1 (
  echo Defilade is running. Close the game, then run this again.
  goto :end
)
if not exist "%ORIG%" (
  echo The mod loader isn't installed here, so there is nothing to undo.
  goto :end
)
copy /y "%ORIG%" "%DLL%" >nul || (echo Couldn't put the game's file back. Close Defilade and try again. & goto :end)
del "%ORIG%"
echo.
echo  The mod loader is removed and the game is back to normal.
echo  Your "mods" folder was left as it is; delete it if you don't want it.
echo  (Steam's "Verify integrity of game files" also puts the game back to normal.)
:end
echo.
pause
