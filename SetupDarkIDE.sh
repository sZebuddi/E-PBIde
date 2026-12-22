#!/bin/bash
# [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
#              Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
#              see LICENSE in the project root. Not made or supported by Fantaisie Software.
#              [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
# [ZC-BuildLinux] New file - not part of the official PureBasic source. Added by Zeb & Claude.
# Last updated: 2026-11-13 UK  (v4 - [ZC-DbgOnly] DARKIDE_DEBUGGER_ONLY=1 builds only the debugger)  (v3 - [ZC-Features] $DARKIDE_FEATURES on the IDE compile)
#
# ************************************************************************
# *  SetupDarkIDE.sh  -  builds the IDE and debugger on Linux / macOS     *
# *  and puts them into a PureBasic folder (the twin of BuildDarkIDE.cmd).*
# *                                                                      *
# *     bash SetupDarkIDE.sh  <PureBasicFolder>  [ASM|C]                  *
# *                                                                      *
# *  Use a SEPARATE copy of PureBasic 6, not your everyday one - the      *
# *  IDE and debugger in it are replaced (the old ones are kept as        *
# *  ..._original and ..._previous next to them).                         *
# *  It runs the official makefiles (BuildEnv.sh + make), with the        *
# *  compiler's -q taken off so its output is shown.                      *
# *  Not here: the DarkMode library and ZCSearch.dll (Windows only).      *
# *                                                                      *
# *  DARKIDE_UNATTENDED=1 (set by the Build Setup app): never ask -       *
# *  stop with an error instead, and use ASM if no backend was given.     *
# ************************************************************************

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PB="${1%/}"
BACKEND="$(echo "${2:-}" | tr a-z A-Z)"

fail() {
	echo
	echo " ****  BUILD STOPPED: $1"
	exit 1
}

# 1. the PureBasic folder
if [ -z "$PB" ]; then
	[ -n "$DARKIDE_UNATTENDED" ] && fail "no PureBasic folder was given."
	read -r -p " The PureBasic folder to build into: " PB
	PB="${PB%/}"
fi

# [ZC-LinuxDeps] the "compilers" folder itself was picked: use the PureBasic folder above it
case "$PB" in
	*/compilers) PB="${PB%/compilers}" ;;
esac

[ -x "$PB/compilers/pbcompiler" ] || fail "no compiler at  $PB/compilers/pbcompiler"

# 2. ASM or C backend
if [ "$BACKEND" != "ASM" ] && [ "$BACKEND" != "C" ]; then
	if [ -n "$DARKIDE_UNATTENDED" ]; then
		BACKEND="ASM"
	else
		echo
		echo "    1 = ASM backend  - pbcompiler   (quicker to build)"
		echo "    2 = C backend    - pbcompilerc  (uses gcc, slower to build, faster IDE)"
		read -r -p " Which one (1 or 2)? " ANSWER
		BACKEND="ASM"
		[ "$ANSWER" = "2" ] && BACKEND="C"
	fi
fi

if [ "$BACKEND" = "C" ]; then
	COMPILER="$PB/compilers/pbcompilerc"
	[ -x "$COMPILER" ] || fail "C backend asked for, but there is no  $COMPILER"
else
	COMPILER="$PB/compilers/pbcompiler"
fi

# 3. the tools the makefiles need
for TOOL in make zip; do
	command -v $TOOL >/dev/null 2>&1 || fail "'$TOOL' is not installed (e.g.  sudo apt install $TOOL )."
done

