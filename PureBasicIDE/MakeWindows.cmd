@echo off
:: [ZC-Licence] MODIFIED FILE - changed by Zeb & Claude (unofficial dark-mode IDE fork, not by Fantaisie Software).
::              Based on fantaisie-software/purebasic, branch devel, commit d6bf109 of 2026-11-18 ([ZC-Merge] merged 2026-11-20, first based on edb9c0e of 2026-10-08). Last modified 2026-10-09.
::              Every change is marked [ZC-...]; see CHANGES-DarkMode.txt. Changes released under the GPL v3.
::              [ZC-Credit] Extra term for these changes (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.

:: ************************************************************************
:: *             Windows Build Script without preconditions               *
:: ************************************************************************
::
:: This script is an optional replacement to build the IDE/Debugger on
:: Windows without the need to install any Unix tools such as make.
::
:: Run this script as follows:
::
::    MakeWindows.cmd <TargetPureBasicDirectory>
::
:: No previous setup or use of "BuildEnv.cmd" is required in this case.
:: For more information on the <TargetPureBasicDirectory> parameter, see 
:: the description of "BuildEnv.cmd" in the main directory.
::
:: NOTE:
:: The makefile is still the official way to build the IDE and debugger,
:: even on Windows. This script is for convenience only. If you make
:: any changes to this build script, the same changes must be made
:: (and tested) in the makefile as well!
::
:: ************************************************************************

:: Check presence of the mandatory argument
IF NOT [%1]==[] GOTO path_argument_ok

echo Invalid parameters: Missing argument for target PureBasic directory
pause
exit /b 1

:path_argument_ok

:: Set PUREBASIC_HOME and ensure the compiler and IDE are in the path
set PUREBASIC_HOME=%1
set PATH=%PUREBASIC_HOME%\Compilers;%PUREBASIC_HOME%;%PATH%

@echo on

:: ************** Build steps start here *********************************

:: Set path of this script as current directory in case it was started from elsewhere
cd /d %~dp0

:: The generated files go to Build\<processor> of the compiler, as #BuildDirectory in CompilerFlags.pb
:: (see the Makefile)
SET BUILD=Build\x86
PBCompiler /VERSION | findstr /C:" - x64)" 1>nul && SET BUILD=Build\x64
PBCompiler /VERSION | findstr /C:" - arm64)" 1>nul && SET BUILD=Build\arm64

:: Clean/Reset the Build directory
IF EXIST %BUILD%\ rmdir /Q /S %BUILD%
mkdir %BUILD%

:: Create the "Build/<processor>/dummy" file for compatibility with using the real makefile
type NUL > %BUILD%\dummy

:: Generate themes
:: [ZC-DarkMode] /QUIET removed so the compiler output is shown
PBCompiler /CONSOLE tools\maketheme.pb /EXE %BUILD%\maketheme.exe
%BUILD%\maketheme.exe %BUILD%\DefaultTheme.zip data\DefaultTheme
%BUILD%\maketheme.exe %PUREBASIC_HOME%\Themes\SilkTheme.zip data\SilkTheme

:: Generate build info
:: [ZC-DarkMode] /QUIET removed so the compiler output is shown
PBCompiler /CONSOLE tools/makebuildinfo.pb /EXE %BUILD%\makebuildinfo.exe
%BUILD%\makebuildinfo.exe %BUILD%

:: Generate version info resource
:: [ZC-DarkMode] /QUIET removed so the compiler output is shown
PBCompiler /CONSOLE tools/makeversion.pb /EXE %BUILD%\makeversion.exe
%BUILD%\makeversion.exe ide %BUILD%\VersionInfo.rc data/PBSourceFile.ico

:: Compile the IDE
:: [ZC-DarkMode] /QUIET removed so the compiler output is shown
PBCompiler PureBasic.pb /EXE %PUREBASIC_HOME%\PureBasic.exe /THREAD /UNICODE /XP /USER /ICON data/PBLogoBig.ico /DPIAWARE /RESOURCE %BUILD%\VersionInfo.rc
