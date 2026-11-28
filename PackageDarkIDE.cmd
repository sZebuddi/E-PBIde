@echo off
:: [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
::              Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
::              see LICENSE in the project root. Not made or supported by Fantaisie Software.
::              [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
:: [ZC-DarkMode] New file - not part of the official PureBasic source.
setlocal EnableExtensions

:: ************************************************************************
:: *  PackageDarkIDE.cmd  -  pack this folder into a .7z for download,    *
:: *  and write its SHA256 hash next to it                                 *
:: ************************************************************************
::
::  Put this file in the purebasic-devel folder and double-click it.
::  Needs 7-Zip (https://www.7-zip.org).
::
::  Left out of the archive:
::      PureBasic\              your PureBasic installation used for building
::      purebasic-devel\        an old copy of the source
::      Build\                  built exes (BuildDarkIDE.cmd output, packages)
::      PureBasicIDE\Build\     files generated while building the IDE
::      BuildDarkIDE.path       no longer used
::      DarkModeLib\Module_DarkMode.pbi    [ZC-Setup] copied there at build time from PureBasicIDE\
::      DarkModeLib\BuildDarkModeLib.path  [ZC-Setup] remembers the builder's own PureBasic folder
::      DarkModeLib\DarkMode.previous      [ZC-LibReplace] the old library, kept during a library build
::
::  Output (in Build\Package\):
::      PureBasic-IDE-DarkMode-src-YYYY-MM-DD.7z
::      PureBasic-IDE-DarkMode-src-YYYY-MM-DD.7z.sha256
::
:: ************************************************************************

:: ---- find 7-Zip --------------------------------------------------------
set "SEVENZIP="
:: (a 32-bit Command Prompt sees "Program Files (x86)" as %ProgramFiles%, so the real
::  64-bit folder is checked through %ProgramW6432% and by name as well)
if exist "%ProgramFiles(x86)%\7-Zip\7z.exe" set "SEVENZIP=%ProgramFiles(x86)%\7-Zip\7z.exe"
if exist "%ProgramFiles%\7-Zip\7z.exe"      set "SEVENZIP=%ProgramFiles%\7-Zip\7z.exe"
if exist "%SystemDrive%\Program Files\7-Zip\7z.exe" set "SEVENZIP=%SystemDrive%\Program Files\7-Zip\7z.exe"
if defined ProgramW6432 if exist "%ProgramW6432%\7-Zip\7z.exe" set "SEVENZIP=%ProgramW6432%\7-Zip\7z.exe"
if not defined SEVENZIP for %%X in (7z.exe) do if not "%%~$PATH:X"=="" set "SEVENZIP=%%~$PATH:X"
if not defined SEVENZIP goto no7zip

:: ---- names -------------------------------------------------------------
for %%I in ("%~dp0.") do (
	set "TOPNAME=%%~nxI"
	set "PARENT=%%~dpI"
)
for /f %%D in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd"') do set "TODAY=%%D"
set "OUTDIR=%~dp0Build\Package"
set "ARCHIVE=PureBasic-IDE-DarkMode-src-%TODAY%.7z"

if not exist "%OUTDIR%" mkdir "%OUTDIR%"
if exist "%OUTDIR%\%ARCHIVE%"        del "%OUTDIR%\%ARCHIVE%"
if exist "%OUTDIR%\%ARCHIVE%.sha256" del "%OUTDIR%\%ARCHIVE%.sha256"

echo.
echo  Packing  %PARENT%%TOPNAME%
echo  into     %OUTDIR%\%ARCHIVE%
echo.

:: ---- pack (run from the parent folder so the archive has one top folder)
cd /d "%PARENT%" || goto failed
"%SEVENZIP%" a -t7z -mx=9 "%OUTDIR%\%ARCHIVE%" "%TOPNAME%" ^
	"-x!%TOPNAME%\PureBasic" ^
	"-x!%TOPNAME%\purebasic-devel" ^
	"-x!%TOPNAME%\Build" ^
	"-x!%TOPNAME%\PureBasicIDE\Build" ^
	"-x!%TOPNAME%\BuildDarkIDE.path" ^
	"-x!%TOPNAME%\DarkModeLib\Module_DarkMode.pbi" ^
	"-x!%TOPNAME%\DarkModeLib\BuildDarkModeLib.path" ^
	"-x!%TOPNAME%\DarkModeLib\DarkMode.previous" || goto failed

:: ---- SHA256 ------------------------------------------------------------
set "HASH="
for /f "skip=1 delims=" %%H in ('certutil -hashfile "%OUTDIR%\%ARCHIVE%" SHA256') do if not defined HASH set "HASH=%%H"
if not defined HASH goto failed
set "HASH=%HASH: =%"
> "%OUTDIR%\%ARCHIVE%.sha256" echo %HASH% *%ARCHIVE%

echo.
echo  Done.
echo    Archive : %OUTDIR%\%ARCHIVE%
echo    SHA256  : %HASH%
echo.
endlocal
pause
exit /b 0

:no7zip
echo.
echo  7-Zip's 7z.exe was not found in Program Files or on the PATH.
echo  Install it from https://www.7-zip.org, or add its folder to the PATH, and run this again.
echo.
endlocal
pause
exit /b 1

:failed
echo.
echo  ****  PACKING FAILED - see the messages above.
echo.
endlocal
pause
exit /b 1
