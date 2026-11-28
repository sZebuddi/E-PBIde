@echo off
:: [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
::              Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
::              see LICENSE in the project root. Not made or supported by Fantaisie Software.
::              [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
:: [ZC-UserLib] New file - builds the DarkMode user library (PureLibrary).
:: [ZC-Setup] lives in purebasic-devel\DarkModeLib\ so it is part of the source package;
:: [ZC-BuildApp] Set DARKIDE_UNATTENDED=1 (the Build Setup app does) and it never asks or waits:
::              a missing folder / compiler, or a running IDE, stops it with an error instead.
::            SetupDarkIDE.cmd runs it after building the IDE.
::
::   BuildDarkModeLib.cmd  [PureBasic folder]
::
::   1. Copies the newest Module_DarkMode.pbi from the IDE source
::      (..\PureBasicIDE\) into this folder.
::   2. Builds DarkModeLib.pb with the C backend compiler (pbcompilerc.exe /PURELIBRARY),
::      which puts the library into <PureBasic>\PureLibraries\UserLibraries\DarkMode
::   3. The PureBasic folder is remembered in BuildDarkModeLib.path for next time.
::
::   Build it with the same PureBasic that will use it (a PureLibrary only works with
::   the version it was built with). Close the IDE first, or restart its compiler after.

setlocal
set "HERE=%~dp0"
set "PB_HOME="

if not "%~1"=="" (
	set "PB_HOME=%~1"
	goto tidy_home
)

if exist "%HERE%BuildDarkModeLib.path" set /p "PB_HOME=" < "%HERE%BuildDarkModeLib.path"
if not defined PB_HOME goto ask_home
if defined DARKIDE_UNATTENDED goto tidy_home   & rem [ZC-BuildApp] use last time's folder without asking

echo.
echo  PureBasic folder from last time: %PB_HOME%
echo  Press Enter to use it, or type another folder.
set "NEW_HOME="
set /p "NEW_HOME=PureBasic folder: "
if defined NEW_HOME set "PB_HOME=%NEW_HOME%"
goto tidy_home

:ask_home
if defined DARKIDE_UNATTENDED goto no_home   & rem [ZC-BuildApp] nobody to ask
echo.
echo  Which PureBasic installation should get the DarkMode library?
echo  Type or paste the full path, e.g.  C:\Program Files\PureBasic   (just Enter to quit)
echo.
set "PB_HOME="
set /p "PB_HOME=PureBasic folder: "
if not defined PB_HOME goto quit

:tidy_home
set "PB_HOME=%PB_HOME:"=%"
if "%PB_HOME:~-1%"=="\" set "PB_HOME=%PB_HOME:~0,-1%"

if exist "%PB_HOME%\Compilers\pbcompilerc.exe" goto home_ok
echo.
echo  No C backend compiler found at:
echo      %PB_HOME%\Compilers\pbcompilerc.exe
echo  (A PureLibrary can only be made with the C backend, PureBasic 6 or later.)
goto ask_home

:home_ok
> "%HERE%BuildDarkModeLib.path" echo %PB_HOME%
set "PATH=%PB_HOME%\Compilers;%PB_HOME%;%PATH%"

echo.
echo  PureBasic folder : %PB_HOME%
echo  Library folder   : %HERE%
echo.

:: 1. newest module from the IDE source
set "IDE_MODULE=%HERE%..\PureBasicIDE\Module_DarkMode.pbi"   & rem [ZC-Setup] the IDE source next to this folder
if not exist "%IDE_MODULE%" goto check_module
copy /Y "%IDE_MODULE%" "%HERE%Module_DarkMode.pbi" >nul || goto failed
echo  Module_DarkMode.pbi copied from the IDE source.

:check_module
if exist "%HERE%Module_DarkMode.pbi" goto build
echo  ****  Module_DarkMode.pbi is missing from this folder.
goto failed

:build

:: [ZC-LibReplace] An existing library is NOT overwritten by the compiler (the new one silently
:: isn't written), so the old one is moved out of the way first, kept here as DarkMode.previous,
:: and put back if the build fails. Afterwards a new library must really be there.
set "LIBFILE=%PB_HOME%\PureLibraries\UserLibraries\DarkMode"

:check_running
set "RUNNING="
tasklist /FI "IMAGENAME eq PureBasic.exe" 2>nul | find /I "PureBasic.exe" >nul && set "RUNNING=1"
if not defined RUNNING goto not_running
echo  The PureBasic IDE is still running - it keeps the library in use.
if defined DARKIDE_UNATTENDED goto failed   & rem [ZC-BuildApp] nobody to press a key: stop
echo  Close the IDE, then press a key.  (Ctrl+C to stop.)
pause >nul
goto check_running

:not_running
if exist "%HERE%DarkMode.previous" del "%HERE%DarkMode.previous"
if not exist "%LIBFILE%" goto build_now
move /Y "%LIBFILE%" "%HERE%DarkMode.previous" >nul || goto locked
echo  Old library moved aside (kept as DarkModeLib\DarkMode.previous until the new one is built).

:build_now
:: [ZC-LibReplace] end

:: 2. build
echo.
echo ==== Building the DarkMode library =======================================
pushd "%HERE%"
"%PB_HOME%\Compilers\pbcompilerc.exe" "DarkModeLib.pb" /PURELIBRARY /OUTPUT "DarkMode"
set "RESULT=%ERRORLEVEL%"
popd
if not "%RESULT%"=="0" goto restore
if not exist "%LIBFILE%" goto restore   & rem [ZC-LibReplace] the compiler said OK, but is the library really there?
if exist "%HERE%DarkMode.previous" del "%HERE%DarkMode.previous"   & rem [ZC-LibReplace]

echo.
echo  Done. Library: %PB_HOME%\PureLibraries\UserLibraries\DarkMode
echo  Restart the IDE (or Compiler ^> Restart Compiler), then try DarkModeLibTest.pb.
echo.
if not defined DARKIDE_NOPAUSE pause   & rem [ZC-Setup]
exit /b 0

:: [ZC-LibReplace] build failed: put the old library back
:restore
if exist "%LIBFILE%" goto failed
if not exist "%HERE%DarkMode.previous" goto failed
move /Y "%HERE%DarkMode.previous" "%LIBFILE%" >nul && echo  The old library has been put back.
goto failed

:locked
echo.
echo  ****  The old library can't be moved - something still has it open:
echo  ****  %LIBFILE%
echo  ****  Close the IDE and any running PureBasic programs, then try again.
goto failed

:failed
echo.
echo  ****  BUILD FAILED - see the messages above.
echo.
if not defined DARKIDE_NOPAUSE pause   & rem [ZC-Setup]
exit /b 1

::  [ZC-BuildApp] unattended and no usable PureBasic folder: stop instead of asking
:no_home
echo.
echo  ****  BUILD STOPPED: no usable PureBasic folder was given (Compilers\pbcompilerc.exe not found).
echo.
exit /b 2

:quit
exit /b 0
