; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-FlowDock] New file - added by Zeb & Claude, 2026-11-16
;  Last updated : 16/11/2026 23:45 UK   (version 2 [ZC-FlowDockDPI] the window fills the tab with display scaling on);  16/11/2026 23:15 UK   (version 1)
;
;  The Flow Chart docked in the Tools panel: a "Flow" tool (Preferences > Tools Panel: add "Flow Chart
;  (docked)"). Its tab has a button; pressed, the Flow Chart window (ZC_FlowChart.pb, untouched) is
;  opened if it isn't and put inside the tab, without its frame, and it fills the tab as the panel is
;  resized. Taking the tool off the panel (or closing the IDE) puts the window back as a normal one and
;  closes it, so its saved place stays sensible.
;  Windows only (a window put inside another is a Windows call); elsewhere the tab says to use
;  Tools > Flow Chart. The chart's keys (F = follow etc.) need its own window, so they work undocked.
;  Included by PureBasic.pb after ZC_FlowChart.pb.
; --------------------------------------------------------------------------------------------

Global iZCFlowDockBox.i		; the tab's container (#PB_Any)
Global iZCFlowDockBtn.i		; "Show the Flow Chart here" (Windows) / the note (elsewhere)
Global bZCFlowDocked.b		; #True = the Flow Chart window is inside the tab
Global iZCFlowDockStyle.i	; the window's style before it went in (put back when it comes out)

; the Flow Chart window still inside the tab? (it may have been closed by Tools > Flow Chart)
Procedure.b bZC_FlowDock_Check()

	If bZCFlowDocked And IsWindow(#WINDOW_FlowChart) = 0
		bZCFlowDocked = #False
	EndIf

	If IsGadget(iZCFlowDockBtn)
		HideGadget(iZCFlowDockBtn, bZCFlowDocked)
	EndIf

	ProcedureReturn bZCFlowDocked
EndProcedure

; the Flow Chart window into the tab
Procedure ZC_FlowDock_In()
	CompilerIf #CompileWindows
		Protected iHwnd.i

		If IsGadget(iZCFlowDockBox) = 0 Or bZC_FlowDock_Check()
			ProcedureReturn
		EndIf

		If ZCFlow::bIsOpen() = #False
			ZC_FlowChartOpen()
		EndIf

		If ZCFlow::bIsOpen() = #False Or IsWindow(#WINDOW_FlowChart) = 0
			ProcedureReturn											; nothing to chart (no code open)
		EndIf

		iHwnd				= WindowID(#WINDOW_FlowChart)
		iZCFlowDockStyle	= GetWindowLongPtr_(iHwnd, #GWL_STYLE)
		SetWindowLongPtr_(iHwnd, #GWL_STYLE, (iZCFlowDockStyle & ~(#WS_POPUP | #WS_CAPTION | #WS_THICKFRAME | #WS_SYSMENU | #WS_MINIMIZEBOX | #WS_MAXIMIZEBOX)) | #WS_CHILD)
		SetParent_(iHwnd, GadgetID(iZCFlowDockBox))
		SetWindowPos_(iHwnd, 0, 0, 0, DesktopScaledX(GadgetWidth(iZCFlowDockBox)), DesktopScaledY(GadgetHeight(iZCFlowDockBox)), #SWP_NOZORDER | #SWP_FRAMECHANGED | #SWP_SHOWWINDOW)	; [ZC-FlowDockDPI] changed - Windows counts real pixels: scaled (it filled 80% at 125%)
		bZCFlowDocked = #True
		bZC_FlowDock_Check()
	CompilerEndIf
EndProcedure

; the Flow Chart window out of the tab, back as a normal window, then closed
Procedure ZC_FlowDock_Out()
	CompilerIf #CompileWindows
		Protected iHwnd.i

		If bZC_FlowDock_Check() = #False
			ProcedureReturn
		EndIf

		iHwnd = WindowID(#WINDOW_FlowChart)
		SetParent_(iHwnd, 0)
		SetWindowLongPtr_(iHwnd, #GWL_STYLE, iZCFlowDockStyle)
		SetWindowPos_(iHwnd, 0, DesktopScaledX(WindowX(#WINDOW_Main) + 60), DesktopScaledY(WindowY(#WINDOW_Main) + 60), DesktopScaledX(900), DesktopScaledY(640), #SWP_NOZORDER | #SWP_FRAMECHANGED | #SWP_HIDEWINDOW)	; [ZC-FlowDockDPI] changed - scaled too
		bZCFlowDocked = #False
		ZC_FlowChartClose()											; it saves this normal place
	CompilerEndIf
EndProcedure

Procedure ZC_FlowDock_CreateFunction(*Entry.ToolsPanelEntry)
	iZCFlowDockBox = ContainerGadget(#PB_Any, 0, 0, 0, 0)

	CompilerIf #CompileWindows
		iZCFlowDockBtn = ButtonGadget(#PB_Any, 10, 10, 220, 28, "Show the Flow Chart here")
	CompilerElse
		iZCFlowDockBtn = TextGadget(#PB_Any, 10, 10, 260, 40, "Docking needs Windows - use Tools > Flow Chart")
	CompilerEndIf

	CloseGadgetList()
	bZCFlowDocked = #False
EndProcedure

Procedure ZC_FlowDock_DestroyFunction(*Entry.ToolsPanelEntry)
	ZC_FlowDock_Out()
	iZCFlowDockBox = 0
	iZCFlowDockBtn = 0
EndProcedure

Procedure ZC_FlowDock_ResizeHandler(*Entry.ToolsPanelEntry, PanelWidth, PanelHeight)

	If IsGadget(iZCFlowDockBox)
		ResizeGadget(iZCFlowDockBox, 0, 0, PanelWidth, PanelHeight)

		If bZC_FlowDock_Check()
			ResizeWindow(#WINDOW_FlowChart, 0, 0, PanelWidth, PanelHeight)	; it lays its chart out again itself
		EndIf

	EndIf

EndProcedure

Procedure ZC_FlowDock_EventHandler(*Entry.ToolsPanelEntry, EventGadgetID)

	If EventGadgetID = iZCFlowDockBtn
		ZC_FlowDock_In()
	EndIf

EndProcedure

; the tool made available to the Tools panel (as Issues.pb does)
Global stZCFlowDockVT.ToolsPanelFunctions

stZCFlowDockVT\CreateFunction	= @ZC_FlowDock_CreateFunction()
stZCFlowDockVT\DestroyFunction	= @ZC_FlowDock_DestroyFunction()
stZCFlowDockVT\ResizeHandler	= @ZC_FlowDock_ResizeHandler()
stZCFlowDockVT\EventHandler		= @ZC_FlowDock_EventHandler()

AddElement(AvailablePanelTools())
AvailablePanelTools()\FunctionsVT			= stZCFlowDockVT
AvailablePanelTools()\NeedDestroyFunction	= 1
AvailablePanelTools()\ToolID$				= "ZCFlowDock"
AvailablePanelTools()\PanelTitle$			= "ZCFlowShort"
AvailablePanelTools()\ToolName$				= "ZCFlowLong"
