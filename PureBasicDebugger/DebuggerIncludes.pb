; --------------------------------------------------------------------------------------------
;  Copyright (c) Fantaisie Software. All rights reserved.
;  Dual licensed under the GPL and Fantaisie Software licenses.
;  See LICENSE and LICENSE-FANTAISIE in the project root for license information.
; --------------------------------------------------------------------------------------------
;  [ZC-Licence] MODIFIED FILE - changed by Zeb & Claude (unofficial dark-mode IDE fork, not by Fantaisie Software).
;  Based on fantaisie-software/purebasic, branch devel, commit a4b341b of 2026-12-11 ([ZC-Merge2] merged 2026-12-17). New upstream file; our debugger includes moved in from StandaloneDebugger.pb.
;  Every change is marked [ZC-...]; see CHANGES-DarkMode.txt. Changes released under the GPL v3.
;  [ZC-Credit] Extra term for these changes (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------

; The debugger engine and its windows, without any host: included by StandaloneDebugger.pb (and
; by the unit tests in UnitTests/), which define the procedures declared for the host in DebuggerCommon.pb
; (DebuggerCallback(), Debugger_ShowLine(), FlushEvents()...). The IDE includes these files itself.

; All the variables of the debugger have to be declared
EnableExplicit

; first must of course be the shared compiling flags:
CompilerSelect #PB_Compiler_OS
  CompilerCase #PB_OS_Windows
    XIncludeFile "..\PureBasicIDE\CompilerFlags.pb"
  CompilerCase #PB_OS_Linux
    XIncludeFile "../PureBasicIDE/CompilerFlags.pb"
  CompilerCase #PB_OS_MacOS
    XIncludeFile "../PureBasicIDE/CompilerFlags.pb"
CompilerEndSelect

; next must be the debugger common file and the standalone common stuff
XIncludeFile "DebuggerCommon.pb"
XIncludeFile "Standalone_Common.pb"

XIncludeFile ".."+#Separator+"PureBasicConfigPath.pb"

; must be here to affect all OpenWindow() calls with a macro
XIncludeFile ".."+#Separator+"PureBasicIDE"+#Separator+"LinuxWindowIcon.pb"

; Gadget Size file from dialog manager
;
XIncludeFile ".." + #Separator + "GetRequiredSize.pb"

; [ZC-Merge2] moved here from StandaloneDebugger.pb (upstream #579 moved the includes into this file); same place in the list as before.
; [ZC-Merge2] the DisableExplicit lines that followed these are gone: our files comply with EnableExplicit (plan choice B).
; [ZC-DarkMode] include DarkMode.pbi (Windows only)
; dark theme for the Windows debugger: switched on after Standalone_LoadPreferences() when
; "Enable Dark Mode appearance" is ticked in the IDE preferences
CompilerIf #CompileWindows
	XIncludeFile ".." + #Separator + "PureBasicIDE" + #Separator + "Module_DarkMode.pbi"
CompilerEndIf

Global DisplayDarkMode

; [ZC-ModernAll] added 10/12/2026 - the IDE's modern look (Preferences > General > "Modern look"): flat controls, window frames
#ZC_StandaloneDebugger = 1
XIncludeFile ".." + #Separator + "PureBasicIDE" + #Separator + "ZC_Theme.pbi"
XIncludeFile ".." + #Separator + "PureBasicIDE" + #Separator + "ZC_FlatCtl.pb"

; include non-debugger files of the IDE
;
XIncludeFile ".."+#Separator+"PureBasicIDE"+#Separator+"Macro.pb"
XIncludeFile ".."+#Separator+"PureBasicIDE"+#Separator+"LinuxExtensions.pb"
XIncludeFile ".."+#Separator+"PureBasicIDE"+#Separator+"WindowsExtensions.pb"
XIncludeFile ".."+#Separator+"PureBasicIDE"+#Separator+"MacExtensions.pb"

XIncludeFile ".."+#Separator+"PureBasicIDE"+#Separator+"WindowsDebugging.pb" ; has IDE dependencies, not really needed anyway
XIncludeFile ".."+#Separator+"PureBasicIDE"+#Separator+"LinuxDebugging.pb"

XIncludeFile ".."+#Separator+"PureBasicIDE"+#Separator+"FileSystem.pb"
XIncludeFile ".."+#Separator+"PureBasicIDE"+#Separator+"Misc.pb"
XIncludeFile ".."+#Separator+"PureBasicIDE"+#Separator+"Language.pb"
XIncludeFile ".."+#Separator+"PureBasicIDE"+#Separator+"HighlightingEngine.pb"

; include shared debugger files
;
XIncludeFile "Misc.pb"
XIncludeFile "VariableGadget.pb"
XIncludeFile "ZC_PaintLog.pb"		; [ZC-PaintLog] blank-while-dragging log (Windows), #ZC_PaintLog = 0 to switch off  [ZC-Merge2] moved here from StandaloneDebugger.pb
XIncludeFile "Communication_PipeWindows.pb"
XIncludeFile "Communication_PipeUnix.pb"
XIncludeFile "Communication.pb"
XIncludeFile "DebugOutput.pb"
XIncludeFile "AsmDebug.pb"
XIncludeFile "MemoryViewer.pb"
XIncludeFile "VariableDebug.pb"
XIncludeFile "History.pb"
XIncludeFile "DataBreakPoints.pb"
XIncludeFile "WatchList.pb"
XIncludeFile "LibraryViewer.pb"
XIncludeFile "Profiler.pb"
XIncludeFile "Purifier.pb"
XIncludeFile "DebuggerGUI.pb"

; Plugins for LibraryViewer
XIncludeFile "Plugin_Image.pb"
XIncludeFile "Plugin_Xml.pb"
