@echo off
setlocal
cd /d "%~dp0.."
if not exist "%~1" exit /b 2
if not exist export mkdir export
"%~1" --headless --import || exit /b 1
"%~1" --headless -s tests/check.gd || exit /b 1
"%~1" --headless -s tests/scene.gd || exit /b 1
"%~1" --headless --export-release "Windows Desktop" export/GearHunt.exe || exit /b 1
copy /y tools\Surface.cmd export\Surface.cmd || exit /b 1
copy /y README.md export\Liesmich.txt || exit /b 1
