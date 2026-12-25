@echo off
chcp 65001 >nul
cd /d "%~dp0"
"%ProgramFiles%\nodejs\node.exe" "src\desktop.js" --router luna --mode balanced --project "%USERPROFILE%\Documents\Codex" %1
if errorlevel 1 (
    if /i not "%~1"=="--check" pause
    exit /b 1
)
