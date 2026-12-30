@echo off
title HeroBuddy for Windows - Launcher
setlocal

set "DIR=%~dp0"
set "EXE=%DIR%HeroBuddy.exe"
set "SRC=%DIR%HeroBuddyWin.cs"

if exist "%EXE%" (
    echo Launching HeroBuddy...
    start "" "%EXE%"
    exit /b 0
)

echo ==================================================
echo   HeroBuddy - Avengers + Doctor Doom (Windows)
echo ==================================================
echo Compiling native Windows app (one-time, ~2 sec)...

set "CSC=%SystemRoot%\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if not exist "%CSC%" set "CSC=%SystemRoot%\Microsoft.NET\Framework\v4.0.30319\csc.exe"

if not exist "%CSC%" (
    echo ERROR: .NET Framework 4.x compiler not found.
    pause
    exit /b 1
)

"%CSC%" /nologo /optimize+ /target:winexe /out:"%EXE%" ^
    /reference:System.dll ^
    /reference:System.Core.dll ^
    /reference:System.Drawing.dll ^
    /reference:System.Windows.Forms.dll ^
    "%SRC%"

if errorlevel 1 (
    echo Build failed! Please check the error above.
    pause
    exit /b 1
)

echo Built HeroBuddy.exe! Launching now...
echo Look for the HeroBuddy icon in your Windows System Tray (bottom-right)!
start "" "%EXE%"
exit /b 0
