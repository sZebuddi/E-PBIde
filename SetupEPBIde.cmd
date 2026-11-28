@echo off
:: [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
::              Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
::              see LICENSE in the project root. Not made or supported by Fantaisie Software.
::              [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
:: [ZC-Setup] New file - not part of the official PureBasic source.
setlocal EnableExtensions

:: ************************************************************************
:: *  SetupEPBIde.cmd   -  ONE command to set everything up:               *
:: [ZC-Rename] 22/11/2026: renamed from SetupDarkIDE.cmd (E-PBIde); the Builder app runs BuildDarkIDE.cmd itself
:: *    1. builds and installs the dark-mode IDE and debugger              *
:: *       (BuildDarkIDE.cmd), with the dark module for                    *
:: *       Compiler Options > "Dark mode application"                       *
:: *    2. builds and installs the DarkMode user library                    *
:: *       (DarkModeLib\BuildDarkModeLib.cmd), so programs can just call    *
:: *       DarkModeEnable()                                                 *
:: ************************************************************************
::
::  Run it by double-clicking, or from a command prompt:
::      SetupEPBIde.cmd                     asks for the PureBasic folder
::      SetupEPBIde.cmd D:\PureBasic        uses the folder you give
::      SetupEPBIde.cmd D:\PureBasic C      [ZC-Backend] ...and builds the IDE with the C backend
::                                           (ASM = the ASM backend; asked if left out)
::  The DarkMode library is always built with the C backend (PureBasic requires that).
:: [ZC-BuildApp] Set DARKIDE_UNATTENDED=1 (the Build Setup app does) and it never asks or waits:
::              a missing folder / compiler, or a running IDE, stops it with an error instead.
::
::  Use a SEPARATE copy of PureBasic 6 (or later) for this, not your everyday
::  install: its IDE gets replaced (the old one is kept as PureBasic_original.exe).
::  The C backend compiler (Compilers\pbcompilerc.exe) is needed for the library.
::
::  Afterwards: start PureBasic.exe in that folder and switch dark mode on in
::  Preferences > General > "Enable Dark Mode appearance" (then restart the IDE).
::
:: ************************************************************************

set "SRC=%~dp0"
set "PB_HOME="

if not "%~1"=="" (
	set "PB_HOME=%~1"
	goto tidy_home
)

:ask_home
if defined DARKIDE_UNATTENDED goto no_home   & rem [ZC-BuildApp] nobody to ask
echo.
echo  ===  Dark PureBasic IDE - setup  ===
echo.
echo  Which PureBasic installation should get the dark IDE, debugger and library?
echo  (Use a separate copy of PureBasic 6 for this, not your main one.)
echo.
echo  Type or paste the full path, e.g.  D:\PB_Dev   (just Enter to quit)
echo.
set "PB_HOME="
set /p "PB_HOME=PureBasic folder: "
if not defined PB_HOME goto quit

:tidy_home
set "PB_HOME=%PB_HOME:"=%"
if "%PB_HOME:~-1%"=="\" set "PB_HOME=%PB_HOME:~0,-1%"

if exist "%PB_HOME%\Compilers\pbcompiler.exe" goto has_compiler
echo.
echo  No PureBasic compiler found at  %PB_HOME%\Compilers\pbcompiler.exe
goto ask_home

:has_compiler
if exist "%PB_HOME%\Compilers\pbcompilerc.exe" goto has_ccompiler
echo.
echo  No C backend compiler found at  %PB_HOME%\Compilers\pbcompilerc.exe
echo  - it is needed for the DarkMode library, PureBasic 6 or later.
goto ask_home

:has_ccompiler

:: [ZC-Backend] ASM or C backend for the IDE and debugger (asked once, passed on)
set "BACKEND=%~2"
if /I "%BACKEND%"=="ASM" goto backend_done
if /I "%BACKEND%"=="C"   goto backend_done

:ask_backend
if defined DARKIDE_UNATTENDED set "BACKEND=ASM"   & rem [ZC-BuildApp] not given: the ASM backend
if defined DARKIDE_UNATTENDED goto backend_done
echo.
echo  Build the IDE and debugger with which compiler?
echo     1 = ASM backend  - pbcompiler.exe  (quicker to build)
echo     2 = C backend    - pbcompilerc.exe (uses gcc, slower to build)
echo  (the DarkMode library always uses the C backend)
echo.
set "BACKEND_CHOICE="
set /p "BACKEND_CHOICE=Choose 1 or 2, Enter for 1: "
set "BACKEND="
if "%BACKEND_CHOICE%"==""  set "BACKEND=ASM"
if "%BACKEND_CHOICE%"=="1" set "BACKEND=ASM"
if "%BACKEND_CHOICE%"=="2" set "BACKEND=C"
if not defined BACKEND goto ask_backend

:backend_done

:: the two build scripts run without stopping for a key press
set "DARKIDE_NOPAUSE=1"

:: [ZC-Merge] 2026-11-20 - the old Step 0 (dialogs\*.xml turned into Build\*.pb by DialogCompiler.exe)
:: was removed: the official IDE now uses the Dialog library, which reads the .xml files when a
:: dialog opens, so a change to an .xml file always reaches the IDE (no DialogManager any more).

echo.
echo ########################################################################
echo #  Step 1 of 2:  the dark IDE and debugger                             #
echo ########################################################################
call "%SRC%BuildDarkIDE.cmd" "%PB_HOME%" %BACKEND%   & rem [ZC-Backend]
if errorlevel 1 goto failed_ide

echo.
echo ########################################################################
echo #  Step 2 of 2:  the DarkMode user library                             #
echo ########################################################################
call "%SRC%DarkModeLib\BuildDarkModeLib.cmd" "%PB_HOME%"
if errorlevel 1 goto failed_lib

echo.
echo ########################################################################
echo  All done.
echo.
echo    IDE + debugger : %PB_HOME%\PureBasic.exe   (built with the %BACKEND% backend)
echo    Dark module    : %PB_HOME%\DarkMode\Module_DarkMode.pbi
echo    User library   : %PB_HOME%\PureLibraries\UserLibraries\DarkMode
echo.
echo  Next:
echo    1. Start %PB_HOME%\PureBasic.exe
echo    2. Preferences ^> General ^> "Enable Dark Mode appearance", restart the IDE
echo    3. Your own programs: DarkModeEnable() at the top (user library), or tick
echo       Compiler Options ^> "Dark mode application" (nothing in the source)
echo    4. Try DarkModeLib\DarkModeLibTest.pb
echo ########################################################################
echo.
endlocal
if not defined DARKIDE_UNATTENDED pause   & rem [ZC-BuildApp]
exit /b 0

:: [ZC-Dialogs] added - a dialog couldn't be converted, so the IDE isn't built with a stale window
:failed_dialogs
popd
:failed_dialogs_nopop
echo.
echo  ****  SETUP STOPPED: the dialogs couldn't be made (see above). Nothing was built or installed.
echo.
endlocal
if not defined DARKIDE_UNATTENDED pause   & rem [ZC-BuildApp]
exit /b 1

:failed_ide
echo.
echo  ****  SETUP STOPPED: the IDE build failed (see above). The library was not built.
echo.
endlocal
if not defined DARKIDE_UNATTENDED pause   & rem [ZC-BuildApp]
exit /b 1

:failed_lib
echo.
echo  ****  SETUP STOPPED: the IDE is installed, but the DarkMode library build failed (see above).
echo.
endlocal
if not defined DARKIDE_UNATTENDED pause   & rem [ZC-BuildApp]
exit /b 1

:: [ZC-BuildApp] unattended and no usable PureBasic folder: stop instead of asking
:no_home
echo.
echo  ****  SETUP STOPPED: no usable PureBasic folder was given (it needs Compilers\pbcompiler.exe and pbcompilerc.exe).
echo.
endlocal
exit /b 2

:quit
endlocal
exit /b 0
