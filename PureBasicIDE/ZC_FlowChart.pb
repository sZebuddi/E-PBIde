; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
; [ZC-FlowChart] New file - not part of the official PureBasic source. Added by Zeb & Claude.
; Last updated:	29/11/2026 14:45 UK   ([ZC-FlowQuarterArrows] version 19 half as many direction arrows again: #ChevronGap 360, the trace every 160);
;				29/11/2026 (earlier)   ([ZC-FlowHalfArrows] version 18 half as many direction arrows: along the lines (#ChevronGap 180) and
;				along the trace and its trail (every 80 units), in the Web view too);  29/11/2026 14:00 UK   ([ZC-FlowZoomPct] version 17 the zoom % at the bottom right, as in the Web view);  29/11/2026 13:05 UK   ([ZC-FlowStillAll] version 16 the whole chart in view: the view stays still while tracing (canvas and Web
;				view, Follow too); the web pages' chart box fixed (its left part was cut off));  29/11/2026 12:30 UK   ([ZC-FlowTrace] version 15 stage 2 of the WebView Flow Chart: the debugger's trace in the Web view - the shape
;				it is on lit up and drawn bigger, the way it came (green / red / cyan, the older steps fading), a statement box's "2/4"
;				step circle, the view sliding only when the shape is near an edge; the Web button is remembered (ZC_FlowChart.prefs));
;				28/11/2026 22:38 UK   ([ZC-FlowWebView] version 14 stage 1 of the WebView Flow Chart: the Web button draws the chart in this window
;				with the Presentation page in a calm "work" mode (SVG: smooth zoom / pan, sharp at any size, click = show in editor,
;				double-click = go into, Fit / 100% / Top / Legend / F5 / F11 / Backspace / Esc work there too); the canvas stays
;				for the map, the debugger's trace and when the button is up);  26/11/2026 21:22 UK   ([ZC-FlowWeb] version 13 the Presentation view: the chart as a glowing, animated SVG in a WebView
;				window - zoom, pan, Tour, Clean mode, Save SVG / PNG 4K - the Present button / F11; page ZC_FlowPresent.html);
;				25/11/2026 09:14 UK   ([ZC-DlgLang] version 12 the window's texts in the IDE's language);  2026-11-20 15:40 UK   (version 11) [ZC-FlowStepLine2] the lit-up statement in amber, outlined, with a bigger
;				arrow (the blue band was hard to see on the blue box).  2026-11-20 15:20 UK   (version 10) [ZC-FlowStepLine] while the debugger steps through a statement box,
;				the line(s) of the statement it is on are lit up inside the box (a band + a small arrow on the left), also in
;				the magnified box drawn over it (DrawCurrentBig - that is why the first try showed nothing).
;				2026-11-20 14:10 UK   (version 9) [ZC-FlowTronArc2] trace arcs between two shapes side by side: flatter,
;				and the way back (right to left) goes under the shapes, so the two ways no longer lie on top of each other.
;				2026-11-20 10:30 UK   (version 8) [ZC-FlowChevrons] small arrow heads along the longer lines, so the way
;				the flow goes can be seen at a glance (not only at the end of a line).  2026-11-15 17:10 UK   (version 7) [ZC-FlowAlignEq] in a box, the = of neighbouring lines is lined up in one
;				column, as the Code Styler does in the source.  2026-11-14 12:50 UK   (version 6) [ZC-FlowSpeed] a source from the editor is split into lines in one pass (it took
;				up to 40 s for a big one).  2026-11-14 11:00 UK   (version 5) [ZC-VerTitle] the version in the window title (ZCFlow::#Version$, ZCFlow::sTitleTail).  2026-11-13 UK   [ZC-FlowWord] bShowProc(); [ZC-RetType] IsOpen() -> bIsOpen().  2026-11-10 [ZC-Audit] audit fixes (fonts freed safely, bDark / bFixed .b, AddFileNode depth stop).  [ZC-Tools] the IDE side is left out when the standalone tool includes this file (#ZC_Tool).  Before: 2026-11-03 22:45 UK   [ZC-FlowAutoOpen2] opens at the first traced line; Follow on the F key  [ZC-FlowFollowMode]
; [ZC-FlowTronArc] 2026-11-02 a travel line between two shapes side by side arcs over the top (it ran straight
;                through the middle of them); the step circle of the box the debugger is in is about twice the
;                size, with bold numbers and a light / dark green ring.
; [ZC-FlowLegendTrace] 2026-11-02 the legend shows the trace: green / red / cyan travel lines, the step
;                circle, and the selected shape's light / dark / light green frame.
; [ZC-FlowTronBranch] 2026-11-02 the travelled path says what a decision did: green when an If was true
;                (Yes), a loop went round or a Case was taken; red when an If was false (No) or a loop ended;
;                cyan for every other step. It is a solid line with an arrow head every 20 units showing the
;                direction (was a dashed red line).
; [ZC-FlowTronReset] 2026-11-02 the red travelled path and the step progress are cleared when a debug run
;                starts or ends - a new run drew a red line from its first shape to where the last one stopped.
; [ZC-FlowStepsNow] 2026-11-02 while tracing / stepping through a statement box, its circle shows how far
;                the debugger has got: "2/4" = on its 2nd step of 4.
; [ZC-FlowSteps] 2026-11-02 a statement box holding more than one line gets a small circle on its top
;                right corner with the number of steps the debugger takes through it (its source lines).
;                [ZC-FlowSelBands] bands now 2.5 | 2 | 2.5 (light stroke 7 wide, dark 2 wide).
; [ZC-FlowSelBands] 2026-11-02 the selected / traced shape's frame is three bands: light green 3.5, dark
;                green 3, light green 3.5 (a light stroke 10 wide with the dark one 3 wide down its middle).
; [ZC-FlowSelDark] 2026-11-02 the selected / traced shape's frame is Zeb's dark green $095302 (RGB 9,83,2),
;                drawn thicker; its bold italic text stays in the normal text colour so it can be read.
; [ZC-FlowOpen] 2026-11-02 the chart is centred in the canvas when the window opens (it was laid out
;                before the window had its final size, so it sat off to one side).
; [ZC-FlowTreeFit] 2026-11-02 the procedure list: a fixed-width font (so the line numbers line up), and the
;                pane only as wide as the deepest indent + longest name + 2 + the line number.
; [ZC-FlowStrong] 2026-11-02 stronger shape colours on the dark theme (they were too pale and ran into each
;                other); the selected shape uses the Tools panel's front colour from Preferences.
; [ZC-FlowTronRed] 2026-11-02 the travelled path (connector and dashed arrow) is bright red, to catch the eye
;                (brighter than the dull red of the ProcedureReturn shapes, so it isn't taken for one).
; [ZC-FlowSelColor] 2026-11-02 the selected / traced shape's frame and text use the editor's normal text
;                colour from Preferences (the green of variable names in Zeb's theme) instead of yellow.
; [ZC-FlowSelText] 2026-11-02 the selected / traced shape's text is bold italic in the highlight colour
;                (made a little smaller if it wouldn't fit the shape).
; [ZC-FlowTronZoom] 2026-11-02 when the trace (or a Step) moves into another procedure's chart, the
;                zoom you set is kept (BuildChart() used to go back to 100%).
; [ZC-FlowTronMain] 2026-11-02 a traced line in a file's main code (not in a procedure) now shows that
;                file's "(main code)" chart - mFileMain() holds the file's first entry, which is its first
;                procedure when the main code comes after the procedures, so the old chart stayed up.
; [ZC-FlowTronPath] 2026-11-02 while the debugger traces, the way from the last shape to the current one
;                is drawn green: the connector itself when it is the next shape down, otherwise a green
;                curved arrow (into a branch, back up a loop) - so the direction of travel can be seen.
; [ZC-FlowTronFix] 2026-11-02 the standalone debugger gives the main file as a relative name (e.g.
;                "MyProg.pb"): TraceLine() now finds the chart's own file for it (sChartFile()), and says in
;                the status line when a traced line isn't in the chart.
; [ZC-FlowTron] 2026-11-02 Flow Chart Trace: when the debugger stops at a line (a Step, a breakpoint, or
;                every line while tracing), an open Flow Chart shows that procedure's chart and picks out
;                the line's shape - the IDE debugger directly, the standalone debugger through WM_COPYDATA.
; [ZC-FlowFont] 2026-11-01 the font is chosen in Preferences > Editor > Fonts ("Flow chart font");
;                not chosen = DejaVu Sans Mono, or Consolas if DejaVu isn't installed. Used for the
;                chart, legend and map; the procedure list gets it 1 pt smaller.
; [ZC-FlowDpi] 2026-11-01 "100%" is 100% of the Windows display scaling: at 125% the chart's shapes
;                and text are as big as the rest of the IDE (they were drawn in plain pixels, so
;                a size smaller). The zoom limits and the map's zoom steps scale the same way.
; [ZC-FlowLegend] 2026-11-01 a legend: the key to the shapes and colours of the flow chart (and of
;                the map), over the top-right corner of the chart. Legend button / F1 shows / hides it.
; [ZC-FlowMerge] 2026-11-01 the ZC_DebugTime() call is only compiled where Common.pb has it, so this
;                same file works in the main copy (no [ZC-DebugLog]) and the rust copy.
; [ZC-FlowVar] 2026-11-01 Ctrl+Shift+J (Tools > Flow Chart at Variable): the flow chart of the
;                procedure the variable selected in the Variable Viewer panel is in, with the
;                shape of its line picked out. Ctrl+Shift+G now picks out the cursor line's shape too.
; [ZC-FlowZoom] 2026-10-31 on the map, zooming in on a procedure (Ctrl+Wheel past 150%) opens its
;                flow chart in place, on top of its box; zooming out closes it again.
; [ZC-FlowMap] 2026-10-31 Map button: the whole project as file boxes holding procedure boxes,
;                with arrows for the calls. Zoomed out = files only; zoom in = their procedures.
;                Click = select (green = calls, orange = called by), double-click = its flow chart.
; [ZC-FlowFile] 2026-10-31 clicking a file in the tree charts that whole file: its main code
;                with the main code of its includes spliced in, as "(whole program)" does.
; [ZC-FlowTree] 2026-10-31 the tree is laid out like the project: main file with its includes
;                nested under it, then the other project files, then the open files that
;                are not in the project (each with their own includes).
; Needs:		ZC_FlowChart.xml in the same folder (IncludeBinary)
;
; Tools > Flow Chart: the PBFlow flow chart viewer, built into the IDE.
;  - Charts the project (main file + its includes + the other project files),
;    or the active source with its includes when no project is open.
;  - Files open in the editor are charted from the editor, so unsaved changes show.
;  - Opens on the procedure holding the editor cursor.
;  - Double-click a shape: include = its file's chart, call = that procedure's chart,
;    anything else = show the line in the editor. Right-click = show the line in the editor.
;  - Refresh / F5 = chart the code again after editing it (same chart, same zoom and place).
;  - Back / Backspace = previous chart. Esc closes the window.
;
; The viewer is the module ZCFlow (its own names, so nothing clashes with the IDE);
; the ZC_FlowChart...() procedures at the end are the IDE side.
; All its PB objects are #PB_Any, except the window: #WINDOW_FlowChart (Common.pb).
; --------------------------------------------------------------------------------------------

DeclareModule ZCFlow
	#Untitled$ = "<untitled>"										; name used for a source never saved
	#Version$	= "19"												; [ZC-FlowQuarterArrows] 19 half as many arrows again; [ZC-FlowHalfArrows] 18 half as many direction arrows; [ZC-FlowZoomPct] 17 the zoom %; [ZC-FlowStillAll] 16 still while the whole chart is in view; [ZC-FlowTrace] 15 the debugger's trace in the Web view, the Web button remembered; [ZC-FlowWebView] 14 the chart drawn by a WebView in the window (Web button); [ZC-FlowWeb] 13 the Presentation view (WebView);												; [ZC-DlgLang] 12 the window texts in the IDE language; [ZC-VerTitle] Flow Chart's version (+ 1 each change): 1 the first, 2 [ZC-FlowAutoOpen2] 03/11,
																	; 3 [ZC-Audit] / [ZC-Tools] 10/11, 4 [ZC-FlowWord] 13/11, 5 the version in the title,
																	; 6 [ZC-FlowSpeed] 14/11 the editor's text split in one pass,
																	; 7 [ZC-FlowAlignEq] 15/11 the = of a box's lines lined up,
									; 8 [ZC-FlowChevrons] 20/11 small direction arrows along the lines,
									; 9 [ZC-FlowTronArc2] 20/11 side-by-side trace arcs flatter, the way back underneath,
									; 10 [ZC-FlowStepLine] 20/11 the statement the debugger is on lit up inside its box,
									; 11 [ZC-FlowStepLine2] 20/11 that line in amber, outlined, bigger arrow,
									; 12 [ZC-DlgLang] 25/11 the window texts in the IDE language, 13 [ZC-FlowWeb] 26/11 the Presentation view
	Global sTitleTail.s												; [ZC-VerTitle] after the version in the title: set by E-PBIde ("  [DEBUG]") or the tool ("  (tool v4)")

	Prototype.i ProtoGetText(sFile.s, *Out.String)				; #True + text if the file is open in the editor
	Prototype	ProtoJump(sFile.s, iLine.i)						; show that line in the editor
	Prototype	ProtoVarPick(sText.s, sFile.s, iLine.i)			; [ZC-VarPick] pick a name of this code in the Variable Viewer panel
	Prototype.i	ProtoCatchXML(iXml.i, *pXml, iSize.i)			; [ZC-DlgLang] added - CatchXML() with the texts in the IDE's language
	Global		gpCatchXML.ProtoCatchXML					; [ZC-DlgLang] added - set by E-PBIde to iZC_DlgLang_CatchXML() (0 = plain CatchXML(), as in the tool)

	Declare		Show(sMain.s, List liFiles.s(), List liOpen.s(), sRoot.s, sCursorFile.s, iCursorLine.i, iParentWin.i, *GetText, *Jump)	; [ZC-FlowTree] + liOpen(), sRoot
	Declare		Events(iEvent.i)
	Declare		Close()
	Declare.b	bIsOpen()	; [ZC-RetType] was .i IsOpen()
	Declare		SetFont(sName.s, iSize.i)									; [ZC-FlowFont] the font from Preferences, used when the window opens
	Declare		SetSelColor(iColor.i)										; [ZC-FlowSelColor] colour of the selected shape (RGB, -1 = the theme's)
	Declare		TraceLine(sFile.s, iLine.i)								; [ZC-FlowTron] the debugger is at this line: show its shape
	Declare		TraceReset()												; [ZC-FlowTronReset] a debug run started / ended: forget the travelled path
	Declare		SetVarPick(*VarPick)										; [ZC-VarPick] the IDE's ZC_VarPickFromText()
	Declare		FollowFile(sFile.s, iLine.i)								; [ZC-FlowFollow] the editor shows this file: show its chart
	Declare.b	bShowProc(sName.s)									; [ZC-FlowWord] show the chart of the procedure with this name
	Declare		FreeAll()											; [ZC-FlowFree] a program that is ending: frees everything (the standalone tool)
	Declare		SetPrefsFile(sFile.s)								; [ZC-FlowTrace] where the Web button is remembered ("" = not kept: the standalone tool)
EndDeclareModule

Module ZCFlow
	EnableExplicit

	#MenuBase		= 1000	; first popup menu item id (menu events only reach this window)
	#MenuEscape		= 999	; Esc closes the window
	#MenuRefresh	= 998	; F5 = Refresh
	#MenuLegend		= 997	; [ZC-FlowLegend] F1 = show / hide the legend
	#MenuPulse		= 996	; [ZC-FlowPulse] F2 = pulse on the flow line on / off  [ZC-FlowGlide] and the glide + arrival ring
	#MenuPresent	= 994	; [ZC-FlowWeb] F11 = the Presentation view
	#MenuBack		= 993	; [ZC-FlowWebView] Backspace in the WebView view = Back
	#MenuFollow		= 995	; [ZC-FlowFollowMode] the F key = Follow (the view slides with the flow) / Still (the chart keeps still)
	#FollowTau		= 700.0	; [ZC-FlowFollowMode] Follow: how softly the view catches up with the traced shape (ms)
	#EntryMs		= 3000	; [ZC-FlowFollowMode] how long the "came in from there" arrow shows after a change of chart
	#PulseMs		= 1100	; [ZC-FlowPulse] time for one pulse to run from start to end of the line
	#PulseMinMs		= 33	; [ZC-FlowPulse] fastest frame rate (about 30 a second)
	#GlideMs		= 3600	; [ZC-FlowGlide] time for the view to slide to the next picked shape  [ZC-FlowScroll] was 260  [ZC-FlowSlow] was 450  [ZC-FlowNoBars] was 1800
	#FlashMs		= 450	; [ZC-FlowGlide] time for the arrival ring to swell out and fade
	#TrailMax		= 16	; [ZC-FlowTrail] steps before the current one shown as a fading trail  [ZC-FlowFadeLong] was 8
	#PopMs			= 300	; [ZC-FlowTrail] time for the step counter's pop when its number goes up
	#StartScale		= 2.0	; [ZC-FlowStartBig] text size of the Start oval (the procedure name) - 2 = twice the chart text
	#FadeMs			= 700	; [ZC-FlowXFade] time for the change of chart  [ZC-FlowFadeIO] 700: the first half fades the old one out, the second half fades the new one in (was 500, a cross-fade)
	#CurScale		= 1.2	; [ZC-FlowCurBig] the shape the debugger is on is drawn this much bigger (at 100% zoom)  [ZC-FlowSlow] was 1.6
	#CurScaleMax	= 4.0	; [ZC-FlowCurBig] ... and at most this much bigger when zoomed out
	#BoostMax		= 3.0	; [ZC-FlowCurBig] zoomed out, trace lines / arrow heads grow by up to this much
	#TimerSize		= 1		; window timer: size check + coalesced redraws
	#TreeDepths		= 6		; [ZC-FlowTree] line numbers line up in the tree down to this depth
	#MapGap			= 10	; [ZC-FlowMap] space between procedure boxes
	#MapFileGap		= 60	; [ZC-FlowMap] space between file boxes
	#MapDetailZoom	= 0.45	; [ZC-FlowMap] from this zoom on, files show their procedures
	#MapMaxFaint	= 6000	; [ZC-FlowMap] more calls than this: only the selected box's are drawn
	#MapColOut		= $FF78C850	; [ZC-FlowMap] RGBA(80, 200, 120, 255) - green: what it calls
	#MapOpenZoom	= 1.5	; [ZC-FlowZoom] zoomed in this far on the map, the procedure under the mouse opens in place
	#MapColIn		= $FF3C96F0	; [ZC-FlowMap] RGBA(240, 150, 60, 255) - orange: what calls it

	; node types
	Enumeration
		#NT_Start
		#NT_End
		#NT_Process
		#NT_Label
		#NT_Return
		#NT_Jump
		#NT_If
		#NT_Select
		#NT_Case
		#NT_Loop
		#NT_Repeat
		#NT_Include
	EndEnumeration

	; layout (chart units = pixels at 100%)
	#GapY			= 72	; [ZC-FlowGap] vertical space between shapes - 3 x (was 24, then 5 x = 120, 4 x = 96)
	#GapX			= 36
	#PadX			= 12
	#PadY			= 7
	#LoopGap		= 22
	#Margin			= 40
	#FontPx			= 13
	#MaxBoxLines	= 10
	#MaxChars		= 64
	#LineW			= 1.3
	#ChevronGap		= 360		; [ZC-FlowChevrons] distance between the small direction arrows along a line  [ZC-FlowHalfArrows] 180: half as many (was 90)  [ZC-FlowQuarterArrows] 360: half again
	#ChevronMin		= 70		; [ZC-FlowChevrons] a shorter line gets none (its end arrow is enough)
	#ChevronEnd		= 34		; [ZC-FlowChevrons] kept clear of each end (and of the end arrow head)

	#IdentChars$	= "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_"
	#NoLabelWords$	= "|ELSE|DEFAULT|REPEAT|FOREVER|WEND|NEXT|ENDIF|ENDSELECT|BREAK|CONTINUE|END|RETURN|FAKERETURN|PROCEDURERETURN|ENDPROCEDURE|ENDSTRUCTURE|ENDENUMERATION|ENDINTERFACE|ENDDATASECTION|ENDMACRO|ENDIMPORT|ENDMODULE|ENDDECLAREMODULE|ENDWITH|COMPILERELSE|COMPILERENDIF|COMPILERDEFAULT|COMPILERENDSELECT|"


	; ----------------------------------------------------------------------
	; Structures
	; ----------------------------------------------------------------------

	Structure stStmt
		sText.s				; one logical statement (comments removed)
		iLine.i				; source line it starts on
		sTarget.s
		sFile.s
	EndStructure

	Structure stProc
		sName.s
		sHeader.s			; "Procedure.s sName(...)" line, shown in the Start shape
		sFile.s
		iLine.i
		iEndLine.i			; EndProcedure line (to find the procedure holding the cursor)
		List liStmt.stStmt()
	EndStructure

	Structure stMapBox				; [ZC-FlowMap] a file or procedure box on the map
		sText.s
		iProc.i						; its entry in liProcs() (a file: its "(whole file)" entry), -1 = none
		iFile.i						; file box it is in
		bMain.b						; #True = a file's main code
		iLines.i
		iFirst.i					; a file: its first procedure box and how many
		iCount.i
		iCallsOut.i
		iCallsIn.i
		fX.f
		fY.f
		fW.f
		fH.f
	EndStructure

	Structure stMapEdge				; [ZC-FlowMap] box iFrom calls box iTo
		iFrom.i
		iTo.i
	EndStructure

	Structure stFile				; [ZC-FlowTree] one loaded file, for the tree
		sPath.s
		sParent.s					; file whose IncludeFile brought it in ("" = a root file)
		iGroup.i					; 0 = project / main, 1 = open in the IDE but not in the project
	EndStructure

	; Nodes are linked by array INDEX (no pointers) - -1 = none
	Structure stHist
		iProc.i
		fZoom.f
		fPanX.f
		fPanY.f
	EndStructure

	Structure stNode
		iType.i
		sFile.s
		sText.s
		sFoot.s				; Repeat: Until condition
		iLine.i
		iLine2.i			; Repeat: Until / ForEver line
		iFlag.i				; Repeat: #True = ForEver    Case: #True = Default
		iFirst.i			; first node of body (If: Yes branch)
		iNext.i				; next node in the same sequence
		iAlt.i				; If: first node of No branch
		iFalls.i			; #True if flow continues below this node
		fTW.f				; text size
		fTH.f
		fBW.f				; shape size
		fBH.f
		fTW2.f				; Repeat footer text / shape size
		fTH2.f
		fBW2.f
		fBH2.f
		fL.f				; block extent left / right of its axis, total height
		fR.f
		fH.f
		fAux.f				; If: No column offset   Case: column offset   Loop/Repeat: body height   Select: tallest column
		fX.f				; where it was drawn (axis x, top y) - used for clicks
		fY.f
		fY2.f				; Repeat footer top
		iSteps.i			; [ZC-FlowSteps] statement box: source lines in it (= debugger steps through it)
		iLastSrc.i			; [ZC-FlowSteps] the source line of its last statement
		sSrcLines.s			; [ZC-FlowStepsNow] its source lines, "|12|13|15|"
		sTextSrc.s			; [ZC-FlowStepLine] the source line of each text line in the box, "|12|12|13|" (a : b gives two)
	EndStructure

	; ----------------------------------------------------------------------
	; Globals
	; ----------------------------------------------------------------------

	Global NewList liProcs.stProc()
	Global Dim aStmts.stStmt(0)
	Global Dim aNodes.stNode(255)

	Global iStmtCount.i, iPos.i, iNodeCount.i
	Global iRoot.i			= -1
	Global iSel.i			= -1
	Global fSeqL.f, fSeqR.f, iSeqFalls.i
	Global fChartL.f, fChartR.f, fChartH.f
	Global fZoom.f			= 1.0
	Global fDpi.f			= 1.0	; [ZC-FlowDpi] display scaling (1.25 at 125%): fZoom = fDpi is "100%"
	Global fPanX.f, fPanY.f, fLineH.f
	Global iCanvasW.i, iCanvasH.i
	Global bDragging.b, bDragMoved.b
	Global iDragX.i, iDragY.i, fDragPanX.f, fDragPanY.f
	Global sFilePath.s
	Global iCurProc.i		= -1
	Global iMissing.i
	Global sTreeSample.s
	Global NewMap mLoaded.i()
	Global NewMap mProcIdx.i()
	Global NewMap mFileWhole.i()			; [ZC-FlowFile] LCase file path -> its "(whole file)" entry
	Global NewMap mFileMain.i()
	Global NewList liHist.stHist()
	Global Dim aTreeProc.i(0)
	Global Dim aProcTree.i(0)
	Global NewList liWhole.stStmt()
	Global NewMap mSpliced.i()
	Global Dim aMenuProc.i(31)
	Global bNeedRedraw.b
	Global iWin.i			= -1	; flow chart window (#WINDOW_FlowChart), -1 = closed
	Global iDlg.i, iXml.i, iFontChart.i, iFontTree.i, iMenuCalls.i
	Global iFontChartSel.i				; [ZC-FlowSelText] bold italic, for the selected / traced shape's text
	Global iFontChartBold.i				; [ZC-FlowTronArc] bold, for the step circle of the box the debugger is in
	Global qFlowOpened.q				; [ZC-FlowOpen] when the window opened: size changes soon after it centre the chart
	Global iTreeDepthMax.i = 2			; [ZC-FlowTreeFit] deepest procedure line in the tree (its indent level)
	Global iTreeDigits.i = 4			; [ZC-FlowTreeFit] digits of the biggest line number
	Global bKeepZoom.b					; [ZC-FlowTronZoom] the next BuildChart() keeps the zoom
	Global sFontName.s = "Consolas", iFontSize.i = 10	; [ZC-FlowFont] set by SetFont() from the Preferences choice
	Global iSelColor.i = -1								; [ZC-FlowSelColor] set by SetSelColor() from the IDE's colours, -1 = the palette's
	Global iBtnOpen.i, iBtnRefresh.i, iBtnBack.i, iBtnFit.i, iBtnZoom100.i, iBtnTop.i, iTxtFile.i
	Global iBtnLegend.i, bLegend.b = #True	; [ZC-FlowLegend] the legend is shown until it is switched off (kept while the IDE runs)
	Global iSplit.i, iTreeProcs.i, iChartPane.i, iCanvasHost.i, iCanvas.i, iScrollV.i, iScrollH.i, iTxtStatus.i
	Global iWinX.i, iWinY.i, iWinW.i, iWinH.i	; last window place (kept while the IDE runs)
	Global pGetText.ProtoGetText			; IDE: text of a file open in the editor
	Global pJump.ProtoJump					; IDE: show a file + line in the editor
	Global pVarPick.ProtoVarPick			; [ZC-VarPick] IDE: pick a name in the Variable Viewer panel
	Global bSetMode.b						; #True = files given by the IDE, #False = opened from disk
	Global sSetMain.s, sSetCursor.s, iSetLine.i
	Global NewList liSetFiles.s()
	Global NewList liSetOpen.s()		; [ZC-FlowTree] open files that are not in the project
	Global NewList liFileTree.stFile()	; [ZC-FlowTree] every file read, in load order (liFiles is used by local lists)
	Global sRootName.s					; [ZC-FlowTree] "Project: name" heading of the tree
	Global Dim aMapBox.stMapBox(0)		; [ZC-FlowMap] procedure boxes
	Global Dim aMapFile.stMapBox(0)		; [ZC-FlowMap] file boxes
	Global Dim aMapEdge.stMapEdge(0)	; [ZC-FlowMap] calls
	Global Dim aMapBoxOf.i(0)			; [ZC-FlowMap] liProcs() entry -> its box, -1 = none
	Global NewMap mMapEdge.i()			; [ZC-FlowMap] "from,to" -> 1, so each call is kept once
	Global NewMap mMapFileEdge.i()		; [ZC-FlowMap] "file,file" -> how many calls
	Global iMapBoxes.i, iMapEdges.i, iMapFiles.i, iBtnMap.i
	Global iMapSel.i		= -1		; [ZC-FlowMap] selected procedure box
	Global iMapSelFile.i	= -1		; [ZC-FlowMap] selected file box
	Global bMapMode.b, bMapBuilt.b, bMapViewSet.b
	Global fMapW.f, fMapH.f, fMapZoom.f, fMapPanX.f, fMapPanY.f
	Global fFlowZoom.f, fFlowPanX.f, fFlowPanY.f, fFlowL.f, fFlowR.f, fFlowH.f
	Global iPendingLine.i				; [ZC-FlowVar] line whose shape is picked out at the next drawing, 0 = none
	Global sPendingFile.s				; [ZC-FlowVar] its file
	Global iFlowProc.i		= -1		; [ZC-FlowZoom] the chart the flow view showed (the map can build others in place)
	Global iMapOpen.i		= -1		; [ZC-FlowZoom] procedure box whose flow chart is open in place, -1 = none
	Global iTronPrev.i		= -1		; [ZC-FlowTronPath] the shape the trace was on before (-1 = none)
	Global iTronCur.i		= -1		; [ZC-FlowTronPath] the shape the trace is on now
	Global bTronPending.b				; [ZC-FlowTronPath] the next line picked out is a traced one
	Global bTronDrawn.b					; [ZC-FlowTronPath] this drawing has already shown the way (as a connector)
	Global bPulse.b			= #True		; [ZC-FlowPulse] a light pulse runs along the flow line (F2)
	Global bPulseShown.b				; [ZC-FlowPulse] the last drawing had a flow line with a pulse on it
	Global qPulseNext.q					; [ZC-FlowPulse] ElapsedMilliseconds() when the next frame is due
	Global qTraceLast.q					; [ZC-FlowFollow] ElapsedMilliseconds() of the last trace step (the trace leads then)
	Global bBarsHidden.b				; [ZC-FlowNoBars] the scroll bars are hidden (while tracing)
	Global bFollow.b					; [ZC-FlowFollowMode] #True = Follow: the view slides with the flow; #False = Still (show inside only)
	Global bFollowGlide.b				; [ZC-FlowFollowMode] the view is catching up with the traced shape
	Global qFollowTick.q				; [ZC-FlowFollowMode] the last catch-up step
	Global iBtnFollow.i					; [ZC-FlowFollowMode] the Follow toggle button
	Global giWorkWeb.i					; [ZC-FlowWebView] added 28/11/2026 (up here: BuildChart, SetMapMode and OnTimer use them) - the WebView drawing the chart in the Flow Chart window (0 = not made yet)
	Global gbWorkWeb.b					; [ZC-FlowWebView] #True = the Web button is down (kept while the IDE runs)
	Global gbWorkShown.b				; [ZC-FlowWebView] #True = the WebView is showing now (not on the map, not without a chart)
	Global gsWorkLast.s					; [ZC-FlowWebView] the drawing it shows (the same one is not loaded again)
	Global giBtnWeb.i					; [ZC-FlowWebView] the Web button
	Global gsWorkTrace.s				; [ZC-FlowTrace] added 29/11/2026 - the trace last sent to the Web view (the same one is not sent again)
	Global gbWorkReady.b				; [ZC-FlowTrace] the Web view's page has loaded (zcPres("ready")) - a script sent before is lost
	Global gsFlowPrefs.s				; [ZC-FlowTrace] the file the Web button is kept in ("" = not kept)
	Global bEntry.b						; [ZC-FlowFollowMode] the "came in from there" arrow is shown
	Global qEntry.q						; [ZC-FlowFollowMode] when the chart changed
	Global fEntryX.f, fEntryY.f			; [ZC-FlowFollowMode] where on the screen the shape left behind was
	Global bGlide.b						; [ZC-FlowGlide] the view is sliding to a picked shape
	Global qGlideStart.q				; [ZC-FlowGlide] when the slide started
	Global iGlideDur.i		= #GlideMs	; [ZC-FlowSlow] how long this slide takes (shorter than the time between trace steps)
	Global fGlideFromX.f, fGlideFromY.f	; [ZC-FlowGlide] pan at the start of the slide
	Global fGlideToX.f, fGlideToY.f		; [ZC-FlowGlide] pan at the end of the slide
	Global iGlideProc.i		= -2		; [ZC-FlowGlide] chart the last picked shape was in (another chart = jump, no slide)
	Global iFlashNode.i		= -1		; [ZC-FlowGlide] shape the arrival ring is round, -1 = none
	Global qFlash.q						; [ZC-FlowGlide] when the ring started

	Structure stTrail					; [ZC-FlowTrail] one step of the trace: from shape, to shape, true / false / plain
		iFrom.i
		iTo.i
		iOutcome.i
	EndStructure

	Structure stGeom					; [ZC-FlowTrail] the curve of a step: start, 2 control points, end
		fX1.f
		fY1.f
		fC1X.f
		fC1Y.f
		fC2X.f
		fC2Y.f
		fX2.f
		fY2.f
	EndStructure

	Global Dim aTrail.stTrail(#TrailMax - 1)	; [ZC-FlowTrail] 0 = the step just before the current one
	Global iTrailCount.i						; [ZC-FlowTrail]
	Global iPopNow.i							; [ZC-FlowTrail] the step counter number last seen
	Global qPop.q								; [ZC-FlowTrail] when it changed
	Global bBigShown.b							; [ZC-FlowCurBig] the magnified shape was drawn (its box below, for the arrival ring)
	Global iFadeImg.i							; [ZC-FlowXFade] a picture of the chart being left, 0 = no fade
	Global qFadeStart.q							; [ZC-FlowXFade] when the fade started
	Global fBigL.f, fBigT.f, fBigW.f, fBigH.f	; [ZC-FlowCurBig]
	Global iTronLine.i					; [ZC-FlowStepsNow] the source line the debugger is on
	Global iTronOutcome.i				; [ZC-FlowTronBranch] the last step: 0 = plain, 1 = true / taken (green), 2 = false / ended (red)
	Global fOpenL.f, fOpenR.f, fOpenH.f	; [ZC-FlowZoom] its chart's size
	Global iLoadGroup.i					; [ZC-FlowTree] group of the files being read now

	Global iColBg.i, iColLine.i, iColEdge.i, iColSel.i, iColText.i, iColDim.i
	Global iColProcess.i, iColIf.i, iColSelect.i, iColCase.i, iColLoop.i, iColTerm.i
	Global iColReturn.i, iColJump.i, iColLabel.i, iColInclude.i

	; [ZC-FlowDpi] the zoom as the user sees it: 1.0 = "100%" at any display scaling
	Procedure.f fZoomRel()
		ProcedureReturn fZoom / fDpi
	EndProcedure

	; colours follow the IDE: dark when its dark mode is on, light otherwise
	Procedure SetPalette()
		Protected bDark.b

		CompilerIf #PB_Compiler_OS = #PB_OS_Windows
			bDark = DarkMode::IsEnabled()
		CompilerEndIf

		If bDark
			iColBg			= RGBA( 30,  31,  34, 255)
			iColLine		= RGBA(150, 156, 168, 255)
			iColEdge		= RGBA(120, 126, 138, 255)
			iColSel			= RGBA(255, 200,  40, 255)
			iColText		= RGBA(232, 232, 232, 255)
			iColDim			= RGBA(150, 150, 150, 255)
			iColProcess		= RGBA( 28,  92, 168, 255)	; [ZC-FlowStrong] was RGBA( 38,  62,  96, 255)
			iColIf			= RGBA(176, 120,   0, 255)	; [ZC-FlowStrong] was RGBA(104,  78,  26, 255)
			iColSelect		= RGBA(124,  58, 168, 255)	; [ZC-FlowStrong] was RGBA( 84,  52, 104, 255)
			iColCase		= RGBA( 92,  48, 132, 255)	; [ZC-FlowStrong] was RGBA( 64,  46,  82, 255)
			iColLoop		= RGBA( 20, 130,  70, 255)	; [ZC-FlowStrong] was RGBA( 32,  86,  58, 255)
			iColTerm		= RGBA( 88,  92, 102, 255)	; [ZC-FlowStrong] was RGBA( 70,  72,  78, 255)
			iColReturn		= RGBA(170,  40,  40, 255)	; [ZC-FlowStrong] was RGBA(118,  44,  44, 255)
			iColJump		= RGBA(190,  95,  20, 255)	; [ZC-FlowStrong] was RGBA(118,  72,  36, 255)
			iColLabel		= RGBA( 60,  84, 130, 255)	; [ZC-FlowStrong] was RGBA( 50,  64,  90, 255)
			iColInclude		= RGBA(  0, 128, 140, 255)	; [ZC-FlowStrong] was RGBA( 28,  88,  96, 255)
		Else
			iColBg			= RGBA(250, 250, 250, 255)
			iColLine		= RGBA( 90,  96, 108, 255)
			iColEdge		= RGBA(130, 136, 148, 255)
			iColSel			= RGBA(230, 130,   0, 255)
			iColText		= RGBA( 20,  20,  20, 255)
			iColDim			= RGBA(110, 110, 110, 255)
			iColProcess		= RGBA(214, 228, 245, 255)
			iColIf			= RGBA(250, 232, 190, 255)
			iColSelect		= RGBA(232, 214, 240, 255)
			iColCase		= RGBA(240, 228, 246, 255)
			iColLoop		= RGBA(208, 236, 218, 255)
			iColTerm		= RGBA(226, 228, 232, 255)
			iColReturn		= RGBA(246, 206, 206, 255)
			iColJump		= RGBA(250, 222, 196, 255)
			iColLabel		= RGBA(218, 226, 240, 255)
			iColInclude		= RGBA(204, 234, 238, 255)
		EndIf


		If iSelColor >= 0		; [ZC-FlowSelColor] the IDE's normal text colour (green in Zeb's theme) for the selected shape
			iColSel = RGBA(Red(iSelColor), Green(iSelColor), Blue(iSelColor), 255)
		EndIf

	EndProcedure

	; ----------------------------------------------------------------------
	; Small helpers
	; ----------------------------------------------------------------------

	Procedure.f fMax(fA.f, fB.f)
		If fA > fB : ProcedureReturn fA : EndIf
		ProcedureReturn fB
	EndProcedure

	Procedure.f fMin(fA.f, fB.f)
		If fA < fB : ProcedureReturn fA : EndIf
		ProcedureReturn fB
	EndProcedure

	; [ZC-FlowCurBig] 2026-11-03 added - zoomed out below 100%, the trace's lines, arrow heads, pulse and ring
	; are drawn bigger (1 / zoom, at most #BoostMax), so they stay easy to see on a chart fitted to the window
	Procedure.f fBoost()
		Protected fRel.f = fZoomRel()

		If fRel >= 1 Or fRel <= 0
			ProcedureReturn 1
		EndIf

		ProcedureReturn fMin(1 / fRel, #BoostMax)
	EndProcedure

	Procedure.s sClip(sText.s)
		sText = Trim(sText)
		If Len(sText) > #MaxChars
			ProcedureReturn Left(sText, #MaxChars - 3) + "..."
		EndIf
		ProcedureReturn sText
	EndProcedure

	; first identifier of a statement, upper case ("Procedure.s x(" -> "PROCEDURE")
	Procedure.s sFirstWord(sText.s)
		Protected iIdx.i, sChar.s, sWord.s
		sText = Trim(sText)

		For iIdx = 1 To Len(sText)
			sChar = Mid(sText, iIdx, 1)

			If FindString(#IdentChars$, sChar)
				sWord = sWord + sChar
			Else
				Break
			EndIf

		Next

		ProcedureReturn UCase(sWord)
	EndProcedure

	; text after the first identifier ("If a = 1" -> "a = 1")
	Procedure.s sAfterWord(sText.s)
		Protected iIdx.i
		sText = Trim(sText)
		iIdx  = 1

		While iIdx <= Len(sText) And FindString(#IdentChars$, Mid(sText, iIdx, 1))
			iIdx + 1
		Wend

		ProcedureReturn Trim(Mid(sText, iIdx))
	EndProcedure

	Procedure.i iIsIdent(sText.s)
		Protected iIdx.i
		If sText = "" Or FindString("0123456789", Left(sText, 1)) : ProcedureReturn #False : EndIf

		For iIdx = 1 To Len(sText)
			If FindString(#IdentChars$, Mid(sText, iIdx, 1)) = 0 : ProcedureReturn #False : EndIf
		Next

		ProcedureReturn #True
	EndProcedure

	; keyword used for flow parsing - Compiler* blocks map onto the normal ones
	Procedure.s sKeyword(sText.s)
		Protected sWord.s
		sText = Trim(sText)
		If Left(sText, 2) = "@@" : ProcedureReturn "@@MARK" : EndIf
		If Right(sText, 1) = ":" And FindString(sText, " ") = 0 : ProcedureReturn "@LABEL" : EndIf
		sWord = sFirstWord(sText)

		Select sWord
			Case "COMPILERIF"			: ProcedureReturn "IF"
			Case "COMPILERELSEIF"		: ProcedureReturn "ELSEIF"
			Case "COMPILERELSE"			: ProcedureReturn "ELSE"
			Case "COMPILERENDIF"		: ProcedureReturn "ENDIF"
			Case "COMPILERSELECT"		: ProcedureReturn "SELECT"
			Case "COMPILERCASE"			: ProcedureReturn "CASE"
			Case "COMPILERDEFAULT"		: ProcedureReturn "DEFAULT"
			Case "COMPILERENDSELECT"	: ProcedureReturn "ENDSELECT"
		EndSelect

		ProcedureReturn sWord
	EndProcedure

	; does a line carry on to the next one (ends with , + | ( etc.)
	Procedure.i iIsContinued(sText.s)
		Protected sLast.s
		sText = Trim(sText)
		If sText = "" : ProcedureReturn #False : EndIf
		sLast = Right(sText, 1)
		If FindString(",+|(&=-*/<>", sLast) : ProcedureReturn #True : EndIf
		If UCase(Right(sText, 4)) = " AND" Or UCase(Right(sText, 3)) = " OR" Or UCase(Right(sText, 4)) = " XOR" : ProcedureReturn #True : EndIf
		ProcedureReturn #False
	EndProcedure

	; ----------------------------------------------------------------------
	; Source reading
	; ----------------------------------------------------------------------

	; split one source line into statements: drops the ; comment,
	; splits on : (not ::), respects "strings", ~"escaped" and 'c'
	Procedure SplitStatements(sCode.s, iLine.i, List liOut.stStmt())
		Protected iIdx.i, iMode.i, iStart.i, iPieces.i, sChar.s, sPiece.s
		iIdx   = 1
		iStart = 1

		While iIdx <= Len(sCode)
			sChar = Mid(sCode, iIdx, 1)

			Select iMode

				Case 0		; plain code
					Select sChar
						Case ";"
							sCode = Left(sCode, iIdx - 1)
							Break
						Case #DQUOTE$
							If iIdx > 1 And Mid(sCode, iIdx - 1, 1) = "~"
								iMode = 2
							Else
								iMode = 1
							EndIf
						Case "'"
							iMode = 3
						Case ":"

							If Mid(sCode, iIdx + 1, 1) = ":"
								iIdx + 1		; Module::Name - not a separator
							Else
								sPiece = Trim(Mid(sCode, iStart, iIdx - iStart))

								If sPiece <> ""

									If iPieces = 0 And iIsIdent(sPiece) And FindString(#NoLabelWords$, "|" + UCase(sPiece) + "|") = 0
										sPiece = sPiece + ":"		; it's a label
									EndIf

									AddElement(liOut())
									liOut()\sText	= sPiece
									liOut()\iLine	= iLine
									iPieces + 1
								EndIf

								iStart = iIdx + 1
							EndIf

					EndSelect

				Case 1		; "string"
					If sChar = #DQUOTE$ : iMode = 0 : EndIf

				Case 2		; ~"escaped string"
					If sChar = "\"
						iIdx + 1
					ElseIf sChar = #DQUOTE$
						iMode = 0
					EndIf

				Case 3		; 'c'
					If sChar = "'" : iMode = 0 : EndIf

			EndSelect

			iIdx + 1
		Wend

		sPiece = Trim(Mid(sCode, iStart))

		If sPiece <> ""
			AddElement(liOut())
			liOut()\sText	= sPiece
			liOut()\iLine	= iLine
		EndIf

	EndProcedure

	Procedure.s sProcName(sHeader.s)
		Protected sText.s = sAfterWord(sHeader)

		If Left(sText, 1) = "."						; Procedure.s -> skip the type
			sText = Mid(sText, FindString(sText + " ", " "))
		EndIf

		ProcedureReturn Trim(StringField(sText, 1, "("))
	EndProcedure

	; full path of an IncludeFile / IncludePath argument, "" if
	; it can't be followed - only "literal" or #PB_Compiler_FilePath + "literal"
	Procedure.s sResolvePath(sArg.s, sIncDir.s, sFileDir.s)
		Protected iQ1.i, iQ2.i, sRel.s, sFull.s
		sArg = Trim(sArg)

		If FindString(UCase(sArg), "#PB_COMPILER_FILEPATH")
			sIncDir = sFileDir
		ElseIf FindString(sArg, "+") Or FindString(sArg, "#")
			ProcedureReturn ""							; an expression - can't follow it
		EndIf

		iQ1 = FindString(sArg, #DQUOTE$)
		If iQ1 = 0 : ProcedureReturn "" : EndIf
		iQ2 = FindString(sArg, #DQUOTE$, iQ1 + 1)
		If iQ2 = 0 : ProcedureReturn "" : EndIf
		sRel = Mid(sArg, iQ1 + 1, iQ2 - iQ1 - 1)

		CompilerIf #PB_Compiler_OS = #PB_OS_Windows
			sRel = ReplaceString(sRel, "/", "\")
		CompilerEndIf

		If Mid(sRel, 2, 1) = ":" Or Left(sRel, 1) = "\" Or Left(sRel, 1) = "/"
			sFull = sRel
		Else
			sFull = sIncDir + sRel
		EndIf

		ProcedureReturn sFull
	EndProcedure

	; the lines of a file: from the IDE editor if it is open there (so unsaved
	; changes show), otherwise from disk
	Procedure.i iGetLines(sPath.s, List liText.s())
		Protected oText.String, iFile.i, iFmt.i
		Protected *pChar.Character, *pStart					; [ZC-FlowSpeed]

		If pGetText And pGetText(sPath, @oText)

			; [ZC-FlowSpeed] split it in one pass. It was FindString() + Mid() from the start each line: both
			; measure the whole text every time, so a long source took seconds (40 s for a big one, reported)
			*pChar	= @oText\s
			*pStart	= *pChar

			If *pChar = 0										; an empty text can have no string memory at all
				AddElement(liText())
				ProcedureReturn #True
			EndIf

			While *pChar\c

				If *pChar\c = #LF
					AddElement(liText())

					If *pChar > *pStart									; an empty line stays "" (no PeekS of 0 characters)
						liText() = RTrim(PeekS(*pStart, (*pChar - *pStart) / SizeOf(Character)), #CR$)
					EndIf

					*pStart = *pChar + SizeOf(Character)
				EndIf

				*pChar + SizeOf(Character)
			Wend

			AddElement(liText())								; the last line (empty after a final line break, as before)

			If *pChar > *pStart
				liText() = RTrim(PeekS(*pStart, (*pChar - *pStart) / SizeOf(Character)), #CR$)
			EndIf

			ProcedureReturn #True
		EndIf

		iFile = ReadFile(#PB_Any, sPath)
		If iFile = 0 : ProcedureReturn #False : EndIf
		iFmt = ReadStringFormat(iFile)

		While Not Eof(iFile)
			AddElement(liText())
			liText() = ReadString(iFile, iFmt)
		Wend

		CloseFile(iFile)
		ProcedureReturn #True
	EndProcedure

	; reads ONE file, adds its entries, then follows its IncludeFile /
	; XIncludeFile lines (each file is read once)
	Procedure.i iLoadFile(sPath.s, sParent.s = "")	; [ZC-FlowTree] + sParent
		Protected iLineNo.i, iCarryLine.i, iInProc.i
		Protected sLine.s, sCarry.s, sText.s, sWord.s, sSkipEnd.s, sModule.s
		Protected iStart.i, sFileDir.s, sIncDir.s, sTarget.s
		NewList liLine.stStmt()
		NewList liText.s()						; the file's lines
		NewList liInc.s()

		If FindMapElement(mLoaded(), LCase(sPath)) : ProcedureReturn #True : EndIf
		mLoaded(LCase(sPath)) = 1
		AddElement(liFileTree())						; [ZC-FlowTree]
		liFileTree()\sPath		= sPath
		liFileTree()\sParent	= sParent
		liFileTree()\iGroup	= iLoadGroup
		iStart		= ListSize(liProcs())
		sFileDir	= GetPathPart(sPath)
		sIncDir		= sFileDir
		NewList liAll.stStmt()
		NewList liMain.stStmt()

		If iGetLines(sPath, liText()) = #False
			FreeList(liText())
			ProcedureReturn #False
		EndIf

		ForEach liText()
			sLine = ReplaceString(liText(), #TAB$, " ")
			iLineNo + 1
			ClearList(liLine())
			SplitStatements(sLine, iLineNo, liLine())

			If sCarry <> "" And FirstElement(liLine())
				liLine()\sText	= sCarry + " " + liLine()\sText
				liLine()\iLine	= iCarryLine
				sCarry			= ""
			EndIf

			If LastElement(liLine())

				If iIsContinued(liLine()\sText)
					sCarry		= liLine()\sText
					iCarryLine	= liLine()\iLine
					DeleteElement(liLine())
				EndIf

			EndIf

			ForEach liLine()
				AddElement(liAll())
				liAll() = liLine()
			Next

		Next

		FreeList(liText())

		If sCarry <> ""
			AddElement(liAll())
			liAll()\sText	= sCarry
			liAll()\iLine	= iCarryLine
		EndIf

		ForEach liAll()
			liAll()\sFile = sPath
		Next

		ForEach liAll()
			sText = liAll()\sText
			sWord = sFirstWord(sText)
			If sWord = "RUNTIME" : sWord = sFirstWord(sAfterWord(sText)) : EndIf

			If sSkipEnd <> ""
				If sWord = sSkipEnd : sSkipEnd = "" : EndIf
				Continue
			EndIf

			Select sWord
				Case "PROCEDURE", "PROCEDUREC", "PROCEDUREDLL", "PROCEDURECDLL"
					AddElement(liProcs())
					liProcs()\sName		= sModule + sProcName(sText)
					liProcs()\sHeader	= sText
					liProcs()\iLine		= liAll()\iLine
					liProcs()\sFile		= sPath
					iInProc = #True
				Case "ENDPROCEDURE"
					If iInProc : liProcs()\iEndLine = liAll()\iLine : EndIf
					iInProc = #False
				Case "STRUCTURE"							: sSkipEnd = "ENDSTRUCTURE"
				Case "INTERFACE"							: sSkipEnd = "ENDINTERFACE"
				Case "ENUMERATION", "ENUMERATIONBINARY"		: sSkipEnd = "ENDENUMERATION"
				Case "DATASECTION"							: sSkipEnd = "ENDDATASECTION"
				Case "MACRO"								: sSkipEnd = "ENDMACRO"
				Case "IMPORT", "IMPORTC"					: sSkipEnd = "ENDIMPORT"
				Case "DECLAREMODULE"						: sSkipEnd = "ENDDECLAREMODULE"
				Case "MODULE"								: sModule  = sAfterWord(sText) + "::"
				Case "ENDMODULE"							: sModule  = ""
				Case "INCLUDEPATH"
					sTarget = sResolvePath(sAfterWord(sText), sFileDir, sFileDir)
					If sTarget <> "" : sIncDir = sTarget : EndIf
					If sIncDir <> "" And Right(sIncDir, 1) <> "\" And Right(sIncDir, 1) <> "/" : sIncDir = sIncDir + #PS$ : EndIf	; [ZC-FlowLinux] was + "\" (Windows only)
				Case "INCLUDEFILE", "XINCLUDEFILE"
					sTarget = sResolvePath(sAfterWord(sText), sIncDir, sFileDir)

					If sTarget <> "" And FileSize(sTarget) < 0 And sIncDir <> sFileDir
						sTarget = sResolvePath(sAfterWord(sText), sFileDir, sFileDir)
					EndIf

					If sTarget <> "" And FileSize(sTarget) < 0 : sTarget = "" : EndIf

					If sTarget = ""
						iMissing + 1
					Else
						AddElement(liInc())
						liInc() = sTarget
					EndIf

					liAll()\sTarget = sTarget

					If iInProc
						AddElement(liProcs()\liStmt())
						liProcs()\liStmt() = liAll()
					Else
						AddElement(liMain())
						liMain() = liAll()
					EndIf

				Case "DECLARE", "DECLAREC", "DECLAREDLL", "DECLARECDLL", "PROTOTYPE", "PROTOTYPEC"
					; declarations only - nothing to chart
				Default

					If iInProc
						AddElement(liProcs()\liStmt())
						liProcs()\liStmt() = liAll()
					Else
						AddElement(liMain())
						liMain() = liAll()
					EndIf

			EndSelect

		Next

		; main code goes first in this file's part of the list
		If ListSize(liMain())

			If SelectElement(liProcs(), iStart)
				InsertElement(liProcs())
			Else
				AddElement(liProcs())
			EndIf

			liProcs()\sName		= "(main code)"
			liProcs()\sHeader	= "Start"
			liProcs()\sFile		= sPath
			FirstElement(liMain())
			liProcs()\iLine		= liMain()\iLine

			ForEach liMain()
				AddElement(liProcs()\liStmt())
				liProcs()\liStmt() = liMain()
			Next

		EndIf

		FreeList(liLine())
		FreeList(liAll())
		FreeList(liMain())

		ForEach liInc()
			iLoadFile(liInc(), sPath)			; [ZC-FlowTree] + its parent
		Next

		FreeList(liInc())
		ProcedureReturn #True
	EndProcedure

	; walks a .pbp project XML for its files and main input file
	Procedure PbpWalk(iNode.i, List liFiles.s(), List liMain.s())

		While iNode

			If XMLNodeType(iNode) = #PB_XML_Normal

				Select LCase(GetXMLNodeName(iNode))
					Case "file"
						AddElement(liFiles())
						liFiles() = GetXMLAttribute(iNode, "name")
					Case "inputfile"
						AddElement(liMain())
						liMain() = GetXMLAttribute(iNode, "value")
				EndSelect

				PbpWalk(ChildXMLNode(iNode), liFiles(), liMain())
			EndIf

			iNode = NextXMLNode(iNode)
		Wend

	EndProcedure

	Procedure ResetData()
		ClearList(liProcs())
		ClearMap(mLoaded())
		ClearMap(mProcIdx())
		ClearMap(mFileMain())
		ClearMap(mFileWhole())					; [ZC-FlowFile]
		ClearList(liFileTree())					; [ZC-FlowTree]
		iLoadGroup	= 0
		iMissing	= 0
	EndProcedure

	; adds the "(whole program)" entry and the lookups for the double-click jumps
	Procedure FinishLoad()
		Protected sName.s, iIdx.i

		If FirstElement(liProcs())
			sName = liProcs()\sFile
			InsertElement(liProcs())
			liProcs()\sName		= "(whole program)"
			liProcs()\sHeader	= "Whole"
			liProcs()\sFile		= sName
		EndIf

		ForEach liProcs()
			If liProcs()\sHeader = "Whole" : Continue : EndIf
			iIdx = ListIndex(liProcs())
			If FindMapElement(mFileMain(), LCase(liProcs()\sFile)) = 0 : mFileMain(LCase(liProcs()\sFile)) = iIdx : EndIf

			If liProcs()\sHeader <> "Start"
				mProcIdx(UCase(liProcs()\sName)) = iIdx
				sName = UCase(StringField(liProcs()\sName, 2, "::"))			; Module::Name -> also Name
				If sName <> "" And FindMapElement(mProcIdx(), sName) = 0 : mProcIdx(sName) = iIdx : EndIf
			EndIf

		Next


		; [ZC-FlowFile] one "(whole file)" entry per file, at the end of the list (so no other
		; entry moves); the tree shows it on the file's own line, not as an extra line
		ForEach liFileTree()
			LastElement(liProcs())
			AddElement(liProcs())
			liProcs()\sName		= "(whole file)"
			liProcs()\sHeader	= "Whole"
			liProcs()\sFile		= liFileTree()\sPath
			mFileWhole(LCase(liFileTree()\sPath)) = ListIndex(liProcs())
		Next

	EndProcedure

	; a .pb / .pbi with all its includes, or a .pbp project, from disk
	Procedure.i iLoadProject(sPath.s)
		Protected iXml.i, iOK.i, sBase.s, sName.s
		NewList liFiles.s()
		NewList liMain.s()

		ResetData()

		If LCase(GetExtensionPart(sPath)) = "pbp"
			iXml = LoadXML(#PB_Any, sPath)

			If iXml And XMLStatus(iXml) = #PB_XML_Success
				PbpWalk(MainXMLNode(iXml), liFiles(), liMain())
				sBase = GetPathPart(sPath)
				If FirstElement(liMain()) : If FirstElement(liFiles()) : InsertElement(liFiles()) : Else : AddElement(liFiles()) : EndIf : liFiles() = liMain() : EndIf

				ForEach liFiles()
					sName = liFiles()

					CompilerIf #PB_Compiler_OS = #PB_OS_Windows
						sName = ReplaceString(sName, "/", "\")
					CompilerEndIf

					If Mid(sName, 2, 1) <> ":" And Left(sName, 1) <> "\" And Left(sName, 1) <> "/" : sName = sBase + sName : EndIf

					If FileSize(sName) >= 0
						iLoadFile(sName)
						iOK = #True
					EndIf

				Next

			EndIf

			If iXml : FreeXML(iXml) : EndIf
		Else
			iOK = iLoadFile(sPath)
		EndIf

		FinishLoad()
		FreeList(liFiles())
		FreeList(liMain())
		ProcedureReturn iOK
	EndProcedure

	; the files the IDE gave: the main file (with its includes) first, then the
	; other project files
	Procedure.i iLoadSet()
		ResetData()
		If sSetMain <> "" : iLoadFile(sSetMain) : EndIf

		ForEach liSetFiles()
			iLoadFile(liSetFiles())
		Next

		iLoadGroup = 1								; [ZC-FlowTree] then the open files not in the project
		ForEach liSetOpen()
			iLoadFile(liSetOpen())
		Next

		iLoadGroup = 0

		FinishLoad()
		ProcedureReturn Bool(ListSize(liProcs()) > 0)
	EndProcedure

	; ----------------------------------------------------------------------
	; Flow tree building (recursive descent over aStmts())
	; NOTE: never write  aNodes(i)\x = iParse...()  in one go - the call
	; may ReDim aNodes() - always go through a temp variable (iTmp)
	; ----------------------------------------------------------------------

	Declare.i iParseSeq(sStop.s)

	Procedure.i iNewNode(iType.i, sText.s, iLine.i)
		Protected stBlank.stNode

		If iNodeCount > ArraySize(aNodes())
			ReDim aNodes.stNode(iNodeCount * 2)
		EndIf

		aNodes(iNodeCount)			= stBlank
		aNodes(iNodeCount)\iType	= iType
		aNodes(iNodeCount)\sText	= sText
		aNodes(iNodeCount)\iLine	= iLine
		aNodes(iNodeCount)\iFirst	= -1
		aNodes(iNodeCount)\iNext	= -1
		aNodes(iNodeCount)\iAlt		= -1
		If iPos >= 0 And iPos < iStmtCount : aNodes(iNodeCount)\sFile = aStmts(iPos)\sFile : EndIf
		iNodeCount + 1
		ProcedureReturn iNodeCount - 1
	EndProcedure

	Procedure.i iParseIf()
		Protected iNode.i, iTmp.i
		iNode = iNewNode(#NT_If, sClip(sAfterWord(aStmts(iPos)\sText)), aStmts(iPos)\iLine)
		iPos + 1
		iTmp = iParseSeq("|ELSEIF|ELSE|ENDIF|")
		aNodes(iNode)\iFirst = iTmp

		If iPos < iStmtCount

			Select sKeyword(aStmts(iPos)\sText)
				Case "ELSEIF"							; ElseIf = a new If in the No branch
					iTmp = iParseIf()
					aNodes(iNode)\iAlt = iTmp
				Case "ELSE"
					iPos + 1
					iTmp = iParseSeq("|ENDIF|")
					aNodes(iNode)\iAlt = iTmp
					If iPos < iStmtCount : iPos + 1 : EndIf
				Case "ENDIF"
					iPos + 1
			EndSelect

		EndIf

		ProcedureReturn iNode
	EndProcedure

	Procedure.i iParseLoop(sWord.s)
		Protected iNode.i, iTmp.i, sEnd.s = "|NEXT|"
		If sWord = "WHILE" : sEnd = "|WEND|" : EndIf
		iNode = iNewNode(#NT_Loop, sClip(aStmts(iPos)\sText), aStmts(iPos)\iLine)
		iPos + 1
		iTmp = iParseSeq(sEnd)
		aNodes(iNode)\iFirst = iTmp
		If iPos < iStmtCount : iPos + 1 : EndIf
		ProcedureReturn iNode
	EndProcedure

	Procedure.i iParseRepeat()
		Protected iNode.i, iTmp.i
		iNode = iNewNode(#NT_Repeat, "", aStmts(iPos)\iLine)
		iPos + 1
		iTmp = iParseSeq("|UNTIL|FOREVER|")
		aNodes(iNode)\iFirst = iTmp

		If iPos < iStmtCount
			aNodes(iNode)\iLine2 = aStmts(iPos)\iLine

			If sKeyword(aStmts(iPos)\sText) = "UNTIL"
				aNodes(iNode)\sFoot = sClip(sAfterWord(aStmts(iPos)\sText))
			Else
				aNodes(iNode)\iFlag = #True
			EndIf

			iPos + 1
		Else
			aNodes(iNode)\iFlag = #True
		EndIf

		ProcedureReturn iNode
	EndProcedure

	Procedure.i iParseSelect()
		Protected iNode.i, iCase.i, iTail.i = -1, iTmp.i, iHasDefault.i, sWord.s
		iNode = iNewNode(#NT_Select, sClip(sAfterWord(aStmts(iPos)\sText)), aStmts(iPos)\iLine)
		iPos + 1

		While iPos < iStmtCount
			sWord = sKeyword(aStmts(iPos)\sText)

			Select sWord

				Case "CASE", "DEFAULT"

					If sWord = "CASE"
						iCase = iNewNode(#NT_Case, sClip("Case " + sAfterWord(aStmts(iPos)\sText)), aStmts(iPos)\iLine)
					Else
						iCase = iNewNode(#NT_Case, "Default", aStmts(iPos)\iLine)
						aNodes(iCase)\iFlag	= #True
						iHasDefault			= #True
					EndIf

					iPos + 1
					iTmp = iParseSeq("|CASE|DEFAULT|ENDSELECT|")
					aNodes(iCase)\iFirst = iTmp

					If iTail < 0
						aNodes(iNode)\iFirst = iCase
					Else
						aNodes(iTail)\iNext = iCase
					EndIf

					iTail = iCase

				Case "ENDSELECT"
					iPos + 1
					Break

				Default
					iPos + 1							; stray line before the first Case

			EndSelect

		Wend

		If Not iHasDefault								; show the "nothing matched" path
			iCase = iNewNode(#NT_Case, "(no match)", 0)
			aNodes(iCase)\iFlag = #True

			If iTail < 0
				aNodes(iNode)\iFirst = iCase
			Else
				aNodes(iTail)\iNext = iCase
			EndIf

		EndIf

		ProcedureReturn iNode
	EndProcedure

	; parses statements until one whose keyword is in sStop ("|ENDIF|ELSE|")
	; returns the first node of the sequence, -1 if empty
	Procedure.i iParseSeq(sStop.s)
		Protected iHead.i = -1, iTail.i = -1, iNode.i, iProc.i = -1, iLines.i, iPlain.i
		Protected sText.s, sWord.s

		While iPos < iStmtCount
			sText	= aStmts(iPos)\sText
			sWord	= sKeyword(sText)
			If sWord <> "" And FindString(sStop, "|" + sWord + "|") : Break : EndIf
			iNode	= -1
			iPlain	= #False

			Select sWord
				Case "IF"
					iNode = iParseIf()
				Case "SELECT"
					iNode = iParseSelect()
				Case "FOR", "FOREACH", "WHILE"
					iNode = iParseLoop(sWord)
				Case "REPEAT"
					iNode = iParseRepeat()
				Case "PROCEDURERETURN", "FAKERETURN"
					iNode = iNewNode(#NT_Return, sClip(sText), aStmts(iPos)\iLine)
					iPos + 1
				Case "BREAK", "CONTINUE", "GOTO", "END"
					iNode = iNewNode(#NT_Jump, sClip(sText), aStmts(iPos)\iLine)
					iPos + 1
				Case "INCLUDEFILE", "XINCLUDEFILE"
					iNode = iNewNode(#NT_Include, sClip(sText), aStmts(iPos)\iLine)
					aNodes(iNode)\sFoot = aStmts(iPos)\sTarget
					iPos + 1
				Case "@@MARK"
					iNode = iNewNode(#NT_Label, Mid(sText, 3), aStmts(iPos)\iLine)
					iPos + 1
				Case "@LABEL"
					iNode = iNewNode(#NT_Label, sText, aStmts(iPos)\iLine)
					iPos + 1
				Default											; plain statement - merge into one box
					iPlain = #True

					If iProc >= 0 And iLines < #MaxBoxLines
						aNodes(iProc)\sText = aNodes(iProc)\sText + #LF$ + sClip(sText)
						aNodes(iProc)\sTextSrc + Str(aStmts(iPos)\iLine) + "|"	; [ZC-FlowStepLine]
						iLines + 1

						If aStmts(iPos)\iLine <> aNodes(iProc)\iLastSrc		; [ZC-FlowSteps] a new source line = one more step
							aNodes(iProc)\iSteps + 1					; (a : b on one line is one step)
							aNodes(iProc)\iLastSrc = aStmts(iPos)\iLine
							aNodes(iProc)\sSrcLines + Str(aStmts(iPos)\iLine) + "|"	; [ZC-FlowStepsNow]
						EndIf

					Else
						iNode	= iNewNode(#NT_Process, sClip(sText), aStmts(iPos)\iLine)
						iProc	= iNode
						iLines	= 1
						aNodes(iNode)\iSteps	= 1							; [ZC-FlowSteps]
						aNodes(iNode)\iLastSrc	= aStmts(iPos)\iLine
						aNodes(iNode)\sSrcLines	= "|" + Str(aStmts(iPos)\iLine) + "|"	; [ZC-FlowStepsNow]
						aNodes(iNode)\sTextSrc	= "|" + Str(aStmts(iPos)\iLine) + "|"	; [ZC-FlowStepLine]
					EndIf

					iPos + 1
			EndSelect

			If Not iPlain : iProc = -1 : EndIf

			If iNode >= 0

				If iHead < 0
					iHead = iNode
				Else
					aNodes(iTail)\iNext = iNode
				EndIf

				iTail = iNode
			EndIf

		Wend

		ProcedureReturn iHead
	EndProcedure

	; does a ForEver body contain a Break (not inside an inner loop)
	Procedure.i iContainsBreak(iFirst.i)
		Protected iNode.i = iFirst, iCase.i

		While iNode >= 0

			Select aNodes(iNode)\iType
				Case #NT_Jump
					If sFirstWord(aNodes(iNode)\sText) = "BREAK" : ProcedureReturn #True : EndIf
				Case #NT_If
					If iContainsBreak(aNodes(iNode)\iFirst) Or iContainsBreak(aNodes(iNode)\iAlt) : ProcedureReturn #True : EndIf
				Case #NT_Select
					iCase = aNodes(iNode)\iFirst

					While iCase >= 0
						If iContainsBreak(aNodes(iCase)\iFirst) : ProcedureReturn #True : EndIf
						iCase = aNodes(iCase)\iNext
					Wend

			EndSelect

			iNode = aNodes(iNode)\iNext
		Wend

		ProcedureReturn #False
	EndProcedure

	; ----------------------------------------------------------------------
	; Layout (needs an active vector drawing for text sizes)
	; every block is laid out around a vertical axis at x = 0, top y = 0
	; ----------------------------------------------------------------------

	Declare.f fLayoutSeq(iFirst.i)

	Procedure.f fTextW(sText.s)
		Protected iIdx.i, fW.f
		For iIdx = 1 To CountString(sText, #LF$) + 1
			fW = fMax(fW, VectorTextWidth(StringField(sText, iIdx, #LF$)))
		Next
		ProcedureReturn fW
	EndProcedure

	Procedure.f fTextH(sText.s)
		ProcedureReturn (CountString(sText, #LF$) + 1) * fLineH
	EndProcedure

	; [ZC-FlowAlignEq] where a statement's "=" is (not in a string, not part of <= >= <>), 0 = none
	Procedure.i iEqPos(sLine.s)
		Protected iIdx.i, sChar.s, bInStr.b

		For iIdx = 1 To Len(sLine)
			sChar = Mid(sLine, iIdx, 1)

			If sChar = #DQUOTE$
				bInStr = 1 - bInStr
			ElseIf sChar = ";" And bInStr = #False
				Break
			ElseIf sChar = "=" And bInStr = #False

				If iIdx > 1 And FindString("<>!=", Mid(sLine, iIdx - 1, 1))
					Continue
				EndIf

				If Mid(sLine, iIdx + 1, 1) = "<" Or Mid(sLine, iIdx + 1, 1) = ">"
					Continue
				EndIf

				ProcedureReturn iIdx
			EndIf

		Next

		ProcedureReturn 0
	EndProcedure

	; [ZC-FlowAlignEq] a box's lines (LF between): neighbouring lines with an "=" get it in one column, one space
	; either side ("#DM_TVGN_Root = 0" / "#DM_TVM_GetNextItem = $110A" -> both = at the same place)
	Procedure.s sAlignEq(sText.s)
		Protected iCount.i = CountString(sText, #LF$) + 1, iIdx.i, iRun.i, iWide.i, iPos.i, sOut.s, sLeft.s

		If iCount < 2 Or FindString(sText, "=") = 0
			ProcedureReturn sText
		EndIf

		Dim aLine.s(iCount + 1)		; + 1: aPos(iCount + 1) = 0 ends a run safely
		Dim aPos.i(iCount + 1)

		For iIdx = 1 To iCount
			aLine(iIdx)	= Trim(StringField(sText, iIdx, #LF$))
			aPos(iIdx)	= iEqPos(aLine(iIdx))
		Next

		iIdx = 1

		While iIdx <= iCount

			If aPos(iIdx) = 0
				iIdx + 1
				Continue
			EndIf

			; one run of lines that all have an "="
			iRun	= iIdx
			iWide	= 0

			While iRun <= iCount And aPos(iRun)
				sLeft = RTrim(Left(aLine(iRun), aPos(iRun) - 1))

				If Len(sLeft) > iWide
					iWide = Len(sLeft)
				EndIf

				iRun + 1
			Wend

			If iRun - iIdx >= 2

				For iPos = iIdx To iRun - 1
					sLeft			= RTrim(Left(aLine(iPos), aPos(iPos) - 1))
					aLine(iPos)	= sLeft + Space(iWide - Len(sLeft) + 1) + "= " + LTrim(Mid(aLine(iPos), aPos(iPos) + 1))
				Next

			EndIf

			iIdx = iRun
		Wend

		For iIdx = 1 To iCount

			If iIdx > 1
				sOut + #LF$
			EndIf

			sOut + aLine(iIdx)
		Next

		FreeArray(aLine())
		FreeArray(aPos())
		ProcedureReturn sOut
	EndProcedure

	Procedure LayoutNode(iNode.i)
		Protected fHW.f, fYesH.f, fYesL.f, fYesR.f, iYesF.i
		Protected fNoH.f, fNoL.f, fNoR.f, iNoF.i
		Protected fBodyH.f, fBodyL.f, fBodyR.f, fTotal.f, fMaxColH.f, fX.f
		Protected iCase.i, iCount.i, iAnyF.i

		With aNodes(iNode)

			If \iType = #NT_Process			; [ZC-FlowAlignEq] the = of its lines in one column
				\sText = sAlignEq(\sText)
			EndIf

			\fTW = fTextW(\sText)
			\fTH = fTextH(\sText)

			; [ZC-FlowStartBig] the Start oval (the procedure's name) in bold at #StartScale x the size, so the
			; procedure being shown can be read at a glance
			If (\iType = #NT_Start Or \iType = #NT_End) And iFontChartBold And IsFont(iFontChartBold)	; [ZC-FlowEndBig] + #NT_End
				VectorFont(FontID(iFontChartBold), #FontPx * iFontSize / 10.0 * #StartScale)
				\fTW = fTextW(\sText)
				\fTH = fTextH(\sText) * #StartScale
				VectorFont(FontID(iFontChart), #FontPx * iFontSize / 10.0)
			EndIf

			Select \iType

				Case #NT_If
					\fBW	= \fTW * 1.5 + 28				; diamond big enough to hold the text
					\fBH	= \fTH * 3 + 8
					fHW		= \fBW / 2
					fYesH	= fLayoutSeq(\iFirst)	: fYesL = fSeqL : fYesR = fSeqR : iYesF = iSeqFalls
					fNoH	= fLayoutSeq(\iAlt)		: fNoL  = fSeqL : fNoR  = fSeqR : iNoF  = iSeqFalls
					\fAux	= fMax(fHW, fYesR) + #GapX + fNoL
					\fL		= fMax(fHW, fYesL)
					\fR		= \fAux + fNoR
					\fH		= \fBH + #GapY + fMax(fYesH, fNoH) + #GapY
					\iFalls	= Bool(iYesF Or iNoF)

				Case #NT_Select
					\fBW	= \fTW * 1.5 + 28
					\fBH	= \fTH * 3 + 8
					fHW		= \fBW / 2
					iCase	= \iFirst

					While iCase >= 0
						aNodes(iCase)\fTW	= fTextW(aNodes(iCase)\sText)
						aNodes(iCase)\fTH	= fTextH(aNodes(iCase)\sText)
						aNodes(iCase)\fBW	= aNodes(iCase)\fTW + 2 * #PadX
						aNodes(iCase)\fBH	= aNodes(iCase)\fTH + 2 * #PadY
						fBodyH				= fLayoutSeq(aNodes(iCase)\iFirst)
						aNodes(iCase)\fL	= fMax(fSeqL, aNodes(iCase)\fBW / 2)
						aNodes(iCase)\fR	= fMax(fSeqR, aNodes(iCase)\fBW / 2)
						aNodes(iCase)\fH	= aNodes(iCase)\fBH
						If fBodyH > 0 : aNodes(iCase)\fH = aNodes(iCase)\fH + #GapY + fBodyH : EndIf
						aNodes(iCase)\fAux	= fBodyH
						aNodes(iCase)\iFalls	= iSeqFalls
						fTotal		= fTotal + aNodes(iCase)\fL + aNodes(iCase)\fR
						fMaxColH	= fMax(fMaxColH, aNodes(iCase)\fH)
						iAnyF		= iAnyF | iSeqFalls
						iCount + 1
						iCase = aNodes(iCase)\iNext
					Wend

					If iCount > 1 : fTotal = fTotal + #GapX * (iCount - 1) : EndIf
					fX		= -fTotal / 2
					iCase	= \iFirst

					While iCase >= 0						; column offsets, left to right
						aNodes(iCase)\fY2	= fX + aNodes(iCase)\fL		; column offset from the axis
						fX					= fX + aNodes(iCase)\fL + aNodes(iCase)\fR + #GapX
						iCase				= aNodes(iCase)\iNext
					Wend

					\fL		= fMax(fHW, fTotal / 2)
					\fR		= \fL
					\fAux	= fMaxColH
					\fH		= \fBH + #GapY + fMaxColH + #GapY
					\iFalls	= iAnyF

				Case #NT_Loop
					\fBH	= \fTH + 2 * #PadY
					\fBW	= \fTW + 2 * #PadX + \fBH		; hexagon points
					fHW		= \fBW / 2
					fBodyH	= fLayoutSeq(\iFirst)
					\fAux	= fBodyH
					\fL		= fMax(fHW, fSeqL) + #LoopGap
					\fR		= fMax(fHW, fSeqR) + #LoopGap
					\fH		= \fBH + #GapY + fBodyH + #GapY * 2
					\iFalls	= #True

				Case #NT_Repeat
					\fBW	= 0
					\fBH	= 0
					fBodyH	= fLayoutSeq(\iFirst) : fBodyL = fSeqL : fBodyR = fSeqR
					\fAux	= fBodyH

					If \iFlag								; ForEver
						\fL		= fBodyL + #LoopGap
						\fR		= fBodyR
						\fH		= #GapY + fBodyH + #GapY
						\iFalls	= iContainsBreak(\iFirst)
					Else									; Until <cond>
						\fTW2	= fTextW(\sFoot)
						\fTH2	= fTextH(\sFoot)
						\fBW2	= \fTW2 * 1.5 + 28
						\fBH2	= \fTH2 * 3 + 8
						\fL		= fMax(fBodyL, \fBW2 / 2) + #LoopGap
						\fR		= fMax(fBodyR, \fBW2 / 2)
						\fH		= #GapY + fBodyH + #GapY + \fBH2
						\iFalls	= #True
					EndIf

				Default										; plain boxes
					\fBH = \fTH + 2 * #PadY
					\fBW = \fTW + 2 * #PadX

					If \iType = #NT_Start Or \iType = #NT_End Or \iType = #NT_Return
						\fBW = \fBW + \fBH * 0.5			; room for the round ends
					EndIf

					If \iType = #NT_Include : \fBW = \fBW + 16 : EndIf

					\fL		= \fBW / 2
					\fR		= \fL
					\fH		= \fBH
					\iFalls	= Bool(\iType <> #NT_Return And \iType <> #NT_Jump)

			EndSelect

		EndWith

	EndProcedure

	; lays out a sequence - returns its height, sets fSeqL / fSeqR / iSeqFalls
	Procedure.f fLayoutSeq(iFirst.i)
		Protected iNode.i = iFirst, iFalls.i = #True, fH.f, fL.f, fR.f

		While iNode >= 0
			LayoutNode(iNode)
			If iNode <> iFirst : fH = fH + #GapY : EndIf
			fH		= fH + aNodes(iNode)\fH
			fL		= fMax(fL, aNodes(iNode)\fL)
			fR		= fMax(fR, aNodes(iNode)\fR)
			iFalls	= aNodes(iNode)\iFalls
			iNode	= aNodes(iNode)\iNext
		Wend

		fSeqL		= fL
		fSeqR		= fR
		iSeqFalls	= iFalls
		ProcedureReturn fH
	EndProcedure

	Procedure.f fSeqHeight(iFirst.i)
		Protected iNode.i = iFirst, fH.f

		While iNode >= 0
			If iNode <> iFirst : fH = fH + #GapY : EndIf
			fH		= fH + aNodes(iNode)\fH
			iNode	= aNodes(iNode)\iNext
		Wend

		ProcedureReturn fH
	EndProcedure

	Procedure.i iSeqFallsOf(iFirst.i)
		Protected iNode.i = iFirst
		If iNode < 0 : ProcedureReturn #True : EndIf
		While aNodes(iNode)\iNext >= 0 : iNode = aNodes(iNode)\iNext : Wend
		ProcedureReturn aNodes(iNode)\iFalls
	EndProcedure

	; ----------------------------------------------------------------------
	; Drawing primitives
	; ----------------------------------------------------------------------

	Procedure StrokeLines()
		VectorSourceColor(iColLine)
		StrokePath(#LineW)
	EndProcedure

	Procedure FillStroke(iFill.i, iNode.i)
		VectorSourceColor(iFill)
		FillPath(#PB_Path_Preserve)

		If iNode = iSel		; [ZC-FlowSelBands] light green | dark green | light green (3.5 + 3 + 3.5), was one dark green line 3.6 wide
			VectorSourceColor(RGBA(128, 255, 0, 255))
			StrokePath(7, #PB_Path_Preserve)		; [ZC-FlowSelBands] 2.5 + 2 + 2.5 (was 10: 3.5 + 3 + 3.5)
			VectorSourceColor(iColSel)
			StrokePath(2)							; was 3
		Else
			VectorSourceColor(iColEdge)
			StrokePath(1.2)
		EndIf

	EndProcedure

	Procedure ArrowHead(fX1.f, fY1.f, fX2.f, fY2.f)
		Protected fDX.f = fX2 - fX1, fDY.f = fY2 - fY1, fLen.f
		Protected fK.f = fMin(fBoost(), 2)		; [ZC-FlowCurBig] bigger heads when zoomed out (up to 2x)
		fLen = Sqr(fDX * fDX + fDY * fDY)
		If fLen < 0.01 : ProcedureReturn : EndIf
		fDX = fDX / fLen
		fDY = fDY / fLen
		MovePathCursor(fX2, fY2)
		AddPathLine(fX2 - fDX * 18 * fK - fDY * 9 * fK,	fY2 - fDY * 18 * fK + fDX * 9 * fK)	; [ZC-FlowCurBig] * fK  [ZC-FlowArrow2] 18 / 9 (was 9 / 4.5)
		AddPathLine(fX2 - fDX * 18 * fK + fDY * 9 * fK,	fY2 - fDY * 18 * fK - fDX * 9 * fK)
		ClosePath()
		VectorSourceColor(iColLine)
		FillPath()
	EndProcedure

	; [ZC-FlowChevrons] added - small filled arrow heads along a line, pointing the way the flow goes
	; (from fX1,fY1 to fX2,fY2). One in the middle of a line up to #ChevronGap + 2 * #ChevronEnd long,
	; more along a longer one; none on a line shorter than #ChevronMin.
	Procedure Chevrons(fX1.f, fY1.f, fX2.f, fY2.f)
		Protected fDX.f		= fX2 - fX1
		Protected fDY.f		= fY2 - fY1
		Protected fLen.f	= Sqr(fDX * fDX + fDY * fDY)
		Protected fK.f		= fMin(fBoost(), 2)		; as ArrowHead(): bigger when zoomed out
		Protected fPos.f, fEndPos.f, fPX.f, fPY.f
		
		If fLen < #ChevronMin
			ProcedureReturn
		EndIf
		
		fDX		= fDX / fLen
		fDY		= fDY / fLen
		fEndPos	= fLen - #ChevronEnd
		
		If fLen < #ChevronGap + 2 * #ChevronEnd
			fPos = fLen / 2							; just one, in the middle
		Else
			fPos = #ChevronEnd + (fEndPos - #ChevronEnd - Int((fEndPos - #ChevronEnd) / #ChevronGap) * #ChevronGap) / 2	; spread evenly
		EndIf
		
		While fPos <= fEndPos Or fLen < #ChevronGap + 2 * #ChevronEnd
			fPX = fX1 + fDX * (fPos + 4 * fK)		; the tip, a little ahead of fPos
			fPY = fY1 + fDY * (fPos + 4 * fK)
			MovePathCursor(fPX, fPY)
			AddPathLine(fPX - fDX * 8 * fK - fDY * 4.5 * fK,	fPY - fDY * 8 * fK + fDX * 4.5 * fK)
			AddPathLine(fPX - fDX * 8 * fK + fDY * 4.5 * fK,	fPY - fDY * 8 * fK - fDX * 4.5 * fK)
			ClosePath()
			
			If fLen < #ChevronGap + 2 * #ChevronEnd
				Break
			EndIf
			
			fPos + #ChevronGap
		Wend
		
		VectorSourceColor(iColLine)
		FillPath()
	EndProcedure
	
	Procedure PathLine(fX1.f, fY1.f, fX2.f, fY2.f, bChevrons.b = #True)	; [ZC-FlowChevrons] + bChevrons (#False for lines with no direction)
		MovePathCursor(fX1, fY1)
		AddPathLine(fX2, fY2)
		StrokeLines()
		
		If bChevrons						; [ZC-FlowChevrons]
			Chevrons(fX1, fY1, fX2, fY2)	; [ZC-FlowChevrons]
		EndIf								; [ZC-FlowChevrons]
		
	EndProcedure

	Procedure DrawArrow(fX1.f, fY1.f, fX2.f, fY2.f)
		PathLine(fX1, fY1, fX2, fY2)
		ArrowHead(fX1, fY1, fX2, fY2)
	EndProcedure

	; [ZC-FlowTronPath] the colour of the way travelled - [ZC-FlowTronRed] bright red (was green 70,210,100 /
	; 20,150,60), a little darker on the light theme
	Procedure.i iTronColorOf(iOutcome.i)		; [ZC-FlowLegendTrace] was iTronColor() (the legend needs each colour)
		Protected bDark.b		; [ZC-Audit] .b to match the b prefix (was .i)

		CompilerIf #PB_Compiler_OS = #PB_OS_Windows
			bDark = DarkMode::IsEnabled()
		CompilerEndIf

		Select iOutcome		; [ZC-FlowTronBranch] green = true / taken, red = false / ended, cyan = a plain step
			Case 1
				If bDark : ProcedureReturn RGBA( 60, 220,  90, 255) : EndIf
				ProcedureReturn RGBA(  0, 150,  50, 255)
			Case 2
				If bDark : ProcedureReturn RGBA(255,  70,  70, 255) : EndIf
				ProcedureReturn RGBA(215,  30,  30, 255)
			Default
				If bDark : ProcedureReturn RGBA( 40, 200, 255, 255) : EndIf
				ProcedureReturn RGBA(  0, 120, 200, 255)
		EndSelect

	EndProcedure

	; [ZC-FlowLegendTrace] the colour of the last step's travel line
	Procedure.i iTronColor()
		ProcedureReturn iTronColorOf(iTronOutcome)
	EndProcedure

	; [ZC-FlowTronBranch] #True when iTarget is in the block starting at iFirst (or in anything inside it)
	Procedure.b bInBlock(iFirst.i, iTarget.i, iDepth.i = 0)	; [ZC-RetType] .b - a yes/no answer, to match the b prefix (was .i)
		Protected iNode.i = iFirst

		If iDepth > 64 : ProcedureReturn #False : EndIf		; (a safety stop)

		While iNode >= 0 And iNode < iNodeCount
			If iNode = iTarget : ProcedureReturn #True : EndIf
			If aNodes(iNode)\iFirst >= 0 And bInBlock(aNodes(iNode)\iFirst, iTarget, iDepth + 1) : ProcedureReturn #True : EndIf
			If aNodes(iNode)\iAlt >= 0 And bInBlock(aNodes(iNode)\iAlt, iTarget, iDepth + 1) : ProcedureReturn #True : EndIf
			iNode = aNodes(iNode)\iNext
		Wend

		ProcedureReturn #False
	EndProcedure

	; [ZC-FlowTronBranch] what the step from iFrom to iTo means: 1 = true / taken, 2 = false / ended, 0 = plain
	Procedure.i iTronOutcomeOf(iFrom.i, iTo.i)

		If iFrom < 0 Or iTo < 0 Or iFrom >= iNodeCount Or iTo >= iNodeCount
			ProcedureReturn 0
		EndIf

		Select aNodes(iFrom)\iType
			Case #NT_If												; Yes branch: true; No branch or past it: false
				If aNodes(iFrom)\iFirst >= 0 And bInBlock(aNodes(iFrom)\iFirst, iTo) : ProcedureReturn 1 : EndIf
				ProcedureReturn 2
			Case #NT_Loop											; into the body: round again; anywhere else: it ended
				If aNodes(iFrom)\iFirst >= 0 And bInBlock(aNodes(iFrom)\iFirst, iTo) : ProcedureReturn 1 : EndIf
				ProcedureReturn 2
			Case #NT_Select, #NT_Case								; a Case taken
				If aNodes(iFrom)\iFirst >= 0 And bInBlock(aNodes(iFrom)\iFirst, iTo) : ProcedureReturn 1 : EndIf
		EndSelect

		ProcedureReturn 0
	EndProcedure

	; [ZC-FlowTronPath] an arrow head in the green
	Procedure TronHead(fX1.f, fY1.f, fX2.f, fY2.f, fSize.f = 11, iColor.i = 0)	; [ZC-FlowTronBranch] + fSize  [ZC-FlowTrail] + iColor (0 = the current step's)
		Protected fDX.f = fX2 - fX1, fDY.f = fY2 - fY1, fLen.f
		fLen = Sqr(fDX * fDX + fDY * fDY)
		If fLen < 0.01 : ProcedureReturn : EndIf
		fDX = fDX / fLen
		fDY = fDY / fLen
		MovePathCursor(fX2, fY2)
		AddPathLine(fX2 - fDX * fSize - fDY * fSize / 2,	fY2 - fDY * fSize + fDX * fSize / 2)
		AddPathLine(fX2 - fDX * fSize + fDY * fSize / 2,	fY2 - fDY * fSize - fDX * fSize / 2)
		ClosePath()

		If iColor = 0					; [ZC-FlowTrail]
			iColor = iTronColor()
		EndIf

		VectorSourceColor(iColor)		; [ZC-FlowTrail] was iTronColor()
		FillPath()
	EndProcedure

	; [ZC-FlowPulse] 2026-11-03 added - a light pulse running along the flow line in the direction of the
	; flow: a bright head with a fading tail, in a lighter shade of the line's colour. The window's timer
	; redraws the chart while a pulse is shown (see OnTimer).
	Procedure TronPulse(fX1.f, fY1.f, fC1X.f, fC1Y.f, fC2X.f, fC2Y.f, fX2.f, fY2.f)
		Protected fPhase.f, fT.f, fU.f, fX.f, fY.f, iK.i, iColor.i, iR.i, iG.i, iB.i, iMs.i

		If bPulse = #False
			ProcedureReturn
		EndIf

		bPulseShown	= #True
		iMs			= ElapsedMilliseconds() % #PulseMs		; [ZC-FlowPulse] fixed - % into an integer (PB has no % on floats)
		fPhase		= iMs
		fPhase		= fPhase / #PulseMs * 1.25				; 0 - 1.25, so the tail runs off the end too

		iColor	= iTronColor()
		iR		= (Red(iColor)		+ 255 * 2) / 3		; two thirds of the way to white
		iG		= (Green(iColor)	+ 255 * 2) / 3
		iB		= (Blue(iColor)		+ 255 * 2) / 3

		For iK = 11 To 0 Step -1						; the tail first, the head last (on top)
			fT = fPhase - iK * 0.02

			If fT < 0 Or fT > 1
				Continue
			EndIf

			fU = 1 - fT
			fX = fU * fU * fU * fX1 + 3 * fU * fU * fT * fC1X + 3 * fU * fT * fT * fC2X + fT * fT * fT * fX2
			fY = fU * fU * fU * fY1 + 3 * fU * fU * fT * fC1Y + 3 * fU * fT * fT * fC2Y + fT * fT * fT * fY2

			If iK = 0									; a soft glow round the head
				AddPathCircle(fX, fY, 9 * fBoost())		; [ZC-FlowCurBig] * fBoost()
				VectorSourceColor(RGBA(iR, iG, iB, 70))
				FillPath()
			EndIf

			AddPathCircle(fX, fY, (5 - iK * 0.3) * fBoost())	; [ZC-FlowCurBig] * fBoost()
			VectorSourceColor(RGBA(iR, iG, iB, 235 - iK * 18))
			FillPath()
		Next

	EndProcedure

	; [ZC-FlowTronBranch] a solid line along a curve (a straight line when the control points are on it), with
	; a small arrow head every 20 units and a bigger one at the end, so the direction can be seen all along it
	Procedure TronCurve(fX1.f, fY1.f, fC1X.f, fC1Y.f, fC2X.f, fC2Y.f, fX2.f, fY2.f)
		Protected iStep.i, fT.f, fU.f, fX.f, fY.f, fLX.f = fX1, fLY.f = fY1, fRun.f, fSeg.f
		Protected iSteps.i = 80
		Protected fHX.f = fX1, fHY.f = fY1		; a point just before the end, for the big head's direction
		Protected fK.f = fBoost()				; [ZC-FlowCurBig] bigger when zoomed out

		MovePathCursor(fX1, fY1)
		AddPathCurve(fC1X, fC1Y, fC2X, fC2Y, fX2, fY2)
		VectorSourceColor(iTronColor())
		StrokePath(2.6 * fK)		; [ZC-FlowCurBig] * fK

		For iStep = 1 To iSteps
			fT = iStep / iSteps
			fU = 1 - fT
			fX = fU * fU * fU * fX1 + 3 * fU * fU * fT * fC1X + 3 * fU * fT * fT * fC2X + fT * fT * fT * fX2
			fY = fU * fU * fU * fY1 + 3 * fU * fU * fT * fC1Y + 3 * fU * fT * fT * fC2Y + fT * fT * fT * fY2
			fSeg = Sqr((fX - fLX) * (fX - fLX) + (fY - fLY) * (fY - fLY))
			fRun + fSeg

			If fRun >= 160 * fK And iStep < iSteps - 4		; every 160 units ([ZC-FlowQuarterArrows] was 80), not right at the end (the big head is there)  [ZC-FlowCurBig] * fK  [ZC-FlowArrow2] 40 (was 20)  [ZC-FlowHalfArrows] 80: half as many (was 40)
				TronHead(fLX, fLY, fX, fY, 14 * fK)			; [ZC-FlowArrow2] 14 (was 7)
				fRun = 0
			EndIf

			If iStep = iSteps - 2 : fHX = fX : fHY = fY : EndIf

			fLX = fX
			fLY = fY
		Next

		TronHead(fHX, fHY, fX2, fY2, 22 * fK)	; [ZC-FlowCurBig] * fK  [ZC-FlowArrow2] 22 (was 11)
		TronPulse(fX1, fY1, fC1X, fC1Y, fC2X, fC2Y, fX2, fY2)	; [ZC-FlowPulse]
	EndProcedure

	; [ZC-FlowTronPath] the connector the trace just went along
	Procedure TronArrow(fX1.f, fY1.f, fX2.f, fY2.f)
		TronCurve(fX1, fY1, fX1, fY1, fX2, fY2, fX2, fY2)	; [ZC-FlowTronBranch] with the arrow heads (was a plain line + head)
	EndProcedure

	; [ZC-FlowTrail] 2026-11-03 added - the curve of a step from shape iFrom to shape iTo (taken out of DrawTronPath,
	; so the trail uses the same curves)
	Procedure TronGeom(iFrom.i, iTo.i, *G.stGeom)
		Protected fX1.f, fY1.f, fX2.f, fY2.f, fC1X.f, fC1Y.f, fC2X.f, fC2Y.f, fOut.f

		; [ZC-FlowTronArc] side by side (their heights overlap): an arc over the top of both, down onto this one
		If aNodes(iTo)\fY < aNodes(iFrom)\fY + aNodes(iFrom)\fBH And aNodes(iTo)\fY + aNodes(iTo)\fBH > aNodes(iFrom)\fY
			; [ZC-FlowTronArc2] changed - a flatter arc (rises 16 + 6% of the distance, at most 34; was always 45, so
			; arcs over several shapes stacked on top of each other), with the control points pulled in a quarter
			; of the way. Left to right it goes over the top; right to left (the way back) under the bottom, so the
			; two directions between the same shapes never lie on top of each other
			fX1		= aNodes(iFrom)\fX
			fX2		= aNodes(iTo)\fX
			fOut	= fMin(16 + Abs(fX2 - fX1) * 0.06, 34)
			
			If fX2 >= fX1					; [ZC-FlowTronArc2] going right: over the top
				fY1		= aNodes(iFrom)\fY
				fY2		= aNodes(iTo)\fY
				fOut	= fMin(fY1, fY2) - fOut
			Else							; [ZC-FlowTronArc2] going left: under the bottom
				fY1		= aNodes(iFrom)\fY + aNodes(iFrom)\fBH
				fY2		= aNodes(iTo)\fY + aNodes(iTo)\fBH
				fOut	= fMax(fY1, fY2) + fOut
			EndIf
			
			fC1X	= fX1 + (fX2 - fX1) * 0.25	; [ZC-FlowTronArc2] pulled in (was fX1)
			fC1Y	= fOut
			fC2X	= fX2 - (fX2 - fX1) * 0.25	; [ZC-FlowTronArc2] pulled in (was fX2)
			fC2Y	= fOut
		ElseIf aNodes(iTo)\fY > aNodes(iFrom)\fY + aNodes(iFrom)\fBH / 2		; going down: bottom of the last to the top of this one ([ZC-FlowTronArc] was If)
			fX1		= aNodes(iFrom)\fX
			fY1		= aNodes(iFrom)\fY + aNodes(iFrom)\fBH
			fX2		= aNodes(iTo)\fX
			fY2		= aNodes(iTo)\fY
			fC1X	= fX1
			fC1Y	= fY1 + (fY2 - fY1) * 0.5
			fC2X	= fX2
			fC2Y	= fY2 - (fY2 - fY1) * 0.5
		Else																				; going up (a loop): out to the right and back in
			fX1		= aNodes(iFrom)\fX + aNodes(iFrom)\fBW / 2
			fY1		= aNodes(iFrom)\fY + aNodes(iFrom)\fBH / 2
			fX2		= aNodes(iTo)\fX + aNodes(iTo)\fBW / 2
			fY2		= aNodes(iTo)\fY + aNodes(iTo)\fBH / 2
			fOut	= fMax(fX1, fX2) + 60
			fC1X	= fOut
			fC1Y	= fY1
			fC2X	= fOut
			fC2Y	= fY2
		EndIf

		*G\fX1 = fX1 : *G\fY1 = fY1 : *G\fC1X = fC1X : *G\fC1Y = fC1Y
		*G\fC2X = fC2X : *G\fC2Y = fC2Y : *G\fX2 = fX2 : *G\fY2 = fY2
	EndProcedure

	; [ZC-FlowTronPath] when the way wasn't a plain connector (into a branch, back up a loop, out of a
	; Select ...): a green curved arrow from the last shape to the current one, over the chart
	; [ZC-FlowTrail] changed - the curve is worked out by TronGeom()
	Procedure DrawTronPath()
		Protected stG.stGeom

		If iTronPrev < 0 Or iTronCur < 0 Or iTronPrev >= iNodeCount Or iTronCur >= iNodeCount Or iTronPrev = iTronCur	; [ZC-FlowUnder] bTronDrawn taken out
			ProcedureReturn
		EndIf

		; [ZC-FlowUnder] a plain connector is drawn by DrawSeq() itself (this now runs before DrawSeq(), so
		; bTronDrawn can't tell any more): the same test as there
		If aNodes(iTronPrev)\iNext = iTronCur And aNodes(iTronPrev)\iFalls And aNodes(iTronPrev)\fH = aNodes(iTronPrev)\fBH
			ProcedureReturn
		EndIf

		TronGeom(iTronPrev, iTronCur, @stG)
		TronCurve(stG\fX1, stG\fY1, stG\fC1X, stG\fC1Y, stG\fC2X, stG\fC2Y, stG\fX2, stG\fY2)	; [ZC-FlowTronBranch] solid with arrow heads (was dashed)
	EndProcedure

	; [ZC-FlowTrail] 2026-11-03 added - the steps before the current one, oldest first, each fainter and
	; thinner the older it is, in its own green / red / cyan. A step drawn once already (loops) isn't drawn again.
	Procedure DrawTrail()
		Protected iK.i, iJ.i, iAlpha.i, iColor.i, bSeen.b, stG.stGeom
		Protected iStep.i, fT.f, fU.f, fHX.f, fHY.f
		Protected fRun.f, fLX.f, fLY.f, fX.f, fY.f		; [ZC-FlowFadeLong]

		For iK = iTrailCount - 1 To 0 Step -1

			With aTrail(iK)

				If \iFrom < 0 Or \iTo < 0 Or \iFrom >= iNodeCount Or \iTo >= iNodeCount Or \iFrom = \iTo
					Continue
				EndIf

				If \iFrom = iTronPrev And \iTo = iTronCur
					Continue			; the current step is drawn bright anyway
				EndIf

				bSeen = #False

				For iJ = 0 To iK - 1	; drawn already as a newer step

					If aTrail(iJ)\iFrom = \iFrom And aTrail(iJ)\iTo = \iTo
						bSeen = #True
						Break
					EndIf

				Next

				If bSeen
					Continue
				EndIf

				iColor	= iTronColorOf(\iOutcome)
				iAlpha	= 190 - iK * 10		; [ZC-FlowFadeLong] fades over 16 steps (was 20 a step over 8)
				iColor	= RGBA(Red(iColor), Green(iColor), Blue(iColor), iAlpha)

				TronGeom(\iFrom, \iTo, @stG)
				MovePathCursor(stG\fX1, stG\fY1)
				AddPathCurve(stG\fC1X, stG\fC1Y, stG\fC2X, stG\fC2Y, stG\fX2, stG\fY2)
				VectorSourceColor(iColor)
				StrokePath((2.2 - iK * 0.075) * fBoost())	; [ZC-FlowCurBig] * fBoost()  [ZC-FlowFadeLong] 0.075 (was 0.15)

				; [ZC-FlowFadeLong] small arrow heads along it every 20 units, like the current step's line
				fRun	= 0
				fLX		= stG\fX1
				fLY		= stG\fY1

				For iStep = 1 To 76
					fT		= iStep / 80
					fU		= 1 - fT
					fX		= fU * fU * fU * stG\fX1 + 3 * fU * fU * fT * stG\fC1X + 3 * fU * fT * fT * stG\fC2X + fT * fT * fT * stG\fX2
					fY		= fU * fU * fU * stG\fY1 + 3 * fU * fU * fT * stG\fC1Y + 3 * fU * fT * fT * stG\fC2Y + fT * fT * fT * stG\fY2
					fRun	+ Sqr((fX - fLX) * (fX - fLX) + (fY - fLY) * (fY - fLY))

					If fRun >= 160 * fBoost()								; [ZC-FlowArrow2] 40 (was 20)  [ZC-FlowHalfArrows] 80: half as many (was 40)  [ZC-FlowQuarterArrows] 160: half again
						TronHead(fLX, fLY, fX, fY, 12 * fBoost(), iColor)	; [ZC-FlowArrow2] 12 (was 6)
						fRun = 0
					EndIf

					fLX = fX
					fLY = fY
				Next

				; a point just before the end, for the arrow head's direction
				fT	= 0.97
				fU	= 1 - fT
				fHX	= fU * fU * fU * stG\fX1 + 3 * fU * fU * fT * stG\fC1X + 3 * fU * fT * fT * stG\fC2X + fT * fT * fT * stG\fX2
				fHY	= fU * fU * fU * stG\fY1 + 3 * fU * fU * fT * stG\fC1Y + 3 * fU * fT * fT * stG\fC2Y + fT * fT * fT * stG\fY2
				TronHead(fHX, fHY, stG\fX2, stG\fY2, 16 * fBoost(), iColor)	; [ZC-FlowCurBig] * fBoost()  [ZC-FlowArrow2] 16 (was 8)

			EndWith

		Next

	EndProcedure

	; [ZC-FlowTrail] a step the trace has left goes to the front of the trail (the oldest drops off)
	Procedure TrailPush(iFrom.i, iTo.i, iOutcome.i)
		Protected iK.i

		For iK = #TrailMax - 1 To 1 Step -1
			aTrail(iK) = aTrail(iK - 1)
		Next

		aTrail(0)\iFrom	= iFrom
		aTrail(0)\iTo		= iTo
		aTrail(0)\iOutcome	= iOutcome

		If iTrailCount < #TrailMax
			iTrailCount + 1
		EndIf

	EndProcedure

	Procedure ShapeRound(fX.f, fY.f, fW.f, fH.f, fRad.f)
		MovePathCursor(fX + fRad, fY)
		AddPathArc(fX + fW,	fY,			fX + fW,	fY + fH,	fRad)
		AddPathArc(fX + fW,	fY + fH,	fX,			fY + fH,	fRad)
		AddPathArc(fX,		fY + fH,	fX,			fY,			fRad)
		AddPathArc(fX,		fY,			fX + fW,	fY,			fRad)
		ClosePath()
	EndProcedure

	; [ZC-FlowGlide] 2026-11-03 added - the arrival ring: a light green outline that swells out from the
	; picked shape and fades, so the eye finds where the trace (or a pick) landed
	Procedure DrawFlash()
		Protected iMs.i, fT.f, fD.f

		If bPulse = #False Or iFlashNode < 0 Or iFlashNode >= iNodeCount
			ProcedureReturn
		EndIf

		iMs = ElapsedMilliseconds() - qFlash

		If iMs >= #FlashMs
			iFlashNode = -1
			ProcedureReturn
		EndIf

		fT			= iMs
		fT			= fT / #FlashMs
		fD			= (4 + 16 * fT) * fBoost()	; [ZC-FlowCurBig] * fBoost()
		bPulseShown	= #True				; keeps the timer drawing frames until it is over

		If bBigShown And iFlashNode = iTronCur		; [ZC-FlowCurBig] round the magnified shape
			ShapeRound(fBigL - fD, fBigT - fD, fBigW + 2 * fD, fBigH + 2 * fD, 6 + fD)
		Else

			With aNodes(iFlashNode)
				ShapeRound(\fX - \fBW / 2 - fD, \fY - fD, \fBW + 2 * fD, \fBH + 2 * fD, 6 + fD)
			EndWith

		EndIf

		VectorSourceColor(RGBA(128, 255, 0, 230 * (1 - fT)))
		StrokePath((3.5 - 2 * fT) * fBoost())	; [ZC-FlowCurBig] * fBoost()
	EndProcedure

	Declare ShapeDiamond(fCX.f, fY.f, fW.f, fH.f)	; [ZC-FlowCurBig] (further down)
	Declare ShapeHex(fCX.f, fY.f, fW.f, fH.f)

	; [ZC-FlowCurBig] 2026-11-03 added - the shape the debugger is on, drawn again over the chart, #CurScale x
	; bigger (more when zoomed out, up to #CurScaleMax) round its own centre, with its text in bold, so the
	; current line can be read at a glance. The chart's layout doesn't change, so nothing else moves.
	Declare StepLineBand(iNode.i, fX.f, fY.f, fLine.f, fTW.f, fScale.f = 1)	; [ZC-FlowStepLine] defined further down, used here
	
	Procedure DrawCurrentBig()
		Protected fCX.f, fTop.f, fW.f, fH.f, fTW.f, fTH.f, sText.s, iType.i, fS.f, fCY.f
		Protected fSize.f, fWide.f, fFit.f, iIdx.i, iFill.i, fX.f, fY.f, iLines.i

		bBigShown = #False

		If iTronCur < 0 Or iTronCur >= iNodeCount Or iFontChartBold = 0 Or IsFont(iFontChartBold) = 0
			ProcedureReturn
		EndIf

		With aNodes(iTronCur)
			iType = \iType

			If iType = #NT_Repeat And \iLine2 > 0 And iTronLine = \iLine2		; on the Until line: its diamond
				fCX = \fX : fTop = \fY2 : fW = \fBW2 : fH = \fBH2 : fTW = \fTW2 : fTH = \fTH2 : sText = \sFoot
				iType = #NT_If
			Else
				fCX = \fX : fTop = \fY : fW = \fBW : fH = \fBH : fTW = \fTW : fTH = \fTH : sText = \sText
			EndIf

		EndWith

		If fW <= 0 Or fH <= 0
			ProcedureReturn
		EndIf

		fS		= fMin(#CurScale * fBoost(), #CurScaleMax)
		fCY		= fTop + fH / 2
		fBigW	= fW * fS
		fBigH	= fH * fS
		fBigL	= fCX - fBigW / 2
		fBigT	= fCY - fBigH / 2

		Select iType
			Case #NT_If, #NT_Select
				ShapeDiamond(fCX, fBigT, fBigW, fBigH)
				If iType = #NT_If : iFill = iColIf : Else : iFill = iColSelect : EndIf
			Case #NT_Loop
				ShapeHex(fCX, fBigT, fBigW, fBigH)
				iFill = iColLoop
			Case #NT_Repeat
				ShapeRound(fBigL, fBigT, fBigW, fBigH, 5 * fS)
				iFill = iColLoop
			Case #NT_Case
				ShapeRound(fBigL, fBigT, fBigW, fBigH, 5 * fS)
				iFill = iColCase
			Case #NT_Start, #NT_End
				ShapeRound(fBigL, fBigT, fBigW, fBigH, fBigH / 2)
				iFill = iColTerm
			Case #NT_Return
				ShapeRound(fBigL, fBigT, fBigW, fBigH, fBigH / 2)
				iFill = iColReturn
			Case #NT_Jump
				ShapeRound(fBigL, fBigT, fBigW, fBigH, 7 * fS)
				iFill = iColJump
			Case #NT_Label
				ShapeRound(fBigL, fBigT, fBigW, fBigH, 3 * fS)
				iFill = iColLabel
			Case #NT_Include
				AddPathBox(fBigL, fBigT, fBigW, fBigH)
				iFill = iColInclude
			Default
				AddPathBox(fBigL, fBigT, fBigW, fBigH)
				iFill = iColProcess
		EndSelect

		; the same light green | dark green | light green frame as the selected shape
		VectorSourceColor(iFill)
		FillPath(#PB_Path_Preserve)
		VectorSourceColor(RGBA(128, 255, 0, 255))
		StrokePath(7 * fMin(fS, 2), #PB_Path_Preserve)
		VectorSourceColor(iColSel)
		StrokePath(2 * fMin(fS, 2))

		; the text in bold, fS x the size (smaller if the bold text would be wider than the shape allows)
		If sText <> ""
			fSize	= #FontPx * iFontSize / 10.0
			iLines	= CountString(sText, #LF$) + 1
			VectorFont(FontID(iFontChartBold), fSize * fS)

			For iIdx = 1 To iLines
				fWide = fMax(fWide, VectorTextWidth(StringField(sText, iIdx, #LF$)))
			Next

			fFit = 1

			If fWide > fTW * fS And fWide > 0
				fFit = fTW * fS / fWide
				VectorFont(FontID(iFontChartBold), fSize * fS * fFit)
			EndIf

			fX = fCX - fTW * fS / 2
			fY = fCY - fTH * fS * fFit / 2
			
			If iType = #NT_Process			; [ZC-FlowStepLine] the statement the debugger is on, lit up in the magnified box too
				StepLineBand(iTronCur, fX, fY, fLineH * fS * fFit, fTW * fS, fS)
			EndIf
			
			VectorSourceColor(iColText)

			For iIdx = 1 To iLines
				MovePathCursor(fX, fY + (iIdx - 1) * fLineH * fS * fFit)
				DrawVectorText(StringField(sText, iIdx, #LF$))
			Next

			VectorFont(FontID(iFontChart), fSize)		; back to the plain font
		EndIf

		bBigShown = #True
	EndProcedure

	Procedure ShapeDiamond(fCX.f, fY.f, fW.f, fH.f)
		MovePathCursor(fCX, fY)
		AddPathLine(fCX + fW / 2,	fY + fH / 2)
		AddPathLine(fCX,			fY + fH)
		AddPathLine(fCX - fW / 2,	fY + fH / 2)
		ClosePath()
	EndProcedure

	Procedure ShapeHex(fCX.f, fY.f, fW.f, fH.f)
		Protected fTip.f = fH / 2
		MovePathCursor(fCX - fW / 2 + fTip,	fY)
		AddPathLine(fCX + fW / 2 - fTip,	fY)
		AddPathLine(fCX + fW / 2,			fY + fH / 2)
		AddPathLine(fCX + fW / 2 - fTip,	fY + fH)
		AddPathLine(fCX - fW / 2 + fTip,	fY + fH)
		AddPathLine(fCX - fW / 2,			fY + fH / 2)
		ClosePath()
	EndProcedure

	; multi-line text block, centred in a shape of height fBoxH
	; [ZC-FlowStepLine] added - while the debugger is in statement box iNode, light up the text line(s) of the
	; statement it is on: a soft band behind them and a small arrow on the left, in the trace colour.
	; fX / fY: where the text starts, fLine: the line height, fTW: the text width (all as DrawBlockText uses)
	Procedure StepLineBand(iNode.i, fX.f, fY.f, fLine.f, fTW.f, fScale.f = 1)	; fScale: the magnified shape's size (DrawCurrentBig)
		Protected iIdx.i, iCount.i, fRowY.f
		
		If iNode < 0 Or iNode >= iNodeCount Or iNode <> iTronCur Or iTronLine < 1 Or aNodes(iNode)\sTextSrc = ""
			ProcedureReturn
		EndIf
		
		If aNodes(iNode)\iSteps < 2		; one step: the whole box is the step, nothing to pick out
			ProcedureReturn
		EndIf
		
		iCount	= CountString(aNodes(iNode)\sTextSrc, "|") - 1
		
		For iIdx = 1 To iCount
			
			If Val(StringField(aNodes(iNode)\sTextSrc, iIdx + 1, "|")) = iTronLine
				fRowY = fY + (iIdx - 1) * fLine
				; [ZC-FlowStepLine2] stronger: an amber band (was the trace colour at alpha 70, too faint on the blue box)
				; with a bright amber outline, and a bigger arrow
				AddPathBox(fX - 11 * fScale, fRowY + 1, fTW + 18 * fScale, fLine)	; inside the box (#PadX = 12 each side)
				VectorSourceColor(RGBA(255, 190, 0, 105))					; the band
				FillPath(#PB_Path_Preserve)
				VectorSourceColor(RGBA(255, 210, 40, 255))					; its outline
				StrokePath(1.6 * fScale)
				MovePathCursor(fX - 11 * fScale, fRowY + 1 + fLine / 2 - 5.5 * fScale)	; the arrow, in the band's left end, pointing at the line
				AddPathLine(fX - 1 * fScale, fRowY + 1 + fLine / 2)
				AddPathLine(fX - 11 * fScale, fRowY + 1 + fLine / 2 + 5.5 * fScale)
				ClosePath()
				VectorSourceColor(RGBA(255, 235, 0, 255))					; [ZC-FlowStepLine2] yellow arrow (Zeb)
				FillPath()
			EndIf
			
		Next
		
	EndProcedure
	
	Procedure DrawBlockText(sText.s, fCX.f, fTop.f, fBoxH.f, fTW.f, fTH.f, iNode.i = -1)	; [ZC-FlowSelText] + iNode
		Protected iIdx.i, fX.f = fCX - fTW / 2, fY.f = fTop + (fBoxH - fTH) / 2
		Protected fSize.f, fWide.f, fScale.f = 1.0, fLine.f = fLineH

		; [ZC-FlowStartBig] the Start oval: bold, #StartScale x the size (laid out for it in LayoutNode)
		If iNode >= 0 And iNode < iNodeCount And (aNodes(iNode)\iType = #NT_Start Or aNodes(iNode)\iType = #NT_End) And iFontChartBold And IsFont(iFontChartBold)	; [ZC-FlowEndBig] + #NT_End
			fSize = #FontPx * iFontSize / 10.0
			VectorFont(FontID(iFontChartBold), fSize * #StartScale)
			VectorSourceColor(iColText)

			For iIdx = 1 To CountString(sText, #LF$) + 1
				MovePathCursor(fX, fY + (iIdx - 1) * fLineH * #StartScale)
				DrawVectorText(StringField(sText, iIdx, #LF$))
			Next

			VectorFont(FontID(iFontChart), fSize)		; back to the plain font for the rest
			ProcedureReturn
		EndIf

		; [ZC-FlowSelText] the selected / traced shape: bold italic in the highlight colour, made smaller if
		; that is wider than the plain text (the shape was sized for the plain text)
		If iNode >= 0 And iNode = iSel And iFontChartSel And IsFont(iFontChartSel)
			fSize = #FontPx * iFontSize / 10.0
			VectorFont(FontID(iFontChartSel), fSize)

			For iIdx = 1 To CountString(sText, #LF$) + 1
				fWide = fMax(fWide, VectorTextWidth(StringField(sText, iIdx, #LF$)))
			Next

			If fWide > fTW And fWide > 0
				fScale = fTW / fWide
				VectorFont(FontID(iFontChartSel), fSize * fScale)
			EndIf

			fLine	= fLineH * fScale
			fY		= fTop + (fBoxH - fTH * fScale) / 2
			StepLineBand(iNode, fX, fY, fLine, fTW)	; [ZC-FlowStepLine] the statement the debugger is on, behind the text
			VectorSourceColor(iColText)		; [ZC-FlowSelDark] was iColSel: dark green text couldn't be read on the shapes

			For iIdx = 1 To CountString(sText, #LF$) + 1
				MovePathCursor(fX, fY + (iIdx - 1) * fLine)
				DrawVectorText(StringField(sText, iIdx, #LF$))
			Next

			VectorFont(FontID(iFontChart), fSize)		; back to the plain font for the rest
			ProcedureReturn
		EndIf

		StepLineBand(iNode, fX, fY, fLineH, fTW)	; [ZC-FlowStepLine] the statement the debugger is on, behind the text
		VectorSourceColor(iColText)

		For iIdx = 1 To CountString(sText, #LF$) + 1
			MovePathCursor(fX, fY + (iIdx - 1) * fLineH)
			DrawVectorText(StringField(sText, iIdx, #LF$))
		Next

	EndProcedure

	; [ZC-FlowSteps] a small circle with the number of steps, centred on a statement box's top right corner
	; [ZC-FlowStepsNow] which step of statement box iNode the debugger is on (1 = its first line), 0 = not in it
	Procedure.i iStepNow(iNode.i)
		Protected iField.i

		If iNode <> iTronCur Or iTronLine < 1 Or aNodes(iNode)\sSrcLines = ""
			ProcedureReturn 0
		EndIf

		For iField = 2 To CountString(aNodes(iNode)\sSrcLines, "|")
			If Val(StringField(aNodes(iNode)\sSrcLines, iField, "|")) = iTronLine : ProcedureReturn iField - 1 : EndIf
		Next

		ProcedureReturn 0
	EndProcedure

	Procedure DrawStepBadge(fCX.f, fCY.f, iSteps.i, iNow.i = 0, bSmall.i = #False)	; [ZC-FlowStepsNow] + iNow: "2/4" while the debugger is in it [ZC-FlowTronArc] + bSmall (the legend)
		Protected sNum.s = Str(iSteps), fSize.f = #FontPx * iFontSize / 10.0, fR.f
		Protected fScale.f = 1, iMs.i, fT.f		; [ZC-FlowTrail] the pop

		If iNow > 0 : sNum = Str(iNow) + "/" + Str(iSteps) : EndIf	; [ZC-FlowStepsNow]

		; [ZC-FlowTronArc] the box the debugger is in: about twice the size, bold, with a light / dark green ring
		If iNow > 0 And bSmall = #False And iFontChartBold And IsFont(iFontChartBold)

			; [ZC-FlowTrail] the number went up: the circle pops (swells and settles back)
			If iNow <> iPopNow
				iPopNow	= iNow
				qPop	= ElapsedMilliseconds()
			EndIf

			iMs = ElapsedMilliseconds() - qPop

			If bPulse And iMs < #PopMs
				fT			= iMs
				fT			= fT / #PopMs
				fScale		= 1 + 0.4 * Sin(#PI * fT)
				bPulseShown	= #True		; keeps the timer drawing frames until it is over
			EndIf

			VectorFont(FontID(iFontChartBold), fSize * 1.5 * fScale)	; [ZC-FlowTrail] * fScale
			fR = fMax(VectorTextWidth(sNum), VectorTextHeight(sNum)) / 2 + 6

			AddPathCircle(fCX, fCY, fR)
			VectorSourceColor(RGBA(235, 235, 235, 255))
			FillPath(#PB_Path_Preserve)
			VectorSourceColor(RGBA(128, 255, 0, 255))
			StrokePath(5, #PB_Path_Preserve)
			VectorSourceColor(iColSel)
			StrokePath(1.6)
		Else
			VectorFont(FontID(iFontChart), fSize * 0.8)
			fR = fMax(VectorTextWidth(sNum), VectorTextHeight(sNum)) / 2 + 3

			AddPathCircle(fCX, fCY, fR)
			VectorSourceColor(RGBA(235, 235, 235, 255))
			FillPath(#PB_Path_Preserve)
			VectorSourceColor(iColEdge)
			StrokePath(1)
		EndIf

		VectorSourceColor(RGBA(20, 20, 20, 255))
		MovePathCursor(fCX - VectorTextWidth(sNum) / 2, fCY - VectorTextHeight(sNum) / 2)
		DrawVectorText(sNum)

		VectorFont(FontID(iFontChart), fSize)		; back to the chart font
	EndProcedure

	Procedure DrawSmall(sText.s, fX.f, fY.f)
		VectorSourceColor(iColDim)
		MovePathCursor(fX, fY)
		DrawVectorText(sText)
	EndProcedure

	; ----------------------------------------------------------------------
	; Chart drawing
	; ----------------------------------------------------------------------

	Declare DrawSeq(iFirst.i, fAX.f, fTop.f)

	Procedure DrawNode(iNode.i, fAX.f, fTop.f)
		Protected fHW.f, fMid.f, fBodyTop.f, fBottom.f, fNoX.f, fEnd.f
		Protected fLX.f, fRX.f, fBack.f, fJoin.f, fFootTop.f, fMid2.f
		Protected fCX.f, fCaseTop.f, fCaseBot.f, fBus1.f, fBus2.f
		Protected fMin1.f, fMax1.f, fMin2.f, fMax2.f
		Protected iCase.i, iFalls.i, iAny.i

		With aNodes(iNode)
			\fX = fAX
			\fY = fTop

			Select \iType

				Case #NT_If
					ShapeDiamond(fAX, fTop, \fBW, \fBH)
					FillStroke(iColIf, iNode)
					DrawBlockText(\sText, fAX, fTop, \fBH, \fTW, \fTH, iNode)	; [ZC-FlowSelText] + iNode
					fHW			= \fBW / 2
					fMid		= fTop + \fBH / 2
					fBodyTop	= fTop + \fBH + #GapY
					fBottom		= fTop + \fH
					fNoX		= fAX + \fAux

					; Yes - straight down
					DrawArrow(fAX, fTop + \fBH, fAX, fBodyTop)
					DrawSmall("Yes", fAX + 5, fTop + \fBH + 1)

					If \iFirst >= 0
						DrawSeq(\iFirst, fAX, fBodyTop)
						If iSeqFallsOf(\iFirst) : PathLine(fAX, fBodyTop + fSeqHeight(\iFirst), fAX, fBottom) : EndIf
					Else
						PathLine(fAX, fBodyTop, fAX, fBottom)
					EndIf

					; No - out to the right, down, back to the axis
					PathLine(fAX + fHW, fMid, fNoX, fMid)
					DrawSmall("No", fAX + fHW + 5, fMid - fLineH - 1)

					If \iAlt >= 0
						DrawArrow(fNoX, fMid, fNoX, fBodyTop)
						DrawSeq(\iAlt, fNoX, fBodyTop)

						If iSeqFallsOf(\iAlt)
							PathLine(fNoX, fBodyTop + fSeqHeight(\iAlt), fNoX, fBottom)
							DrawArrow(fNoX, fBottom, fAX, fBottom)
						EndIf

					Else
						PathLine(fNoX, fMid, fNoX, fBottom)
						DrawArrow(fNoX, fBottom, fAX, fBottom)
					EndIf

				Case #NT_Select
					ShapeDiamond(fAX, fTop, \fBW, \fBH)
					FillStroke(iColSelect, iNode)
					DrawBlockText(\sText, fAX, fTop, \fBH, \fTW, \fTH, iNode)	; [ZC-FlowSelText] + iNode
					fBus1		= fTop + \fBH + #GapY / 2
					fCaseTop	= fTop + \fBH + #GapY
					fBus2		= fCaseTop + \fAux + #GapY / 2
					fBottom		= fTop + \fH
					fMin1		= fAX : fMax1 = fAX : fMin2 = fAX : fMax2 = fAX
					PathLine(fAX, fTop + \fBH, fAX, fBus1)
					iCase		= \iFirst

					While iCase >= 0
						fCX = fAX + aNodes(iCase)\fY2		; column offset from layout
						aNodes(iCase)\fX	= fCX
						aNodes(iCase)\fY	= fCaseTop
						fMin1				= fMin(fMin1, fCX)
						fMax1				= fMax(fMax1, fCX)
						DrawArrow(fCX, fBus1, fCX, fCaseTop)
						ShapeRound(fCX - aNodes(iCase)\fBW / 2, fCaseTop, aNodes(iCase)\fBW, aNodes(iCase)\fBH, 5)
						FillStroke(iColCase, iCase)
						DrawBlockText(aNodes(iCase)\sText, fCX, fCaseTop, aNodes(iCase)\fBH, aNodes(iCase)\fTW, aNodes(iCase)\fTH, iCase)	; [ZC-FlowSelText] + iCase
						fCaseBot	= fCaseTop + aNodes(iCase)\fBH
						fEnd		= fCaseBot

						If aNodes(iCase)\iFirst >= 0
							DrawArrow(fCX, fCaseBot, fCX, fCaseBot + #GapY)
							DrawSeq(aNodes(iCase)\iFirst, fCX, fCaseBot + #GapY)
							fEnd = fCaseBot + #GapY + aNodes(iCase)\fAux
						EndIf

						If aNodes(iCase)\iFalls
							PathLine(fCX, fEnd, fCX, fBus2)
							fMin2	= fMin(fMin2, fCX)
							fMax2	= fMax(fMax2, fCX)
							iAny	= #True
						EndIf

						iCase = aNodes(iCase)\iNext
					Wend

					PathLine(fMin1, fBus1, fMax1, fBus1, #False)	; [ZC-FlowChevrons] #False: the Case bar has no one direction

					If iAny
						PathLine(fMin2, fBus2, fMax2, fBus2, #False)	; [ZC-FlowChevrons] #False: the joining bar has no one direction
						PathLine(fAX, fBus2, fAX, fBottom)
					EndIf

				Case #NT_Loop
					ShapeHex(fAX, fTop, \fBW, \fBH)
					FillStroke(iColLoop, iNode)
					DrawBlockText(\sText, fAX, fTop, \fBH, \fTW, \fTH, iNode)	; [ZC-FlowSelText] + iNode
					fHW			= \fBW / 2
					fMid		= fTop + \fBH / 2
					fBodyTop	= fTop + \fBH + #GapY
					fBack		= fBodyTop + \fAux + #GapY
					fBottom		= fTop + \fH
					fLX			= fAX - \fL + #LoopGap / 2
					fRX			= fAX + \fR - #LoopGap / 2
					DrawArrow(fAX, fTop + \fBH, fAX, fBodyTop)
					fEnd		= fBodyTop
					iFalls		= #True

					If \iFirst >= 0
						DrawSeq(\iFirst, fAX, fBodyTop)
						fEnd	= fBodyTop + \fAux
						iFalls	= iSeqFallsOf(\iFirst)
					EndIf

					If iFalls								; back to the top
						MovePathCursor(fAX, fEnd)
						AddPathLine(fAX, fBack)
						AddPathLine(fLX, fBack)
						AddPathLine(fLX, fMid)
						StrokeLines()
						Chevrons(fAX, fEnd, fAX, fBack)		; [ZC-FlowChevrons] down,
						Chevrons(fAX, fBack, fLX, fBack)	; [ZC-FlowChevrons] left
						Chevrons(fLX, fBack, fLX, fMid)		; [ZC-FlowChevrons] and up, back to the top
						DrawArrow(fLX, fMid, fAX - fHW, fMid)
					EndIf

					; loop finished - exit on the right
					MovePathCursor(fAX + fHW, fMid)
					AddPathLine(fRX, fMid)
					AddPathLine(fRX, fBottom)
					StrokeLines()
					Chevrons(fAX + fHW, fMid, fRX, fMid)	; [ZC-FlowChevrons] out to the right
					Chevrons(fRX, fMid, fRX, fBottom)		; [ZC-FlowChevrons] and down
					DrawArrow(fRX, fBottom, fAX, fBottom)

				Case #NT_Repeat
					fJoin		= fTop + #GapY / 2
					fBodyTop	= fTop + #GapY
					fLX			= fAX - \fL + #LoopGap / 2
					PathLine(fAX, fTop, fAX, fJoin)
					DrawArrow(fAX, fJoin, fAX, fBodyTop)
					AddPathCircle(fAX, fJoin, 3)
					VectorSourceColor(iColLine)
					FillPath()
					fEnd		= fBodyTop
					iFalls		= #True

					If \iFirst >= 0
						DrawSeq(\iFirst, fAX, fBodyTop)
						fEnd	= fBodyTop + \fAux
						iFalls	= iSeqFallsOf(\iFirst)
					EndIf

					If \iFlag								; ForEver
						fBack = fEnd + #GapY / 2

						If iFalls
							MovePathCursor(fAX, fEnd)
							AddPathLine(fAX, fBack)
							AddPathLine(fLX, fBack)
							AddPathLine(fLX, fJoin)
							StrokeLines()
							Chevrons(fAX, fBack, fLX, fBack)	; [ZC-FlowChevrons] left
							Chevrons(fLX, fBack, fLX, fJoin)	; [ZC-FlowChevrons] and up
							DrawArrow(fLX, fJoin, fAX - 3, fJoin)
							DrawSmall("ForEver", fLX + 4, fBack + 2)
						EndIf

						If \iFalls : PathLine(fAX, fBack, fAX, fTop + \fH) : EndIf	; left by Break

					Else									; Until <cond>
						fFootTop	= fEnd + #GapY
						\fY2		= fFootTop
						fMid2		= fFootTop + \fBH2 / 2
						If iFalls : DrawArrow(fAX, fEnd, fAX, fFootTop) : EndIf
						ShapeDiamond(fAX, fFootTop, \fBW2, \fBH2)
						FillStroke(iColLoop, iNode)
						DrawBlockText(\sFoot, fAX, fFootTop, \fBH2, \fTW2, \fTH2, iNode)	; [ZC-FlowSelText] + iNode
						MovePathCursor(fAX - \fBW2 / 2, fMid2)
						AddPathLine(fLX, fMid2)
						AddPathLine(fLX, fJoin)
						StrokeLines()
						Chevrons(fAX - \fBW2 / 2, fMid2, fLX, fMid2)	; [ZC-FlowChevrons] left
						Chevrons(fLX, fMid2, fLX, fJoin)			; [ZC-FlowChevrons] and up
						DrawArrow(fLX, fJoin, fAX - 3, fJoin)
						DrawSmall("No", fAX - \fBW2 / 2 - 22, fMid2 - fLineH - 1)
						DrawSmall("Yes", fAX + 5, fFootTop + \fBH2 + 1)
					EndIf

				Default										; plain boxes
					Select \iType
						Case #NT_Start, #NT_End
							ShapeRound(fAX - \fBW / 2, fTop, \fBW, \fBH, \fBH / 2)
							FillStroke(iColTerm, iNode)
						Case #NT_Return
							ShapeRound(fAX - \fBW / 2, fTop, \fBW, \fBH, \fBH / 2)
							FillStroke(iColReturn, iNode)
						Case #NT_Jump
							ShapeRound(fAX - \fBW / 2, fTop, \fBW, \fBH, 7)
							FillStroke(iColJump, iNode)
						Case #NT_Label
							ShapeRound(fAX - \fBW / 2, fTop, \fBW, \fBH, 3)
							FillStroke(iColLabel, iNode)
						Case #NT_Include
							AddPathBox(fAX - \fBW / 2, fTop, \fBW, \fBH)

							If \sFoot = ""
								FillStroke(iColTerm, iNode)					; include not found
							Else
								FillStroke(iColInclude, iNode)
							EndIf

							PathLine(fAX - \fBW / 2 + 7,	fTop,	fAX - \fBW / 2 + 7,	fTop + \fBH, #False)	; [ZC-FlowChevrons] #False: a box's side bar, not a flow line
							PathLine(fAX + \fBW / 2 - 7,	fTop,	fAX + \fBW / 2 - 7,	fTop + \fBH, #False)	; [ZC-FlowChevrons] #False: a box's side bar, not a flow line
						Default
							AddPathBox(fAX - \fBW / 2, fTop, \fBW, \fBH)
							FillStroke(iColProcess, iNode)
					EndSelect

					DrawBlockText(\sText, fAX, fTop, \fBH, \fTW, \fTH, iNode)	; [ZC-FlowSelText] + iNode

					If \iType = #NT_Process And \iSteps > 1		; [ZC-FlowSteps] how many steps through this box
						DrawStepBadge(fAX + \fBW / 2, fTop, \iSteps, iStepNow(iNode))	; [ZC-FlowStepsNow] + how far the debugger has got
					EndIf

			EndSelect

		EndWith

	EndProcedure

	Procedure DrawSeq(iFirst.i, fAX.f, fTop.f)
		Protected iNode.i = iFirst, fY.f = fTop

		While iNode >= 0
			DrawNode(iNode, fAX, fY)

			If aNodes(iNode)\iNext >= 0 And aNodes(iNode)\iFalls

				If iNode = iTronPrev And aNodes(iNode)\iNext = iTronCur And aNodes(iNode)\fH = aNodes(iNode)\fBH	; [ZC-FlowTronPath] the trace went along this one
					TronArrow(fAX, fY + aNodes(iNode)\fH, fAX, fY + aNodes(iNode)\fH + #GapY)
					bTronDrawn = #True
				Else
					DrawArrow(fAX, fY + aNodes(iNode)\fH, fAX, fY + aNodes(iNode)\fH + #GapY)
				EndIf

			EndIf

			fY		= fY + aNodes(iNode)\fH + #GapY
			iNode	= aNodes(iNode)\iNext
		Wend

	EndProcedure

	; scrollbars follow the chart size, zoom and position
	; scroll position = how far the chart's top-left margin is past the view
	Procedure UpdateScrollBars()
		Protected iMaxV.i, iMaxH.i, iPosV.i, iPosH.i

		If iRoot < 0
			DisableGadget(iScrollV, #True)
			DisableGadget(iScrollH, #True)
			ProcedureReturn
		EndIf

		iMaxV	= fChartH * fZoom + 2 * #Margin
		iMaxH	= (fChartL + fChartR) * fZoom + 2 * #Margin
		iPosV	= #Margin - fPanY
		iPosH	= fChartL * fZoom + #Margin - fPanX
		SetGadgetAttribute(iScrollV,	#PB_ScrollBar_Maximum,		iMaxV)
		SetGadgetAttribute(iScrollV,	#PB_ScrollBar_PageLength,	iCanvasH)
		SetGadgetAttribute(iScrollH,	#PB_ScrollBar_Maximum,		iMaxH)
		SetGadgetAttribute(iScrollH,	#PB_ScrollBar_PageLength,	iCanvasW)
		SetGadgetState(iScrollV, iPosV)							; PB clamps it to the range
		SetGadgetState(iScrollH, iPosH)
		DisableGadget(iScrollV, Bool(iMaxV <= iCanvasH))
		DisableGadget(iScrollH, Bool(iMaxH <= iCanvasW))
	EndProcedure

	Declare DrawMap()		; [ZC-FlowMap] further down
	Declare ShowNodeInfo(iNode.i)	; [ZC-FlowVar] further down
	Declare RequestRedraw()			; [ZC-FlowVar] further down (used by FocusPendingLine)
	Declare PresentRefresh(bForce.b)	; [ZC-FlowWeb] further down (used by BuildChart)
	Declare WorkShow(bOn.b)			; [ZC-FlowWebView] further down: the WebView view shown / hidden (BuildChart, SetMapMode)
	Declare WorkLayout()				; [ZC-FlowWebView] further down: its size follows the chart pane (OnTimer)
	Declare WorkTraceSync()				; [ZC-FlowTrace] further down: the debugger's trace into the Web view (Redraw)

	; [ZC-FlowVar] picks out the shape of the line asked for and brings it into view (the shapes
	; only have their places once the chart has been drawn, so Redraw() calls this)
	Procedure FocusPendingLine()
		Protected iN.i, iBest.i = -1, iBestLine.i, sKey.s = LCase(sPendingFile)
		Protected fM.f, fSL.f, fSR.f, fST.f, fSB.f, bInView.b	; [ZC-FlowStill]
		Protected fMX.f, fMY.f, fS.f, bOutX.b, bOutY.b			; [ZC-FlowScroll]
		Protected fRefX.f, fRefY.f, bWasGlide.b					; [ZC-FlowSlow2]
		Protected bWhole.b										; [ZC-FlowStillAll] the whole chart is in view

		For iN = 0 To iNodeCount - 1

			If aNodes(iN)\iLine > 0 And aNodes(iN)\iLine <= iPendingLine And aNodes(iN)\iLine >= iBestLine
				If sKey = "" Or LCase(aNodes(iN)\sFile) = sKey : iBest = iN : iBestLine = aNodes(iN)\iLine : EndIf
			EndIf

		Next

		iPendingLine = 0

		If iBest >= 0

			If bTronPending And iBest <> iTronCur		; [ZC-FlowTronPath] remember where the trace came from

				If iTronPrev >= 0 And iTronCur >= 0		; [ZC-FlowTrail] the step being left goes on the trail
					TrailPush(iTronPrev, iTronCur, iTronOutcome)
				EndIf

				iTronPrev		= iTronCur
				iTronCur		= iBest
				iTronOutcome	= iTronOutcomeOf(iTronPrev, iTronCur)	; [ZC-FlowTronBranch] true / false / plain
			EndIf

			bTronPending = #False						; [ZC-FlowTronPath] (set again by the next traced line)

			iSel	= iBest

			; [ZC-FlowStillAll] added 29/11/2026 - the whole chart in view (same chart): the view stays still, in Follow mode
			; too - only the trace moves (it slid with the shapes near an edge, and Follow always centred them)
			bWhole = Bool(iCurProc = iGlideProc And fPanX - fChartL * fZoom >= -1 And fPanX + fChartR * fZoom <= iCanvasW + 1 And fPanY >= -1 And fPanY + fChartH * fZoom <= iCanvasH + 1)

			; [ZC-FlowGlide] changed - in the same chart the view slides there (and a ring swells out round the
			; shape); in a new chart, or with the animations off (F2), it jumps there as before
			; [ZC-FlowFollowMode] added - Follow: the view keeps the traced shape in the middle, catching up softly
			; (it carries on smoothly across trace steps); Still: the [ZC-FlowStill] rules below
			If bWhole											; [ZC-FlowStillAll]
				bFollowGlide	= #False
				bGlide			= #False
			ElseIf bFollow
				fGlideToX	= iCanvasW / 2 - aNodes(iBest)\fX * fZoom		; the traced shape across the middle, a third of the way down
				fGlideToY	= iCanvasH / 3 - aNodes(iBest)\fY * fZoom

				If bPulse And iCurProc = iGlideProc
					bGlide			= #False
					bFollowGlide	= #True
					qFollowTick		= ElapsedMilliseconds()
				Else
					bFollowGlide	= #False
					fPanX			= fGlideToX
					fPanY			= fGlideToY
				EndIf

			Else
				bFollowGlide = #False

				; [ZC-FlowSlow2] added - a slide still under way: the shape is judged against where the view is
				; going, not where it is now, so the next trace steps don't restart (speed up) the slide
				bWasGlide = Bool(bGlide And iCurProc = iGlideProc)

				If bWasGlide
					fRefX = fGlideToX
					fRefY = fGlideToY
				Else
					fRefX = fPanX
					fRefY = fPanY
				EndIf

				fGlideToX	= iCanvasW / 2 - aNodes(iBest)\fX * fZoom
				fGlideToY	= iCanvasH / 3 - aNodes(iBest)\fY * fZoom

				; [ZC-FlowStill] added - while the shape is well inside the visible area (always so
				; when the whole procedure fits), the view keeps still and only the trace moves over it. It only
				; slides when the shape would be off the edge (30 px margin).
				fM		= DesktopScaledX(30)
				fSL		= fRefX + (aNodes(iBest)\fX - aNodes(iBest)\fBW / 2) * fZoom	; [ZC-FlowSlow2] fRefX / fRefY (were fPanX / fPanY)
				fSR		= fRefX + (aNodes(iBest)\fX + aNodes(iBest)\fBW / 2) * fZoom
				fST		= fRefY + aNodes(iBest)\fY * fZoom
				fSB		= fRefY + (aNodes(iBest)\fY + aNodes(iBest)\fBH) * fZoom

				; [ZC-FlowScroll] the magnified shape ([ZC-FlowCurBig]) needs the extra room too
				fMX = fM
				fMY = fM

				If iBest = iTronCur
					fS	= fMin(#CurScale * fBoost(), #CurScaleMax)
					fMX	+ (fS - 1) * aNodes(iBest)\fBW / 2 * fZoom
					fMY	+ (fS - 1) * aNodes(iBest)\fBH / 2 * fZoom
				EndIf

				bOutX	= Bool(fSL < fMX Or fSR > iCanvasW - fMX)
				bOutY	= Bool(fST < fMY Or fSB > iCanvasH - fMY)
				bInView	= Bool(bOutX = #False And bOutY = #False)

				; [ZC-FlowScroll] changed - the view only moves on the side the shape is off: off the bottom / top
				; it scrolls up / down only (the shape a third of the way down), off a side it scrolls across only.
				; A new chart with the shape out of view still centres on it straight away.
				If iCurProc = iGlideProc Or bInView
					If bOutX = #False : fGlideToX = fRefX : EndIf	; [ZC-FlowSlow2] fRefX / fRefY (were fPanX / fPanY)
					If bOutY = #False : fGlideToY = fRefY : EndIf
				EndIf

				If bWasGlide And bInView
					; [ZC-FlowSlow2] the slide under way will show it: let it carry on as it is
				ElseIf bPulse And iCurProc = iGlideProc And (Abs(fGlideToX - fPanX) > 4 Or Abs(fGlideToY - fPanY) > 4)
					fGlideFromX	= fPanX
					fGlideFromY	= fPanY
					qGlideStart	= ElapsedMilliseconds()
					bGlide		= #True
					iGlideDur	= #GlideMs		; [ZC-FlowSlow2] always the full slow slide (it carries on across trace steps; was cut to 80% of the step time)
				Else
					bGlide	= #False
					fPanX	= fGlideToX
					fPanY	= fGlideToY
				EndIf

			EndIf

			iGlideProc = iCurProc

			If bPulse
				iFlashNode	= iBest
				qFlash		= ElapsedMilliseconds()
			EndIf

			ShowNodeInfo(iBest)
			RequestRedraw()
		EndIf

	EndProcedure


	; ----------------------------------------------------------------------
	; [ZC-FlowLegend] Legend - the key to the shapes and colours. Drawn over the top-right
	; corner of the visible chart at a fixed size: it doesn't zoom or scroll with the chart.
	; ----------------------------------------------------------------------

	; fill + thin edge for a legend sample
	Procedure LegendFill(iFill.i, fEdge.f)
		VectorSourceColor(iFill)
		FillPath(#PB_Path_Preserve)
		VectorSourceColor(iColEdge)
		StrokePath(fEdge)
	EndProcedure

	; a map call line with its arrow head, for the legend
	Procedure LegendArrow(fX1.f, fY.f, fX2.f, iColor.i, fS.f)
		MovePathCursor(fX1, fY)
		AddPathLine(fX2 - 6 * fS, fY)
		VectorSourceColor(iColor)
		StrokePath(2.4 * fS)
		MovePathCursor(fX2, fY)
		AddPathLine(fX2 - 8 * fS,	fY - 4 * fS)
		AddPathLine(fX2 - 8 * fS,	fY + 4 * fS)
		ClosePath()
		FillPath()
	EndProcedure

	Procedure DrawLegend()
		Protected fS.f		= DesktopScaledX(100) / 100.0				; screen scale (the legend keeps its size)
		Protected fRowH.f	= 22 * fS
		Protected fSW.f		= 42 * fS									; sample shape size
		Protected fSH.f		= 15 * fS
		Protected fPad.f	= 10 * fS
		Protected iRows.i, iRow.i, fTextW.f, fW.f, fH.f, fX.f, fY.f, fCX.f, fRY.f, fTextH.f
		Protected sTitle.s	= "Legend   (F1 hides it)"
		Protected Dim aText.s(15)		; [ZC-FlowLegendTrace] was 11

		If bMapMode
			aText(0)	= "File"
			aText(1)	= "Procedure"
			aText(2)	= "Main code of a file"
			aText(3)	= "Calls  (from the selected box)"
			aText(4)	= "Called by  (into the selected box)"
			aText(5)	= "Other calls"
			iRows		= 6
		Else
			aText(0)	= "Procedure start / end"
			aText(1)	= "Statements"
			aText(2)	= "If / ElseIf"
			aText(3)	= "Select"
			aText(4)	= "Case / Default"
			aText(5)	= "For / ForEach / While"
			aText(6)	= "Until / ForEver  (Repeat loop)"
			aText(7)	= "ProcedureReturn"
			aText(8)	= "Break / Continue / Goto / End"
			aText(9)	= "Label  /  ;- mark"
			aText(10)	= "IncludeFile  (double-click opens it)"
			aText(11)	= "Selected / where the debugger is"				; [ZC-FlowLegendTrace] was "Selected"
			aText(12)	= "Trace: If true / loop again / Case taken"		; [ZC-FlowLegendTrace]
			aText(13)	= "Trace: If false / loop ended"
			aText(14)	= "Trace: a plain step"
			aText(15)	= "Steps in a box  (2/4 = on step 2 of 4)"
			iRows		= 16												; was 12
		EndIf

		VectorFont(FontID(iFontChart), 12 * fS * iFontSize / 10)	; [ZC-FlowFont] was 12 * fS
		fTextH	= VectorTextHeight("Ag")
		fTextW	= VectorTextWidth(sTitle)

		For iRow = 0 To iRows - 1
			If VectorTextWidth(aText(iRow)) > fTextW : fTextW = VectorTextWidth(aText(iRow)) : EndIf
		Next

		fW	= fPad + fSW + fPad + fTextW + fPad
		fH	= fPad + fRowH * (iRows + 1) + fPad / 2
		fX	= iCanvasW - fW - 12 * fS
		fY	= 10 * fS
		If fX < 4 : fX = 4 : EndIf

		; the panel
		ShapeRound(fX, fY, fW, fH, 6 * fS)
		VectorSourceColor((iColBg & $FFFFFF) | ($F0 << 24))
		FillPath(#PB_Path_Preserve)
		VectorSourceColor(iColEdge)
		StrokePath(1.2 * fS)
		VectorSourceColor(iColDim)
		MovePathCursor(fX + fPad, fY + fPad)
		DrawVectorText(sTitle)

		For iRow = 0 To iRows - 1
			fRY	= fY + fPad + fRowH * (iRow + 1) + (fRowH - fSH) / 2		; top of the sample
			fCX	= fX + fPad + fSW / 2

			If bMapMode

				Select iRow
					Case 0
						AddPathBox(fCX - fSW / 2, fRY, fSW, fSH)
						LegendFill((iColTerm & $FFFFFF) | ($90 << 24), 1.2 * fS)
					Case 1
						AddPathBox(fCX - fSW / 2, fRY, fSW, fSH)
						LegendFill(iColProcess, 1.2 * fS)
					Case 2
						AddPathBox(fCX - fSW / 2, fRY, fSW, fSH)
						LegendFill(iColLabel, 1.2 * fS)
					Case 3
						LegendArrow(fCX - fSW / 2, fRY + fSH / 2, fCX + fSW / 2, #MapColOut, fS)
					Case 4
						LegendArrow(fCX - fSW / 2, fRY + fSH / 2, fCX + fSW / 2, #MapColIn, fS)
					Case 5
						LegendArrow(fCX - fSW / 2, fRY + fSH / 2, fCX + fSW / 2, (iColLine & $FFFFFF) | (110 << 24), fS)
				EndSelect

			Else

				Select iRow
					Case 0
						ShapeRound(fCX - fSW / 2, fRY, fSW, fSH, fSH / 2)
						LegendFill(iColTerm, 1.2 * fS)
					Case 1
						AddPathBox(fCX - fSW / 2, fRY, fSW, fSH)
						LegendFill(iColProcess, 1.2 * fS)
					Case 2
						ShapeDiamond(fCX, fRY - 2 * fS, fSW, fSH + 4 * fS)
						LegendFill(iColIf, 1.2 * fS)
					Case 3
						ShapeDiamond(fCX, fRY - 2 * fS, fSW, fSH + 4 * fS)
						LegendFill(iColSelect, 1.2 * fS)
					Case 4
						ShapeRound(fCX - fSW / 2, fRY, fSW, fSH, 5 * fS)
						LegendFill(iColCase, 1.2 * fS)
					Case 5
						ShapeHex(fCX, fRY, fSW, fSH)
						LegendFill(iColLoop, 1.2 * fS)
					Case 6
						ShapeDiamond(fCX, fRY - 2 * fS, fSW, fSH + 4 * fS)
						LegendFill(iColLoop, 1.2 * fS)
					Case 7
						ShapeRound(fCX - fSW / 2, fRY, fSW, fSH, fSH / 2)
						LegendFill(iColReturn, 1.2 * fS)
					Case 8
						ShapeRound(fCX - fSW / 2, fRY, fSW, fSH, 6 * fS)
						LegendFill(iColJump, 1.2 * fS)
					Case 9
						ShapeRound(fCX - fSW / 2, fRY, fSW, fSH, 3 * fS)
						LegendFill(iColLabel, 1.2 * fS)
					Case 10
						AddPathBox(fCX - fSW / 2, fRY, fSW, fSH)
						LegendFill(iColInclude, 1.2 * fS)
						PathLine(fCX - fSW / 2 + 6 * fS,	fRY,	fCX - fSW / 2 + 6 * fS,	fRY + fSH, #False)	; [ZC-FlowChevrons] #False: a box's side bar, not a flow line
						PathLine(fCX + fSW / 2 - 6 * fS,	fRY,	fCX + fSW / 2 - 6 * fS,	fRY + fSH, #False)	; [ZC-FlowChevrons] #False: a box's side bar, not a flow line
						VectorSourceColor(iColEdge)
						StrokePath(1.2 * fS)
					Case 11		; [ZC-FlowLegendTrace] light / dark / light green, like the chart (was one line 2.6 wide)
						AddPathBox(fCX - fSW / 2, fRY, fSW, fSH)
						VectorSourceColor(iColProcess)
						FillPath(#PB_Path_Preserve)
						VectorSourceColor(RGBA(128, 255, 0, 255))
						StrokePath(4.5 * fS, #PB_Path_Preserve)
						VectorSourceColor(iColSel)
						StrokePath(1.5 * fS)
					Case 12, 13, 14		; [ZC-FlowLegendTrace] the travel lines
						LegendArrow(fCX - fSW / 2, fRY + fSH / 2, fCX + fSW / 2, iTronColorOf(iRow - 11), fS)
					Case 15
						AddPathBox(fCX - fSW / 2, fRY, fSW, fSH)
						LegendFill(iColProcess, 1.2 * fS)
						DrawStepBadge(fCX + fSW / 2, fRY, 4, 2, #True)	; [ZC-FlowTronArc] the small one in the legend
						VectorFont(FontID(iFontChart), 12 * fS * iFontSize / 10)	; back to the legend's font
				EndSelect

			EndIf

			VectorSourceColor(iColText)
			MovePathCursor(fX + fPad + fSW + fPad, fRY + (fSH - fTextH) / 2)
			DrawVectorText(aText(iRow))
		Next

		FreeArray(aText())
	EndProcedure

	; [ZC-FlowBadgeTop] 2026-11-03 added - the magnified current shape ([ZC-FlowCurBig]) covered its own "k/N"
	; step circle: draw the circle again on the magnified shape's top right corner
	Declare DrawFadeOld()		; [ZC-FlowXFade] fixed - further down (used by Redraw())

	; [ZC-FlowFollowMode] 2026-11-03 added - after a change of chart, a faint line with arrow heads from where the
	; shape left behind was on the screen to the shape the trace is on now, so you can see which way the flow
	; came in (up, down, across, slanting ...). It shows for #EntryMs, fading out over the last second.
	Procedure DrawEntry()
		Protected iMs.i, fTX.f, fTY.f, fDX.f, fDY.f, fLen.f, fR.f, iAlpha.i, iColor.i, fD.f, fX2.f, fY2.f

		If bEntry = #False
			ProcedureReturn
		EndIf

		iMs = ElapsedMilliseconds() - qEntry

		If iMs >= #EntryMs Or bMapMode
			bEntry = #False
			ProcedureReturn
		EndIf

		bPulseShown = #True		; keeps the timer drawing frames while it shows

		If iTronCur < 0 Or iTronCur >= iNodeCount
			ProcedureReturn		; the trace hasn't been placed on the new chart yet
		EndIf

		fTX		= fPanX + aNodes(iTronCur)\fX * fZoom
		fTY		= fPanY + (aNodes(iTronCur)\fY + aNodes(iTronCur)\fBH / 2) * fZoom
		fDX		= fTX - fEntryX
		fDY		= fTY - fEntryY
		fLen	= Sqr(fDX * fDX + fDY * fDY)
		fR		= fMax(aNodes(iTronCur)\fBW, aNodes(iTronCur)\fBH) / 2 * fZoom * #CurScale + 6	; stop at the shape's edge

		If fLen < fR + 30
			ProcedureReturn		; too short to show a direction
		EndIf

		fDX = fDX / fLen
		fDY = fDY / fLen
		fX2 = fTX - fDX * fR
		fY2 = fTY - fDY * fR

		iAlpha = 150

		If iMs > #EntryMs - 1000
			iAlpha = 150 * (#EntryMs - iMs) / 1000
		EndIf

		iColor = iTronColorOf(0)
		iColor = RGBA(Red(iColor), Green(iColor), Blue(iColor), iAlpha)

		ResetCoordinates()
		AddPathCircle(fEntryX, fEntryY, 5)		; where it came from
		VectorSourceColor(iColor)
		FillPath()
		MovePathCursor(fEntryX, fEntryY)
		AddPathLine(fX2, fY2)
		VectorSourceColor(iColor)
		StrokePath(3)

		fD = 40

		While fD < fLen - fR - 30			; small heads every 40 px
			TronHead(fEntryX + fDX * (fD - 1), fEntryY + fDY * (fD - 1), fEntryX + fDX * fD, fEntryY + fDY * fD, 14, iColor)
			fD + 40
		Wend

		TronHead(fX2 - fDX, fY2 - fDY, fX2, fY2, 22, iColor)	; the big one at the end
	EndProcedure

	Procedure DrawCurrentBadge()

		If bBigShown = #False Or iTronCur < 0 Or iTronCur >= iNodeCount
			ProcedureReturn
		EndIf

		If aNodes(iTronCur)\iType = #NT_Process And aNodes(iTronCur)\iSteps > 1
			DrawStepBadge(fBigL + fBigW, fBigT, aNodes(iTronCur)\iSteps, iStepNow(iTronCur))
		EndIf

	EndProcedure

	; [ZC-FlowZoomPct] added 29/11/2026 - the zoom in a small box at the bottom right, as the Web view shows it (100% = one
	; chart unit to one screen pixel at the Windows scaling: fZoom / fDpi), so the two views can be compared
	Procedure DrawZoomPct()
		Protected sPct.s = Str(Round(fZoom / fDpi * 100, #PB_Round_Nearest)) + "%"
		Protected fTW.f, fTH.f, fPX.f = DesktopScaledX(12), fPY.f = DesktopScaledY(6), fX.f, fY.f

		VectorFont(FontID(iFontChart), DesktopScaledY(13))
		fTW	= VectorTextWidth(sPct)
		fTH	= VectorTextHeight(sPct)
		fX	= iCanvasW - fTW - 2 * fPX - DesktopScaledX(16)
		fY	= iCanvasH - fTH - 2 * fPY - DesktopScaledY(14)
		ShapeRound(fX, fY, fTW + 2 * fPX, fTH + 2 * fPY, DesktopScaledX(8))
		VectorSourceColor(RGBA(22, 28, 44, 225))
		FillPath(#PB_Path_Preserve)
		VectorSourceColor(RGBA(90, 110, 150, 160))
		StrokePath(1)
		MovePathCursor(fX + fPX, fY + fPY)
		VectorSourceColor(RGBA(215, 225, 245, 255))
		DrawVectorText(sPct)
	EndProcedure

	Procedure Redraw()
		bPulseShown = #False				; [ZC-FlowPulse] TronPulse() sets it again when a flow line is drawn

		If StartVectorDrawing(CanvasVectorOutput(iCanvas))
			iCanvasW = DesktopScaledX(GadgetWidth(iCanvasHost))
			iCanvasH = DesktopScaledY(GadgetHeight(iCanvasHost))
			VectorSourceColor(iColBg)
			FillVectorOutput()
			VectorFont(FontID(iFontChart), #FontPx * iFontSize / 10.0)	; [ZC-FlowFont] was #FontPx (the size from Preferences, 10 = as before)

			If bMapMode										; [ZC-FlowMap]
				TranslateCoordinates(fPanX, fPanY)
				ScaleCoordinates(fZoom, fZoom)
				DrawMap()
			ElseIf iRoot >= 0
				TranslateCoordinates(fPanX, fPanY)
				ScaleCoordinates(fZoom, fZoom)
				; [ZC-FlowUnder] changed - the trail and the trace's curved lines are drawn first, so they go under the
				; shapes, not over them (the shapes' places are the same as in the last drawing: the layout doesn't change)
				DrawTrail()						; [ZC-FlowTrail] the steps before, fading
				DrawTronPath()					; [ZC-FlowTronPath] the way, when it wasn't a plain connector
				bTronDrawn = #False				; [ZC-FlowTronPath]
				DrawSeq(iRoot, 0, 0)
				DrawCurrentBig()				; [ZC-FlowCurBig] the shape the debugger is on, magnified (over the arrow's end)
				DrawCurrentBadge()				; [ZC-FlowBadgeTop] its step circle on top of it
				DrawFlash()						; [ZC-FlowGlide] the arrival ring
			Else
				DrawSmall("Nothing to chart - open a source file or a project in the IDE, then Reload", 20, 20)
			EndIf

			DrawEntry()											; [ZC-FlowFollowMode] which way the flow came in
			DrawFadeOld()										; [ZC-FlowXFade] the chart being left, fading out over the new one

			If bLegend And (bMapMode Or iRoot >= 0)				; [ZC-FlowLegend] over the chart, not zoomed or scrolled
				ResetCoordinates()
				DrawLegend()
			EndIf

			If bMapMode Or iRoot >= 0							; [ZC-FlowZoomPct] the zoom, bottom right, as in the Web view
				ResetCoordinates()
				DrawZoomPct()
			EndIf

			StopVectorDrawing()
		EndIf

		If iPendingLine > 0 And bMapMode = #False And iRoot >= 0 : FocusPendingLine() : EndIf	; [ZC-FlowVar]

		If gbWorkShown		; [ZC-FlowTrace] the Web view shows the trace too
			WorkTraceSync()
		EndIf

		UpdateScrollBars()
	EndProcedure

	; scrollbar moved - follow it straight away (bound event,
	; so the chart moves while the thumb is still being dragged)
	Procedure OnScroll()
		bGlide = #False		; [ZC-FlowGlide] the user takes over the view
		bFollowGlide = #False	; [ZC-FlowFollowMode]

		If EventGadget() = iScrollV
			fPanY = #Margin - GetGadgetState(iScrollV)
		ElseIf EventGadget() = iScrollH
			fPanX = fChartL * fZoom + #Margin - GetGadgetState(iScrollH)
		EndIf

		Redraw()
	EndProcedure

	; mark the chart for redrawing - the 15 ms timer draws it
	; once, so a burst of wheel / drag events doesn't stack up full redraws
	Procedure RequestRedraw()
		bNeedRedraw = #True
	EndProcedure

	; ----------------------------------------------------------------------
	; View control
	; ----------------------------------------------------------------------

	Procedure UpdateCanvasSize()
		iCanvasW = DesktopScaledX(GadgetWidth(iCanvasHost))
		iCanvasH = DesktopScaledY(GadgetHeight(iCanvasHost))
	EndProcedure

	; [ZC-FlowTree] tree indent = exactly 3 characters of the tree font, so the line
	; numbers of procedures at different depths still line up in one column
	Procedure SetTreeIndent()
		CompilerIf #PB_Compiler_OS = #PB_OS_Windows
			Protected iImg.i = CreateImage(#PB_Any, 1, 1), iW.i

			If iImg

				If StartDrawing(ImageOutput(iImg))
					DrawingFont(FontID(iFontTree))
					iW = TextWidth("WWW")
					StopDrawing()
				EndIf

				FreeImage(iImg)
			EndIf

			If iW > 0 : SendMessage_(GadgetID(iTreeProcs), #TVM_SETINDENT, iW, 0) : EndIf
		CompilerEndIf
	EndProcedure

	; tree pane just wide enough for its longest line
	Procedure FitListPane()
		Protected iImg.i, iW.i = 160

		iImg = CreateImage(#PB_Any, 1, 1)

		If iImg

			If sTreeSample <> "" And StartDrawing(ImageOutput(iImg))
				DrawingFont(FontID(iFontTree))
				iW = DesktopUnscaledX(TextWidth(sTreeSample)) + 64	; + indent, expander, scrollbar, border
				StopDrawing()
			EndIf

			FreeImage(iImg)
		EndIf

		If iW < 160 : iW = 160 : EndIf
		If iW > WindowWidth(iWin) * 0.45 : iW = WindowWidth(iWin) * 0.45 : EndIf
		SetGadgetState(iSplit, iW)
	EndProcedure

	Procedure ViewTop()
		Protected fW.f = (fChartL + fChartR) * fZoom

		If fW + 2 * #Margin <= iCanvasW
			fPanX = iCanvasW / 2 - fZoom * (fChartR - fChartL) / 2		; centred
		Else
			fPanX = #Margin + fChartL * fZoom							; left aligned
		EndIf

		; [ZC-FlowVCentre] changed - a chart that fits the height is centred up and down too (was always at the top)
		If fChartH * fZoom + 2 * #Margin <= iCanvasH
			fPanY = (iCanvasH - fChartH * fZoom) / 2
		Else
			fPanY = #Margin
		EndIf

		RequestRedraw()
	EndProcedure

	Procedure FitView()
		If iRoot < 0 : ProcedureReturn : EndIf
		fZoom = fMin(iCanvasW / (fChartL + fChartR + 2 * #Margin), iCanvasH / (fChartH + 2 * #Margin))
		fZoom = fMax(0.05 * fDpi, fMin(fZoom, 2.0 * fDpi))	; [ZC-FlowDpi] was 0.05 / 2.0
		fPanX = iCanvasW / 2 - fZoom * (fChartR - fChartL) / 2
		fPanY = (iCanvasH - fChartH * fZoom) / 2
		RequestRedraw()
	EndProcedure

	; ----------------------------------------------------------------------
	; Build the chart for procedure number iIndex
	; ----------------------------------------------------------------------

	; copies a file's main code into liWhole(), and at each
	; IncludeFile splices that file's main code in too (each file only once)
	; returns #True if the file had main code to add
	Procedure.i iAddWholeFile(sFile.s)
		NewList liCopy.stStmt()

		If FindMapElement(mSpliced(), LCase(sFile)) : ProcedureReturn #False : EndIf
		mSpliced(LCase(sFile)) = 1
		If FindMapElement(mFileMain(), LCase(sFile)) = 0 : ProcedureReturn #False : EndIf
		If SelectElement(liProcs(), mFileMain()) = 0 Or liProcs()\sHeader <> "Start" : ProcedureReturn #False : EndIf
		CopyList(liProcs()\liStmt(), liCopy())					; own copy - recursion moves liProcs()

		ForEach liCopy()
			AddElement(liWhole())
			liWhole() = liCopy()

			If liCopy()\sTarget <> "" And FindMapElement(mSpliced(), LCase(liCopy()\sTarget)) = 0

				If iAddWholeFile(liCopy()\sTarget)
					AddElement(liWhole())
					liWhole()\sText	= "@@end of " + GetFilePart(liCopy()\sTarget)
					liWhole()\iLine	= liCopy()\iLine
					liWhole()\sFile	= liCopy()\sFile
				EndIf

			EndIf

		Next

		FreeList(liCopy())
		ProcedureReturn #True
	EndProcedure

	; [ZC-FlowTitle] 2026-11-03 added - the window title and the file line above the chart show the file
	; whose chart is shown (they only ever showed the main / project file, set when the tree was filled).
	; Another file of a project: "Flow Chart  -  File.pb   (Main.pb)". The map shows the main file.
	Procedure ShowFileTitle(sFile.s)

		If sFile = "" Or bMapMode
			sFile = sFilePath
		EndIf

		If sFilePath <> "" And LCase(sFile) <> LCase(sFilePath)
			SetWindowTitle(iWin, "Flow Chart  v" + #Version$ + sTitleTail + "  -  " + GetFilePart(sFile) + "   (" + GetFilePart(sFilePath) + ")")	; [ZC-VerTitle] + the version
		Else
			SetWindowTitle(iWin, "Flow Chart  v" + #Version$ + sTitleTail + "  -  " + GetFilePart(sFile))	; [ZC-VerTitle]
		EndIf

		SetGadgetText(iTxtFile, "  " + sFile)
	EndProcedure

	; [ZC-FlowXFade] 2026-11-03 added - before another procedure's chart is built, keep a picture of what the
	; window shows now; the next drawings lay it over the new chart, fading out (a cross-fade, #FadeMs)
	Procedure FadeCapture()
		Protected iImg.i

		If iFadeImg And IsImage(iFadeImg)
			FreeImage(iFadeImg)
		EndIf

		iFadeImg = 0

		If bPulse = #False Or bMapMode Or iRoot < 0 Or IsGadget(iCanvas) = 0 Or iCanvasW < 2 Or iCanvasH < 2
			ProcedureReturn
		EndIf

		iImg = CreateImage(#PB_Any, iCanvasW, iCanvasH, 32)

		If iImg = 0
			ProcedureReturn
		EndIf

		If StartDrawing(ImageOutput(iImg))
			DrawImage(GetGadgetAttribute(iCanvas, #PB_Canvas_Image), 0, 0)
			StopDrawing()
			iFadeImg	= iImg
			qFadeStart	= ElapsedMilliseconds()
		Else
			FreeImage(iImg)
		EndIf

	EndProcedure

	; [ZC-FlowXFade] the old chart's picture over the new chart, more see-through each frame
	; [ZC-FlowFadeIO] changed - not a cross-fade any more: first the old chart fades out to the background,
	; then the new one fades in from it
	Procedure DrawFadeOld()
		Protected iMs.i, fT.f, iAlpha.i

		If iFadeImg = 0
			ProcedureReturn
		EndIf

		iMs = ElapsedMilliseconds() - qFadeStart

		If iMs >= #FadeMs Or IsImage(iFadeImg) = 0 Or bPulse = #False

			If IsImage(iFadeImg)
				FreeImage(iFadeImg)
			EndIf

			iFadeImg = 0
			ProcedureReturn
		EndIf

		fT			= iMs
		fT			= fT / #FadeMs
		bPulseShown	= #True				; keeps the timer drawing frames until it is over
		ResetCoordinates()

		If fT < 0.5						; [ZC-FlowFadeIO] first half: the old chart, the background colour coming over it
			MovePathCursor(0, 0)
			DrawVectorImage(ImageID(iFadeImg), 255)
			iAlpha = 255 * fT * 2
		Else							; second half: the new chart (drawn already), the background colour going away
			iAlpha = 255 * (1 - (fT - 0.5) * 2)
		EndIf

		AddPathBox(0, 0, iCanvasW, iCanvasH)
		VectorSourceColor(RGBA(Red(iColBg), Green(iColBg), Blue(iColBg), iAlpha))
		FillPath()
	EndProcedure

	; [ZC-FlowFollowMode] 2026-11-03 added - the trace is leaving this chart for another one (a call, or back
	; from one): keep where on the screen its shape was, for the "came in from there" arrow on the new chart
	Procedure EntryCapture()
		bEntry = #False

		If iTronCur < 0 Or iTronCur >= iNodeCount Or ElapsedMilliseconds() - qTraceLast > 3000 Or bMapMode
			ProcedureReturn
		EndIf

		fEntryX	= fPanX + aNodes(iTronCur)\fX * fZoom
		fEntryY	= fPanY + (aNodes(iTronCur)\fY + aNodes(iTronCur)\fBH / 2) * fZoom
		qEntry	= ElapsedMilliseconds()
		bEntry	= #True
	EndProcedure

	Procedure BuildChart(iIndex.i)
		Protected iBody.i, iTail.i, iNode.i, sEndText.s = "EndProcedure"

		If iIndex <> iCurProc		; [ZC-FlowXFade] another chart: cross-fade from this one
			EntryCapture()			; [ZC-FlowFollowMode] where the flow leaves this chart from
			FadeCapture()
		EndIf

		iRoot		= -1
		iSel		= -1
		iNodeCount	= 0
		iCurProc	= iIndex
		iTronPrev	= -1		; [ZC-FlowTronPath] a new chart: the shapes are new
		iTronCur	= -1
		iTrailCount	= 0			; [ZC-FlowTrail] and so is the trail

		If iIndex < 0 Or SelectElement(liProcs(), iIndex) = 0
			RequestRedraw()
			ProcedureReturn
		EndIf

		ShowFileTitle(liProcs()\sFile)		; [ZC-FlowTitle]
		iStmtCount = 0

		If liProcs()\sHeader = "Whole"
			ClearList(liWhole())
			ClearMap(mSpliced())
			If iAddWholeFile(liProcs()\sFile) = #False And ListSize(liWhole()) = 0	; [ZC-FlowFile] a file with no main code
				AddElement(liWhole())
				liWhole()\sText	= "@@no main code - its procedures are listed under it in the tree"
				liWhole()\sFile	= liProcs()\sFile
			EndIf

			ReDim aStmts.stStmt(ListSize(liWhole()))

			ForEach liWhole()
				aStmts(iStmtCount) = liWhole()
				iStmtCount + 1
			Next

			ClearList(liWhole())
			SelectElement(liProcs(), iIndex)					; iAddWholeFile() moved it
		Else
			ReDim aStmts.stStmt(ListSize(liProcs()\liStmt()))

			ForEach liProcs()\liStmt()
				aStmts(iStmtCount) = liProcs()\liStmt()
				iStmtCount + 1
			Next

		EndIf

		If liProcs()\sHeader = "Start" Or liProcs()\sHeader = "Whole" : sEndText = "End" : EndIf
		iPos	= 0

		If liProcs()\sName = "(whole file)"										; [ZC-FlowFile] a whole file: Start + its name
			iRoot = iNewNode(#NT_Start, "Start  -  " + GetFilePart(liProcs()\sFile), 0)
		ElseIf liProcs()\sHeader = "Whole"
			iRoot = iNewNode(#NT_Start, "Start", 0)
		Else
			iRoot = iNewNode(#NT_Start, sClip(liProcs()\sHeader), liProcs()\iLine)
		EndIf

		iBody	= iParseSeq("")
		aNodes(iRoot)\iNext = iBody
		iTail	= iRoot
		While aNodes(iTail)\iNext >= 0 : iTail = aNodes(iTail)\iNext : Wend
		iNode	= iNewNode(#NT_End, sEndText, 0)
		aNodes(iTail)\iNext = iNode

		If StartVectorDrawing(CanvasVectorOutput(iCanvas))
			VectorFont(FontID(iFontChart), #FontPx * iFontSize / 10.0)	; [ZC-FlowFont] was #FontPx (the size from Preferences, 10 = as before)
			fLineH	= VectorTextHeight("Ag")
			fChartH	= fLayoutSeq(iRoot)
			fChartL	= fSeqL
			fChartR	= fSeqR
			StopVectorDrawing()
		EndIf

		If bKeepZoom = #False		; [ZC-FlowTronZoom] the trace keeps the zoom you set
			fZoom = fDpi	; [ZC-FlowDpi] was 1.0
		EndIf

		ViewTop()
		; [ZC-FlowScroll] the [ZC-FlowCurBig] zoom-out to fit a big chart was taken out again (too far out)
		PresentRefresh(#False)		; [ZC-FlowWeb] the Presentation window (when open) shows the new chart too
		WorkShow(gbWorkWeb)			; [ZC-FlowWebView] and the WebView view in this window (when the Web button is down)
	EndProcedure

	Procedure ShowNodeInfo(iNode.i)
		Protected iLine.i, sText.s, sFile.s

		If iNode < 0
			SetGadgetText(iTxtStatus, "")
			ProcedureReturn
		EndIf

		If iCurProc >= 0 And SelectElement(liProcs(), iCurProc) : sFile = GetFilePart(liProcs()\sFile) + " : " : EndIf
		If aNodes(iNode)\sFile <> "" : sFile = GetFilePart(aNodes(iNode)\sFile) + " : " : EndIf

		Select aNodes(iNode)\iType
			Case #NT_Repeat
				iLine = aNodes(iNode)\iLine2
				sText = "Until " + aNodes(iNode)\sFoot
			Case #NT_Include
				iLine = aNodes(iNode)\iLine

				If aNodes(iNode)\sFoot = ""
					sText = "include not found"
				Else
					sText = aNodes(iNode)\sFoot + "     (double-click to open)"
				EndIf

			Default
				iLine = aNodes(iNode)\iLine
				sText = StringField(aNodes(iNode)\sText, 1, #LF$)
		EndSelect

		If iLine > 0
			SetGadgetText(iTxtStatus, sFile + "line " + Str(iLine) + ":   " + sText)
		Else
			SetGadgetText(iTxtStatus, sText)
		EndIf

	EndProcedure

	; [ZC-VarPick] a shape was clicked: its variable is picked in the IDE's Variable Viewer panel
	Procedure PickVarOf(iNode.i)
		Protected sFile.s

		If iNode < 0 Or pVarPick = 0
			ProcedureReturn
		EndIf

		sFile = aNodes(iNode)\sFile

		If sFile = "" And iCurProc >= 0 And SelectElement(liProcs(), iCurProc)
			sFile = liProcs()\sFile
		EndIf

		pVarPick(aNodes(iNode)\sText, sFile, aNodes(iNode)\iLine)
	EndProcedure

	Procedure SetVarPick(*VarPick)	; [ZC-VarPick]
		pVarPick = *VarPick
	EndProcedure

	Procedure.i iHitNode(fCX.f, fCY.f)
		Protected iIdx.i

		For iIdx = iNodeCount - 1 To 0 Step -1
			With aNodes(iIdx)

				If \iType = #NT_Repeat

					If Not \iFlag And fCX >= \fX - \fBW2 / 2 And fCX <= \fX + \fBW2 / 2 And fCY >= \fY2 And fCY <= \fY2 + \fBH2
						ProcedureReturn iIdx
					EndIf

				ElseIf fCX >= \fX - \fBW / 2 And fCX <= \fX + \fBW / 2 And fCY >= \fY And fCY <= \fY + \fBH
					ProcedureReturn iIdx
				EndIf

			EndWith
		Next

		ProcedureReturn -1
	EndProcedure

	; ----------------------------------------------------------------------
	; File handling
	; ----------------------------------------------------------------------

	; [ZC-FlowTree] adds one file to the tree: its main code and procedures, then the
	; files it includes (each one nested one level deeper)
	Procedure AddFileNode(Array aFile.stFile(1), iCount.i, iIdx.i, iDepth.i, iPad.i, *iItem.Integer, *iMaxDepth.Integer)
		Protected iChild.i, iWidth.i, sKey.s = LCase(aFile(iIdx)\sPath)

		If iDepth > 64 : ProcedureReturn : EndIf					; [ZC-Audit] a safety stop, like bInBlock() (each file is listed once, so it should never be reached)

		If iDepth > *iMaxDepth\i : *iMaxDepth\i = iDepth : EndIf
		AddGadgetItem(iTreeProcs, -1, GetFilePart(aFile(iIdx)\sPath), 0, iDepth)
		aTreeProc(*iItem\i) = -1

		If FindMapElement(mFileWhole(), sKey)										; [ZC-FlowFile] click = the whole file
			aTreeProc(*iItem\i)		= mFileWhole()
			aProcTree(mFileWhole())	= *iItem\i
		EndIf

		*iItem\i + 1

		ForEach liProcs()
			If liProcs()\sHeader = "Whole" Or LCase(liProcs()\sFile) <> sKey : Continue : EndIf
			iWidth = iPad + 3 * (iTreeDepthMax - iDepth - 1)		; deeper = less padding, so the numbers line up ([ZC-FlowTreeFit] the real deepest level, was #TreeDepths)
			If iWidth < iPad : iWidth = iPad : EndIf
			AddGadgetItem(iTreeProcs, -1, LSet(liProcs()\sName, iWidth) + RSet(Str(liProcs()\iLine), iTreeDigits), 0, iDepth + 1)	; [ZC-FlowTreeFit] was RSet(..., 7)
			aTreeProc(*iItem\i)					= ListIndex(liProcs())
			aProcTree(ListIndex(liProcs()))		= *iItem\i
			*iItem\i + 1
		Next

		For iChild = 0 To iCount - 1
			If LCase(aFile(iChild)\sParent) = sKey
				AddFileNode(aFile(), iCount, iChild, iDepth + 1, iPad, *iItem, *iMaxDepth)
			EndIf
		Next

	EndProcedure

	; fills the tree and shows the best chart: the entry shown before (Reload), else
	; the procedure holding the cursor line, else that file's main code
	; [ZC-FlowTree] changed: tree laid out like the project (headings, files, includes nested)
	Declare SetMapMode(bOn.b)		; [ZC-FlowMap] further down

	Procedure FillTree(sTitle.s, sCursorFile.s, iGotoLine.i, sOldName.s, sOldFile.s)
		Protected iBest.i, iMaxName.i, iFound.i, iCount.i, iIdx.i, iGroup.i, iHead.i, iFirstFile.i, sText.s
		Protected oItem.Integer, oMaxDepth.Integer
		Protected Dim aFile.stFile(0)
		Protected bWasMap.b = bMapMode						; [ZC-FlowMap]
		Protected iDepth.i, iUp.i, sParent.s, sNext.s		; [ZC-FlowTreeFit]

		bMapBuilt = #False									; [ZC-FlowMap] the data changed: work the map out again

		sFilePath = sTitle
		ClearList(liHist())
		DisableGadget(iBtnBack, #True)
		SetWindowTitle(iWin, "Flow Chart  v" + #Version$ + sTitleTail + "  -  " + GetFilePart(sTitle))	; [ZC-VerTitle]
		SetGadgetText(iTxtFile, "  " + sTitle)
		ClearGadgetItems(iTreeProcs)
		ReDim aTreeProc.i(ListSize(liProcs()) + ListSize(liFileTree()) + 4)
		ReDim aProcTree.i(ListSize(liProcs()) + 1)

		; the chart to show first
		ForEach liProcs()
			If Len(liProcs()\sName) > iMaxName : iMaxName = Len(liProcs()\sName) : EndIf

			If iFound = #False

				If sOldName <> ""

					If liProcs()\sName = sOldName And liProcs()\sFile = sOldFile
						iBest	= ListIndex(liProcs())
						iFound	= #True
					EndIf

				ElseIf iGotoLine > 0 And LCase(liProcs()\sFile) = LCase(sCursorFile)

					Select liProcs()\sHeader
						Case "Whole"
						Case "Start"
							iBest = ListIndex(liProcs())				; the file's main code, unless a procedure holds the line
						Default
							If liProcs()\iLine <= iGotoLine And iGotoLine <= liProcs()\iEndLine
								iBest	= ListIndex(liProcs())
								iFound	= #True
							EndIf
					EndSelect

				EndIf

			EndIf

		Next

		; the files as an array, so the nesting can be walked without disturbing liFileTree()
		iCount = ListSize(liFileTree())
		If iCount > 0 : ReDim aFile.stFile(iCount - 1) : EndIf

		ForEach liFileTree()
			aFile(ListIndex(liFileTree())) = liFileTree()
		Next

		; [ZC-FlowTreeFit] the deepest procedure line (a file's depth: 1 + its parents; its procedures one more)
		; and the digits of the biggest line number, so the pane is no wider than it needs to be
		iTreeDepthMax	= 2
		iTreeDigits		= 1

		For iIdx = 0 To iCount - 1
			iDepth	= 1
			sParent	= LCase(aFile(iIdx)\sParent)

			While sParent <> "" And iDepth < 32		; (32: a safety stop for an include loop)
				iDepth + 1
				sNext = ""

				For iUp = 0 To iCount - 1
					If LCase(aFile(iUp)\sPath) = sParent : sNext = LCase(aFile(iUp)\sParent) : Break : EndIf
				Next

				sParent = sNext
			Wend

			If iDepth + 1 > iTreeDepthMax : iTreeDepthMax = iDepth + 1 : EndIf
		Next

		ForEach liProcs()
			If Len(Str(liProcs()\iLine)) > iTreeDigits : iTreeDigits = Len(Str(liProcs()\iLine)) : EndIf
		Next

		; (whole program) at the top
		If FirstElement(liProcs()) And liProcs()\sName = "(whole program)"	; [ZC-FlowFile] (a file entry can be first now)
			AddGadgetItem(iTreeProcs, -1, liProcs()\sName, 0, 0)
			aTreeProc(oItem\i)	= 0
			aProcTree(0)		= oItem\i
			oItem\i + 1
		EndIf

		; the project (or the files opened), then the open files that are not in it
		For iGroup = 0 To 1
			iHead = -1

			For iIdx = 0 To iCount - 1

				If aFile(iIdx)\iGroup = iGroup And aFile(iIdx)\sParent = ""

					If iHead < 0						; the group heading, once
						iHead = oItem\i

						If iGroup = 0
							AddGadgetItem(iTreeProcs, -1, sRootName, 0, 0)
						Else
							AddGadgetItem(iTreeProcs, -1, "Open files", 0, 0)
						EndIf

						aTreeProc(oItem\i) = -1
						oItem\i + 1
						If iGroup = 0 : iFirstFile = oItem\i : EndIf
					EndIf

					AddFileNode(aFile(), iCount, iIdx, 1, iMaxName + 2, @oItem, @oMaxDepth)	; [ZC-FlowTreeFit] + 2: two characters before the number
				EndIf

			Next

			If iHead >= 0 : SetGadgetItemState(iTreeProcs, iHead, #PB_Tree_Expanded) : EndIf
		Next

		If iFirstFile > 0 And iFirstFile < oItem\i : SetGadgetItemState(iTreeProcs, iFirstFile, #PB_Tree_Expanded) : EndIf	; open the main file
		sTreeSample = LSet("", 3 * iTreeDepthMax + iMaxName + 2 + iTreeDigits, "W")	; [ZC-FlowTreeFit] was iMaxName + 3 * #TreeDepths + 8
		If ListSize(liProcs()) = 0 : iBest = -1 : EndIf
		SetTreeIndent()
		FitListPane()
		UpdateCanvasSize()
		If bWasMap : SetMapMode(#False) : EndIf				; [ZC-FlowMap] the chart is built in flow mode,
		BuildChart(iBest)
		If bWasMap : SetMapMode(#True) : EndIf				; [ZC-FlowMap] then back to the map (worked out again)
		If iBest >= 0 : SetGadgetState(iTreeProcs, aProcTree(iBest)) : EndIf
		sText = Str(iCount) + " file(s),  " + Str(ListSize(liProcs())) + " entries"
		If iMissing : sText = sText + ",  " + Str(iMissing) + " include(s) not found" : EndIf
		SetGadgetText(iTxtStatus, sText)
		FreeArray(aFile())
	EndProcedure

	; the entry shown now, so Reload can come back to it
	Procedure.s sCurrentEntry(*sFile.String)
		If iCurProc >= 0 And SelectElement(liProcs(), iCurProc)
			*sFile\s = liProcs()\sFile
			ProcedureReturn liProcs()\sName
		EndIf

		ProcedureReturn ""
	EndProcedure

	; a .pb / .pbi / .pbp from disk (Open... button or a dropped file)
	Procedure OpenSource(sPath.s)
		Protected oOldFile.String, sOldName.s

		If sPath = "" : ProcedureReturn : EndIf
		If sPath = sFilePath And bSetMode = #False : sOldName = sCurrentEntry(@oOldFile) : EndIf

		If iLoadProject(sPath) = #False
			MessageRequester("Flow Chart", "Can't read:" + #LF$ + sPath, #PB_MessageRequester_Error)
			ProcedureReturn
		EndIf

		bSetMode	= #False
		sRootName	= GetFilePart(sPath)				; [ZC-FlowTree]
		FillTree(sPath, sPath, 0, sOldName, oOldFile\s)
	EndProcedure

	; the IDE's files again - picks up edits made since (Reload button)
	Procedure ReloadSet(bKeepEntry.b)
		Protected oOldFile.String, sOldName.s, sTitle.s

		If bKeepEntry : sOldName = sCurrentEntry(@oOldFile) : EndIf
		iLoadSet()
		sTitle = sSetMain
		If sTitle = "" And FirstElement(liSetFiles()) : sTitle = liSetFiles() : EndIf
		FillTree(sTitle, sSetCursor, iSetLine, sOldName, oOldFile\s)
	EndProcedure

	; Refresh button / F5: the code may have been changed in the editor - chart it
	; again and come back to the same chart, at the same zoom and place
	Procedure Refresh()
		Protected oOldFile.String, sOldName.s, fOldZoom.f = fZoom, fOldPanX.f = fPanX, fOldPanY.f = fPanY

		sOldName = sCurrentEntry(@oOldFile)

		If bSetMode
			ReloadSet(#True)
		Else
			OpenSource(sFilePath)
		EndIf

		If sOldName <> "" And iCurProc >= 0 And SelectElement(liProcs(), iCurProc)

			If liProcs()\sName = sOldName And liProcs()\sFile = oOldFile\s
				fZoom	= fOldZoom
				fPanX	= fOldPanX
				fPanY	= fOldPanY
				RequestRedraw()
			EndIf

		EndIf

		SetGadgetText(iTxtStatus, "Refreshed " + FormatDate("%hh:%ii:%ss", Date()) + "  -  " + GetGadgetText(iTxtStatus))
	EndProcedure

	; show entry iIdx, remembering the current view for Back
	Procedure GoToProc(iIdx.i, iRecord.i = #True)
		If iIdx < 0 Or iIdx >= ListSize(liProcs()) : ProcedureReturn : EndIf

		If iRecord And iCurProc >= 0 And iCurProc <> iIdx
			AddElement(liHist())
			liHist()\iProc	= iCurProc
			liHist()\fZoom	= fZoom
			liHist()\fPanX	= fPanX
			liHist()\fPanY	= fPanY
			DisableGadget(iBtnBack, #False)
		EndIf

		BuildChart(iIdx)
		SetGadgetState(iTreeProcs, aProcTree(iIdx))
		SelectElement(liProcs(), iIdx)
		SetGadgetText(iTxtStatus, GetFilePart(liProcs()\sFile) + " : " + liProcs()\sName)
	EndProcedure

	; back to the chart (and view) before the last jump
	Procedure GoBack()
		Protected stStep.stHist

		If LastElement(liHist()) = 0 : ProcedureReturn : EndIf
		stStep = liHist()
		DeleteElement(liHist())
		BuildChart(stStep\iProc)
		fZoom = stStep\fZoom
		fPanX = stStep\fPanX
		fPanY = stStep\fPanY
		RequestRedraw()
		SetGadgetState(iTreeProcs, aProcTree(stStep\iProc))
		DisableGadget(iBtnBack, Bool(ListSize(liHist()) = 0))
	EndProcedure

	; shows the shape's source line in the IDE editor
	Procedure ShowInEditor(iNode.i)
		Protected iLine.i

		If iNode < 0 Or pJump = 0 : ProcedureReturn : EndIf
		iLine = aNodes(iNode)\iLine
		If aNodes(iNode)\iType = #NT_Repeat : iLine = aNodes(iNode)\iLine2 : EndIf

		If iLine > 0 And aNodes(iNode)\sFile <> ""
			pJump(aNodes(iNode)\sFile, iLine)
		Else
			SetGadgetText(iTxtStatus, "That shape has no source line")
		EndIf

	EndProcedure

	; double-click - an include opens its file, any other shape jumps to the
	; procedure it calls (a menu if it calls more than one), or else shows
	; the line in the editor
	Procedure JumpFromNode(iNode.i)
		Protected iIdx.i, iJdx.i, iCount.i, iDup.i, iItem.i, sScan.s, sWord.s

		If iNode < 0 : ProcedureReturn : EndIf

		Select aNodes(iNode)\iType
			Case #NT_Include

				If aNodes(iNode)\sFoot = ""
					SetGadgetText(iTxtStatus, "That include file was not found")
				ElseIf FindMapElement(mFileMain(), LCase(aNodes(iNode)\sFoot))
					GoToProc(mFileMain(), #True)
				Else
					SetGadgetText(iTxtStatus, "Nothing to chart in " + GetFilePart(aNodes(iNode)\sFoot))
				EndIf

				ProcedureReturn
			Case #NT_Start
				ShowInEditor(iNode)								; its own header
				ProcedureReturn
			Case #NT_Repeat
				sScan = aNodes(iNode)\sFoot
			Default
				sScan = aNodes(iNode)\sText
		EndSelect

		iIdx = 1

		While iIdx <= Len(sScan)

			If Mid(sScan, iIdx, 1) = #DQUOTE$					; skip "strings"
				iIdx = FindString(sScan, #DQUOTE$, iIdx + 1)
				If iIdx = 0 : Break : EndIf
				iIdx + 1
				Continue
			EndIf

			If FindString(#IdentChars$, Mid(sScan, iIdx, 1))
				iJdx = iIdx

				While iIdx <= Len(sScan) And (FindString(#IdentChars$, Mid(sScan, iIdx, 1)) Or Mid(sScan, iIdx, 1) = ":")
					iIdx + 1
				Wend

				sWord = UCase(Mid(sScan, iJdx, iIdx - iJdx))
				iJdx  = iIdx
				While Mid(sScan, iJdx, 1) = " " : iJdx + 1 : Wend

				If Mid(sScan, iJdx, 1) = "(" And FindMapElement(mProcIdx(), sWord) And iCount <= ArraySize(aMenuProc())
					iDup = #False

					For iItem = 0 To iCount - 1
						If aMenuProc(iItem) = mProcIdx() : iDup = #True : EndIf
					Next

					If Not iDup
						aMenuProc(iCount) = mProcIdx()
						iCount + 1
					EndIf

				EndIf

				Continue
			EndIf

			iIdx + 1
		Wend

		Select iCount
			Case 0
				ShowInEditor(iNode)								; no call: show the line in the editor instead
			Case 1
				GoToProc(aMenuProc(0), #True)
			Default
				If iMenuCalls And IsMenu(iMenuCalls) : FreeMenu(iMenuCalls) : EndIf
				iMenuCalls = CreatePopupMenu(#PB_Any)

				If iMenuCalls

					For iItem = 0 To iCount - 1
						SelectElement(liProcs(), aMenuProc(iItem))
						MenuItem(#MenuBase + iItem, liProcs()\sName)
					Next

					DisplayPopupMenu(iMenuCalls, WindowID(iWin))
				EndIf

		EndSelect

	EndProcedure

	; ----------------------------------------------------------------------
	; Events
	; ----------------------------------------------------------------------

	; ----------------------------------------------------------------------
	; [ZC-FlowMap] Map view: the whole project as file boxes holding procedure
	; boxes, with arrows for which procedure calls which. Zoomed out it shows
	; the files only (with arrows between files); zoom in and each file opens
	; into its procedures. Double-click a procedure = its flow chart.
	; ----------------------------------------------------------------------

	Procedure.f fMapTextW(sText.s)
		ProcedureReturn VectorTextWidth(sText)
	EndProcedure

	; the box of a procedure entry (-1 = none)
	Procedure.i iMapBoxOf(iProc.i)
		If iProc >= 0 And iProc <= ArraySize(aMapBoxOf()) : ProcedureReturn aMapBoxOf(iProc) : EndIf
		ProcedureReturn -1
	EndProcedure

	; one call found: box iFrom calls box iTo (each pair once)
	Procedure MapAddEdge(iFrom.i, iTo.i)
		Protected sKey.s

		If iFrom = iTo Or iFrom < 0 Or iTo < 0 : ProcedureReturn : EndIf
		sKey = Str(iFrom) + "," + Str(iTo)
		If FindMapElement(mMapEdge(), sKey) : ProcedureReturn : EndIf
		mMapEdge(sKey) = 1

		If iMapEdges > ArraySize(aMapEdge()) : ReDim aMapEdge.stMapEdge(iMapEdges * 2 + 64) : EndIf
		aMapEdge(iMapEdges)\iFrom	= iFrom
		aMapEdge(iMapEdges)\iTo		= iTo
		iMapEdges + 1
		aMapBox(iFrom)\iCallsOut + 1
		aMapBox(iTo)\iCallsIn + 1
	EndProcedure

	; the calls in one statement: a known procedure name followed by "("
	Procedure MapScanCalls(iBox.i, sText.s)
		Protected *pChar.Character = @sText, iStart.i, iAt.i, iLen.i = Len(sText), sWord.s, iC.i

		While iAt < iLen
			iC = PeekC(*pChar + iAt * SizeOf(Character))

			If iC = 34											; skip "strings"
				iAt + 1

				While iAt < iLen And PeekC(*pChar + iAt * SizeOf(Character)) <> 34
					iAt + 1
				Wend

				iAt + 1
				Continue
			EndIf

			If (iC >= 'A' And iC <= 'Z') Or (iC >= 'a' And iC <= 'z') Or iC = '_'
				iStart = iAt

				Repeat
					iAt + 1
					If iAt >= iLen : Break : EndIf
					iC = PeekC(*pChar + iAt * SizeOf(Character))
				Until Not ((iC >= 'A' And iC <= 'Z') Or (iC >= 'a' And iC <= 'z') Or (iC >= '0' And iC <= '9') Or iC = '_' Or iC = ':')

				While iAt < iLen And PeekC(*pChar + iAt * SizeOf(Character)) = ' '
					iAt + 1
				Wend

				If iAt < iLen And PeekC(*pChar + iAt * SizeOf(Character)) = '('
					sWord = UCase(RTrim(Mid(sText, iStart + 1, iAt - iStart)))
					If FindMapElement(mProcIdx(), sWord) : MapAddEdge(iBox, iMapBoxOf(mProcIdx())) : EndIf
				EndIf

				Continue
			EndIf

			iAt + 1
		Wend

	EndProcedure

	; works out every box, its place, and the calls between them
	Procedure BuildMap()
		Protected iFile.i, iCount.i, iBox.i, iCols.i, iRows.i, iCol.i, iRow.i, iFirst.i, iN.i
		Protected fCellW.f, fCellH.f, fX.f, fY.f, fRowH.f, fRowW.f, fArea.f, fBoxLineH.f, fW.f
		Protected sKey.s, sFileKey.s

		iMapBoxes	= 0
		iMapEdges	= 0
		iMapFiles	= 0
		iMapSel		= -1
		iMapOpen	= -1						; [ZC-FlowZoom]
		ClearMap(mMapEdge())
		ClearMap(mMapFileEdge())
		ReDim aMapBoxOf.i(ListSize(liProcs()))

		For iN = 0 To ArraySize(aMapBoxOf())
			aMapBoxOf(iN) = -1
		Next

		If ListSize(liFileTree()) = 0 : bMapBuilt = #True : ProcedureReturn : EndIf
		ReDim aMapFile.stMapBox(ListSize(liFileTree()))
		ReDim aMapBox.stMapBox(ListSize(liProcs()) + 1)

		If StartVectorDrawing(CanvasVectorOutput(iCanvas)) = 0 : ProcedureReturn : EndIf
		VectorFont(FontID(iFontChart), #FontPx * iFontSize / 10.0)	; [ZC-FlowFont] was #FontPx (the size from Preferences, 10 = as before)
		fBoxLineH	= VectorTextHeight("Ag")
		fCellH		= fBoxLineH + 2 * #PadY

		; the boxes of each file
		ForEach liFileTree()
			iFile					= iMapFiles
			sFileKey				= LCase(liFileTree()\sPath)
			aMapFile(iFile)\sText	= GetFilePart(liFileTree()\sPath)
			aMapFile(iFile)\iProc	= -1
			aMapFile(iFile)\iFile	= iFile
			If FindMapElement(mFileWhole(), sFileKey) : aMapFile(iFile)\iProc = mFileWhole() : EndIf
			iFirst					= iMapBoxes
			fCellW					= fMapTextW(aMapFile(iFile)\sText) + 2 * #PadX

			ForEach liProcs()

				If liProcs()\sHeader <> "Whole" And LCase(liProcs()\sFile) = sFileKey
					aMapBox(iMapBoxes)\sText	= liProcs()\sName
					aMapBox(iMapBoxes)\iProc	= ListIndex(liProcs())
					aMapBox(iMapBoxes)\iFile	= iFile
					aMapBox(iMapBoxes)\bMain	= Bool(liProcs()\sHeader = "Start")
					aMapBox(iMapBoxes)\iLines	= ListSize(liProcs()\liStmt())
					aMapBoxOf(ListIndex(liProcs()))	= iMapBoxes
					fW = fMapTextW(sClip(liProcs()\sName)) + 2 * #PadX
					If fW > fCellW : fCellW = fW : EndIf
					iMapBoxes + 1
				EndIf

			Next

			If fCellW > 320 : fCellW = 320 : EndIf
			iCount					= iMapBoxes - iFirst
			aMapFile(iFile)\iFirst	= iFirst
			aMapFile(iFile)\iCount	= iCount
			iCols					= Int(Sqr(iCount * 2.5) + 0.999)	; a bit wider than tall
			If iCols < 1 : iCols = 1 : EndIf
			If iCols > iCount And iCount > 0 : iCols = iCount : EndIf
			iRows					= (iCount + iCols - 1) / iCols

			For iBox = iFirst To iMapBoxes - 1					; place them inside the file box (relative for now)
				iCol				= (iBox - iFirst) % iCols
				iRow				= (iBox - iFirst) / iCols
				aMapBox(iBox)\fX	= #MapGap + iCol * (fCellW + #MapGap)
				aMapBox(iBox)\fY	= fCellH + #MapGap * 2 + iRow * (fCellH + #MapGap)
				aMapBox(iBox)\fW	= fCellW
				aMapBox(iBox)\fH	= fCellH
			Next

			aMapFile(iFile)\fW	= #MapGap + iCols * (fCellW + #MapGap)
			aMapFile(iFile)\fH	= fCellH + #MapGap * 2 + iRows * (fCellH + #MapGap)
			If iCount = 0 : aMapFile(iFile)\fH = fCellH + #MapGap * 2 : EndIf
			fArea				= fArea + aMapFile(iFile)\fW * aMapFile(iFile)\fH
			iMapFiles + 1
		Next

		StopVectorDrawing()

		; the file boxes in rows (load order: a file, then what it includes)
		fRowW = Sqr(fArea) * 1.6

		For iFile = 0 To iMapFiles - 1
			If aMapFile(iFile)\fW > fRowW : fRowW = aMapFile(iFile)\fW : EndIf
		Next

		fX = 0 : fY = 0 : fRowH = 0 : fMapW = 0

		For iFile = 0 To iMapFiles - 1

			If fX > 0 And fX + aMapFile(iFile)\fW > fRowW			; next row
				fX		= 0
				fY		= fY + fRowH + #MapFileGap
				fRowH	= 0
			EndIf

			aMapFile(iFile)\fX = fX
			aMapFile(iFile)\fY = fY

			For iBox = aMapFile(iFile)\iFirst To aMapFile(iFile)\iFirst + aMapFile(iFile)\iCount - 1
				aMapBox(iBox)\fX = aMapBox(iBox)\fX + fX
				aMapBox(iBox)\fY = aMapBox(iBox)\fY + fY
			Next

			fX = fX + aMapFile(iFile)\fW + #MapFileGap
			If aMapFile(iFile)\fH > fRowH : fRowH = aMapFile(iFile)\fH : EndIf
			If fX > fMapW : fMapW = fX : EndIf
		Next

		fMapH = fY + fRowH

		; the calls (and from them, which file uses which)
		For iBox = 0 To iMapBoxes - 1

			If SelectElement(liProcs(), aMapBox(iBox)\iProc)

				ForEach liProcs()\liStmt()
					MapScanCalls(iBox, liProcs()\liStmt()\sText)
				Next

			EndIf

		Next

		For iN = 0 To iMapEdges - 1
			iFile	= aMapBox(aMapEdge(iN)\iFrom)\iFile
			iFirst	= aMapBox(aMapEdge(iN)\iTo)\iFile

			If iFile <> iFirst
				sKey = Str(iFile) + "," + Str(iFirst)
				mMapFileEdge(sKey) = mMapFileEdge(sKey) + 1
			EndIf

		Next

		bMapBuilt = #True
	EndProcedure

	; a line from the middle of one box to the edge of another, with an arrow head
	Procedure MapArrow(*Src.stMapBox, *Dest.stMapBox, iColor.i, fWidth.f)
		Protected fX1.f, fY1.f, fX2.f, fY2.f, fDX.f, fDY.f, fT.f, fTX.f, fTY.f

		fX1 = *Src\fX + *Src\fW / 2 : fY1 = *Src\fY + *Src\fH / 2
		fX2 = *Dest\fX + *Dest\fW / 2     : fY2 = *Dest\fY + *Dest\fH / 2
		fDX = fX2 - fX1               : fDY = fY2 - fY1
		If Abs(fDX) < 0.01 And Abs(fDY) < 0.01 : ProcedureReturn : EndIf
		fTX = 1000000000.0 : fTY = 1000000000.0

		If Abs(fDX) > 0.01 : fTX = (*Dest\fW / 2) / Abs(fDX) : EndIf	; where the line meets the target box
		If Abs(fDY) > 0.01 : fTY = (*Dest\fH / 2) / Abs(fDY) : EndIf
		fT	= fMin(fTX, fTY)
		fX2	= fX2 - fDX * fT
		fY2	= fY2 - fDY * fT
		MovePathCursor(fX1, fY1)
		AddPathLine(fX2, fY2)
		VectorSourceColor(iColor)
		StrokePath(fWidth)
		fT	= Sqr(fDX * fDX + fDY * fDY)
		fDX	= fDX / fT
		fDY	= fDY / fT
		MovePathCursor(fX2, fY2)
		AddPathLine(fX2 - fDX * 9 - fDY * 4.5,	fY2 - fDY * 9 + fDX * 4.5)
		AddPathLine(fX2 - fDX * 9 + fDY * 4.5,	fY2 - fDY * 9 - fDX * 4.5)
		ClosePath()
		FillPath()
	EndProcedure

	Procedure.i iMapVisible(*Box.stMapBox, fX0.f, fY0.f, fX1.f, fY1.f)
		ProcedureReturn Bool(*Box\fX + *Box\fW >= fX0 And *Box\fX <= fX1 And *Box\fY + *Box\fH >= fY0 And *Box\fY <= fY1)
	EndProcedure

	; draws the map (called by Redraw() inside its vector drawing)
	Procedure DrawMap()
		Protected iFile.i, iBox.i, iN.i, iFrom.i, iTo.i, bDetail.b, bText.b, iFaint.i, iColor.i, sKey.s
		Protected fX0.f, fY0.f, fX1.f, fY1.f, fTW.f, sText.s

		fX0		= -fPanX / fZoom
		fY0		= -fPanY / fZoom
		fX1		= (iCanvasW - fPanX) / fZoom
		fY1		= (iCanvasH - fPanY) / fZoom
		bDetail	= Bool(fZoomRel() >= #MapDetailZoom)	; [ZC-FlowDpi] was fZoom
		bText	= Bool(fZoomRel() >= 0.3)
		iFaint	= (iColLine & $FFFFFF) | (70 << 24)

		If iMapFiles = 0
			DrawSmall("Nothing to map", 20, 20)
			ProcedureReturn
		EndIf

		; the file boxes
		For iFile = 0 To iMapFiles - 1
			If iMapVisible(@aMapFile(iFile), fX0, fY0, fX1, fY1) = 0 : Continue : EndIf
			ShapeRound(aMapFile(iFile)\fX, aMapFile(iFile)\fY, aMapFile(iFile)\fW, aMapFile(iFile)\fH, 8)
			VectorSourceColor((iColTerm & $FFFFFF) | ($90 << 24))
			FillPath(#PB_Path_Preserve)

			If iFile = iMapSelFile
				VectorSourceColor(iColSel)
				StrokePath(2.6)
			Else
				VectorSourceColor(iColEdge)
				StrokePath(1.2)
			EndIf

			VectorSourceColor(iColText)
			MovePathCursor(aMapFile(iFile)\fX + #PadX, aMapFile(iFile)\fY + #PadY)
			DrawVectorText(aMapFile(iFile)\sText)

			If bDetail = #False										; zoomed out: just how many
				sText = Str(aMapFile(iFile)\iCount) + " entries"
				VectorSourceColor(iColDim)
				MovePathCursor(aMapFile(iFile)\fX + #PadX, aMapFile(iFile)\fY + #PadY + fLineH * 1.4)
				DrawVectorText(sText)
			EndIf

		Next

		If bDetail = #False										; zoomed out: arrows between files
			ForEach mMapFileEdge()
				sKey	= MapKey(mMapFileEdge())
				iFrom	= Val(StringField(sKey, 1, ","))
				iTo		= Val(StringField(sKey, 2, ","))
				iColor	= iFaint
				If iFrom = iMapSelFile : iColor = #MapColOut : EndIf
				If iTo = iMapSelFile : iColor = #MapColIn : EndIf
				MapArrow(@aMapFile(iFrom), @aMapFile(iTo), iColor, fMin(1 + mMapFileEdge() / 8, 5) / fZoom * 0.6 * fDpi)	; [ZC-FlowDpi] * fDpi
			Next
			ProcedureReturn
		EndIf

		; the calls: all of them faint (unless there are too many), the selected box's in colour
		If iMapEdges <= #MapMaxFaint
			For iN = 0 To iMapEdges - 1
				If aMapEdge(iN)\iFrom = iMapSel Or aMapEdge(iN)\iTo = iMapSel : Continue : EndIf
				MapArrow(@aMapBox(aMapEdge(iN)\iFrom), @aMapBox(aMapEdge(iN)\iTo), iFaint, 1.0)
			Next
		EndIf

		; the procedure boxes
		For iBox = 0 To iMapBoxes - 1
			If iMapVisible(@aMapBox(iBox), fX0, fY0, fX1, fY1) = 0 : Continue : EndIf
			AddPathBox(aMapBox(iBox)\fX, aMapBox(iBox)\fY, aMapBox(iBox)\fW, aMapBox(iBox)\fH)

			If aMapBox(iBox)\bMain
				VectorSourceColor(iColLabel)
			Else
				VectorSourceColor(iColProcess)
			EndIf

			FillPath(#PB_Path_Preserve)

			If iBox = iMapSel
				VectorSourceColor(iColSel)
				StrokePath(2.6)
			Else
				VectorSourceColor(iColEdge)
				StrokePath(1.0)
			EndIf

			If bText
				VectorSourceColor(iColText)
				MovePathCursor(aMapBox(iBox)\fX + #PadX, aMapBox(iBox)\fY + #PadY)
				DrawVectorText(sClip(aMapBox(iBox)\sText))
			EndIf

		Next

		If iMapSel >= 0											; the selected box's calls, on top
			For iN = 0 To iMapEdges - 1
				If aMapEdge(iN)\iFrom = iMapSel
					MapArrow(@aMapBox(iMapSel), @aMapBox(aMapEdge(iN)\iTo), #MapColOut, 1.8)
				ElseIf aMapEdge(iN)\iTo = iMapSel
					MapArrow(@aMapBox(aMapEdge(iN)\iFrom), @aMapBox(iMapSel), #MapColIn, 1.8)
				EndIf
			Next
		EndIf


		If iMapOpen >= 0 And iRoot >= 0						; [ZC-FlowZoom] the flow chart opened in place, on top
			fX0 = aMapBox(iMapOpen)\fX
			fY0 = aMapBox(iMapOpen)\fY
			ShapeRound(fX0 - #MapGap, fY0 - #MapGap, fOpenL + fOpenR + 2 * #MapGap + 2 * #PadX, aMapBox(iMapOpen)\fH + fOpenH + 3 * #MapGap + #GapY, 8)
			VectorSourceColor((iColBg & $FFFFFF) | ($F0 << 24))
			FillPath(#PB_Path_Preserve)
			VectorSourceColor(iColSel)
			StrokePath(2.0)
			AddPathBox(fX0, fY0, aMapBox(iMapOpen)\fW, aMapBox(iMapOpen)\fH)
			VectorSourceColor(iColProcess)
			FillPath()
			VectorSourceColor(iColText)
			MovePathCursor(fX0 + #PadX, fY0 + #PadY)
			DrawVectorText(sClip(aMapBox(iMapOpen)\sText))
			DrawSeq(iRoot, fX0 + #PadX + fOpenL, fY0 + aMapBox(iMapOpen)\fH + #GapY)
		EndIf

	EndProcedure

	; which box is at a chart position: a procedure box (0+), else a file (returned as -2 - file)
	Procedure.i iMapHit(fCX.f, fCY.f)
		Protected iBox.i, iFile.i

		If fZoomRel() >= #MapDetailZoom	; [ZC-FlowDpi] was fZoom
			For iBox = 0 To iMapBoxes - 1
				If fCX >= aMapBox(iBox)\fX And fCX <= aMapBox(iBox)\fX + aMapBox(iBox)\fW And fCY >= aMapBox(iBox)\fY And fCY <= aMapBox(iBox)\fY + aMapBox(iBox)\fH
					ProcedureReturn iBox
				EndIf
			Next
		EndIf

		For iFile = 0 To iMapFiles - 1
			If fCX >= aMapFile(iFile)\fX And fCX <= aMapFile(iFile)\fX + aMapFile(iFile)\fW And fCY >= aMapFile(iFile)\fY And fCY <= aMapFile(iFile)\fY + aMapFile(iFile)\fH
				ProcedureReturn -2 - iFile
			EndIf
		Next

		ProcedureReturn -1
	EndProcedure

	; a click on the map: select it and say what it is
	Procedure MapSelect(iHit.i)
		Protected sText.s

		iMapSel		= -1
		iMapSelFile	= -1

		If iHit >= 0
			iMapSel	= iHit
			sText	= aMapBox(iHit)\sText + "  (" + aMapFile(aMapBox(iHit)\iFile)\sText + ")  -  calls " + Str(aMapBox(iHit)\iCallsOut) + ", called by " + Str(aMapBox(iHit)\iCallsIn) + "     green = calls, orange = called by,  double-click = its flow chart"
			If aMapBox(iHit)\iProc >= 0 And aMapBox(iHit)\iProc <= ArraySize(aProcTree()) : SetGadgetState(iTreeProcs, aProcTree(aMapBox(iHit)\iProc)) : EndIf
		ElseIf iHit <= -2
			iMapSelFile	= -2 - iHit
			sText		= aMapFile(iMapSelFile)\sText + "  -  " + Str(aMapFile(iMapSelFile)\iCount) + " entries     zoom in to see them,  double-click = the whole file's flow chart"
		Else
			sText = "Map: " + Str(iMapFiles) + " file(s),  " + Str(iMapBoxes) + " entries,  " + Str(iMapEdges) + " calls between them"
		EndIf

		SetGadgetText(iTxtStatus, sText)
		RequestRedraw()
	EndProcedure

	; switches between the flow chart and the map (each keeps its own zoom and place)
	Procedure SetMapMode(bOn.b)
		If bOn = bMapMode : ProcedureReturn : EndIf

		If bOn
			fFlowZoom = fZoom : fFlowPanX = fPanX : fFlowPanY = fPanY
			fFlowL = fChartL : fFlowR = fChartR : fFlowH = fChartH
			iFlowProc = iCurProc							; [ZC-FlowZoom]
			bMapMode = #True
			If bMapBuilt = #False : BuildMap() : bMapViewSet = #False : EndIf
			fChartL = 0 : fChartR = fMapW : fChartH = fMapH

			If bMapViewSet
				fZoom = fMapZoom : fPanX = fMapPanX : fPanY = fMapPanY
				RequestRedraw()
			Else
				FitView()
				bMapViewSet = #True
			EndIf

			SetGadgetText(iBtnMap, "Flow")
			ShowFileTitle(sFilePath)		; [ZC-FlowTitle] the map: the main / project file
			MapSelect(iMapSel)
			WorkShow(gbWorkWeb)				; [ZC-FlowWebView] the map is drawn on the canvas (a later stage brings it to the WebView)
		Else
			fMapZoom = fZoom : fMapPanX = fPanX : fMapPanY = fPanY
			bMapMode = #False
			iMapOpen = -1									; [ZC-FlowZoom] a chart opened in place used the shared chart data:
			If iCurProc <> iFlowProc : BuildChart(iFlowProc) : EndIf	; put the flow view's own chart back
			fZoom = fFlowZoom : fPanX = fFlowPanX : fPanY = fFlowPanY
			fChartL = fFlowL : fChartR = fFlowR : fChartH = fFlowH
			SetGadgetText(iBtnMap, "Map")

			If iCurProc >= 0 And SelectElement(liProcs(), iCurProc)	; [ZC-FlowTitle] back to the chart's own file
				ShowFileTitle(liProcs()\sFile)
			EndIf

			SetGadgetText(iTxtStatus, "")
			RequestRedraw()
			WorkShow(gbWorkWeb)				; [ZC-FlowWebView] back to the chart: the WebView view again when the Web button is down
		EndIf

	EndProcedure

	; the data was read again: the map is worked out again (now if it is showing)
	Procedure MapRebuild()
		bMapBuilt = #False

		If bMapMode
			BuildMap()
			fChartL = 0 : fChartR = fMapW : fChartH = fMapH
			MapSelect(-1)
		EndIf

	EndProcedure

	; a tree entry picked while the map shows: select its box and bring it into view
	Procedure MapFocus(iProc.i)
		Protected iBox.i = iMapBoxOf(iProc), iFile.i, fCX.f, fCY.f

		If iBox >= 0
			If fZoomRel() < #MapDetailZoom : fZoom = fDpi : EndIf	; [ZC-FlowDpi] was fZoom < ... : fZoom = 1.0
			fCX = aMapBox(iBox)\fX + aMapBox(iBox)\fW / 2
			fCY = aMapBox(iBox)\fY + aMapBox(iBox)\fH / 2
			MapSelect(iBox)
		Else
			For iFile = 0 To iMapFiles - 1
				If aMapFile(iFile)\iProc = iProc And iProc >= 0
					fCX = aMapFile(iFile)\fX + aMapFile(iFile)\fW / 2
					fCY = aMapFile(iFile)\fY + aMapFile(iFile)\fH / 2
					MapSelect(-2 - iFile)
					Break
				EndIf
			Next
			If iMapSelFile < 0 : ProcedureReturn : EndIf
		EndIf

		fPanX = iCanvasW / 2 - fCX * fZoom
		fPanY = iCanvasH / 2 - fCY * fZoom
		RequestRedraw()
	EndProcedure

	; [ZC-FlowZoom] opens a procedure's flow chart in place on the map (the chart data is shared
	; with the flow view, which gets its own chart back in SetMapMode(#False))
	Procedure MapOpenBox(iBox.i)
		Protected fZ.f = fZoom, fX.f = fPanX, fY.f = fPanY

		If iBox = iMapOpen : ProcedureReturn : EndIf

		If iBox < 0 Or aMapBox(iBox)\iProc < 0
			iMapOpen	= -1
			fChartR		= fMapW
			fChartH		= fMapH
			RequestRedraw()
			ProcedureReturn
		EndIf

		BuildChart(aMapBox(iBox)\iProc)					; also sets the zoom and place for the flow view...
		fOpenL	= fChartL
		fOpenR	= fChartR
		fOpenH	= fChartH
		fZoom	= fZ : fPanX = fX : fPanY = fY			; ...so the map's are put back
		fChartL	= 0
		fChartR	= fMax(fMapW, aMapBox(iBox)\fX + fOpenL + fOpenR + 3 * #MapGap)	; room to scroll to all of it
		fChartH	= fMax(fMapH, aMapBox(iBox)\fY + aMapBox(iBox)\fH + fOpenH + 3 * #MapGap + #GapY)
		iMapOpen	= iBox
		iMapSel		= iBox
		SetGadgetText(iTxtStatus, aMapBox(iBox)\sText + "  -  its flow chart, opened in place.     Zoom out to close it,  right-click a shape = show it in the editor,  double-click = the full chart")
		RequestRedraw()
	EndProcedure

	; [ZC-FlowZoom] after a zoom on the map: open the procedure under the mouse, or close it again
	Procedure MapAutoOpen(iMX.i, iMY.i)
		Protected iHit.i

		If fZoomRel() >= #MapOpenZoom	; [ZC-FlowDpi] was fZoom
			iHit = iMapHit((iMX - fPanX) / fZoom, (iMY - fPanY) / fZoom)
			If iHit >= 0 And iHit <> iMapOpen : MapOpenBox(iHit) : EndIf
		ElseIf iMapOpen >= 0 And fZoomRel() < #MapOpenZoom * 0.8	; [ZC-FlowDpi] was fZoom	; a little lower, so it doesn't flicker open / shut
			MapOpenBox(-1)
			MapSelect(iMapSel)
		EndIf

	EndProcedure

	; [ZC-FlowZoom] is a chart position inside the chart opened in place?
	Procedure.i iInMapOpen(fCX.f, fCY.f)
		Protected fX0.f, fY0.f

		If iMapOpen < 0 : ProcedureReturn #False : EndIf
		fX0 = aMapBox(iMapOpen)\fX - #MapGap
		fY0 = aMapBox(iMapOpen)\fY - #MapGap
		ProcedureReturn Bool(fCX >= fX0 And fCY >= fY0 And fCX <= fX0 + fOpenL + fOpenR + 2 * #MapGap + 2 * #PadX And fCY <= fY0 + aMapBox(iMapOpen)\fH + fOpenH + 3 * #MapGap + #GapY)
	EndProcedure

	; double-click on the map: a procedure or a file -> its flow chart
	Procedure MapOpen(iHit.i)
		Protected iProc.i = -1

		If iHit >= 0
			iProc = aMapBox(iHit)\iProc
		ElseIf iHit <= -2
			iProc = aMapFile(-2 - iHit)\iProc
		EndIf

		If iProc < 0 : ProcedureReturn : EndIf
		SetMapMode(#False)
		GoToProc(iProc, #True)
	EndProcedure

	; [ZC-FlowMap] right-click on the map: show it in the editor
	Procedure MapShowInEditor(iHit.i)
		If iHit < 0 Or pJump = 0 : ProcedureReturn : EndIf

		If SelectElement(liProcs(), aMapBox(iHit)\iProc) And liProcs()\iLine > 0
			pJump(liProcs()\sFile, liProcs()\iLine)
		EndIf

	EndProcedure

	Procedure CanvasEvent()
		Protected iMX.i, iMY.i, iDelta.i, iMods.i, iKey.i, fOld.f

		iMX = GetGadgetAttribute(iCanvas, #PB_Canvas_MouseX)
		iMY = GetGadgetAttribute(iCanvas, #PB_Canvas_MouseY)

		Select EventType()

			Case #PB_EventType_LeftButtonDown
				bGlide		= #False		; [ZC-FlowGlide] the user takes over the view
				bFollowGlide	= #False	; [ZC-FlowFollowMode]
				bDragging	= #True
				bDragMoved	= #False
				iDragX		= iMX
				iDragY		= iMY
				fDragPanX	= fPanX
				fDragPanY	= fPanY

			Case #PB_EventType_MouseMove

				If bDragging
					If Abs(iMX - iDragX) + Abs(iMY - iDragY) > 3 : bDragMoved = #True : EndIf

					If bDragMoved
						fPanX = fDragPanX + (iMX - iDragX)
						fPanY = fDragPanY + (iMY - iDragY)
						RequestRedraw()
					EndIf

				EndIf

			Case #PB_EventType_LeftButtonUp

				If bDragging And Not bDragMoved And bMapMode And iInMapOpen((iMX - fPanX) / fZoom, (iMY - fPanY) / fZoom)	; [ZC-FlowZoom] a shape of the chart opened in place
					iSel = iHitNode((iMX - fPanX) / fZoom, (iMY - fPanY) / fZoom)
					ShowNodeInfo(iSel)
					PickVarOf(iSel)		; [ZC-VarPick]
					RequestRedraw()
				ElseIf bDragging And Not bDragMoved And bMapMode		; [ZC-FlowMap] a click on the map
					MapSelect(iMapHit((iMX - fPanX) / fZoom, (iMY - fPanY) / fZoom))
					If fZoomRel() >= #MapOpenZoom And iMapSel >= 0 : MapOpenBox(iMapSel) : EndIf	; [ZC-FlowDpi] was fZoom	; [ZC-FlowZoom] zoomed in: open it
				ElseIf bDragging And Not bDragMoved And iRoot >= 0		; a click - select the shape
					iSel = iHitNode((iMX - fPanX) / fZoom, (iMY - fPanY) / fZoom)
					ShowNodeInfo(iSel)
					PickVarOf(iSel)		; [ZC-VarPick]
					RequestRedraw()
				EndIf

				bDragging = #False

			Case #PB_EventType_LeftDoubleClick
				If bMapMode And iInMapOpen((iMX - fPanX) / fZoom, (iMY - fPanY) / fZoom)	; [ZC-FlowZoom] the full chart of the one open in place
					MapOpen(iMapOpen)
				ElseIf bMapMode										; [ZC-FlowMap]
					MapOpen(iMapHit((iMX - fPanX) / fZoom, (iMY - fPanY) / fZoom))
				ElseIf iRoot >= 0
					JumpFromNode(iHitNode((iMX - fPanX) / fZoom, (iMY - fPanY) / fZoom))
				EndIf

			Case #PB_EventType_RightClick								; show the line in the IDE editor
				If bMapMode And iInMapOpen((iMX - fPanX) / fZoom, (iMY - fPanY) / fZoom)	; [ZC-FlowZoom] a shape of the chart opened in place
					iSel = iHitNode((iMX - fPanX) / fZoom, (iMY - fPanY) / fZoom)
					RequestRedraw()

					If iSel >= 0
						ShowInEditor(iSel)
					Else
						MapShowInEditor(iMapOpen)
					EndIf

				ElseIf bMapMode										; [ZC-FlowMap]
					MapSelect(iMapHit((iMX - fPanX) / fZoom, (iMY - fPanY) / fZoom))
					MapShowInEditor(iMapSel)
				ElseIf iRoot >= 0
					iSel = iHitNode((iMX - fPanX) / fZoom, (iMY - fPanY) / fZoom)
					RequestRedraw()
					ShowInEditor(iSel)
				EndIf

			Case #PB_EventType_MouseWheel
				bGlide	= #False		; [ZC-FlowGlide] the user takes over the view
				bFollowGlide	= #False	; [ZC-FlowFollowMode]
				iDelta	= GetGadgetAttribute(iCanvas, #PB_Canvas_WheelDelta)
				iMods	= GetGadgetAttribute(iCanvas, #PB_Canvas_Modifiers)

				If iMods & #PB_Canvas_Control					; zoom around the mouse
					fOld = fZoom

					If iDelta > 0
						fZoom = fMin(fZoom * 1.15, 4.0 * fDpi)		; [ZC-FlowZoom] was 3.0 (room to read a chart opened in place) [ZC-FlowDpi] * fDpi
					Else
						fZoom = fMax(fZoom / 1.15, 0.05 * fDpi)	; [ZC-FlowDpi] * fDpi
					EndIf

					fPanX = iMX - (iMX - fPanX) * fZoom / fOld
					fPanY = iMY - (iMY - fPanY) * fZoom / fOld
				ElseIf iMods & #PB_Canvas_Shift
					fPanX = fPanX + iDelta * 60
				Else
					fPanY = fPanY + iDelta * 60
				EndIf

				If bMapMode And iMods & #PB_Canvas_Control : MapAutoOpen(iMX, iMY) : EndIf	; [ZC-FlowZoom]
				RequestRedraw()

			Case #PB_EventType_KeyDown
				iKey = GetGadgetAttribute(iCanvas, #PB_Canvas_Key)

				Select iKey
					Case #PB_Shortcut_Home		: ViewTop()
					Case #PB_Shortcut_PageUp	: fPanY = fPanY + iCanvasH * 0.8 : RequestRedraw()
					Case #PB_Shortcut_PageDown	: fPanY = fPanY - iCanvasH * 0.8 : RequestRedraw()
					Case #PB_Shortcut_Up		: fPanY = fPanY + 40 : RequestRedraw()
					Case #PB_Shortcut_Down		: fPanY = fPanY - 40 : RequestRedraw()
					Case #PB_Shortcut_Left		: fPanX = fPanX + 40 : RequestRedraw()
					Case #PB_Shortcut_Right		: fPanX = fPanX - 40 : RequestRedraw()
					Case #PB_Shortcut_Back		: SetMapMode(#False) : GoBack()	; [ZC-FlowMap] back to the flow chart first
				EndSelect

		EndSelect

	EndProcedure

	; bound timer - also fires while the window is being sized
	Procedure OnTimer()
		Static iLastW.i, iLastH.i
		Protected iW.i, iH.i, qDrawn.q, iDrawMs.i	; [ZC-FlowPulse] + qDrawn, iDrawMs
		Protected iGlideMs.i, fT.f					; [ZC-FlowGlide]
		Protected fDt.f, fK.f						; [ZC-FlowFollowMode]

		If EventTimer() = #TimerSize

			; [ZC-FlowNoBars] while the trace is stepping (a step in the last 3 s), the scroll bars are hidden;
			; they come back when it stops
			If Bool(iTronCur >= 0 And ElapsedMilliseconds() - qTraceLast < 3000) <> bBarsHidden
				bBarsHidden = Bool(bBarsHidden = #False)
				HideGadget(iScrollV, Bool(bBarsHidden Or gbWorkShown))	; [ZC-FlowWebView] still hidden while the WebView shows the chart
				HideGadget(iScrollH, Bool(bBarsHidden Or gbWorkShown))
			EndIf

			WorkLayout()		; [ZC-FlowWebView] the WebView view follows the chart pane's size

			iW = GadgetWidth(iCanvasHost)
			iH = GadgetHeight(iCanvasHost)

			If iW <> iLastW Or iH <> iLastH

				; [ZC-FlowOpen] just opened: the window is still getting its final size, so centre the chart
				; (or the picked-out shape) on each size change, not just shift it by half the change
				If ElapsedMilliseconds() - qFlowOpened < 800 And bMapMode = #False And iRoot >= 0
					UpdateCanvasSize()

					If iSel >= 0 And iSel < iNodeCount
						fPanX = iCanvasW / 2 - aNodes(iSel)\fX * fZoom
						fPanY = iCanvasH / 3 - aNodes(iSel)\fY * fZoom
					Else
						ViewTop()
					EndIf

				ElseIf iLastW > 0
					fPanX = fPanX + DesktopScaledX(iW - iLastW) / 2
				EndIf

				iLastW		= iW
				iLastH		= iH
				bNeedRedraw	= #True
			EndIf

			; [ZC-FlowGlide] the view sliding to a picked shape: ease out (fast at first, gentle at the end)
			If bGlide And ElapsedMilliseconds() >= qPulseNext
				iGlideMs	= ElapsedMilliseconds() - qGlideStart
				fT			= iGlideMs
				fT			= fT / iGlideDur		; [ZC-FlowSlow] was #GlideMs

				If fT >= 1
					fT		= 1
					bGlide	= #False
				EndIf

				fT			= 1 - (1 - fT) * (1 - fT) * (1 - fT)
				fPanX		= fGlideFromX + (fGlideToX - fGlideFromX) * fT
				fPanY		= fGlideFromY + (fGlideToY - fGlideFromY) * fT
				bNeedRedraw	= #True
			EndIf

			; [ZC-FlowFollowMode] Follow: the view catches up with the traced shape a little each frame (softly,
			; so a new step while it is still moving carries on smoothly)
			If bFollowGlide And ElapsedMilliseconds() >= qPulseNext
				fDt			= ElapsedMilliseconds() - qFollowTick
				qFollowTick	= ElapsedMilliseconds()

				If fDt > 100
					fDt = 100
				EndIf

				fK		= 1 - Pow(2.718281828, -fDt / #FollowTau)
				fPanX	+ (fGlideToX - fPanX) * fK
				fPanY	+ (fGlideToY - fPanY) * fK

				If Abs(fGlideToX - fPanX) < 0.5 And Abs(fGlideToY - fPanY) < 0.5
					fPanX			= fGlideToX
					fPanY			= fGlideToY
					bFollowGlide	= #False
				EndIf

				bNeedRedraw = #True
			EndIf

			; [ZC-FlowPulse] a pulse on the flow line: the next frame when it is due (not while minimised)
			If bPulse And bPulseShown And ElapsedMilliseconds() >= qPulseNext And GetWindowState(iWin) <> #PB_Window_Minimize
				bNeedRedraw = #True
			EndIf

			If bNeedRedraw
				bNeedRedraw = #False
				qDrawn = ElapsedMilliseconds()	; [ZC-FlowPulse]
				Redraw()

				; [ZC-FlowPulse] a big chart that takes long to draw gets fewer frames: at most a third of the time drawing
				iDrawMs		= ElapsedMilliseconds() - qDrawn
				qPulseNext	= ElapsedMilliseconds() + #PulseMinMs

				If iDrawMs * 3 > #PulseMinMs
					qPulseNext = ElapsedMilliseconds() + iDrawMs * 3
				EndIf

			EndIf

		EndIf

	EndProcedure

	; ----------------------------------------------------------------------
	; Window
	; ----------------------------------------------------------------------

	; ----------------------------------------------------------------------
	; [ZC-FlowWeb] added 26/11/2026 - the Presentation view (version 13): the chart drawn again as an SVG
	; picture in a WebView window of its own - glowing shapes, moving lights along the flow lines,
	; wheel zoom + drag, a Tour that glides from shape to shape, Clean mode (only the chart, for a
	; background), Save SVG / Save PNG (4K). It reads the same laid-out nodes as DrawNode() / DrawSeq()
	; and goes the same way through them (nothing of the canvas drawing is changed). The page is
	; ZC_FlowPresent.html (IncludeBinary, below), its {{...}} marks filled in by sPresHtml().
	; Click a shape = show it in the editor, double-click = go into it (as on the canvas); a new chart
	; in the Flow Chart window is shown here too (BuildChart() -> PresentRefresh()).
	; ----------------------------------------------------------------------

	#ZC_Event_FlowPres	= #PB_Event_FirstCustomValue + 290	; [ZC-FlowWeb] posted to the Presentation window by its page (EventType = what, EventData = shape)

	Enumeration 1			; [ZC-FlowWeb] what the page asked for
		#PresSave
		#PresShow
		#PresJump
		#PresClose
		#PresReady				; [ZC-FlowTrace] the Web view's page has loaded
	EndEnumeration

	Global giPresWin.i		= -1		; [ZC-FlowWeb] the Presentation window, -1 = closed
	Global giPresWeb.i					; [ZC-FlowWeb] its WebView
	Global giBtnPresent.i				; [ZC-FlowWeb] the Present button of the Flow Chart window
	Global gsPresLast.s					; [ZC-FlowWeb] the drawing last shown (the same one is not loaded again)
	Global gsPresKind.s					; [ZC-FlowWeb] "svg" / "png" - the picture the page made for Save
	Global gsPresData.s					; [ZC-FlowWeb] ... and the picture (SVG text / PNG as Base64)
	Global NewList gll_PresEdge.s()		; [ZC-FlowWeb] the lines, drawn under ...
	Global NewList gll_PresNode.s()		; [ZC-FlowWeb] ... the shapes

	Prototype.l ProtoPresDwmSet(hWnd.i, lAttr.l, *pValue, lSize.l)	; [ZC-FlowWeb] dwmapi DwmSetWindowAttribute()

	Declare PresSeq(iFirst.i, fAX.f, fTop.f)
	Declare PresOnSize()
	Declare PresOnClose()
	Declare PresOnEvent()

	Procedure.s sPresNum(fValue.f)
		ProcedureReturn StrF(fValue, 1)
	EndProcedure

	Procedure.s sPresMove(fX.f, fY.f)
		ProcedureReturn "M" + sPresNum(fX) + " " + sPresNum(fY)
	EndProcedure

	Procedure.s sPresTo(fX.f, fY.f)
		ProcedureReturn " L" + sPresNum(fX) + " " + sPresNum(fY)
	EndProcedure

	; text made safe for the SVG / HTML (tabs as 4 spaces, as in the boxes)
	Procedure.s sPresEsc(sText.s)
		sText = ReplaceString(sText, "&",		"&amp;")
		sText = ReplaceString(sText, "<",		"&lt;")
		sText = ReplaceString(sText, ">",		"&gt;")
		sText = ReplaceString(sText, "'",		"&#39;")
		sText = ReplaceString(sText, #DQUOTE$,	"&quot;")
		sText = ReplaceString(sText, #TAB$,		"    ")
		ProcedureReturn sText
	EndProcedure

	; a string for WebViewExecuteScript(): '...' with \ and ' made safe
	Procedure.s sPresJs(sText.s)
		sText = ReplaceString(sText, "\",	"\\")
		sText = ReplaceString(sText, "'",	"\'")
		ProcedureReturn "'" + sText + "'"
	EndProcedure

	; when a shape / line fades in: further down = later (0.1 to 1.5 s)
	Procedure.s sPresDelay(fY.f)
		Protected fDelay.f = 0.1

		If fChartH > 0
			fDelay = 0.1 + fY / fChartH * 1.4
		EndIf

		If fDelay < 0 : fDelay = 0 : EndIf
		ProcedureReturn "--d:" + StrF(fDelay, 2) + "s"
	EndProcedure

	; a flow line: iKind 0 = plain, 1 = with an arrow head, 2 = a bar with no direction (Select)
	Procedure PresEdge(sPath.s, iKind.i, fY.f)
		Protected sClass.s = "e"

		If iKind = 1
			sClass = "e h"
		ElseIf iKind = 2
			sClass = "e b"
		EndIf

		AddElement(gll_PresEdge())
		gll_PresEdge() = "<path class='" + sClass + "' style='" + sPresDelay(fY) + "' d='" + sPath + "'/>"
	EndProcedure

	Procedure PresLine(fX1.f, fY1.f, fX2.f, fY2.f, iKind.i)

		If fX1 = fX2 And fY1 = fY2		; nothing to draw
			ProcedureReturn
		EndIf

		PresEdge(sPresMove(fX1, fY1) + sPresTo(fX2, fY2), iKind, fMin(fY1, fY2))
	EndProcedure

	Procedure PresDot(fX.f, fY.f)
		AddElement(gll_PresEdge())
		gll_PresEdge() = "<circle class='dot' cx='" + sPresNum(fX) + "' cy='" + sPresNum(fY) + "' r='3.5'/>"
	EndProcedure

	; "Yes" / "No" / "ForEver" beside a line (as DrawSmall())
	Procedure PresSmall(sText.s, fX.f, fY.f)
		AddElement(gll_PresNode())
		gll_PresNode() = "<text class='sm' style='" + sPresDelay(fY) + "' x='" + sPresNum(fX) + "' y='" + sPresNum(fY + fLineH * 0.78) + "'>" + sPresEsc(sText) + "</text>"
	EndProcedure

	; the shapes, as an element with %C where its class goes (drawn twice: the colour, then the shine)
	Procedure.s sPresRound(fX.f, fY.f, fW.f, fH.f, fRad.f)
		ProcedureReturn "<rect class='%C' x='" + sPresNum(fX) + "' y='" + sPresNum(fY) + "' width='" + sPresNum(fW) + "' height='" + sPresNum(fH) + "' rx='" + sPresNum(fRad) + "'/>"
	EndProcedure

	Procedure.s sPresDiamond(fCX.f, fY.f, fW.f, fH.f)
		ProcedureReturn "<path class='%C' d='" + sPresMove(fCX, fY) + sPresTo(fCX + fW / 2, fY + fH / 2) + sPresTo(fCX, fY + fH) + sPresTo(fCX - fW / 2, fY + fH / 2) + " Z'/>"
	EndProcedure

	Procedure.s sPresHex(fCX.f, fY.f, fW.f, fH.f)
		Protected fTip.f = fH / 2
		ProcedureReturn "<path class='%C' d='" + sPresMove(fCX - fW / 2 + fTip, fY) + sPresTo(fCX + fW / 2 - fTip, fY) + sPresTo(fCX + fW / 2, fY + fH / 2) + sPresTo(fCX + fW / 2 - fTip, fY + fH) + sPresTo(fCX - fW / 2 + fTip, fY + fH) + sPresTo(fCX - fW / 2, fY + fH / 2) + " Z'/>"
	EndProcedure

	; the text of a shape, placed as DrawBlockText() places it (bBig: the Start / End oval)
	Procedure.s sPresText(sText.s, fCX.f, fTop.f, fBoxH.f, fTW.f, fTH.f, bBig.b)
		Protected iIdx.i, iCount.i, fLine.f = fLineH, sClass.s = "t", sOut.s
		Protected fX.f = fCX - fTW / 2
		Protected fY.f = fTop + (fBoxH - fTH) / 2

		If bBig
			fLine	= fLineH * #StartScale
			sClass	= "t big"
		EndIf

		iCount	= CountString(sText, #LF$) + 1
		sOut	= "<text class='" + sClass + "' xml:space='preserve'>"

		For iIdx = 1 To iCount
			sOut + "<tspan x='" + sPresNum(fX) + "' y='" + sPresNum(fY + (iIdx - 1) * fLine + fLine * 0.78) + "'>" + sPresEsc(StringField(sText, iIdx, #LF$)) + "</tspan>"
		Next

		ProcedureReturn sOut + "</text>"
	EndProcedure

	; one shape: its colour, its shine, any extra lines, its text and a tooltip (the source line)
	Procedure PresBox(iNode.i, sShape.s, sClass.s, sLabel.s, fTop.f, sExtra.s = "")
		Protected sTip.s = aNodes(iNode)\sText

		If aNodes(iNode)\iLine > 0
			sTip + "   (line " + Str(aNodes(iNode)\iLine) + ")"
		EndIf

		AddElement(gll_PresNode())
		gll_PresNode() = "<g class='n " + sClass + "' data-n='" + Str(iNode) + "' style='" + sPresDelay(fTop) + "'>" + ReplaceString(sShape, "%C", "s") + ReplaceString(sShape, "%C", "g") + sExtra + sLabel + "<title>" + sPresEsc(sTip) + "</title></g>"
	EndProcedure

	; as DrawNode(), line for line, but into gll_PresEdge() / gll_PresNode()
	Procedure PresNode(iNode.i, fAX.f, fTop.f)
		Protected fHW.f, fMid.f, fBodyTop.f, fBottom.f, fNoX.f, fEnd.f
		Protected fLX.f, fRX.f, fBack.f, fJoin.f, fFootTop.f, fMid2.f
		Protected fCX.f, fCaseTop.f, fCaseBot.f, fBus1.f, fBus2.f
		Protected fMin1.f, fMax1.f, fMin2.f, fMax2.f
		Protected iCase.i, iFalls.i, iAny.i, bBig.b, sClass.s, sExtra.s, fLeft.f

		With aNodes(iNode)

			Select \iType

				Case #NT_If
					PresBox(iNode, sPresDiamond(fAX, fTop, \fBW, \fBH), "ci", sPresText(\sText, fAX, fTop, \fBH, \fTW, \fTH, #False), fTop)
					fHW			= \fBW / 2
					fMid		= fTop + \fBH / 2
					fBodyTop	= fTop + \fBH + #GapY
					fBottom		= fTop + \fH
					fNoX		= fAX + \fAux
					PresLine(fAX, fTop + \fBH, fAX, fBodyTop, 1)		; Yes - straight down
					PresSmall("Yes", fAX + 5, fTop + \fBH + 1)

					If \iFirst >= 0
						PresSeq(\iFirst, fAX, fBodyTop)
						If iSeqFallsOf(\iFirst) : PresLine(fAX, fBodyTop + fSeqHeight(\iFirst), fAX, fBottom, 0) : EndIf
					Else
						PresLine(fAX, fBodyTop, fAX, fBottom, 0)
					EndIf

					PresSmall("No", fAX + fHW + 5, fMid - fLineH - 1)	; No - out to the right, down, back to the axis

					If \iAlt >= 0
						PresEdge(sPresMove(fAX + fHW, fMid) + sPresTo(fNoX, fMid) + sPresTo(fNoX, fBodyTop), 1, fMid)
						PresSeq(\iAlt, fNoX, fBodyTop)

						If iSeqFallsOf(\iAlt)
							PresEdge(sPresMove(fNoX, fBodyTop + fSeqHeight(\iAlt)) + sPresTo(fNoX, fBottom) + sPresTo(fAX, fBottom), 1, fBottom)
						EndIf

					Else
						PresEdge(sPresMove(fAX + fHW, fMid) + sPresTo(fNoX, fMid) + sPresTo(fNoX, fBottom) + sPresTo(fAX, fBottom), 1, fMid)
					EndIf

				Case #NT_Select
					PresBox(iNode, sPresDiamond(fAX, fTop, \fBW, \fBH), "cs", sPresText(\sText, fAX, fTop, \fBH, \fTW, \fTH, #False), fTop)
					fBus1		= fTop + \fBH + #GapY / 2
					fCaseTop	= fTop + \fBH + #GapY
					fBus2		= fCaseTop + \fAux + #GapY / 2
					fBottom		= fTop + \fH
					fMin1		= fAX : fMax1 = fAX : fMin2 = fAX : fMax2 = fAX
					PresLine(fAX, fTop + \fBH, fAX, fBus1, 0)
					iCase		= \iFirst

					While iCase >= 0
						fCX		= fAX + aNodes(iCase)\fY2		; column offset from layout
						fMin1	= fMin(fMin1, fCX)
						fMax1	= fMax(fMax1, fCX)
						PresLine(fCX, fBus1, fCX, fCaseTop, 1)
						PresBox(iCase, sPresRound(fCX - aNodes(iCase)\fBW / 2, fCaseTop, aNodes(iCase)\fBW, aNodes(iCase)\fBH, 5), "cc", sPresText(aNodes(iCase)\sText, fCX, fCaseTop, aNodes(iCase)\fBH, aNodes(iCase)\fTW, aNodes(iCase)\fTH, #False), fCaseTop)
						fCaseBot	= fCaseTop + aNodes(iCase)\fBH
						fEnd		= fCaseBot

						If aNodes(iCase)\iFirst >= 0
							PresLine(fCX, fCaseBot, fCX, fCaseBot + #GapY, 1)
							PresSeq(aNodes(iCase)\iFirst, fCX, fCaseBot + #GapY)
							fEnd = fCaseBot + #GapY + aNodes(iCase)\fAux
						EndIf

						If aNodes(iCase)\iFalls
							PresLine(fCX, fEnd, fCX, fBus2, 0)
							fMin2	= fMin(fMin2, fCX)
							fMax2	= fMax(fMax2, fCX)
							iAny	= #True
						EndIf

						iCase = aNodes(iCase)\iNext
					Wend

					PresLine(fMin1, fBus1, fMax1, fBus1, 2)

					If iAny
						PresLine(fMin2, fBus2, fMax2, fBus2, 2)
						PresLine(fAX, fBus2, fAX, fBottom, 0)
					EndIf

				Case #NT_Loop
					PresBox(iNode, sPresHex(fAX, fTop, \fBW, \fBH), "cl", sPresText(\sText, fAX, fTop, \fBH, \fTW, \fTH, #False), fTop)
					fHW			= \fBW / 2
					fMid		= fTop + \fBH / 2
					fBodyTop	= fTop + \fBH + #GapY
					fBack		= fBodyTop + \fAux + #GapY
					fBottom		= fTop + \fH
					fLX			= fAX - \fL + #LoopGap / 2
					fRX			= fAX + \fR - #LoopGap / 2
					PresLine(fAX, fTop + \fBH, fAX, fBodyTop, 1)
					fEnd		= fBodyTop
					iFalls		= #True

					If \iFirst >= 0
						PresSeq(\iFirst, fAX, fBodyTop)
						fEnd	= fBodyTop + \fAux
						iFalls	= iSeqFallsOf(\iFirst)
					EndIf

					If iFalls								; back to the top
						PresEdge(sPresMove(fAX, fEnd) + sPresTo(fAX, fBack) + sPresTo(fLX, fBack) + sPresTo(fLX, fMid) + sPresTo(fAX - fHW, fMid), 1, fEnd)
					EndIf

					; loop finished - exit on the right
					PresEdge(sPresMove(fAX + fHW, fMid) + sPresTo(fRX, fMid) + sPresTo(fRX, fBottom) + sPresTo(fAX, fBottom), 1, fMid)

				Case #NT_Repeat
					fJoin		= fTop + #GapY / 2
					fBodyTop	= fTop + #GapY
					fLX			= fAX - \fL + #LoopGap / 2
					PresLine(fAX, fTop, fAX, fJoin, 0)
					PresLine(fAX, fJoin, fAX, fBodyTop, 1)
					PresDot(fAX, fJoin)
					fEnd		= fBodyTop
					iFalls		= #True

					If \iFirst >= 0
						PresSeq(\iFirst, fAX, fBodyTop)
						fEnd	= fBodyTop + \fAux
						iFalls	= iSeqFallsOf(\iFirst)
					EndIf

					If \iFlag								; ForEver
						fBack = fEnd + #GapY / 2

						If iFalls
							PresEdge(sPresMove(fAX, fEnd) + sPresTo(fAX, fBack) + sPresTo(fLX, fBack) + sPresTo(fLX, fJoin) + sPresTo(fAX - 3, fJoin), 1, fEnd)
							PresSmall("ForEver", fLX + 4, fBack + 2)
						EndIf

						If \iFalls : PresLine(fAX, fBack, fAX, fTop + \fH, 0) : EndIf	; left by Break

					Else									; Until <cond>
						fFootTop	= fEnd + #GapY
						fMid2		= fFootTop + \fBH2 / 2
						If iFalls : PresLine(fAX, fEnd, fAX, fFootTop, 1) : EndIf
						PresBox(iNode, sPresDiamond(fAX, fFootTop, \fBW2, \fBH2), "cl", sPresText(\sFoot, fAX, fFootTop, \fBH2, \fTW2, \fTH2, #False), fFootTop)
						PresEdge(sPresMove(fAX - \fBW2 / 2, fMid2) + sPresTo(fLX, fMid2) + sPresTo(fLX, fJoin) + sPresTo(fAX - 3, fJoin), 1, fJoin)
						PresSmall("No", fAX - \fBW2 / 2 - 22, fMid2 - fLineH - 1)
						PresSmall("Yes", fAX + 5, fFootTop + \fBH2 + 1)
					EndIf

				Default										; plain boxes
					fLeft	= fAX - \fBW / 2
					sExtra	= ""

					Select \iType

						Case #NT_Start, #NT_End
							sClass	= "ct"
							PresBox(iNode, sPresRound(fLeft, fTop, \fBW, \fBH, \fBH / 2), sClass, sPresText(\sText, fAX, fTop, \fBH, \fTW, \fTH, Bool(iFontChartBold And IsFont(iFontChartBold))), fTop)

						Case #NT_Return
							PresBox(iNode, sPresRound(fLeft, fTop, \fBW, \fBH, \fBH / 2), "cr", sPresText(\sText, fAX, fTop, \fBH, \fTW, \fTH, #False), fTop)

						Case #NT_Jump
							PresBox(iNode, sPresRound(fLeft, fTop, \fBW, \fBH, 7), "cj", sPresText(\sText, fAX, fTop, \fBH, \fTW, \fTH, #False), fTop)

						Case #NT_Label
							PresBox(iNode, sPresRound(fLeft, fTop, \fBW, \fBH, 3), "cb", sPresText(\sText, fAX, fTop, \fBH, \fTW, \fTH, #False), fTop)

						Case #NT_Include
							sClass = "cn"
							If \sFoot = "" : sClass = "cx" : EndIf		; include not found
							sExtra = "<path class='ib' d='" + sPresMove(fLeft + 7, fTop) + sPresTo(fLeft + 7, fTop + \fBH) + " " + sPresMove(fLeft + \fBW - 7, fTop) + sPresTo(fLeft + \fBW - 7, fTop + \fBH) + "'/>"
							PresBox(iNode, sPresRound(fLeft, fTop, \fBW, \fBH, 0), sClass, sPresText(\sText, fAX, fTop, \fBH, \fTW, \fTH, #False), fTop, sExtra)

						Default
							PresBox(iNode, sPresRound(fLeft, fTop, \fBW, \fBH, 0), "cp", sPresText(\sText, fAX, fTop, \fBH, \fTW, \fTH, #False), fTop)

					EndSelect

			EndSelect

		EndWith

	EndProcedure

	Procedure PresSeq(iFirst.i, fAX.f, fTop.f)
		Protected iNode.i = iFirst, fY.f = fTop

		While iNode >= 0
			PresNode(iNode, fAX, fY)

			If aNodes(iNode)\iNext >= 0 And aNodes(iNode)\iFalls
				PresLine(fAX, fY + aNodes(iNode)\fH, fAX, fY + aNodes(iNode)\fH + #GapY, 1)
			EndIf

			fY		= fY + aNodes(iNode)\fH + #GapY
			iNode	= aNodes(iNode)\iNext
		Wend

	EndProcedure

	; all the parts as one string, one per line (one copy, not a copy per part)
	Procedure.s sPresJoin(List ll_Parts.s())
		Protected iLen.i, *pBuf, *pPos, sOut.s

		ForEach ll_Parts()
			iLen + Len(ll_Parts()) + 1
		Next

		If iLen = 0 : ProcedureReturn "" : EndIf
		*pBuf = AllocateMemory((iLen + 1) * SizeOf(Character))
		If *pBuf = 0 : ProcedureReturn "" : EndIf
		*pPos = *pBuf

		ForEach ll_Parts()
			CopyMemoryString(ll_Parts() + #LF$, @*pPos)
		Next

		sOut = PeekS(*pBuf)
		FreeMemory(*pBuf)
		ProcedureReturn sOut
	EndProcedure

	; the chart's procedure name ("" for none)
	Procedure.s sPresProcName()
		Protected sName.s

		If iCurProc >= 0 And iCurProc < ListSize(liProcs())
			PushListPosition(liProcs())

			If SelectElement(liProcs(), iCurProc)
				sName = liProcs()\sName
			EndIf

			PopListPosition(liProcs())
		EndIf

		ProcedureReturn sName
	EndProcedure

	; the whole page for the chart now in aNodes() ("" = no chart, or the same as last time when bForce is #False)
	Procedure.s sPresHtml(bForce.b, sMode.s = "")	; [ZC-FlowWebView] + sMode: "work" = the WebView view in the Flow Chart window, "" = the Presentation window
		Protected sEdges.s, sNodes.s, sHtml.s, sName.s, sFont.s
		Protected fFont.f = #FontPx * iFontSize / 10.0

		If iRoot < 0 : ProcedureReturn "" : EndIf

		ClearList(gll_PresEdge())
		ClearList(gll_PresNode())
		PresSeq(iRoot, 0, 0)
		sEdges = sPresJoin(gll_PresEdge())
		sNodes = sPresJoin(gll_PresNode())
		ClearList(gll_PresEdge())			; done with the parts
		ClearList(gll_PresNode())

		If sMode = "work"									; [ZC-FlowWebView] each view keeps its own "last shown"

			If bForce = #False And sEdges + sNodes = gsWorkLast
				ProcedureReturn ""
			EndIf

			gsWorkLast = sEdges + sNodes
		Else

			If bForce = #False And sEdges + sNodes = gsPresLast	; nothing has changed
				ProcedureReturn ""
			EndIf

			gsPresLast = sEdges + sNodes
		EndIf

		sName		= sPresProcName()
		If sName = "" : sName = "Flow Chart" : EndIf
		sFont		= ReplaceString(sFontName, "'", "")
		sHtml		= PeekS(?PresHtmlStart, ?PresHtmlEnd - ?PresHtmlStart, #PB_UTF8 | #PB_ByteLength)
		sHtml		= ReplaceString(sHtml, "{{VB}}",	sPresNum(-fChartL - #Margin) + " " + sPresNum(-#Margin) + " " + sPresNum(fChartL + fChartR + 2 * #Margin) + " " + sPresNum(fChartH + 2 * #Margin))	; [ZC-FlowStillAll] fixed: the chart runs from -fChartL to fChartR (fChartL is how far it reaches left) - was fChartL - #Margin and fChartR - fChartL, so its left part was cut off
		sHtml		= ReplaceString(sHtml, "{{FONT}}",	sPresEsc(sFont))
		sHtml		= ReplaceString(sHtml, "{{FS}}",	StrF(fFont, 2))
		sHtml		= ReplaceString(sHtml, "{{BIG}}",	StrF(fFont * #StartScale, 2))
		sHtml		= ReplaceString(sHtml, "{{TITLE}}",	sPresEsc(sName))
		sHtml		= ReplaceString(sHtml, "{{FILE}}",	sPresEsc(GetFilePart(sFilePath)))
		sHtml		= ReplaceString(sHtml, "{{VER}}",	#Version$)
		sHtml		= ReplaceString(sHtml, "{{EDGES}}",	sEdges)
		sHtml		= ReplaceString(sHtml, "{{NODES}}",	sNodes)
		sHtml		= ReplaceString(sHtml, "{{MODE}}",	sMode)		; [ZC-FlowWebView] the page's body class
		ProcedureReturn sHtml
	EndProcedure

	; the chart now in the Flow Chart window into the Presentation window (when it is open)
	Procedure PresentRefresh(bForce.b)
		Protected sHtml.s, sName.s

		If giPresWin < 0 Or IsWindow(giPresWin) = 0 : ProcedureReturn : EndIf
		sHtml = sPresHtml(bForce)
		If sHtml = "" : ProcedureReturn : EndIf
		SetGadgetItemText(giPresWeb, #PB_WebView_HtmlCode, sHtml)
		sName = sPresProcName()
		If sName <> "" : sName = "  -  " + sName : EndIf
		SetWindowTitle(giPresWin, "Flow Chart Presentation  v" + #Version$ + sTitleTail + sName)
	EndProcedure

	Procedure PresentClose()

		If giPresWin >= 0 And IsWindow(giPresWin)
			UnbindEvent(#PB_Event_SizeWindow,	@PresOnSize(),	giPresWin)
			UnbindEvent(#PB_Event_CloseWindow,	@PresOnClose(),	giPresWin)
			UnbindEvent(#ZC_Event_FlowPres,		@PresOnEvent(),	giPresWin)
			CloseWindow(giPresWin)		; frees the WebView with it
		EndIf

		giPresWin	= -1
		giPresWeb	= 0
		gsPresLast	= ""
		gsPresKind	= ""
		gsPresData	= ""
		ClearList(gll_PresEdge())
		ClearList(gll_PresNode())
	EndProcedure

	; the page's zcPres(action, ...) - nothing modal in here: it is posted to the event loop
	; [ZC-FlowWebView] changed 28/11/2026 - for either page: iTarget = the window it posts to (the Presentation window or the
	; Flow Chart window); "key" (the work view only) = one of the Flow Chart window's keys, posted as its menu event
	Procedure.i iPresCallbackFor(sJsonParameters.s, iTarget.i)
		Protected iJson.i, iArgs.i, iCount.i, sAction.s, sKey.s, iMenu.i

		iJson = ParseJSON(#PB_Any, sJsonParameters)
		If iJson = 0 : ProcedureReturn 0 : EndIf
		iArgs = JSONValue(iJson)

		If JSONType(iArgs) = #PB_JSON_Array
			iCount = JSONArraySize(iArgs)

			If iCount >= 1 And JSONType(GetJSONElement(iArgs, 0)) = #PB_JSON_String
				sAction = GetJSONString(GetJSONElement(iArgs, 0))

				Select sAction

					Case "save"

						If iCount >= 3 And JSONType(GetJSONElement(iArgs, 1)) = #PB_JSON_String And JSONType(GetJSONElement(iArgs, 2)) = #PB_JSON_String
							gsPresKind = GetJSONString(GetJSONElement(iArgs, 1))
							gsPresData = GetJSONString(GetJSONElement(iArgs, 2))
							PostEvent(#ZC_Event_FlowPres, iTarget, 0, #PresSave, 0)
						EndIf

					Case "show", "jump"

						If iCount >= 2 And JSONType(GetJSONElement(iArgs, 1)) = #PB_JSON_Number
							If sAction = "show"
								PostEvent(#ZC_Event_FlowPres, iTarget, 0, #PresShow, GetJSONInteger(GetJSONElement(iArgs, 1)))
							Else
								PostEvent(#ZC_Event_FlowPres, iTarget, 0, #PresJump, GetJSONInteger(GetJSONElement(iArgs, 1)))
							EndIf
						EndIf

					Case "close"
						PostEvent(#ZC_Event_FlowPres, iTarget, 0, #PresClose, 0)

					Case "ready"	; [ZC-FlowTrace] the Web view's page has loaded: the trace can be sent
						PostEvent(#ZC_Event_FlowPres, iTarget, 0, #PresReady, 0)

					Case "key"		; [ZC-FlowWebView] F5 / F11 / Esc / Backspace pressed in the work view

						If iCount >= 2 And JSONType(GetJSONElement(iArgs, 1)) = #PB_JSON_String
							sKey = GetJSONString(GetJSONElement(iArgs, 1))

							Select sKey
								Case "f5"	: iMenu = #MenuRefresh
								Case "f11"	: iMenu = #MenuPresent
								Case "esc"	: iMenu = #MenuEscape
								Case "back"	: iMenu = #MenuBack
							EndSelect

							If iMenu And iTarget >= 0 And IsWindow(iTarget)
								PostEvent(#PB_Event_Menu, iTarget, iMenu)
							EndIf

						EndIf

				EndSelect

			EndIf

		EndIf

		FreeJSON(iJson)
		ProcedureReturn 0
	EndProcedure

	Procedure.i iPresCallback(sJsonParameters.s)		; [ZC-FlowWebView] the Presentation window's page
		ProcedureReturn iPresCallbackFor(sJsonParameters, giPresWin)
	EndProcedure

	Procedure.i iWorkCallback(sJsonParameters.s)		; [ZC-FlowWebView] added 28/11/2026 - the work view's page in the Flow Chart window
		ProcedureReturn iPresCallbackFor(sJsonParameters, iWin)
	EndProcedure

	; Save SVG / Save PNG: the page made the picture (SVG text or PNG as Base64), this writes it
	Procedure PresSave()
		Protected sExt.s = "svg", sPattern.s = "SVG picture (*.svg)|*.svg", sPath.s, sName.s, sMsg.s
		Protected iFile.i, iOut.i, iLen.i, bOk.b, *pIn, *pOut

		If gsPresKind = "png"
			sExt		= "png"
			sPattern	= "PNG picture (*.png)|*.png"
		EndIf

		sName = sPresProcName()
		If sName = "" : sName = "FlowChart" : EndIf
		sName = ReplaceString(ReplaceString(ReplaceString(ReplaceString(sName, "\", "_"), "/", "_"), ":", "_"), "*", "_")
		sName = ReplaceString(ReplaceString(ReplaceString(ReplaceString(ReplaceString(sName, "?", "_"), #DQUOTE$, "_"), "<", "_"), ">", "_"), "|", "_")
		sPath = SaveFileRequester("Save the flow chart picture", GetPathPart(sFilePath) + sName + "." + sExt, sPattern, 0)

		If sPath = ""
			gsPresData = ""
			ProcedureReturn
		EndIf

		If LCase(GetExtensionPart(sPath)) <> sExt : sPath + "." + sExt : EndIf

		If FileSize(sPath) >= 0
			If MessageRequester("Flow Chart", GetFilePart(sPath) + " is already there." + #LF$ + "Replace it?", #PB_MessageRequester_YesNo | #PB_MessageRequester_Warning) <> #PB_MessageRequester_Yes
				gsPresData = ""
				ProcedureReturn
			EndIf
		EndIf

		iFile = CreateFile(#PB_Any, sPath)

		If iFile

			If sExt = "svg"
				bOk = Bool(WriteString(iFile, gsPresData, #PB_UTF8) > 0)
			Else
				iLen = Len(gsPresData)

				If iLen > 0
					*pIn = Ascii(gsPresData)

					If *pIn
						*pOut = AllocateMemory(iLen)

						If *pOut
							iOut = Base64DecoderBuffer(*pIn, iLen, *pOut, iLen)
							If iOut > 0 : bOk = Bool(WriteData(iFile, *pOut, iOut) = iOut) : EndIf
							FreeMemory(*pOut)
						EndIf

						FreeMemory(*pIn)
					EndIf

				EndIf

			EndIf

			CloseFile(iFile)
			If bOk = #False : DeleteFile(sPath) : EndIf
		EndIf

		gsPresData = ""

		If bOk
			sMsg = "Saved " + GetFilePart(sPath)
		Else
			sMsg = "Could not save " + GetFilePart(sPath)
		EndIf

		If giPresWeb And IsGadget(giPresWeb)
			WebViewExecuteScript(giPresWeb, "zcSaved(" + sPresJs(sMsg) + ")")
		EndIf

		If gbWorkShown And giWorkWeb And IsGadget(giWorkWeb)	; [ZC-FlowWebView] the work view saves too
			WebViewExecuteScript(giWorkWeb, "zcSaved(" + sPresJs(sMsg) + ")")
		EndIf

	EndProcedure

	Procedure PresOnSize()
		If giPresWeb And IsGadget(giPresWeb)
			ResizeGadget(giPresWeb, 0, 0, WindowWidth(giPresWin), WindowHeight(giPresWin))
		EndIf
	EndProcedure

	Procedure PresOnClose()
		PresentClose()
	EndProcedure

	Procedure PresOnEvent()
		Protected iNode.i = EventData()

		Select EventType()
			Case #PresSave
				PresSave()
			Case #PresShow
				If iNode >= 0 And iNode < iNodeCount : ShowInEditor(iNode) : EndIf
			Case #PresJump
				If iNode >= 0 And iNode < iNodeCount And bIsOpen() : JumpFromNode(iNode) : EndIf
			Case #PresClose
				PresentClose()
			Case #PresReady				; [ZC-FlowTrace] the page is there: the trace now
				gbWorkReady = #True
				gsWorkTrace = ""
				WorkTraceSync()
		EndSelect

	EndProcedure

	; the Present button / F11: opens the Presentation window (or shows the chart again in it)
	Procedure PresentOpen()
		Protected lDark.l = 1, iLib.i, pSet.ProtoPresDwmSet

		If iRoot < 0
			SetGadgetText(iTxtStatus, "Nothing to present - show a chart first")
			ProcedureReturn
		EndIf

		If giPresWin < 0 Or IsWindow(giPresWin) = 0
			giPresWin = OpenWindow(#PB_Any, 0, 0, 1280, 800, "Flow Chart Presentation  v" + #Version$ + sTitleTail, #PB_Window_SystemMenu | #PB_Window_MinimizeGadget | #PB_Window_MaximizeGadget | #PB_Window_SizeGadget | #PB_Window_ScreenCentered | #PB_Window_Maximize)

			If giPresWin = 0
				giPresWin = -1
				ProcedureReturn
			EndIf

			CompilerIf #PB_Compiler_OS = #PB_OS_Windows		; a dark title bar, to go with the page
				iLib = OpenLibrary(#PB_Any, "dwmapi.dll")

				If iLib
					pSet = GetFunction(iLib, "DwmSetWindowAttribute")
					If pSet : pSet(WindowID(giPresWin), 20, @lDark, 4) : EndIf
					CloseLibrary(iLib)
				EndIf

			CompilerEndIf

			SetWindowColor(giPresWin, RGB(5, 7, 13))
			giPresWeb = WebViewGadget(#PB_Any, 0, 0, WindowWidth(giPresWin), WindowHeight(giPresWin))

			If giPresWeb = 0
				CloseWindow(giPresWin)
				giPresWin = -1
				SetGadgetText(iTxtStatus, "The Presentation view needs a WebView (WebView2 on Windows, WebKitGTK on Linux)")
				ProcedureReturn
			EndIf

			BindWebViewCallback(giPresWeb, "zcPres", @iPresCallback())
			BindEvent(#PB_Event_SizeWindow,		@PresOnSize(),	giPresWin)
			BindEvent(#PB_Event_CloseWindow,	@PresOnClose(),	giPresWin)
			BindEvent(#ZC_Event_FlowPres,		@PresOnEvent(),	giPresWin)
		EndIf

		PresentRefresh(#True)
		SetActiveWindow(giPresWin)
		SetActiveGadget(giPresWeb)
	EndProcedure

	; ----------------------------------------------------------------------
	; [ZC-FlowWebView] added 28/11/2026 - stage 1 of the WebView Flow Chart: with the Web button down, the chart is drawn by a
	; WebView in this window - the Presentation page (the same SVG, PresSeq() / sPresHtml()) in a calm "work" mode. The canvas
	; stays underneath (hidden) and comes back for the map, when there is no chart, and when the button is up. Stage 2: the map
	; and the debugger's trace; stage 3: the canvas drawing goes.
	; ----------------------------------------------------------------------

	; the WebView as big as the chart pane (the Dialog only lays out its own gadgets)
	Procedure WorkLayout()
		Static iLastW.i, iLastH.i
		Protected iW.i, iH.i

		If gbWorkShown = #False Or giWorkWeb = 0 Or IsGadget(giWorkWeb) = 0 : ProcedureReturn : EndIf
		iW = GadgetWidth(iChartPane)
		iH = GadgetHeight(iChartPane)

		If iW <> iLastW Or iH <> iLastH
			ResizeGadget(giWorkWeb, 0, 0, iW, iH)
			iLastW = iW
			iLastH = iH
		EndIf

	EndProcedure

	; the chart now in aNodes() into the WebView (bForce: even if it is the same as last time)
	Procedure WorkRefresh(bForce.b)
		Protected sHtml.s

		If gbWorkShown = #False Or giWorkWeb = 0 Or IsGadget(giWorkWeb) = 0 : ProcedureReturn : EndIf
		sHtml = sPresHtml(bForce, "work")

		If sHtml <> ""
			gbWorkReady = #False		; [ZC-FlowTrace] the trace waits for the new page's "ready"
			SetGadgetItemText(giWorkWeb, #PB_WebView_HtmlCode, sHtml)
		EndIf

	EndProcedure

	; [ZC-FlowTrace] added 29/11/2026 - one trace step as an SVG path (the same curve the canvas draws, TronGeom())
	Procedure.s sWorkTracePath(iFrom.i, iTo.i)
		Protected stG.stGeom

		TronGeom(iFrom, iTo, @stG)
		ProcedureReturn "M" + sPresNum(stG\fX1) + " " + sPresNum(stG\fY1) + " C" + sPresNum(stG\fC1X) + " " + sPresNum(stG\fC1Y) + " " + sPresNum(stG\fC2X) + " " + sPresNum(stG\fC2Y) + " " + sPresNum(stG\fX2) + " " + sPresNum(stG\fY2)
	EndProcedure

	; [ZC-FlowTrace] added 29/11/2026 - the trace as the page's zcTrace() wants it: {"c": the shape it is on, "st": "2/4",
	; "p": [[path, outcome, opacity], ...]} - the step just taken first (bright; not when it was a plain connector, which the
	; chart already shows), then the older steps, each fainter (a step taken again in a loop only once). "null" = no trace
	Procedure.s sWorkTraceJson()
		Protected sOut.s, sSteps.s, iK.i, sSeen.s = "|", sKey.s, fAlpha.f

		If iTronCur < 0 Or iTronCur >= iNodeCount
			ProcedureReturn "null"
		EndIf

		If aNodes(iTronCur)\iType = #NT_Process And aNodes(iTronCur)\iSteps > 1
			sSteps = Str(iStepNow(iTronCur)) + "/" + Str(aNodes(iTronCur)\iSteps)
		EndIf

		If iTronPrev >= 0 And iTronPrev < iNodeCount And iTronPrev <> iTronCur
			sSeen + Str(iTronPrev) + ">" + Str(iTronCur) + "|"

			If Not (aNodes(iTronPrev)\iNext = iTronCur And aNodes(iTronPrev)\iFalls And aNodes(iTronPrev)\fH = aNodes(iTronPrev)\fBH)	; (the test DrawTronPath() uses)
				sOut + ",[" + #DQUOTE$ + sWorkTracePath(iTronPrev, iTronCur) + #DQUOTE$ + "," + Str(iTronOutcome) + ",1]"
			EndIf

		EndIf

		For iK = 0 To iTrailCount - 1

			With aTrail(iK)

				If \iFrom < 0 Or \iTo < 0 Or \iFrom >= iNodeCount Or \iTo >= iNodeCount Or \iFrom = \iTo
					Continue
				EndIf

				sKey = Str(\iFrom) + ">" + Str(\iTo)

				If FindString(sSeen, "|" + sKey + "|")
					Continue
				EndIf

				sSeen	+ sKey + "|"
				fAlpha	= 0.75 - 0.6 * iK / #TrailMax
				sOut	+ ",[" + #DQUOTE$ + sWorkTracePath(\iFrom, \iTo) + #DQUOTE$ + "," + Str(\iOutcome) + "," + StrF(fAlpha, 2) + "]"
			EndWith

		Next

		ProcedureReturn "{" + #DQUOTE$ + "c" + #DQUOTE$ + ":" + Str(iTronCur) + "," + #DQUOTE$ + "st" + #DQUOTE$ + ":" + #DQUOTE$ + sSteps + #DQUOTE$ + "," + #DQUOTE$ + "p" + #DQUOTE$ + ":[" + Mid(sOut, 2) + "]}"
	EndProcedure

	; [ZC-FlowTrace] added 29/11/2026 - the trace into the Web view when it has changed (called after each drawing; the page
	; must have loaded - #PresReady sends it then)
	Procedure WorkTraceSync()
		Protected sJson.s

		If gbWorkShown = #False Or gbWorkReady = #False Or giWorkWeb = 0 Or IsGadget(giWorkWeb) = 0 : ProcedureReturn : EndIf
		sJson = sWorkTraceJson()

		If sJson <> gsWorkTrace
			gsWorkTrace = sJson
			WebViewExecuteScript(giWorkWeb, "zcTrace(" + sJson + ")")
		EndIf

	EndProcedure

	; [ZC-FlowTrace] added 29/11/2026 - the Web button kept between runs of the IDE
	Procedure SetPrefsFile(sFile.s)
		gsFlowPrefs = sFile
	EndProcedure

	Procedure WorkPrefsSave()

		If gsFlowPrefs <> "" And CreatePreferences(gsFlowPrefs)
			WritePreferenceInteger("WebView", gbWorkWeb)
			ClosePreferences()
		EndIf

	EndProcedure

	; the WebView view on (bOn: the Web button is down) or off - it shows only with a chart and not on the map
	Procedure WorkShow(bOn.b)
		Protected bShow.b = Bool(bOn And bMapMode = #False And iRoot >= 0), bWas.b = gbWorkShown

		If iWin < 0 Or IsWindow(iWin) = 0 : ProcedureReturn : EndIf

		If bShow And giWorkWeb = 0						; made the first time it is needed
			OpenGadgetList(iChartPane)
			giWorkWeb = WebViewGadget(#PB_Any, 0, 0, GadgetWidth(iChartPane), GadgetHeight(iChartPane))
			CloseGadgetList()

			If giWorkWeb = 0
				gbWorkWeb	= #False
				bShow		= #False
				SetGadgetState(giBtnWeb, #False)
				SetGadgetText(iTxtStatus, "The Web view needs a WebView (WebView2 on Windows, WebKitGTK on Linux) - the canvas is used")
			Else
				BindWebViewCallback(giWorkWeb, "zcPres", @iWorkCallback())
			EndIf

		EndIf

		gbWorkShown = bShow

		If giWorkWeb And IsGadget(giWorkWeb)
			HideGadget(giWorkWeb, Bool(bShow = #False))
		EndIf

		HideGadget(iCanvasHost,	bShow)
		HideGadget(iScrollV,	Bool(bShow Or bBarsHidden))
		HideGadget(iScrollH,	Bool(bShow Or bBarsHidden))

		If bShow
			WorkLayout()
			WorkRefresh(Bool(bWas = #False))			; just shown: the chart now, even if it was loaded before
			SetGadgetText(iTxtStatus, "Web view: drag = pan  |  wheel = zoom  |  click = show in editor  |  double-click = go into  |  F1 = key  |  F5 = refresh  |  F11 = present  |  Backspace = back  |  Esc = close")
		ElseIf bWas
			gsWorkLast	= ""							; shown again later: loaded again
			gsWorkTrace	= ""							; [ZC-FlowTrace] and its trace sent again
			gbWorkReady	= #False
			SetGadgetText(iTxtStatus, "")
			RequestRedraw()
		EndIf

	EndProcedure

	Procedure Close()
		PresentClose()				; [ZC-FlowWeb] the Presentation window goes with it
		UnbindEvent(#ZC_Event_FlowPres, @PresOnEvent(), iWin)	; [ZC-FlowWebView] the work view's events
		giWorkWeb	= 0				; [ZC-FlowWebView] freed with the window (FreeDialog below)
		gbWorkShown	= #False
		gsWorkLast	= ""

		If iWin < 0 Or IsWindow(iWin) = 0 : iWin = -1 : ProcedureReturn : EndIf

		If GetWindowState(iWin) = #PB_Window_Normal				; remember the place for next time
			iWinX = WindowX(iWin)
			iWinY = WindowY(iWin)
			iWinW = WindowWidth(iWin)
			iWinH = WindowHeight(iWin)
		EndIf

		UnbindEvent(#PB_Event_Timer, @OnTimer(), iWin)
		UnbindGadgetEvent(iScrollV, @OnScroll())
		UnbindGadgetEvent(iScrollH, @OnScroll())
		RemoveWindowTimer(iWin, #TimerSize)
		If iMenuCalls And IsMenu(iMenuCalls) : FreeMenu(iMenuCalls) : EndIf
		FreeDialog(iDlg)										; closes the window and frees its gadgets
		FreeXML(iXml)
		If iFontChart And IsFont(iFontChart) : FreeFont(iFontChart) : EndIf						; [ZC-Audit] checked first (a font that failed to load is 0)
		If iFontTree And IsFont(iFontTree) : FreeFont(iFontTree) : EndIf							; [ZC-Audit]
		iFontChart	= 0																		; [ZC-Audit] none left to free twice
		iFontTree	= 0
		If iFontChartSel And IsFont(iFontChartSel) : FreeFont(iFontChartSel) : EndIf	; [ZC-FlowSelText]
		If iFadeImg And IsImage(iFadeImg) : FreeImage(iFadeImg) : EndIf					; [ZC-FlowXFade]
		iFadeImg = 0																	; [ZC-FlowXFade]
		iFontChartSel = 0
		If iFontChartBold And IsFont(iFontChartBold) : FreeFont(iFontChartBold) : EndIf	; [ZC-FlowTronArc]
		iFontChartBold = 0
		iWin		= -1
		iMenuCalls	= 0
		bMapMode	= #False			; [ZC-FlowMap]
		bMapBuilt	= #False
		bMapViewSet	= #False
		iMapBoxes	= 0
		iMapEdges	= 0
		iMapFiles	= 0
		ClearMap(mMapEdge())
		ClearMap(mMapFileEdge())
		ReDim aMapBox.stMapBox(0)
		ReDim aMapFile.stMapBox(0)
		ReDim aMapEdge.stMapEdge(0)
		ReDim aMapBoxOf.i(0)
		iRoot		= -1
		iCurProc	= -1
		iNodeCount	= 0
		ResetData()
		ClearList(liHist())
		ClearList(liWhole())
		ClearList(liSetFiles())
		ClearList(liSetOpen())					; [ZC-FlowTree]
		ClearMap(mSpliced())
		ReDim aNodes.stNode(255)
		ReDim aStmts.stStmt(0)
	EndProcedure

	Procedure.b bIsOpen()	; [ZC-RetType] was .i IsOpen()
		ProcedureReturn Bool(iWin >= 0 And IsWindow(iWin))
	EndProcedure

	; [ZC-FlowFont] the font to use for the chart, legend, map (iSize) and procedure list (iSize - 1)
	Procedure SetFont(sName.s, iSize.i)
		If sName <> ""	: sFontName = sName	: EndIf
		If iSize >= 6	: iFontSize = iSize	: EndIf
	EndProcedure

	; [ZC-FlowSelColor] the colour of the selected / traced shape's frame and text (RGB), used from the next SetPalette()
	Procedure SetSelColor(iColor.i)
		iSelColor = iColor
		SetPalette()			; straight away when the window is already open
	EndProcedure

	; [ZC-FlowTreeFit] #True when every character of the font is as wide ("i" as wide as "W")
	Procedure.b bFixedWidth(iFont.i)	; [ZC-RetType] .b - a yes/no answer, to match the b prefix (was .i)
		Protected iImg.i = CreateImage(#PB_Any, 1, 1), bFixed.b	; [ZC-Audit] bFixed .b to match the b prefix (was .i)

		If iImg

			If IsFont(iFont) And StartDrawing(ImageOutput(iImg))		; [ZC-Audit] no font (it failed to load) = no FontID(); the image is still freed below
				DrawingFont(FontID(iFont))
				bFixed = Bool(TextWidth("iiii") = TextWidth("WWWW"))
				StopDrawing()
			EndIf

			FreeImage(iImg)
		EndIf

		ProcedureReturn bFixed
	EndProcedure

	Procedure.i iCreateWindow(iParentWin.i)
		Protected iX.i, iY.i, iW.i, iH.i

		qFlowOpened = ElapsedMilliseconds()		; [ZC-FlowOpen]
		; [ZC-DlgLang] changed - the texts in the IDE's language when E-PBIde has set gpCatchXML (was CatchXML() only)
		If gpCatchXML
			iXml = gpCatchXML(#PB_Any, ?FlowXmlStart, ?FlowXmlEnd - ?FlowXmlStart)
		Else
			iXml = CatchXML(#PB_Any, ?FlowXmlStart, ?FlowXmlEnd - ?FlowXmlStart)
		EndIf

		If iXml = 0
			ProcedureReturn #False
		ElseIf XMLStatus(iXml) <> #PB_XML_Success
			MessageRequester("Flow Chart", "ZC_FlowChart.xml error: " + XMLError(iXml), #PB_MessageRequester_Error)
			FreeXML(iXml)
			ProcedureReturn #False
		EndIf

		If iWinW > 0											; same place as last time
			iX = iWinX : iY = iWinY : iW = iWinW : iH = iWinH
		Else													; 85% of the IDE window, centred on it
			iW = WindowWidth(iParentWin)  * 0.85
			iH = WindowHeight(iParentWin) * 0.85
			iX = WindowX(iParentWin) + (WindowWidth(iParentWin)  - iW) / 2
			iY = WindowY(iParentWin) + (WindowHeight(iParentWin) - iH) / 2
		EndIf

		iDlg = CreateDialog(#PB_Any)

		If iDlg = 0
			FreeXML(iXml)
			ProcedureReturn #False
		EndIf

		If OpenXMLDialog(iDlg, iXml, "flowchart", iX, iY, iW, iH, WindowID(iParentWin)) = 0
			MessageRequester("Flow Chart", "Dialog error: " + DialogError(iDlg), #PB_MessageRequester_Error)
			FreeDialog(iDlg)
			FreeXML(iXml)
			ProcedureReturn #False
		EndIf

		iWin		= DialogWindow(iDlg)
		SetWindowTitle(iWin, "Flow Chart  v" + #Version$ + sTitleTail)	; [ZC-VerTitle] until a file is shown
		iBtnOpen	= DialogGadget(iDlg, "BtnOpen")
		iBtnRefresh	= DialogGadget(iDlg, "BtnRefresh")
		iBtnBack	= DialogGadget(iDlg, "BtnBack")
		iBtnFit		= DialogGadget(iDlg, "BtnFit")
		iBtnZoom100	= DialogGadget(iDlg, "BtnZoom100")
		iBtnTop		= DialogGadget(iDlg, "BtnTop")
		iBtnMap		= DialogGadget(iDlg, "BtnMap")	; [ZC-FlowMap]
		iBtnLegend	= DialogGadget(iDlg, "BtnLegend")	; [ZC-FlowLegend]
		iBtnFollow	= DialogGadget(iDlg, "BtnFollow")	; [ZC-FlowFollowMode]
		SetGadgetState(iBtnFollow, bFollow)
		giBtnPresent	= DialogGadget(iDlg, "BtnPresent")	; [ZC-FlowWeb]
		giBtnWeb		= DialogGadget(iDlg, "BtnWeb")		; [ZC-FlowWebView]

		If gsFlowPrefs <> "" And OpenPreferences(gsFlowPrefs)	; [ZC-FlowTrace] the Web button as it was left
			gbWorkWeb = Bool(ReadPreferenceInteger("WebView", gbWorkWeb))
			ClosePreferences()
		EndIf

		SetGadgetState(giBtnWeb, gbWorkWeb)
		gsWorkTrace		= ""		; [ZC-FlowTrace]
		gbWorkReady		= #False
		giWorkWeb		= 0
		gbWorkShown		= #False
		gsWorkLast		= ""
		iTxtFile	= DialogGadget(iDlg, "TxtFile")
		iSplit		= DialogGadget(iDlg, "Split")
		iTreeProcs	= DialogGadget(iDlg, "TreeProcs")
		iChartPane	= DialogGadget(iDlg, "ChartPane")
		iCanvasHost	= DialogGadget(iDlg, "CanvasHost")
		iScrollV	= DialogGadget(iDlg, "ScrollV")
		iScrollH	= DialogGadget(iDlg, "ScrollH")
		iTxtStatus	= DialogGadget(iDlg, "TxtStatus")

		iFontChart	= LoadFont(#PB_Any, sFontName, iFontSize)		; [ZC-FlowFont] was "Consolas", 10
		If iFontChart = 0 : iFontChart = LoadFont(#PB_Any, "Courier New", 10) : EndIf
		iFontChartSel	= LoadFont(#PB_Any, sFontName, iFontSize, #PB_Font_Bold | #PB_Font_Italic)	; [ZC-FlowSelText]
		iFontChartBold	= LoadFont(#PB_Any, sFontName, iFontSize, #PB_Font_Bold)						; [ZC-FlowTronArc]
		If iFontChartBold = 0 : iFontChartBold = LoadFont(#PB_Any, "Courier New", 10, #PB_Font_Bold) : EndIf
		If iFontChartSel = 0 : iFontChartSel = LoadFont(#PB_Any, "Courier New", 10, #PB_Font_Bold | #PB_Font_Italic) : EndIf
		iFontTree	= LoadFont(#PB_Any, sFontName, iFontSize - 1)	; [ZC-FlowFont] was "Consolas", 9
		If iFontTree = 0 : iFontTree = LoadFont(#PB_Any, "Courier New", 9) : EndIf

		If bFixedWidth(iFontTree) = #False		; [ZC-FlowTreeFit] the line numbers only line up in a fixed-width font
			If IsFont(iFontTree) : FreeFont(iFontTree) : EndIf	; [ZC-Audit] checked first
			iFontTree = LoadFont(#PB_Any, "Consolas", iFontSize - 1)
			If iFontTree = 0 : iFontTree = LoadFont(#PB_Any, "Courier New", iFontSize - 1) : EndIf
		EndIf
		SetGadgetFont(iTreeProcs, FontID(iFontTree))
		DisableGadget(iBtnBack, #True)
		GadgetToolTip(iBtnMap, "The whole project as a map of files, procedures and calls")	; [ZC-FlowMap]
		GadgetToolTip(iBtnRefresh, "Chart the code again after you have changed it (F5)")
		GadgetToolTip(iBtnLegend, "Show / hide the key to the shapes and colours (F1)")	; [ZC-FlowLegend]
		GadgetToolTip(giBtnWeb, "Down: the chart drawn by a WebView in this window - smooth zoom, sharp at any size, the debugger's trace shown in it (the map still uses the canvas) - remembered")	; [ZC-FlowWebView]  [ZC-FlowTrace] + the trace, remembered
		GadgetToolTip(giBtnPresent, "The chart full screen in a WebView: glowing, animated, Tour, Save SVG / 4K PNG (F11)")	; [ZC-FlowWeb]
		GadgetToolTip(iBtnFollow, "Down: the view slides with the flow.  Up: the chart keeps still and only the trace moves (F key)")	; [ZC-FlowFollowMode]

		; the canvas is made once at desktop size and never resized - resizing a
		; canvas paints a white strip while the splitter is dragged
		fDpi	= DesktopScaledX(100) / 100.0				; [ZC-FlowDpi] 1.25 at 125% display scaling
		If fDpi <= 0 : fDpi = 1.0 : EndIf
		fZoom	= fDpi
		SetPalette()
		SetGadgetColor(iCanvasHost, #PB_Gadget_BackColor, RGB(Red(iColBg), Green(iColBg), Blue(iColBg)))
		ExamineDesktops()
		OpenGadgetList(iCanvasHost)
		iCanvas = CanvasGadget(#PB_Any, 0, 0, DesktopUnscaledX(DesktopWidth(0)), DesktopUnscaledY(DesktopHeight(0)), #PB_Canvas_Keyboard)
		CloseGadgetList()

		EnableGadgetDrop(iCanvas,		#PB_Drop_Files, #PB_Drag_Copy)
		EnableGadgetDrop(iTreeProcs,	#PB_Drop_Files, #PB_Drag_Copy)
		AddKeyboardShortcut(iWin, #PB_Shortcut_Escape, #MenuEscape)
		AddKeyboardShortcut(iWin, #PB_Shortcut_F5, #MenuRefresh)
		AddKeyboardShortcut(iWin, #PB_Shortcut_F1, #MenuLegend)	; [ZC-FlowLegend]
		AddKeyboardShortcut(iWin, #PB_Shortcut_F2, #MenuPulse)	; [ZC-FlowPulse]
		AddKeyboardShortcut(iWin, #PB_Shortcut_F11, #MenuPresent)	; [ZC-FlowWeb]
		AddKeyboardShortcut(iWin, #PB_Shortcut_F, #MenuFollow)	; [ZC-FlowFollowMode] [ZC-FlowAutoOpen2] the F key (was F3: Find Next in the editor)
		AddWindowTimer(iWin, #TimerSize, 15)
		BindEvent(#PB_Event_Timer, @OnTimer(), iWin)
		BindGadgetEvent(iScrollV, @OnScroll())
		BindGadgetEvent(iScrollH, @OnScroll())
		BindEvent(#ZC_Event_FlowPres, @PresOnEvent(), iWin)	; [ZC-FlowWebView] the work view's clicks (show / go into / save)
		FitListPane()
		UpdateCanvasSize()
		ProcedureReturn #True
	EndProcedure

	; called by the IDE (Tools > Flow Chart): sMain = main file ("" if none),
	; liFiles() = other files to chart (project files), sCursorFile + iCursorLine
	; = where the editor cursor is, so that procedure is shown first
	; [ZC-FlowTronFix] the chart's own path for a file the debugger names: the same path, or a full path that
	; ends with a relative name the debugger gave ("MyProg.pb", "Include\x.pbi"). "" = not in the chart.
	Procedure.s sChartFile(sFile.s)
		Protected sWant.s = LCase(ReplaceString(sFile, "/", "\"))
		Protected sHave.s

		ForEach liProcs()
			sHave = LCase(ReplaceString(liProcs()\sFile, "/", "\"))

			If sHave = sWant
				ProcedureReturn liProcs()\sFile
			EndIf

		Next

		ForEach liProcs()
			sHave = LCase(ReplaceString(liProcs()\sFile, "/", "\"))

			If Len(sHave) > Len(sWant) And Right(sHave, Len(sWant)) = sWant And Mid(sHave, Len(sHave) - Len(sWant), 1) = "\"
				ProcedureReturn liProcs()\sFile
			EndIf

		Next

		ProcedureReturn ""
	EndProcedure

	; [ZC-FlowTron] the debugger stopped at sFile / iLine: show the chart of the procedure holding that line
	; (or of the file's main code) and pick out the line's shape, centred. Doesn't take the focus.
	; [ZC-FlowTronReset] a debug run started or ended: no travelled path, no step progress
	Procedure TraceReset()
		iTronPrev		= -1
		iTronCur		= -1
		iTrailCount		= 0			; [ZC-FlowTrail]
		iTronLine		= 0
		iTronOutcome	= 0			; [ZC-FlowTronBranch]
		bTronPending	= #False

		If bIsOpen()
			RequestRedraw()
		EndIf

	EndProcedure

	Procedure TraceLine(sFile.s, iLine.i)
		Protected iIdx.i = -1
		Protected sKey.s

		If bIsOpen() = #False Or sFile = "" Or iLine < 1
			ProcedureReturn
		EndIf

		qTraceLast = ElapsedMilliseconds()				; [ZC-FlowFollow]
		sKey = LCase(sChartFile(sFile))					; [ZC-FlowTronFix] was LCase(sFile)

		If sKey = ""									; [ZC-FlowTronFix] a file the chart hasn't read: say so
			SetGadgetText(iTxtStatus, "Trace: line " + Str(iLine) + " of " + GetFilePart(sFile) + " - that file is not in this chart (Reload?)")
			ProcedureReturn
		EndIf

		ForEach liProcs()

			If LCase(liProcs()\sFile) = sKey And liProcs()\sHeader <> "Start" And iLine >= liProcs()\iLine And iLine <= liProcs()\iEndLine
				iIdx = ListIndex(liProcs())
				Break
			EndIf

		Next

		; [ZC-FlowTronMain] not in a procedure: the file's "(main code)" entry (was mFileMain(), which is
		; the file's first entry - its first procedure when the main code is at the end of the file)
		If iIdx < 0

			ForEach liProcs()

				If LCase(liProcs()\sFile) = sKey And liProcs()\sHeader = "Start"
					iIdx = ListIndex(liProcs())
					Break
				EndIf

			Next

		EndIf

		If iIdx < 0											; a file the chart doesn't know
			SetGadgetText(iTxtStatus, "Trace: line " + Str(iLine) + " of " + GetFilePart(sFile) + " - no chart for that line")	; [ZC-FlowTronFix]
			ProcedureReturn
		EndIf

		If bMapMode											; on the map: back to the flow chart
			SetMapMode(#False)
		EndIf

		If iIdx <> iCurProc
			bKeepZoom = #True			; [ZC-FlowTronZoom] keep the zoom you set
			GoToProc(iIdx, #False)
			bKeepZoom = #False
		EndIf

		iPendingLine	= iLine								; picked out (and centred) at the next drawing
		sPendingFile	= sKey								; [ZC-FlowTronFix] the chart's own path (was sFile)
		bTronPending	= #True								; [ZC-FlowTronPath] remember the way from the last shape
		iTronLine		= iLine								; [ZC-FlowStepsNow] for "2/4" in a statement box's circle
		RequestRedraw()
	EndProcedure

	; [ZC-FlowFollow] 2026-11-03 added - another tab was shown in the IDE editor: show the chart of its
	; procedure at the cursor (or its main code). Nothing changes when that chart is already shown, while
	; a trace is stepping (the trace leads), or on the map. A file the chart has not read: a note to Reload.
	Procedure FollowFile(sFile.s, iLine.i)
		Protected iIdx.i = -1, sKey.s

		If bIsOpen() = #False Or bMapMode Or sFile = "" Or ElapsedMilliseconds() - qTraceLast < 1500
			ProcedureReturn
		EndIf

		sKey = LCase(sChartFile(sFile))

		If sKey = ""
			SetGadgetText(iTxtStatus, GetFilePart(sFile) + " is not in this chart - F5 (Refresh) to add it")
			ProcedureReturn
		EndIf

		ForEach liProcs()		; the procedure holding the cursor line

			If LCase(liProcs()\sFile) = sKey And liProcs()\sHeader <> "Start" And liProcs()\sHeader <> "Whole" And iLine >= liProcs()\iLine And iLine <= liProcs()\iEndLine
				iIdx = ListIndex(liProcs())
				Break
			EndIf

		Next

		If iIdx < 0				; else the file's main code

			ForEach liProcs()

				If LCase(liProcs()\sFile) = sKey And liProcs()\sHeader = "Start"
					iIdx = ListIndex(liProcs())
					Break
				EndIf

			Next

		EndIf

		If iIdx < 0 Or iIdx = iCurProc
			ProcedureReturn
		EndIf

		GoToProc(iIdx, #True)		; Back returns to the chart shown before
		iPendingLine	= iLine		; the cursor line's shape picked out at the next drawing
		sPendingFile	= sKey
		RequestRedraw()
	EndProcedure

	; [ZC-FlowWord] 2026-11-13 added - show the chart of the procedure with this name (e.g. the word at the
	; editor's cursor, when it is on a call). "Name", "Module::Name" or "Name(" all do. #True = found and shown.
	Procedure.b bShowProc(sName.s)
		Protected sKey.s = UCase(Trim(StringField(Trim(sName), 1, "("))), iIdx.i

		If bIsOpen() = #False Or sKey = "" Or FindMapElement(mProcIdx(), sKey) = 0
			ProcedureReturn #False
		EndIf

		iIdx = mProcIdx()							; kept before SetMapMode(), which may move the map's current element

		If bMapMode
			SetMapMode(#False)						; off the map, onto the chart
		EndIf

		GoToProc(iIdx, #True)
		ProcedureReturn #True
	EndProcedure

	; [ZC-FlowFree] 2026-11-13 added - for a program that is ending (the standalone Flow Chart tool): closes
	; the window if it is open and frees every list, map and array of the module. The module can't be used
	; again after this. The IDE never calls it: it keeps the module for the next time the chart opens.
	Procedure FreeAll()

		If bIsOpen()
			Close()
		EndIf

		FreeList(liProcs())		: FreeList(liHist())		: FreeList(liWhole())
		FreeList(liSetFiles())	: FreeList(liSetOpen())		: FreeList(liFileTree())
		FreeMap(mLoaded())		: FreeMap(mProcIdx())		: FreeMap(mFileWhole())		: FreeMap(mFileMain())
		FreeMap(mSpliced())		: FreeMap(mMapEdge())		: FreeMap(mMapFileEdge())
		FreeArray(aStmts())		: FreeArray(aNodes())		: FreeArray(aTreeProc())	: FreeArray(aProcTree())
		FreeArray(aMenuProc())	: FreeArray(aMapBox())		: FreeArray(aMapFile())		: FreeArray(aMapEdge())
		FreeArray(aMapBoxOf())	: FreeArray(aTrail())
		PresentClose()												; [ZC-FlowWeb]
		FreeList(gll_PresEdge())	: FreeList(gll_PresNode())		; [ZC-FlowWeb]
	EndProcedure

	Procedure Show(sMain.s, List liFiles.s(), List liOpen.s(), sRoot.s, sCursorFile.s, iCursorLine.i, iParentWin.i, *GetText, *Jump)	; [ZC-FlowTree] + liOpen(), sRoot
		pGetText	= *GetText
		pJump		= *Jump

		If bIsOpen() = #False
			If iCreateWindow(iParentWin) = #False : ProcedureReturn : EndIf
		EndIf

		If bMapMode : SetMapMode(#False) : EndIf		; [ZC-FlowVar] show the flow chart, not the map
		bSetMode	= #True
		sSetMain	= sMain
		sSetCursor	= sCursorFile
		iSetLine	= iCursorLine
		ClearList(liSetFiles())

		ForEach liFiles()
			If LCase(liFiles()) <> LCase(sMain)
				AddElement(liSetFiles())
				liSetFiles() = liFiles()
			EndIf
		Next

		sRootName = sRoot								; [ZC-FlowTree]
		ClearList(liSetOpen())

		ForEach liOpen()
			If LCase(liOpen()) <> LCase(sMain)
				AddElement(liSetOpen())
				liSetOpen() = liOpen()
			EndIf
		Next

		ReloadSet(#False)
		iPendingLine	= iCursorLine					; [ZC-FlowVar] pick out the cursor line's shape
		sPendingFile	= sCursorFile
		SetActiveWindow(iWin)
		SetActiveGadget(iCanvas)
	EndProcedure

	; every event of the flow chart window comes here (from the IDE's event loop)
	Procedure Events(iEvent.i)
		Protected iGad.i, iItem.i, sPath.s

		If bIsOpen() = #False : ProcedureReturn : EndIf

		Select iEvent

			Case #PB_Event_CloseWindow
				Close()

			Case #PB_Event_Menu
				iItem = EventMenu()

				If iItem = #MenuEscape
					Close()
				ElseIf iItem = #MenuRefresh
					Refresh()
				ElseIf iItem = #MenuLegend And gbWorkShown	; [ZC-FlowWebView] the work view: its own key
					WebViewExecuteScript(giWorkWeb, "toggleKey()")
				ElseIf iItem = #MenuLegend					; [ZC-FlowLegend]
					bLegend = Bool(bLegend = #False)
					Redraw()
				ElseIf iItem = #MenuPresent					; [ZC-FlowWeb] F11
					PresentOpen()
				ElseIf iItem = #MenuBack					; [ZC-FlowWebView] Backspace in the work view = the Back button
					SetMapMode(#False)
					GoBack()
				ElseIf iItem = #MenuFollow					; [ZC-FlowFollowMode] the F key = the Follow button
					bFollow = Bool(bFollow = #False)
					SetGadgetState(iBtnFollow, bFollow)
					bFollowGlide = #False
				ElseIf iItem = #MenuPulse					; [ZC-FlowPulse] [ZC-FlowGlide] all the animations
					bPulse = Bool(bPulse = #False)

					If bPulse = #False And bGlide		; [ZC-FlowGlide] switched off mid-slide: straight to the end
						bGlide	= #False
						fPanX	= fGlideToX
						fPanY	= fGlideToY
					EndIf

					Redraw()
				ElseIf iItem >= #MenuBase And iItem - #MenuBase <= ArraySize(aMenuProc())
					GoToProc(aMenuProc(iItem - #MenuBase), #True)
				EndIf

			Case #PB_Event_Gadget
				iGad = EventGadget()

				If iGad = iBtnOpen
					sPath = OpenFileRequester("Open PureBasic source or project", sFilePath, "PureBasic source / project (*.pb;*.pbi;*.pbp)|*.pb;*.pbi;*.pbp|All files (*.*)|*.*", 0)
					OpenSource(sPath)
				ElseIf iGad = iBtnRefresh
					Refresh()
				ElseIf iGad = iBtnBack
					SetMapMode(#False)						; [ZC-FlowMap]
					GoBack()
				ElseIf iGad = iBtnFollow					; [ZC-FlowFollowMode] Follow / Still
					bFollow			= GetGadgetState(iBtnFollow)
					bFollowGlide	= #False
					SetActiveGadget(iCanvas)
				ElseIf iGad = giBtnPresent					; [ZC-FlowWeb] the Presentation view
					PresentOpen()
				ElseIf iGad = giBtnWeb						; [ZC-FlowWebView] the WebView view on / off
					gbWorkWeb = GetGadgetState(giBtnWeb)
					WorkShow(gbWorkWeb)
					WorkPrefsSave()							; [ZC-FlowTrace] remembered
				ElseIf iGad = iBtnLegend And gbWorkShown	; [ZC-FlowWebView] the work view: its own key
					WebViewExecuteScript(giWorkWeb, "toggleKey()")
				ElseIf iGad = iBtnLegend					; [ZC-FlowLegend] show / hide the legend
					bLegend = Bool(bLegend = #False)
					Redraw()
				ElseIf iGad = iBtnMap						; [ZC-FlowMap] flow chart <-> map
					SetMapMode(Bool(bMapMode = #False))
				ElseIf iGad = iBtnFit And gbWorkShown		; [ZC-FlowWebView] Fit / 100% / Top in the work view
					WebViewExecuteScript(giWorkWeb, "fitAll()")
				ElseIf iGad = iBtnZoom100 And gbWorkShown
					WebViewExecuteScript(giWorkWeb, "oneToOne()")
				ElseIf iGad = iBtnTop And gbWorkShown
					WebViewExecuteScript(giWorkWeb, "fitWidth()")
				ElseIf iGad = iBtnFit
					FitView()
				ElseIf iGad = iBtnZoom100
					fZoom = fDpi							; [ZC-FlowDpi] was 1.0 - 100% of the display scaling
					ViewTop()
				ElseIf iGad = iBtnTop
					ViewTop()
				ElseIf iGad = iTreeProcs
					iItem = GetGadgetState(iTreeProcs)

					If EventType() = #PB_EventType_Change And iItem >= 0 And iItem <= ArraySize(aTreeProc())
						If bMapMode And aTreeProc(iItem) >= 0						; [ZC-FlowMap] on the map: find it there
						MapFocus(aTreeProc(iItem))
					ElseIf aTreeProc(iItem) >= 0 And aTreeProc(iItem) <> iCurProc
						GoToProc(aTreeProc(iItem), #True)
					EndIf
					EndIf

				ElseIf iGad = iCanvas
					CanvasEvent()
				ElseIf iGad = iSplit
					RequestRedraw()
				EndIf

			Case #PB_Event_GadgetDrop
				OpenSource(StringField(EventDropFiles(), 1, #LF$))

		EndSelect

	EndProcedure

	DataSection
		FlowXmlStart:
		IncludeBinary #PB_Compiler_FilePath + "ZC_FlowChart.xml"
		FlowXmlEnd:
		PresHtmlStart:												; [ZC-FlowWeb] the Presentation page
		IncludeBinary #PB_Compiler_FilePath + "ZC_FlowPresent.html"
		PresHtmlEnd:
	EndDataSection

EndModule

DisableExplicit	; the module has an EnableExplicit inside (the IDE code does not use it)

; [ZC-Tools] the IDE side below is left out of the standalone Flow Chart tool (ZC_Tools\ZC_FlowChartTool.pb defines
; #ZC_Tool before including this file and has its own small IDE side); the IDE never defines #ZC_Tool
CompilerIf Defined(ZC_Tool, #PB_Constant) = #False	; [ZC-Tools]

; --------------------------------------------------------------------------------------------
; [ZC-FlowChart] IDE side
; --------------------------------------------------------------------------------------------

Global *ZC_FlowUntitled.SourceFile	; [ZC-FlowChart] the never-saved source charted as ZCFlow::#Untitled$

ZCFlow::sTitleTail = #ZC_BuildKind$	; [ZC-VerTitle] "  [DEBUG]" in a debug build of E-PBIde, else ""

; [ZC-FlowChart] the open source tab for a file name (0 if it is not open)
Procedure.i iZC_FlowSourceOf(sFile.s)	; [ZC-RetType] .i stated, to match the i prefix
	Protected *Found.SourceFile, *Keep.SourceFile = @FileList()

	If sFile = ZCFlow::#Untitled$

		ForEach FileList()
			If @FileList() = *ZC_FlowUntitled
				*Found = *ZC_FlowUntitled
				Break
			EndIf
		Next

	Else

		ForEach FileList()
			If @FileList() <> *ProjectInfo And FileList()\IsCode And FileList()\FileName$ <> ""
				If sZC_FileKey(FileList()\FileName$) = sZC_FileKey(sFile)
					*Found = @FileList()
					Break
				EndIf
			EndIf
		Next

	EndIf

	If *Keep
		ChangeCurrentElement(FileList(), *Keep)		; leave FileList() as it was (important, as in the original)
	EndIf

	ProcedureReturn *Found
EndProcedure

; [ZC-FlowChart] the editor text of a file, if it is open (so unsaved changes are charted)
Procedure.i iZC_FlowGetText(sFile.s, *Out.String)
	Protected *Src.SourceFile, iLength.i, *Buffer

	*Src = iZC_FlowSourceOf(sFile)
	If *Src = 0 : ProcedureReturn #False : EndIf

	iLength	= ScintillaSendMessage(*Src\EditorGadget, #SCI_GETLENGTH, 0, 0)
	*Buffer	= AllocateMemory(iLength + 1)
	If *Buffer = 0 : ProcedureReturn #False : EndIf
	ScintillaSendMessage(*Src\EditorGadget, #SCI_GETTEXT, iLength + 1, *Buffer)

	If *Src\Parser\Encoding = 0
		*Out\s = PeekS(*Buffer, iLength, #PB_Ascii)
	Else
		*Out\s = PeekS(*Buffer, iLength, #PB_UTF8 | #PB_ByteLength)
	EndIf

	FreeMemory(*Buffer)
	ProcedureReturn #True
EndProcedure

; [ZC-FlowChart] show a file + line in the editor (opens the file if needed)
; [ZC-FlowTron] the debugger (IDE or standalone) stopped at this line: follow it in an open Flow Chart
Global bZCFlowAutoDone.b		; [ZC-FlowAutoOpen2] the Flow Chart was opened (or found open) for this run already

Procedure ZC_FlowTronLine(sFile.s, iLine.i)	; [ZC-FlowTronReset] sFile = "": a debug run started / ended
	Protected iWasActive.i					; [ZC-FlowAutoOpen2]

	If sFile = ""
		ZCFlow::TraceReset()
		bZCFlowAutoDone = #False			; [ZC-FlowAutoOpen2] a new run (or the end of one)
		ProcedureReturn
	EndIf

	; [ZC-FlowAutoOpen2] added - "Open Windows on debugger start > Flow Chart": open it at the first line the
	; debugger stops on (the run's start was too early for it). Once per run, so closing it during the run
	; keeps it closed.
	If iZCAutoOpenFlowChart And bZCFlowAutoDone = #False
		bZCFlowAutoDone = #True

		If ZCFlow::bIsOpen() = #False
			iWasActive = GetActiveWindow()
			ZC_FlowChartOpen(sFile, iLine)

			If iWasActive >= 0 And IsWindow(iWasActive)
				SetActiveWindow(iWasActive)
			EndIf

		EndIf

	EndIf

	If ZCFlow::bIsOpen()
		ZCFlow::TraceLine(sFile, iLine)
	EndIf

EndProcedure

; [ZC-FlowFollow] 2026-11-03 added - called by ChangeActiveSourcecode(): an open Flow Chart shows the
; chart of the new tab (not while debugging: the trace leads then, and not for a never-saved source)
Procedure ZC_FlowFollowEditor()

	If ZCFlow::bIsOpen() = #False Or *ActiveSource = 0 Or *ActiveSource = *ProjectInfo
		ProcedureReturn
	EndIf

	If *ActiveSource\IsCode = #False Or *ActiveSource\FileName$ = "" Or SendEditorMessage(#SCI_GETREADONLY, 0, 0)
		ProcedureReturn
	EndIf

	UpdateCursorPosition()
	ZCFlow::FollowFile(*ActiveSource\FileName$, *ActiveSource\CurrentLine)

EndProcedure

; [ZC-FlowAutoOpen] 2026-11-03 added - a debug run started (IDE debugger or the standalone one): open the
; Flow Chart if Preferences > Debugger > "Open Windows on debugger start" > Flow Chart is ticked and it
; isn't open yet. The window that had the keyboard keeps it.
Procedure ZC_FlowChartAutoOpen()
	Protected iWasActive.i

	If iZCAutoOpenFlowChart = 0 Or ZCFlow::bIsOpen()
		ProcedureReturn
	EndIf

	iWasActive = GetActiveWindow()
	ZC_FlowChartOpen()

	If iWasActive >= 0 And IsWindow(iWasActive)
		SetActiveWindow(iWasActive)
	EndIf

EndProcedure

Procedure ZC_FlowJump(sFile.s, iLine.i)
	Protected *Src.SourceFile = iZC_FlowSourceOf(sFile)

	If *Src
		ChangeCurrentElement(FileList(), *Src)
		ChangeActiveSourcecode()
	ElseIf sFile = ZCFlow::#Untitled$ Or LoadSourceFile(sFile) = 0
		ProcedureReturn
	EndIf

	ChangeActiveLine(iLine, -5)
	SendEditorMessage(#SCI_ENSUREVISIBLE, iLine - 1)	; unfold it if it was folded
	SetActiveWindow(#WINDOW_Main)
EndProcedure

; [ZC-FlowChart] Tools > Flow Chart
Procedure ZC_FlowChartOpen(sAtFile.s = "", iAtLine.i = 0)	; [ZC-FlowVar] + sAtFile, iAtLine: open at that line instead of the cursor
	Protected NewList sFiles.s(), NewList sOpen.s()		; [ZC-FlowTree] + sOpen()
	Protected NewMap mInProject.i()						; [ZC-FlowTree]
	Protected sMain.s, sCursorFile.s, iCursorLine.i, qStart.q, sRoot.s, *Keep.SourceFile

	*ZC_FlowUntitled = 0

	If *ActiveSource <> *ProjectInfo And *ActiveSource\IsCode
		UpdateCursorPosition()
		iCursorLine = *ActiveSource\CurrentLine
		sCursorFile = *ActiveSource\FileName$

		If sCursorFile = ""
			sCursorFile			= ZCFlow::#Untitled$
			*ZC_FlowUntitled	= *ActiveSource
		EndIf

	EndIf

	If sAtFile <> ""									; [ZC-FlowVar] a place was asked for (Ctrl+Shift+J)
		sCursorFile	= sAtFile
		iCursorLine	= iAtLine
	EndIf

	If IsProject

		If *DefaultTarget								; the project's main (input) file
			sMain = *DefaultTarget\FileName$

			If sMain = "" And *DefaultTarget\MainFile$ <> ""
				sMain = *DefaultTarget\MainFile$
				If Mid(sMain, 2, 1) <> ":" And Left(sMain, 1) <> "\" And Left(sMain, 1) <> "/" : sMain = GetPathPart(ProjectFile$) + sMain : EndIf
			EndIf

		EndIf

		ForEach ProjectFiles()
			mInProject(sZC_FileKey(ProjectFiles()\FileName$)) = 1	; [ZC-FlowTree]

			Select LCase(GetExtensionPart(ProjectFiles()\FileName$))
				Case "pb", "pbi"
					AddElement(sFiles())
					sFiles() = ProjectFiles()\FileName$
			EndSelect
		Next

		sRoot = "Project: " + GetFilePart(ProjectFile$, #PB_FileSystem_NoExtension)	; [ZC-FlowTree]

		If sMain = "" And sCursorFile <> "" : sMain = sCursorFile : EndIf

	ElseIf sCursorFile <> ""
		sMain = sCursorFile
	EndIf

	; [ZC-FlowTree] the other source tabs that are not in the project
	If sRoot = "" : sRoot = "Files" : EndIf
	If sMain <> "" : mInProject(sZC_FileKey(sMain)) = 1 : EndIf
	*Keep = @FileList()

	ForEach FileList()

		If @FileList() <> *ProjectInfo And FileList()\IsCode And FileList()\FileName$ <> ""

			If FindMapElement(mInProject(), sZC_FileKey(FileList()\FileName$)) = 0
				AddElement(sOpen())
				sOpen() = FileList()\FileName$
			EndIf

		EndIf

	Next

	If *Keep : ChangeCurrentElement(FileList(), *Keep) : EndIf		; leave FileList() as it was

	If sMain = "" And ListSize(sFiles()) = 0 And ListSize(sOpen()) = 0	; [ZC-FlowTree] + sOpen()
		MessageRequester("Flow Chart", Language("MenuItem", "FlowChartNothing"), #PB_MessageRequester_Info)
	Else
		qStart = ElapsedMilliseconds()
		ZCFlow::SetFont(sZC_FlowFontName(), iZC_FlowFontSize())	; [ZC-FlowFont] the font chosen in Preferences
		ZCFlow::SetVarPick(@ZC_VarPickFromText())	; [ZC-VarPick] a clicked shape picks its variable in the Variable Viewer panel
		ZCFlow::SetPrefsFile(sZC_SettingsPath() + "ZC_FlowChart.prefs")	; [ZC-FlowTrace] the Web button kept there	; [ZC-Portable] beside the preferences (was PureBasicConfigPath())
		ZCFlow::SetSelColor(RGB(9, 83, 2))	; [ZC-FlowSelColor] [ZC-FlowSelDark] Zeb's dark green $095302 (was the Tools panel's front colour)
		ZCFlow::Show(sMain, sFiles(), sOpen(), sRoot, sCursorFile, iCursorLine, #WINDOW_Main, @iZC_FlowGetText(), @ZC_FlowJump())	; [ZC-FlowTree] + sOpen(), sRoot
		CompilerIf Defined(ZC_DebugTime, #PB_Procedure)	; [ZC-FlowMerge] only in copies that have [ZC-DebugLog] (Common.pb)
			ZC_DebugTime("FlowChart", "read + chart " + Str(ListSize(sFiles()) + 1) + " file(s)", qStart)	; [ZC-DebugLog] logged only when #IsDebugMode = #True (Common.pb)
		CompilerEndIf
	EndIf

	FreeList(sFiles())
	FreeList(sOpen())		; [ZC-FlowTree]
	FreeMap(mInProject())	; [ZC-FlowTree]
EndProcedure

; [ZC-FlowChart] events of #WINDOW_FlowChart (from the IDE's event loop)
Procedure ZC_FlowChartEvents(EventID)
	ZCFlow::Events(EventID)
EndProcedure

; [ZC-FlowChart] close it at IDE shutdown
Procedure ZC_FlowChartClose()
	ZCFlow::Close()
EndProcedure

; [ZC-FlowVar] Tools > Flow Chart at Variable (Ctrl+Shift+J): when a variable is selected in the
; Variable Viewer panel and the panel has the keyboard, the flow chart of the procedure it is in
; (or its file's main code), with the shape of its line picked out; anywhere else it opens at
; the editor cursor, as Ctrl+Shift+G does
Procedure ZC_FlowChartAtVariable()
	Protected iRow.i, sFile.s, iLine.i

	If iZCVarDebugWin And IsGadget(iZCVarDebugList) And GetActiveGadget() = iZCVarDebugList
		iRow = GetGadgetState(iZCVarDebugList)

		If iRow >= 0 And SelectElement(ZCVarRows(), iRow)
			sFile	= ZCVarRows()\sFullFile
			iLine	= ZCVarRows()\iLine

			If sFile = "" And *ActiveSource And *ActiveSource <> *ProjectInfo
				sFile = *ActiveSource\FileName$			; the active source (not known = there)
			EndIf

			If iLine > 0 And sFile <> ""
				ZC_FlowChartOpen(sFile, iLine)
			Else
				ChangeStatus(Language("MenuItem", "FlowChartNoLine"), 3000)
			EndIf

			ProcedureReturn
		EndIf

	EndIf

	ZC_FlowChartOpen()
EndProcedure

CompilerEndIf	; [ZC-Tools] end of the IDE side
