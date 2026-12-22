#!/bin/bash
# [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
#              Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
#              see LICENSE in the project root. Not made or supported by Fantaisie Software.
#              [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
# [ZC-BuildLinux] New file - not part of the official PureBasic source. Added by Zeb & Claude.
# Last updated: 2026-11-01 08:30 UTC  (v2) [ZC-LinuxDeps]
#
# ************************************************************************
# *  Setup.sh  -  the Linux / macOS twin of Setup.cmd.                    *
# *  Run it with:   bash Setup.sh                                         *
# *  It compiles the Build Setup app (ZC_BuildSetup.pb) with your         *
# *  PureBasic and starts it; the app does the rest from one window.      *
# *  (SetupDarkIDE.sh still works too, in the terminal.)                  *
# ************************************************************************

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 1. a PureBasic to compile the app with: $PUREBASIC_HOME, the one in the PATH, else ask
PB=""
if [ -n "$PUREBASIC_HOME" ] && [ -x "$PUREBASIC_HOME/compilers/pbcompiler" ]; then
	PB="$PUREBASIC_HOME"
elif command -v pbcompiler >/dev/null 2>&1; then
	PB="$(cd "$(dirname "$(command -v pbcompiler)")/.." && pwd)"
fi

while [ -z "$PB" ] || [ ! -x "$PB/compilers/pbcompiler" ]; do
	[ -n "$PB" ] && echo " No compiler at  $PB/compilers/pbcompiler"
	echo
	echo " Where is PureBasic (any PureBasic 6 - it is only used to compile the setup app)?"
	echo " Type or paste the folder, e.g.  $HOME/purebasic   (just Enter to quit)"
	read -r -p " PureBasic folder: " PB
	[ -z "$PB" ] && exit 0
	PB="${PB%/}"
	PB="${PB%/compilers}"		# [ZC-LinuxDeps] the "compilers" folder itself: use the one above it
done

# 2. compile the app (threadsafe, the build runs in a thread) into Build/
mkdir -p "$SRC/Build"
echo " Compiling the Build Setup app with $PB ..."
export PUREBASIC_HOME="$PB"

if ! "$PB/compilers/pbcompiler" "$SRC/ZC_BuildSetup.pb" --thread -e "$SRC/Build/ZC_BuildSetup"; then
	echo
	echo " ****  The Build Setup app could not be compiled (see above)."
	echo " ****  SetupDarkIDE.sh does the same build in the terminal."
	exit 1
fi

# 3. start it with the source folder (the PureBasic folder to build INTO is picked in the app)
"$SRC/Build/ZC_BuildSetup" "$SRC" &
exit 0
