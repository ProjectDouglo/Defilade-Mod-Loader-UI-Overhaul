@echo off
setlocal
cd /d "%~dp0"
title Defilade Mod Loader - uninstall

set "DLL=libgodotsteam.windows.template_release.x86_64.dll"
set "ORIG=libgodotsteam.original.dll"

tasklist /fi "imagename eq Defilade.exe" 2>nul | find /i "Defilade.exe" >nul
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
