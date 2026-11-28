@echo off
:: --------------------------------------------------------------------------------------------
:: [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
::              Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
::              see LICENSE in the project root. Not made or supported by Fantaisie Software.
::              [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
:: [ZC-ReleasePkg] New file - not part of the official PureBasic source.
:: Last updated:	2026-11-04 17:20 UK  ([ZC-ReleasePkg] the guide is dated too)
:: --------------------------------------------------------------------------------------------
:: ************************************************************************
:: *  MakeReleasePackage.cmd  -  the whole release in one zip             *
:: ************************************************************************
::
::  1. runs MakeInstallZip.cmd (the built files in their PureBasic folders)
::  2. runs MakeReleasePackage.ps1, which makes, dated by when PureBasic.exe was built:
::       Build\Package\E-PureBasicIDE-DD-MM-YYYY-SourceCode.zip
::       Build\Package\E-PBIde-YYYY-MM-DD-Guide.pdf
::       Build\Package\E-PBIde-YYYY-MM-DD-PreCompiled-Binaries.zip
::       Build\Package-YYYY-MM-DD.zip            (the three above in one zip)
::
::  Run it by double-clicking (it uses the folder in BuildDarkIDE.path), or:
::      MakeReleasePackage.cmd "D:\PureBasic"
::  The Build Setup app runs it with DARKIDE_UNATTENDED=1 (never asks or waits).
:: ************************************************************************

setlocal EnableExtensions

set "SRC=%~dp0"
set "PB_HOME="

if not "%~1"=="" (
	set "PB_HOME=%~1"
) else (
	if exist "%SRC%BuildDarkIDE.path" set /p PB_HOME=<"%SRC%BuildDarkIDE.path"
)

if not defined PB_HOME goto no_home
set "PB_HOME=%PB_HOME:"=%"
if "%PB_HOME:~-1%"=="\" set "PB_HOME=%PB_HOME:~0,-1%"
if "%PB_HOME%"=="" goto no_home

:: ---- 1. the install zip (no pause in it - this script pauses at the end) --

set "DARKIDE_NOPAUSE=1"
call "%SRC%MakeInstallZip.cmd" "%PB_HOME%" || goto failed

:: ---- 2. the source zip, the guide, the binaries and the package zip ------

echo.
echo ==== Making the release package =============================================
echo  PureBasic folder : %PB_HOME%

powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC%MakeReleasePackage.ps1" -Src "%SRC:~0,-1%" -PbHome "%PB_HOME%" || goto failed

goto quit

:: ---- endings --------------------------------------------------------------

:no_home
echo  ****  No PureBasic folder: give it as the first parameter, or build once first
echo  ****  (BuildDarkIDE.cmd remembers it in BuildDarkIDE.path).
goto failed_end

:failed
echo.
echo  ****  MAKING THE RELEASE PACKAGE FAILED - see the messages above.

:failed_end
set "DARKIDE_NOPAUSE="
if not defined DARKIDE_UNATTENDED pause
endlocal
exit /b 1

:quit
set "DARKIDE_NOPAUSE="
if not defined DARKIDE_UNATTENDED pause
endlocal
exit /b 0
