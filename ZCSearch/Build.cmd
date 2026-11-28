@echo off
:: [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
::              Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
::              see LICENSE in the project root. Not made or supported by Fantaisie Software.
::              [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
:: [ZC-RustSearch] rebuild ZCSearch.dll from the Rust source (only needed after changing src\lib.rs)
:: Needs Rust: https://rustup.rs  (no Visual Studio needed - this uses the GNU toolchain)
:: [ZC-RustCheck] 2026-11-01 checks for Rust first and says how to get it; finds a fresh Rust install
::                even before it is on the PATH (%USERPROFILE%\.cargo\bin)
:: [ZC-BuildApp]  DARKIDE_UNATTENDED=1 (set by the Build Setup app): no pause at the end
setlocal
cd /d "%~dp0"

:: [ZC-RustCheck] a Rust install puts its tools in %USERPROFILE%\.cargo\bin, but only windows opened
:: after it see that on the PATH - so look there too
if defined CARGO_HOME if exist "%CARGO_HOME%\bin\rustup.exe" set "PATH=%CARGO_HOME%\bin;%PATH%"
if exist "%USERPROFILE%\.cargo\bin\rustup.exe" set "PATH=%USERPROFILE%\.cargo\bin;%PATH%"

where rustup >nul 2>&1
if not errorlevel 1 goto has_rust
echo.
echo  ****  Rust is not installed (rustup was not found).
echo  ****  Get it from https://rustup.rs  (or let the Build Setup app install it),
echo  ****  then run this again. The IDE builds without it, using the ZCSearch.dll that is
echo  ****  already here - Rust is only needed after changing src\lib.rs.
goto failed

:has_rust
rustup toolchain install stable-x86_64-pc-windows-gnu --profile minimal || goto failed
cargo +stable-x86_64-pc-windows-gnu test --release || goto failed
cargo +stable-x86_64-pc-windows-gnu build --release || goto failed
copy /Y "target\release\ZCSearch.dll" "ZCSearch.dll" >nul || goto failed
echo.
echo  Done: ZCSearch.dll rebuilt. Run BuildDarkIDE.cmd to copy it next to PureBasic.exe.
if not defined DARKIDE_UNATTENDED pause
exit /b 0

:failed
echo.
echo  ****  BUILD FAILED
if not defined DARKIDE_UNATTENDED pause
exit /b 1
