@echo off
:: [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
::              Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
::              see LICENSE in the project root. Not made or supported by Fantaisie Software.
::              [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
:: [ZC-DarkMode] New file - not part of the official PureBasic source.
:: Last updated: 2026-12-03 14:30 UK  [ZC-Release124] + the Advanced C Options guide into Help  (2026-11-13 [ZC-DbgOnly] DARKIDE_DEBUGGER_ONLY=1 builds and installs only the debugger  (09/11 [ZC-Features] %DARKIDE_FEATURES% on the IDE compile line))
setlocal EnableExtensions

:: ************************************************************************
:: *  BuildDarkIDE.cmd  -  build the dark-mode IDE and debugger,          *
:: *  then swap them into your PureBasic folder (PB_HOME)                 *
:: ************************************************************************
::
::  Put this file in the purebasic-devel folder (next to BuildEnv.cmd).
::
::  Run it by double-clicking, or from a command prompt:
::      BuildDarkIDE.cmd                     asks for the PureBasic folder
::      BuildDarkIDE.cmd D:\PureBasic        uses the folder you give, no question
::      BuildDarkIDE.cmd D:\PureBasic C      [ZC-Backend] ...and builds with the C backend
::                                           (ASM = the ASM backend; asked if left out)
::
:: [ZC-BuildApp] Set DARKIDE_UNATTENDED=1 (the Build Setup app does) and it never asks or waits:
::              a missing folder / compiler, or a running IDE, stops it with an error instead.
:: [ZC-BuildApp] Set ZC_NODLL=1 to leave the Rust search DLL out (an old copy in PB_HOME is removed).
:: [ZC-DbgOnly]   Set DARKIDE_DEBUGGER_ONLY=1 to build and install only the debugger (the IDE is left as it is).
::
::  PB_HOME is the separate PureBasic install used for IDE development
::  (see BUILD.md) - NOT your everyday install, because its IDE gets replaced.
::
::  What it does:
::    1. Builds the IDE      ->  Build\DarkIDE\PureBasic.exe
::    2. Builds the debugger ->  Build\DarkIDE\PBDebugger.exe
::    3. Only if BOTH built OK, in PB_HOME it renames the existing files:
::           PureBasic.exe            -> PureBasic_original.exe   (first run only)
::           Compilers\PBDebugger.exe -> PBDebugger_original.exe  (first run only)
::       and on later runs to  ..._previous.exe  instead, so the real
::       original is never lost and the last build is one rename away.
::    4. Copies the new IDE and debugger into PB_HOME
::       (and ZCSearch.dll, the Rust project search [ZC-RustSearch]).
::
::  Dark mode itself is switched on/off in the IDE:
::      Preferences > General > "Enable Dark Mode appearance"
::  (the debugger follows the same setting).
::
::  To go back to the original:  delete PureBasic.exe and rename
::  PureBasic_original.exe back to PureBasic.exe (same for PBDebugger).
::
:: ************************************************************************

:: ---- Ask for the PureBasic folder (PB_HOME) ---------------------------

set "SRC=%~dp0"
set "OUT=%SRC%Build\DarkIDE"
set "PB_HOME="

if not "%~1"=="" (
	set "PB_HOME=%~1"
	goto tidy_home
)

:ask_home
if defined DARKIDE_UNATTENDED goto no_home   & rem [ZC-BuildApp] nobody to ask
echo.
echo  Which PureBasic installation should get the new IDE and debugger?
echo  (Use a separate copy of PureBasic for IDE development, not your main one.)
echo.
echo  Type or paste the full path, e.g.  D:\PB_Dev   (just Enter to quit)
echo.
set "PB_HOME="
set /p "PB_HOME=PureBasic folder: "
if not defined PB_HOME goto quit

:tidy_home
:: remove any quotes and a trailing backslash
set "PB_HOME=%PB_HOME:"=%"
if "%PB_HOME:~-1%"=="\" set "PB_HOME=%PB_HOME:~0,-1%"

if exist "%PB_HOME%\Compilers\pbcompiler.exe" goto home_ok

echo.
echo  No PureBasic compiler found at:
echo      %PB_HOME%\Compilers\pbcompiler.exe
echo  Check the folder and try again.
goto ask_home

:home_ok
set "PATH=%PB_HOME%\Compilers;%PB_HOME%;%PATH%"
:: [ZC-Build] tools\makeversion.pb reads the compiler version from %PUREBASIC_HOME%; without it the
:: version string came back empty ("The compiler version string has changed ... Exiting") and the
:: IDE was built without its version info and source-file icon
set "PUREBASIC_HOME=%PB_HOME%"

:: [ZC-Backend] which compiler builds the IDE and debugger: the ASM backend (pbcompiler.exe)
:: or the C backend (pbcompilerc.exe). Second parameter ASM or C, otherwise asked.
:: (the small build tools - themes, version info - always use pbcompiler)
set "BACKEND=%~2"
if /I "%BACKEND%"=="ASM" goto backend_asm
if /I "%BACKEND%"=="C"   goto backend_c

:ask_backend
if defined DARKIDE_UNATTENDED goto backend_asm   & rem [ZC-BuildApp] not given: the ASM backend
echo.
echo  Build the IDE and debugger with which compiler?
echo     1 = ASM backend  - pbcompiler.exe  (quicker to build)
echo     2 = C backend    - pbcompilerc.exe (uses gcc, slower to build, faster IDE)   & rem [ZC-SpeedBuild] optimised
echo.
set "BACKEND_CHOICE="
set /p "BACKEND_CHOICE=Choose 1 or 2, Enter for 1: "
if "%BACKEND_CHOICE%"=="2" goto backend_c
if "%BACKEND_CHOICE%"==""  goto backend_asm
if "%BACKEND_CHOICE%"=="1" goto backend_asm
goto ask_backend

:backend_c
if exist "%PB_HOME%\Compilers\pbcompilerc.exe" goto backend_c_ok
echo.
echo  No C backend compiler at  %PB_HOME%\Compilers\pbcompilerc.exe
if defined DARKIDE_UNATTENDED goto failed   & rem [ZC-BuildApp] C was asked for: don't quietly use ASM
goto ask_backend

:backend_c_ok
set "IDE_COMPILER=pbcompilerc"
set "BACKEND=C"
set "IDE_OPT=/OPTIMIZER"   & rem [ZC-SpeedBuild] the C backend optimises the code (gcc -O2): a faster IDE
goto backend_done

:backend_asm
set "IDE_COMPILER=pbcompiler"
set "BACKEND=ASM"
set "IDE_OPT="   & rem [ZC-SpeedBuild] the optimizer is for the C backend only

:backend_done
:: [ZC-Backend] end

echo.
echo  PureBasic folder : %PB_HOME%
echo  Source folder    : %SRC%
echo  Build output     : %OUT%
echo  IDE compiler     : %BACKEND% backend - %IDE_COMPILER%.exe %IDE_OPT%   & rem [ZC-Backend] [ZC-SpeedBuild] shows /OPTIMIZER too
echo.
"%PB_HOME%\Compilers\%IDE_COMPILER%.exe" /VERSION   & rem [ZC-Backend] the compiler that builds the IDE
echo.

:: ---- The IDE and debugger must not be running --------------------------

:check_running
set "RUNNING="
tasklist /FI "IMAGENAME eq PureBasic.exe"  2>nul | find /I "PureBasic.exe"  >nul && set "RUNNING=1"
tasklist /FI "IMAGENAME eq PBDebugger.exe" 2>nul | find /I "PBDebugger.exe" >nul && set "RUNNING=1"
if not defined RUNNING goto not_running

echo  The PureBasic IDE and/or PBDebugger is still running.
if defined DARKIDE_UNATTENDED goto failed   & rem [ZC-BuildApp] nobody to press a key: stop
echo  Close your programs, their debugger and the IDE, then press a key.
echo  (Ctrl+C to stop.)
pause >nul
goto check_running

:not_running

if not exist "%OUT%" mkdir "%OUT%"
if exist "%OUT%\PureBasic.exe"  del "%OUT%\PureBasic.exe"
if exist "%OUT%\PBDebugger.exe" del "%OUT%\PBDebugger.exe"

:: [ZC-DbgOnly] the debugger alone: straight to step 2
if defined DARKIDE_DEBUGGER_ONLY goto build_debugger

:: ************************************************************************
:: *  1. IDE  (same steps as PureBasicIDE\MakeWindows.cmd)                *
:: ************************************************************************

echo ==== Building the IDE ====================================================
cd /d "%SRC%PureBasicIDE" || goto failed

:: [ZC-Merge] 2026-11-20 - the official build layout (commit d6bf109): the generated files go to
:: Build\<processor> (Build\x64 ...), as #BuildDirectory in CompilerFlags.pb, and there is no dialog
:: step any more - the dialogs\*.xml are read by the Dialog library when a dialog opens.
set "BUILD=Build\x86"
pbcompiler /VERSION | findstr /C:" - x64)" 1>nul && set "BUILD=Build\x64"
pbcompiler /VERSION | findstr /C:" - arm64)" 1>nul && set "BUILD=Build\arm64"

if exist %BUILD%\ rmdir /Q /S %BUILD%
mkdir %BUILD%
type NUL > %BUILD%\dummy

:: themes
:: [ZC-NoQuiet] /QUIET taken off (Zeb: the compiler output is shown, and the Build Setup app counts its lines)
pbcompiler /CONSOLE tools\maketheme.pb /EXE %BUILD%\maketheme.exe || goto failed
%BUILD%\maketheme.exe %BUILD%\DefaultTheme.zip data\DefaultTheme
%BUILD%\maketheme.exe "%PB_HOME%\Themes\SilkTheme.zip" data\SilkTheme

:: build info and version resource
:: [ZC-NoQuiet] /QUIET taken off (Zeb: the compiler output is shown, and the Build Setup app counts its lines)
pbcompiler /CONSOLE tools\makebuildinfo.pb /EXE %BUILD%\makebuildinfo.exe || goto failed
%BUILD%\makebuildinfo.exe %BUILD%
:: [ZC-NoQuiet] /QUIET taken off (Zeb: the compiler output is shown, and the Build Setup app counts its lines)
pbcompiler /CONSOLE tools\makeversion.pb /EXE %BUILD%\makeversion.exe     || goto failed
%BUILD%\makeversion.exe ide %BUILD%\VersionInfo.rc data\PBSourceFile.ico
if not exist %BUILD%\VersionInfo.rc goto failed

:: the IDE itself
:: [ZC-Backend] %IDE_COMPILER% = pbcompiler (ASM backend) or pbcompilerc (C backend)
:: [ZC-SpeedBuild] %IDE_OPT% = /OPTIMIZER with the C backend
:: [ZC-Features] %DARKIDE_FEATURES% = the extras left out, set by the Build Setup app ("/CONSTANT ZC_Translate=0 ...");
:: empty: everything is built in. ZC_Features.pb in PureBasicIDE says what each one is.
if defined DARKIDE_FEATURES echo  Extras left out  : %DARKIDE_FEATURES%
%IDE_COMPILER% PureBasic.pb %IDE_OPT% %DARKIDE_FEATURES% /EXE "%OUT%\PureBasic.exe" /THREAD /UNICODE /XP /USER /DPIAWARE /ICON data\PBLogoBig.ico /RESOURCE %BUILD%\VersionInfo.rc || goto failed
if not exist "%OUT%\PureBasic.exe" goto failed

:: ************************************************************************
:: *  2. Debugger  (same flags as PureBasicDebugger\Makefile)             *
:: ************************************************************************

:build_debugger
echo.
echo ==== Building the debugger ===============================================
cd /d "%SRC%PureBasicDebugger" || goto failed

:: [ZC-Backend] same compiler as the IDE
%IDE_COMPILER% StandaloneDebugger.pb %IDE_OPT% /EXE "%OUT%\PBDebugger.exe" /DPIAWARE /XP /USER /ICON ..\PureBasicIDE\data\PBLogoSmall.ico /UNICODE || goto failed
if not exist "%OUT%\PBDebugger.exe" goto failed

:: [ZC-DbgOnly] the debugger alone: keep the old one, copy the new one in, done (the IDE and the rest are left as they are)
if not defined DARKIDE_DEBUGGER_ONLY goto install_both
echo.
echo ==== Installing into %PB_HOME% ^(the debugger only^) ======================
call :backup "%PB_HOME%\Compilers" PBDebugger     || goto failed
copy /Y "%OUT%\PBDebugger.exe" "%PB_HOME%\Compilers\PBDebugger.exe" >nul || goto copy_failed
echo.
echo  Done.
echo    New debugger : %PB_HOME%\Compilers\PBDebugger.exe
echo    Old one kept as  PBDebugger_original.exe  /  PBDebugger_previous.exe
echo.
goto quit

:install_both

:: ************************************************************************
:: *  3. Rename the existing IDE and debugger in PB_HOME                  *
:: ************************************************************************

echo.
echo ==== Installing into %PB_HOME% ===========================================

call :backup "%PB_HOME%" PureBasic                || goto failed
call :backup "%PB_HOME%\Compilers" PBDebugger     || goto failed

:: ************************************************************************
:: *  4. Copy the new ones in                                             *
:: ************************************************************************

copy /Y "%OUT%\PureBasic.exe"  "%PB_HOME%\PureBasic.exe"            >nul || goto copy_failed
copy /Y "%OUT%\PBDebugger.exe" "%PB_HOME%\Compilers\PBDebugger.exe" >nul || goto copy_failed

:: [ZC-DarkApp] the dark mode module, for "Dark mode application" in Compiler Options
if not exist "%PB_HOME%\DarkMode" mkdir "%PB_HOME%\DarkMode"
copy /Y "%SRC%PureBasicIDE\Module_DarkMode.pbi" "%PB_HOME%\DarkMode\Module_DarkMode.pbi" >nul || goto copy_failed

:: [ZC-GuideMenu] the E-PBIde guide and the DarkMode reference, for Help > ... (PDF)
if not exist "%PB_HOME%\Help" mkdir "%PB_HOME%\Help"
if not exist "%SRC%E-PBIde-Guide.pdf" goto guide_done
copy /Y "%SRC%E-PBIde-Guide.pdf" "%PB_HOME%\Help\E-PBIde-Guide.pdf" >nul || goto copy_failed
echo    Guide        : %PB_HOME%\Help\E-PBIde-Guide.pdf
:guide_done
if not exist "%SRC%DarkModeLib\Module_DarkMode.pdf" goto darkguide_done
copy /Y "%SRC%DarkModeLib\Module_DarkMode.pdf" "%PB_HOME%\Help\Module_DarkMode.pdf" >nul || goto copy_failed
echo    DarkMode ref : %PB_HOME%\Help\Module_DarkMode.pdf
:darkguide_done
:: [ZC-Release124] the Advanced C Options guide, for Help > Help Files (PDF)
if not exist "%SRC%E-PBIde_Advanced_C_Options_Guide.pdf" goto tcguide_done
copy /Y "%SRC%E-PBIde_Advanced_C_Options_Guide.pdf" "%PB_HOME%\Help\E-PBIde_Advanced_C_Options_Guide.pdf" >nul || goto copy_failed
echo    C Options    : %PB_HOME%\Help\E-PBIde_Advanced_C_Options_Guide.pdf
:tcguide_done

:: [ZC-RustSearch] the Rust project search DLL, next to PureBasic.exe (the IDE works without it, just slower)
:: [ZC-BuildApp] ZC_NODLL=1: leave it out (and take away an old one, so the IDE really uses its own search)
if not defined ZC_NODLL goto dll_copy
if exist "%PB_HOME%\ZCSearch.dll" del "%PB_HOME%\ZCSearch.dll"
echo    Search DLL   : left out - the IDE uses its own (slower) search
goto dll_done

:dll_copy
if not exist "%SRC%ZCSearch\ZCSearch.dll" goto dll_missing
copy /Y "%SRC%ZCSearch\ZCSearch.dll" "%PB_HOME%\ZCSearch.dll" >nul || goto copy_failed

:: [ZC-RustCheck] warn when the Rust source is newer than the DLL (it was changed but not rebuilt)
if not exist "%SRC%ZCSearch\src\lib.rs" goto dll_done
powershell -NoProfile -Command "if ((Get-Item '%SRC%ZCSearch\src\lib.rs').LastWriteTime -gt (Get-Item '%SRC%ZCSearch\ZCSearch.dll').LastWriteTime) { exit 1 }" >nul 2>&1
if not errorlevel 1 goto dll_done
if errorlevel 2 goto dll_done   & rem [ZC-RustCheck] PowerShell itself failed: no warning rather than a wrong one
echo.
echo  NOTE: ZCSearch\src\lib.rs is newer than ZCSearch.dll - the Rust source was changed
echo        but the DLL was not rebuilt. Run ZCSearch\Build.cmd (needs Rust), then this again.
goto dll_done

:: [ZC-RustCheck] no DLL: say so (the IDE still works, with its own search)
:dll_missing
echo    Search DLL   : not found in ZCSearch\ - the IDE uses its own (slower) search
echo                   (ZCSearch\Build.cmd makes it, if Rust is installed)

:dll_done

echo.
echo  Done.
echo    New IDE      : %PB_HOME%\PureBasic.exe
echo    New debugger : %PB_HOME%\Compilers\PBDebugger.exe
echo    Dark module  : %PB_HOME%\DarkMode\Module_DarkMode.pbi
if exist "%PB_HOME%\ZCSearch.dll" echo    Search DLL   : %PB_HOME%\ZCSearch.dll
echo    Old ones kept as  ..._original.exe  /  ..._previous.exe
echo.
goto quit


:: ------------------------------------------------------------------------
:: backup <folder> <name>
::   <name>.exe -> <name>_original.exe  if there is no _original yet,
::   otherwise  -> <name>_previous.exe  (replacing the older _previous)
:: ------------------------------------------------------------------------
:backup
if not exist "%~1\%~2.exe" exit /b 0

if not exist "%~1\%~2_original.exe" (
	ren "%~1\%~2.exe" "%~2_original.exe" || exit /b 1
	echo    %~2.exe  renamed to  %~2_original.exe
	exit /b 0
)

if exist "%~1\%~2_previous.exe" del "%~1\%~2_previous.exe" || exit /b 1
ren "%~1\%~2.exe" "%~2_previous.exe" || exit /b 1
echo    %~2.exe  renamed to  %~2_previous.exe
exit /b 0


:: [ZC-BuildApp] unattended and no usable PureBasic folder: stop instead of asking
:no_home
echo.
echo  ****  BUILD STOPPED: no usable PureBasic folder was given (Compilers\pbcompiler.exe not found).
echo.
endlocal
exit /b 2

:copy_failed
echo.
echo  ****  COPY FAILED - the new files are still in %OUT%
echo  ****  Your old IDE/debugger are in %PB_HOME% as ..._original.exe / ..._previous.exe
echo  ****  Copy the new ones across by hand, or rename the old ones back.
echo.
endlocal
if not defined DARKIDE_NOPAUSE pause   & rem [ZC-Setup] no pause when run from SetupEPBIde.cmd
exit /b 1

:failed
echo.
echo  ****  BUILD FAILED - nothing in %PB_HOME% has been changed or renamed,
echo  ****  unless the message above says otherwise.
echo.
endlocal
if not defined DARKIDE_NOPAUSE pause   & rem [ZC-Setup] no pause when run from SetupEPBIde.cmd
exit /b 1

:quit
endlocal
if not defined DARKIDE_NOPAUSE pause   & rem [ZC-Setup] no pause when run from SetupEPBIde.cmd
exit /b 0
