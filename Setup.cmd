@echo off
:: [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
::              Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
::              see LICENSE in the project root. Not made or supported by Fantaisie Software.
::              [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
:: [ZC-BuildApp] New file - not part of the official PureBasic source. Added by Zeb & Claude.
:: Last updated: 2026-11-04 18:40 UK  [ZC-NoQuiet] /QUIET taken off
setlocal EnableExtensions

:: ************************************************************************
:: *  Setup.cmd  -  double-click this to build the dark IDE the easy way.   *
:: *  It compiles the Build Setup app (ZC_BuildSetup.pb) with your         *
:: *  PureBasic and starts it; the app does the rest from one window.       *
:: *  (SetupEPBIde.cmd still works too, in the console.)                   *
:: ************************************************************************

set "SRC=%~dp0"
set "PB_HOME="

:: 1. a PureBasic to compile the app with: the one the build used last, then the usual places
if exist "%SRC%BuildDarkIDE.path" set /p "PB_HOME=" < "%SRC%BuildDarkIDE.path"
if defined PB_HOME if exist "%PB_HOME%\Compilers\pbcompiler.exe" goto found
if exist "%ProgramFiles%\PureBasic\Compilers\pbcompiler.exe" set "PB_HOME=%ProgramFiles%\PureBasic"
if exist "%PB_HOME%\Compilers\pbcompiler.exe" goto found

:ask
echo.
echo  Where is PureBasic installed (any PureBasic 6 - it is only used to compile the setup app)?
echo  Type or paste the folder, e.g.  C:\Program Files\PureBasic   (just Enter to quit)
echo.
set "PB_HOME="
set /p "PB_HOME=PureBasic folder: "
if not defined PB_HOME exit /b 0
set "PB_HOME=%PB_HOME:"=%"
if "%PB_HOME:~-1%"=="\" set "PB_HOME=%PB_HOME:~0,-1%"
if exist "%PB_HOME%\Compilers\pbcompiler.exe" goto found
echo  No compiler at  %PB_HOME%\Compilers\pbcompiler.exe
goto ask

:found
:: 2. compile the app (threadsafe, the build runs in a thread) into Build\
if not exist "%SRC%Build\" mkdir "%SRC%Build"
echo  Compiling the Build Setup app with %PB_HOME% ...
:: [ZC-NoQuiet] /QUIET taken off (Zeb: the compiler output is shown, and the Build Setup app counts its lines)
:: [ZC-BuilderIcon] /ICON added - the command-line compiler ignores the IDE options at the end of the .pb (UseIcon etc.), so the icon is given here
"%PB_HOME%\Compilers\pbcompiler.exe" "%SRC%ZC_BuildSetup.pb" /THREAD /DPIAWARE /XP /ICON "%SRC%PureBasicIDE\data\E-PBIde-Builder.ico" /EXE "%SRC%Build\ZC_BuildSetup.exe"
if errorlevel 1 goto failed
if not exist "%SRC%Build\ZC_BuildSetup.exe" goto failed

:: 3. start it with the source folder - without its last backslash, which would hide the closing quote.
::    The PureBasic folder to build INTO is picked in the app (not this one: it may be your everyday install).
start "" "%SRC%Build\ZC_BuildSetup.exe" "%SRC:~0,-1%"
exit /b 0

:failed
echo.
echo  ****  The Build Setup app could not be compiled (see above).
echo  ****  SetupEPBIde.cmd does the same build in the console.
pause
exit /b 1
