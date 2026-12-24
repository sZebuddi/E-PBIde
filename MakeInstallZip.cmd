@echo off
:: --------------------------------------------------------------------------------------------
:: [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
::              Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
::              see LICENSE in the project root. Not made or supported by Fantaisie Software.
::              [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
:: [ZC-InstallZip] New file - not part of the official PureBasic source.
:: Last updated:	2026-12-23 UK  ([ZC-LangZip] + the five language files); 2026-12-22 UK  ([ZC-LicenceFiles] + E-PBIde-Licence\ LICENSE, LICENSE-FANTAISIE, ZC-NOTICE.txt); 2026-12-03 14:30 UK  ([ZC-Release124] + Help\E-PBIde_Advanced_C_Options_Guide.pdf); 2026-11-28 UK  ([ZC-BetaPack] the README says BETA, Windows only, E-PBIde's own settings folder, reports in the forum, the source on request (the source: github.com/sZebuddi/E-PBIde); 2026-11-14 UK  ([ZC-GarbageInspector] ZC_FreeCheck.exe renamed ZC_GarbageInspector.exe; before: 2026-11-13 [ZC-FreeCheck]; 2026-11-10 [ZC-Tools] + ZC_Tools\ the standalone tools)
:: --------------------------------------------------------------------------------------------
:: ************************************************************************
:: *  MakeInstallZip.cmd  -  the built E-PBIde files in one .zip, in      *
:: *  their PureBasic folders, ready to drop into a PureBasic install      *
:: ************************************************************************
::
::  Takes the files the build put into the build's PureBasic folder:
::      PureBasic.exe                               the IDE
::      Compilers\PBDebugger.exe                    the standalone debugger
::      ZCSearch.dll                                the Rust search DLL (if built in)
::      DarkMode\Module_DarkMode.pbi                for Compiler Options > "Dark mode application"
::      PureLibraries\UserLibraries\DarkMode        the DarkMode user library (if built)
::      Themes\SilkTheme.zip                        the IDE's icon theme (rebuilt by the build)
::      Help\E-PBIde-Guide.pdf                      [ZC-GuideMenu] the guide, for Help > E-PBIde Guide (PDF)
::      Help\Module_DarkMode.pdf                    [ZC-GuideMenu] the DarkMode reference, for Help > DarkMode Reference (PDF)
::      Help\E-PBIde_Advanced_C_Options_Guide.pdf   [ZC-Release124] the Advanced C Options guide, for Help > Help Files
::      Catalogs\<Language>\Editor.catalog          [ZC-LangZip] the language files with our texts (from the source folder)
::  plus E-PBIde-README.txt (what it is, how to install / go back, licence),
::  and zips them with these folder paths into
::      Build\Package\E-PBIde-YYYY-MM-DD-install.zip
::
::  The user opens the zip and drops its contents into their own PureBasic folder
::  (after keeping a copy of their PureBasic.exe and Compilers\PBDebugger.exe).
::
::  Run it by double-clicking (it uses the folder in BuildDarkIDE.path), or:
::      MakeInstallZip.cmd "D:\PureBasic"
::  The Build Setup app runs it with DARKIDE_UNATTENDED=1 (never asks or waits).
::  Uses 7-Zip when it is installed, else Windows' own PowerShell Compress-Archive.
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

echo.
echo ==== Making the install zip =================================================
echo  PureBasic folder : %PB_HOME%

if "%PB_HOME%"=="" goto no_home
if not exist "%PB_HOME%\PureBasic.exe" goto no_ide
if not exist "%PB_HOME%\Compilers\PBDebugger.exe" goto no_ide

:: ---- the date for the name (yyyy-mm-dd, whatever the PC's date format) --

for /f "usebackq delims=" %%D in (`powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd"`) do set "TODAY=%%D"
if "%TODAY%"=="" set "TODAY=build"

set "STAGE=%SRC%Build\InstallZip"
set "PKGDIR=%SRC%Build\Package"
set "ZIP=%PKGDIR%\E-PBIde-%TODAY%-install.zip"

:: ---- 1. copy the files into a clean folder, with their folder paths -----

if exist "%STAGE%" rmdir /S /Q "%STAGE%"
mkdir "%STAGE%\Compilers" || goto failed
if not exist "%PKGDIR%" mkdir "%PKGDIR%"

call :take "PureBasic.exe"                         || goto failed
call :take "Compilers\PBDebugger.exe"              || goto failed
call :maybe "ZCSearch.dll"
call :maybe "DarkMode\Module_DarkMode.pbi"
call :maybe "PureLibraries\UserLibraries\DarkMode"
call :maybe "Themes\SilkTheme.zip"
:: [ZC-Tools] the standalone tools (Tools menu add-ons for any IDE), when they were built
call :maybe "ZC_Tools\ZC_CodeStyler.exe"
call :maybe "ZC_Tools\ZC_Translate.exe"
call :maybe "ZC_Tools\ZC_FlowChart.exe"
call :maybe "ZC_Tools\ZC_GarbageInspector.exe"
call :maybe "ZC_Tools\ZC_Tools-README.txt"
:: [ZC-GuideMenu] the guide: the one in the PureBasic folder (the build copies it there), else the source folder's
if exist "%PB_HOME%\Help\E-PBIde-Guide.pdf" (
	call :maybe "Help\E-PBIde-Guide.pdf"
) else if exist "%SRC%E-PBIde-Guide.pdf" (
	mkdir "%STAGE%\Help" 2>nul
	copy /Y "%SRC%E-PBIde-Guide.pdf" "%STAGE%\Help\E-PBIde-Guide.pdf" >nul && echo    +  Help\E-PBIde-Guide.pdf
) else (
	echo    -  not found, left out: Help\E-PBIde-Guide.pdf
)
:: [ZC-GuideMenu] the DarkMode reference, the same way (its source copy is in DarkModeLib\)
if exist "%PB_HOME%\Help\Module_DarkMode.pdf" (
	call :maybe "Help\Module_DarkMode.pdf"
) else if exist "%SRC%DarkModeLib\Module_DarkMode.pdf" (
	mkdir "%STAGE%\Help" 2>nul
	copy /Y "%SRC%DarkModeLib\Module_DarkMode.pdf" "%STAGE%\Help\Module_DarkMode.pdf" >nul && echo    +  Help\Module_DarkMode.pdf
) else (
	echo    -  not found, left out: Help\Module_DarkMode.pdf
)
:: [ZC-Release124] the Advanced C Options guide, the same way (its source copy is in the source folder)
if exist "%PB_HOME%\Help\E-PBIde_Advanced_C_Options_Guide.pdf" (
	call :maybe "Help\E-PBIde_Advanced_C_Options_Guide.pdf"
) else if exist "%SRC%E-PBIde_Advanced_C_Options_Guide.pdf" (
	mkdir "%STAGE%\Help" 2>nul
	copy /Y "%SRC%E-PBIde_Advanced_C_Options_Guide.pdf" "%STAGE%\Help\E-PBIde_Advanced_C_Options_Guide.pdf" >nul && echo    +  Help\E-PBIde_Advanced_C_Options_Guide.pdf
) else (
	echo    -  not found, left out: Help\E-PBIde_Advanced_C_Options_Guide.pdf
)

:: [ZC-LangZip] added 23/12/2026 - the language files with E-PBIde's own menu and window texts (PureBasic 6.50's files + ours).
:: They were never in the zip, so our texts stayed English for users. From the source folder: the build doesn't copy them.
for %%L in (Deutsch\Editor.catalog Francais\Editor.catalog Italian\Editor.Catalog Russian\editor.catalog Spanish\Editor.catalog) do (
	if not exist "%SRC%Catalogs\%%L" (
		echo    -  MISSING language file: Catalogs\%%L
		goto failed
	)
	for %%F in ("%STAGE%\Catalogs\%%L") do if not exist "%%~dpF" mkdir "%%~dpF"
	copy /Y "%SRC%Catalogs\%%L" "%STAGE%\Catalogs\%%L" >nul || goto failed
	echo    +  Catalogs\%%L
)

:: [ZC-LicenceFiles] added 22/12/2026 - ZC-LICENCES.md rule 5: every package carries LICENSE, LICENSE-FANTAISIE and
:: ZC-NOTICE.txt (from the source folder; in a folder of their own, as the zip is unzipped into the PureBasic folder)
mkdir "%STAGE%\E-PBIde-Licence" 2>nul
for %%L in (LICENSE LICENSE-FANTAISIE ZC-NOTICE.txt) do (
	if not exist "%SRC%%%L" (
		echo    -  MISSING licence file: %%L
		goto failed
	)
	copy /Y "%SRC%%%L" "%STAGE%\E-PBIde-Licence\%%L" >nul || goto failed
	echo    +  E-PBIde-Licence\%%L
)

:: ---- 2. the read-me inside the zip ----------------------------------------

> "%STAGE%\E-PBIde-README.txt" (
	echo E-PBIde BETA - an unofficial, enhanced fork of the PureBasic IDE  ^(built %TODAY%^)
	echo ==================================================================
	echo Not made or supported by Fantaisie Software. Windows only for the moment.
	echo It's a beta: keep backups of your sources. Report problems in the E-PBIde thread on the
	echo PureBasic forum ^(what you did, what happened, a screenshot if you can^).
	echo.
	echo YOUR SETTINGS ARE SAFE
	echo   E-PBIde keeps its settings in its own folder: %%APPDATA%%\E-PBIde\
	echo   ^(a normal PureBasic IDE uses %%APPDATA%%\PureBasic\ - E-PBIde never writes there^).
	echo   The first time it starts, it copies your PureBasic settings into its own folder, so it
	echo   starts the way you have PureBasic set up. To start E-PBIde afresh, delete its folder.
	echo.
	echo INSTALL
	echo   1. Close PureBasic.
	echo   2. In your PureBasic folder, keep a copy of PureBasic.exe and Compilers\PBDebugger.exe
	echo      ^(for example rename them to PureBasic_original.exe / PBDebugger_original.exe^).
	echo      Keep a copy of the Catalogs folder too: five language files in it are replaced.
	echo   3. Drop everything from this zip into your PureBasic folder, with its folders,
	echo      and let it replace the files that are there.
	echo   4. Start PureBasic.exe and tick Preferences ^> General ^> "Enable Dark Mode appearance",
	echo      then restart the IDE.
	echo.
	echo GO BACK
	echo   Delete PureBasic.exe and Compilers\PBDebugger.exe and rename your copies back.
	echo   ZCSearch.dll, the DarkMode folder and PureLibraries\UserLibraries\DarkMode can be deleted.
	echo   Put your copy of the Catalogs folder back.
	echo.
	echo WHAT IS IN HERE
	echo   PureBasic.exe                          the IDE
	echo   Compilers\PBDebugger.exe               the standalone debugger
	echo   ZCSearch.dll                           fast project / folder search ^(optional, Windows x64^)
	echo   DarkMode\Module_DarkMode.pbi           for Compiler Options ^> "Dark mode application"
	echo   PureLibraries\UserLibraries\DarkMode   the DarkMode user library: DarkModeEnable^(^)
	echo   Themes\SilkTheme.zip                   the IDE's icon theme
	echo   Help\E-PBIde-Guide.pdf                 the guide ^(Help ^> E-PBIde Guide^)
	echo   Help\Module_DarkMode.pdf               the DarkMode module / library reference ^(Help ^> DarkMode Reference^)
	echo   Help\E-PBIde_Advanced_C_Options_Guide.pdf   Compiler ^> Advanced C Options - for advanced programmers ^(Help ^> Help Files^)
	echo   ZC_Tools\                              Code Styler, Translate, Flow Chart, Garbage Inspector for Tools ^> Configure Tools ^(see its README^)
	echo   Catalogs\                              German, French, Italian, Russian, Spanish: PureBasic 6.50 texts + ours
	echo   E-PBIde-Licence\                       LICENSE ^(GNU GPL v3^), LICENSE-FANTAISIE, ZC-NOTICE.txt - the licence: keep them with the files
	echo   ^(the DarkMode, Help and ZC_Tools files only when they were built^)
	echo.
	echo Built with the PureBasic version in that folder; use it with the same PureBasic version.
	echo.
	echo LICENCE
	echo   Based on the PureBasic IDE source by Fantaisie Software ^(github.com/fantaisie-software/purebasic^),
	echo   dual licensed GPL / Fantaisie Software licence. The changes are released under the GNU GPL v3.
	echo   The full source of this build: github.com/sZebuddi/E-PBIde
)

:: ---- 3. zip it: 7-Zip if there, else PowerShell -----------------------------

if exist "%ZIP%" del "%ZIP%"

set "SEVENZIP="
if exist "%ProgramFiles%\7-Zip\7z.exe" set "SEVENZIP=%ProgramFiles%\7-Zip\7z.exe"
if not defined SEVENZIP if exist "%ProgramFiles(x86)%\7-Zip\7z.exe" set "SEVENZIP=%ProgramFiles(x86)%\7-Zip\7z.exe"

if defined SEVENZIP (
	echo  Zipping with 7-Zip ...
	pushd "%STAGE%"
	"%SEVENZIP%" a -tzip -mx=9 "%ZIP%" * >nul || ( popd & goto failed )
	popd
) else (
	echo  Zipping with PowerShell ...
	powershell -NoProfile -Command "Compress-Archive -Path '%STAGE%\*' -DestinationPath '%ZIP%' -Force" || goto failed
)

if not exist "%ZIP%" goto failed
rmdir /S /Q "%STAGE%"

echo.
echo  Done. Install zip:
echo    %ZIP%
echo.
goto quit

:: ---- helpers --------------------------------------------------------------

:: a file that must be there
:take
if not exist "%PB_HOME%\%~1" (
	echo  ****  missing: %PB_HOME%\%~1
	exit /b 1
)
call :copyone "%~1"
exit /b %errorlevel%

:: a file that is only there when it was built
:maybe
if not exist "%PB_HOME%\%~1" (
	echo    -  not built, left out: %~1
	exit /b 0
)
call :copyone "%~1"
exit /b 0

:copyone
for %%F in ("%STAGE%\%~1") do if not exist "%%~dpF" mkdir "%%~dpF"
copy /Y "%PB_HOME%\%~1" "%STAGE%\%~1" >nul || exit /b 1
echo    +  %~1
exit /b 0

:: ---- endings --------------------------------------------------------------

:no_home
echo  ****  No PureBasic folder: give it as the first parameter, or build once first
echo  ****  (BuildDarkIDE.cmd remembers it in BuildDarkIDE.path).
goto failed_end

:no_ide
echo  ****  No built IDE / debugger in that folder - build first (BuildDarkIDE.cmd or the Build Setup app).
goto failed_end

:failed
echo.
echo  ****  MAKING THE INSTALL ZIP FAILED - see the messages above.

:failed_end
if exist "%STAGE%" rmdir /S /Q "%STAGE%"
if not defined DARKIDE_NOPAUSE if not defined DARKIDE_UNATTENDED pause
endlocal
exit /b 1

:quit
if not defined DARKIDE_NOPAUSE if not defined DARKIDE_UNATTENDED pause
endlocal
exit /b 0
