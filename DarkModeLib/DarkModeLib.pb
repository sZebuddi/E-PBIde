; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;[ZC-UserLib] New file - DarkMode.pbi as a PureBasic user library (PureLibrary).
;[ZC-Setup] part of the source package: purebasic-devel\DarkModeLib\ (built by SetupDarkIDE.cmd)
;
;  DarkModeLib.pb  -  builds the "DarkMode" user library from Module_DarkMode.pbi
;
;  Build it with BuildDarkModeLib.cmd (in this folder). The library goes into
;  <PureBasic>\PureLibraries\UserLibraries\DarkMode and from then on every program
;  compiled with that PureBasic can simply call:
;
;      DarkModeEnable()
;
;  No XIncludeFile needed. The library is only linked into programs that use it.
;
;  Commands (optional parameters in [ ]):
;      DarkModeEnable()                         dark theme on (Windows 10 1809+), #True if it worked
;      DarkModeIsEnabled()                      #True when the dark theme is on
;      DarkModeVersion()                        [ZC-Version] the version as a number: 300 = 0.3.0
;                                               (major * 10000 + minor * 100 + patch)
;      DarkModePause([bPause])                  #True: windows opened from now on stay light, #False: dark again
;      DarkModeSetDark(Window [, bDark])        [ZC-LiveSwitch] an open window and its gadgets light (#False)
;                                               or dark again (#True, the default) - while it stays open
;      DarkModeIsDark(Window)                   [ZC-LiveSwitch] #True when that window has the dark look
;      DarkModeCentreRequesters([bOn])          requesters open centred on their window (#False: off again)
;      DarkModeShade(lColour [, iPercent])      a program's own light tint made dark (35% of it kept by default)
;      DarkModeText(lColour)                    a program's own text colour: the dark theme text colour when on
;      DarkModeColour(iWhich)                   the theme colours, as constants can't be in a library:
;                                               0 back, 1 control, 2 text, 3 grey text, 4 border, 5 select
;      DarkModeSplitterLine([bOn])              [ZC-SplitLine] splitters: drag a grey line, resize once
;                                               when let go (#False: resize while dragging, the default)
;      DarkModeSelectionColour(Gadget, Back [, Text])
;                                               [ZC-SelColour] own colours for the selected item of a ListIcon
;                                               or Tree (Gadget -1 = all of them, Back -1 = the theme's again)
;      DarkModeFree()                           [ZC-DMFree] at the very end of the program: everything the dark
;                                               theme made (brushes, hook, libraries ...) freed again
;
;  Rules for a PureLibrary (PureBasic manual "Building a PureLibrary"): only the C backend
;  compiler can make one, no code outside procedures, optional parameters are done with
;  numbered functions (DarkModePause2 = DarkModePause with one more parameter), and it must
;  be built again with every new PureBasic version.

XIncludeFile "Module_DarkMode.pbi"   ; copied here from the IDE source by BuildDarkModeLib.cmd

;  QuickHelp  DarkModeEnable() - Dark theme for every window and gadget (Windows 10 1809+)
ProcedureDLL DarkModeEnable()
	ProcedureReturn DarkMode::Enable()
EndProcedure

;  QuickHelp  DarkModeIsEnabled() - #True when the dark theme is on
ProcedureDLL DarkModeIsEnabled()
	ProcedureReturn DarkMode::IsEnabled()
EndProcedure

;  QuickHelp  DarkModeVersion() - the DarkMode version as a number: 300 = 0.3.0 (major * 10000 + minor * 100 + patch)
ProcedureDLL DarkModeVersion()		;[ZC-Version]
	ProcedureReturn DarkMode::iVersion()
EndProcedure

;  QuickHelp  DarkModePause([Pause]) - #True: windows opened from now on stay light, #False: dark again
ProcedureDLL DarkModePause()
	DarkMode::Pause(#True)
EndProcedure

ProcedureDLL DarkModePause2(bPause.i)
	DarkMode::Pause(bPause)
EndProcedure

;  [ZC-LiveSwitch] QuickHelp  DarkModeSetDark(Window [, Dark]) - an open window light (#False) or dark again (#True)
ProcedureDLL DarkModeSetDark(iWindow.i)
	ProcedureReturn DarkMode::SetDark(iWindow, #True)
EndProcedure

ProcedureDLL DarkModeSetDark2(iWindow.i, bDark.i)
	ProcedureReturn DarkMode::SetDark(iWindow, bDark)
EndProcedure

;  [ZC-LiveSwitch] QuickHelp  DarkModeIsDark(Window) - #True when the window has the dark look
ProcedureDLL DarkModeIsDark(iWindow.i)
	ProcedureReturn DarkMode::IsDark(iWindow)
EndProcedure

;  QuickHelp  DarkModeCentreRequesters([On]) - requesters open centred on their window
ProcedureDLL DarkModeCentreRequesters()
	ProcedureReturn DarkMode::CentreRequesters(#True)
EndProcedure

ProcedureDLL DarkModeCentreRequesters2(bOn.i)
	ProcedureReturn DarkMode::CentreRequesters(bOn)
EndProcedure

;  QuickHelp  DarkModeShade(Colour [, Percent]) - a light tint made dark (Percent of it kept, 35 by default)
ProcedureDLL.l DarkModeShade(lColour.l)
	ProcedureReturn DarkMode::Shade(lColour)
EndProcedure

ProcedureDLL.l DarkModeShade2(lColour.l, iPercent.i)
	ProcedureReturn DarkMode::Shade(lColour, iPercent)
EndProcedure

;  QuickHelp  DarkModeText(Colour) - the dark theme text colour when on, else Colour
ProcedureDLL.l DarkModeText(lColour.l)
	ProcedureReturn DarkMode::Text(lColour)
EndProcedure

;  QuickHelp  DarkModeColour(Which) - theme colour: 0 back, 1 control, 2 text, 3 grey text, 4 border, 5 select
ProcedureDLL.l DarkModeColour(iWhich.i)
	
	Select iWhich
		Case 0 : ProcedureReturn DarkMode::#BackColor
		Case 1 : ProcedureReturn DarkMode::#ControlColor
		Case 2 : ProcedureReturn DarkMode::#TextColor
		Case 3 : ProcedureReturn DarkMode::#GrayText
		Case 4 : ProcedureReturn DarkMode::#BorderColor
		Case 5 : ProcedureReturn DarkMode::#SelectColor
	EndSelect
	
	ProcedureReturn 0
EndProcedure

;  [ZC-SplitLine] QuickHelp  DarkModeSplitterLine([On]) - splitters: drag a line, resize once when let go
ProcedureDLL DarkModeSplitterLine()
	DarkMode::SplitterLine(#True)
EndProcedure

ProcedureDLL DarkModeSplitterLine2(bOn.i)
	DarkMode::SplitterLine(bOn)
EndProcedure

;  [ZC-SelColour] QuickHelp  DarkModeSelectionColour(Gadget, Back [, Text]) - own selection colours (Gadget -1 = all, Back -1 = theme's)
ProcedureDLL DarkModeSelectionColour(iGadget.i, lBack.l)
	DarkMode::SelectionColour(iGadget, lBack)
EndProcedure

ProcedureDLL DarkModeSelectionColour2(iGadget.i, lBack.l, lText.l)
	DarkMode::SelectionColour(iGadget, lBack, lText)
EndProcedure

;  [ZC-DMFree] QuickHelp  DarkModeFree() - at the very end of the program: everything the dark theme made freed again
ProcedureDLL DarkModeFree()
	DarkMode::FreeAll()
EndProcedure