# 3b. [ZC-LinuxDeps] Linux: what the compiler needs to LINK the IDE - checked now, so a missing
#     package is found in a second instead of after the whole compile. Everything missing is
#     listed at once, with the install line for Debian / Ubuntu / Mint.
if [ "$(uname -s)" != "Darwin" ]; then
	MISSING=""
	WEBKIT_MSG=""

	command -v gcc        >/dev/null 2>&1 || MISSING="$MISSING gcc"
	command -v pkg-config >/dev/null 2>&1 || MISSING="$MISSING pkg-config"

	if command -v pkg-config >/dev/null 2>&1; then

		if [ "${PB_GTK:-3}" = "2" ]; then
			pkg-config --exists gtk+-2.0 || MISSING="$MISSING libgtk2.0-dev"
		else
			pkg-config --exists gtk+-3.0 || MISSING="$MISSING libgtk-3-dev"
		fi

		# which WebKitGTK this PureBasic was made for (4.0: the build for Ubuntu 22.04 and older,
		# 4.1: the build for Ubuntu 24.04 and newer) - the name is inside its libraries
		WANT="$(grep -aoh 'webkit2gtk-4\.[01]' "$PB/compilers/pbcompiler" "$PB/compilers/pbcompilerc" "$PB"/purelibraries/linux/libraries/* 2>/dev/null | sort -u | head -n 1)"

		if [ -n "$WANT" ]; then

			if ! pkg-config --exists "$WANT"; then
				MISSING="$MISSING lib${WANT}-dev"

				if [ "$WANT" = "webkit2gtk-4.0" ] && pkg-config --exists webkit2gtk-4.1; then
					WEBKIT_MSG="This PureBasic was made for WebKitGTK 4.0, but this Linux only has 4.1
       (Ubuntu 24.04 / Mint 22 / Debian 13 have no 4.0). Either:
         - use the PureBasic download for Ubuntu 24.04 (made for 4.1) - the clean way, or
         - point the 4.0 name at 4.1 (a workaround that has worked for others):
           sudo ln -s /usr/lib/x86_64-linux-gnu/pkgconfig/webkit2gtk-4.1.pc /usr/lib/x86_64-linux-gnu/pkgconfig/webkit2gtk-4.0.pc"
				fi

			fi

		elif ! pkg-config --exists webkit2gtk-4.0 && ! pkg-config --exists webkit2gtk-4.1; then
			MISSING="$MISSING libwebkit2gtk-4.1-dev(or-4.0)"				# couldn't tell which: either one
		fi

	fi

	if [ -n "$MISSING" ]; then
		echo
		echo " Missing for the build:$MISSING"
		echo " Install with:  sudo apt install$(echo "$MISSING" | sed 's/(or-4.0)//')"
		[ -n "$WEBKIT_MSG" ] && echo && echo " NOTE: $WEBKIT_MSG"
		fail "packages are missing (see above) - install them, then build again."
	fi

	echo " Libraries check : gcc, pkg-config, GTK and ${WANT:-WebKitGTK} found."
fi

# 4. not while the IDE or debugger in that folder is running
if command -v pgrep >/dev/null 2>&1; then
	if pgrep -f "$PB/compilers/purebasic" >/dev/null 2>&1 || pgrep -f "$PB/compilers/pbdebugger" >/dev/null 2>&1; then
		[ -n "$DARKIDE_UNATTENDED" ] && fail "the IDE or debugger in $PB is running - close it first."
		read -r -p " The IDE or debugger is running - close it, then press Enter. " ANSWER
	fi
fi

echo
echo " PureBasic folder : $PB"
echo " Source folder    : $SRC"
echo " IDE compiler     : $BACKEND backend - $(basename "$COMPILER")"
echo
"$PB/compilers/pbcompiler" --version

# 5. the official build environment (PB_BATCH=1: no shell is opened)
export PB_BATCH=1
. "$SRC/BuildEnv.sh" "$PB" || fail "BuildEnv.sh could not set up the build."

C_FLAG=""
[ "$BACKEND" = "C" ] && C_FLAG="C_BACKEND=1"

# 6. keep the old IDE and debugger: ..._original once, ..._previous every time (copies - a failed
#    build leaves the current ones as they are)
EXES="purebasic pbdebugger"
[ -n "$DARKIDE_DEBUGGER_ONLY" ] && EXES="pbdebugger"	# [ZC-DbgOnly] the debugger alone: the IDE is left as it is
for EXE in $EXES; do
	if [ -f "$PB/compilers/$EXE" ]; then
		[ -f "$PB/compilers/${EXE}_original" ] || cp -p "$PB/compilers/$EXE" "$PB/compilers/${EXE}_original"
		cp -p "$PB/compilers/$EXE" "$PB/compilers/${EXE}_previous"
		echo "   $EXE  copied to  ${EXE}_previous"
	fi
done

# 7. the IDE  (PBCOMPILER= on the make line replaces the makefile's "pbcompiler -q")
if [ -z "$DARKIDE_DEBUGGER_ONLY" ]; then	# [ZC-DbgOnly] DARKIDE_DEBUGGER_ONLY=1 (the Build Setup app): only the debugger is built
	echo
	echo "==== Building the IDE ===================================================="
	cd "$SRC/PureBasicIDE" || fail "no PureBasicIDE folder in $SRC"
	# [ZC-Features] $DARKIDE_FEATURES = the extras left out, set by the Build Setup app ("--constant ZC_Translate=0 ...")
	[ -n "$DARKIDE_FEATURES" ] && echo " Extras left out  : $DARKIDE_FEATURES"
	make $C_FLAG PBCOMPILER="$COMPILER $DARKIDE_FEATURES" || fail "the IDE did not build (see above)."	# [ZC-Features] + $DARKIDE_FEATURES
fi

# 8. the debugger
echo
echo "==== Building the debugger ==============================================="
cd "$SRC/PureBasicDebugger" || fail "no PureBasicDebugger folder in $SRC"
make $C_FLAG PBCOMPILER="\"$COMPILER\"" || fail "the debugger did not build (see above)."

echo
echo " Done."
[ -z "$DARKIDE_DEBUGGER_ONLY" ] && echo "   New IDE      : $PB/compilers/purebasic"	# [ZC-DbgOnly] not built when only the debugger is
echo "   New debugger : $PB/compilers/pbdebugger"
echo "   Old ones kept as  ..._original  /  ..._previous"
exit 0
