; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
; [ZC-DualView] New file - not part of the official PureBasic source. Added by Zeb & Claude.
; Last updated:	2026-12-23 UK  ([ZC-DualRows] the right bar keeps the tab row limit; [ZC-DualOwn3] round 3: the right bar's tabs get their icons; Ctrl+Tab stays in the view's own files; the main bar's tab list leaves out the right view's files; [ZC-DualOwn2] round 2: the left view's tab stays lit while the right view is worked in, new files join the view worked in, option to share the files when split view starts; [ZC-DualOwn] each view can keep its own files, with its own tab bar; [ZC-DualBarWide] in split view the file tab bar can go across both views - fewer rows)  (before: 2026-11-13 UK  ([ZC-RetType] DualView_Blend() -> lDualView_Blend())  (before: 2026-10-19))
; [ZC-DualDrag2] dragging the bar between the views only moves a grey line (the IDE window is locked,
;                nothing repaints); the views are resized once when the mouse button is let go.
; [ZC-DualFix]   the clone is closed while compiling (it froze the IDE) and opened again afterwards.
; [ZC-DualClone] "Clone to other view": the same file in both views (one document, two editors,
;                each with its own scroll position and cursor). Typing in either changes both.
; [ZC-DualDrag]  drag a file tab onto the right view (or onto the right half of the editor in single
;                view) to show it there; drag the right view's tab onto the left side to swap the views.
; [ZC-DualView2] the right view has its own tab header (name, x to close), the tab bar is as wide
;                as the left view; Ctrl+C/X/V/A are put back when the other view is activated.
;
; Split view: two sources side by side in the editor area (like "Move to other view" in Notepad++).
;
;   Right-click a file tab > "Show in other view"  : that file goes into the right-hand view,
;                                                     the file you had before stays on the left.
;   Right-click it again  > "Show in other view"  : the two views swap sides.
;   Right-click a file tab > "Single view"         : back to one editor.
;
; Click into either editor to make it the active source: its tab is selected and everything
; (Find, procedure list, compile, ...) works on it. Choosing another tab puts that file into
; the left view; the right view keeps its file. Drag the bar between the views to resize them.
;
; Every source already has its own Scintilla editor (the IDE only shows the active one),
; so the split view only shows a second one and lays the two out side by side.

#DualView_DividerWidth	= 6											; width of the bar between the two views
#DualView_FocusType		= #PB_EventType_FirstCustomValue + 77		; posted when the user clicks into the other view

Global *DualLeft.SourceFile											; source in the left view
Global *DualRight.SourceFile										; source in the right view (0 = single view)
Global *DualPrevious.SourceFile										; code source that was active before the current one
Global iDualSplit.i			= 500									; position of the bar, per mille of the editor width
Global iDualShownLeft.i												; editor gadgets shown as the two views right now
Global iDualShownRight.i
Global bDualDragging.i												; the bar is being dragged
Global bDualTabDown.i												; [ZC-DualDrag] left button went down on a file tab
Global *DualDragSource.SourceFile									; [ZC-DualDrag] the file of that tab
Global bDualHeadDown.i												; [ZC-DualDrag] left button went down on the right view's tab
Global bDualDropHover.i												; [ZC-DualDrag] a dragged tab is over the right view (its tab is lit)
Global giDualDownX.i, giDualDownY.i										; [ZC-DualDragSafe] added 21/12/2026: where the button went down on a tab (screen)
Global *DualClone.SourceFile										; [ZC-DualClone] file shown in both views (0 = no clone)
Global iCloneLeft.i, iCloneRight.i									; [ZC-DualClone] its two editors: in the left / right view
Global iCloneOrig.i, iCloneExtra.i									; [ZC-DualClone] the file's own editor / the one made for the clone
Global iCloneMask.i													; [ZC-DualClone] the file's own SCI_SETMODEVENTMASK (the other editor gets 0)
Global iDualCloseX.i												; [ZC-DualView2] x where the header's close button starts (-1 = none)

Global gsZCDualOwnSig.s												; [ZC-DualOwn] what the right view's tab bar shows (rebuilt only when it changes)
Global gbZCDualHidden.b												; [ZC-DualOwn] tabs are hidden in the main tab bar right now
Global *gZCDualTabDown.SourceFile									; [ZC-DualOwn] the file whose tab in the right view's bar the button went down on

Declare DualView_EndClone()									; [ZC-DualClone] used before it is defined
Declare DualView_Single()									; [ZC-DualOwn] used before it is defined
Declare DualView_Sync()									; [ZC-DualOwn] used before it is defined

CompilerIf #CompileWindows											; [ZC-DualDrag2] the drag line, in UserInterface.pb ([ZC-SplitDrag3])
	Declare ZC_DragLineStart()
	Declare ZC_DragLineMove(iX.i, iY.i, iWidth.i, iHeight.i)
	Declare ZC_DragLineEnd()
	Declare DualView_HookDivider()
CompilerEndIf

; a source with a code editor (not the project tab, not a form)
Procedure DualView_IsCode(*Source.SourceFile)

	If *Source And *Source <> *ProjectInfo

		If *Source\IsForm = 0
			ProcedureReturn #True
		EndIf

	EndIf

	ProcedureReturn #False
EndProcedure

; both views are shown right now (one of them must be the active source)
Procedure DualView_IsOn()

	If *DualClone										; [ZC-DualClone] the same file in both views
		ProcedureReturn Bool(*ActiveSource = *DualClone)
	EndIf

	If *DualLeft And *DualRight And *DualLeft <> *DualRight

		If *ActiveSource = *DualLeft Or *ActiveSource = *DualRight
			ProcedureReturn #True
		EndIf

	EndIf

	ProcedureReturn #False
EndProcedure

; [ZC-DualOwn] added 22/12/2026 - split view with each view keeping its own files (Preferences option, not with a clone)
Procedure.b bDualView_Own()
	Protected bOwn.b = Bool(giZCDualOwn And *DualClone = 0 And DualView_IsOn())

	ProcedureReturn bOwn
EndProcedure

; [ZC-DualOwn] another code file in the same group as *Exclude (1 = the right view's group), 0 = none
Procedure DualView_OwnNext(*Exclude.SourceFile, iSide.i)
	Protected *Found.SourceFile = 0

	PushListPosition(FileList())

	ForEach FileList()

		If @FileList() <> *Exclude And FileList()\ZCSide = iSide And DualView_IsCode(@FileList())
			*Found = @FileList()
			Break
		EndIf

	Next

	PopListPosition(FileList())
	ProcedureReturn *Found
EndProcedure

; [ZC-DualOwn] every file back in the one group (single view)
Procedure DualView_OwnReset()
	PushListPosition(FileList())

	ForEach FileList()
		FileList()\ZCSide = 0
	Next

	PopListPosition(FileList())
EndProcedure

; [ZC-DualClone] the editors of the two views (with a clone: the file's two editors)
Procedure DualView_LeftGadget()

	If *DualClone
		ProcedureReturn iCloneLeft
	EndIf

	ProcedureReturn *DualLeft\EditorGadget
EndProcedure

Procedure DualView_RightGadget()

	If *DualClone
		ProcedureReturn iCloneRight
	EndIf

	ProcedureReturn *DualRight\EditorGadget
EndProcedure

; [ZC-DualClone] is the right view the one being worked in?
Procedure DualView_RightActive()

	If *DualClone
		ProcedureReturn Bool(*ActiveSource = *DualClone And *DualClone\EditorGadget = iCloneRight)
	EndIf

	ProcedureReturn Bool(*ActiveSource = *DualRight)
EndProcedure

; [ZC-DualOwn3] added 22/12/2026 - #True: *Source is in the right view's group right now (each view its own files)
Procedure.i iDualView_InRight(*Source.SourceFile)
	Protected bRight.i

	If *Source
		bRight = Bool(bDualView_Own() And *Source\ZCSide = 1 And DualView_IsCode(*Source))
	EndIf

	ProcedureReturn bRight
EndProcedure

; [ZC-DualOwn3] added 22/12/2026 - the picture of main tab bar item iIndex (the file-type icon / dot), 0 = none
Procedure.i iDualView_TabImageID(iIndex.i)
	Protected *Main.TabBarGadget = GetGadgetData(#GADGET_FilesPanel)
	Protected iID.i

	If *Main And iIndex >= 0 And iIndex < ListSize(*Main\Item())
		PushListPosition(*Main\Item())
		SelectElement(*Main\Item(), iIndex)

		If *Main\Item()\Image And IsImage(*Main\Item()\Image)
			iID = ImageID(*Main\Item()\Image)
		EndIf

		PopListPosition(*Main\Item())
	EndIf

	ProcedureReturn iID
EndProcedure

; [ZC-DualOwn2] added 22/12/2026 - the group a new / opened file joins: the right view's (1) while it is the view being
; worked in with each view its own files, else the left one (0)
Procedure.i iDualView_NewSide()
	Protected iSide.i = Bool(bDualView_Own() And DualView_RightActive())

	ProcedureReturn iSide
EndProcedure

; [ZC-DualOwn2] added 22/12/2026 - split view just started with each view its own files and "share" on: the right view's
; group gets the second half of the code files (in tab order); the two files shown stay on their own sides
Procedure DualView_OwnShare()
	Protected iCount.i, iHalf.i, iNum.i

	PushListPosition(FileList())

	ForEach FileList()

		If DualView_IsCode(@FileList())
			iCount + 1
		EndIf

	Next

	iHalf = (iCount + 1) / 2

	ForEach FileList()

		If DualView_IsCode(@FileList())
			FileList()\ZCSide = Bool(iNum >= iHalf)
			iNum + 1
		Else
			FileList()\ZCSide = 0
		EndIf

	Next

	PopListPosition(FileList())

	If *DualLeft
		*DualLeft\ZCSide = 0
	EndIf

	If *DualRight
		*DualRight\ZCSide = 1
	EndIf

EndProcedure

; this editor gadget is one of the two views and must stay visible
Procedure DualView_KeepShown(iGadget.i)

	If DualView_IsOn()

		If iGadget = DualView_LeftGadget() Or iGadget = DualView_RightGadget()		; [ZC-DualClone] was *DualLeft/*DualRight\EditorGadget
			ProcedureReturn #True
		EndIf

	EndIf

	ProcedureReturn #False
EndProcedure

; called by ChangeActiveSourcecode() just before *ActiveSource changes
Procedure DualView_BeforeActivate(*OldSource.SourceFile, *NewSource.SourceFile)

	If *NewSource And *NewSource\ZCSide = 1 And DualView_IsCode(*NewSource) = 0	; [ZC-DualOwn2] added 22/12/2026 - the project page / a form never joins the right group
		*NewSource\ZCSide = 0
	EndIf

	If DualView_IsCode(*OldSource) And *OldSource <> *NewSource
		*DualPrevious = *OldSource
	EndIf

	; [ZC-DualClone] another file chosen while one is in both views: the clone ends, that file stays on the
	;right and the new one goes left
	If *DualClone And DualView_IsCode(*NewSource) And *NewSource <> *DualClone
		*DualRight = *DualClone
		DualView_EndClone()
	EndIf

	; any other file chosen goes into the left view, the right view keeps its file

	If *DualRight And DualView_IsCode(*NewSource) And *NewSource <> *DualRight

		If giZCDualOwn And *DualClone = 0 And *NewSource\ZCSide = 1		; [ZC-DualOwn] a file of the right view's group goes there
			*DualRight = *NewSource
		Else
			*DualLeft = *NewSource
		EndIf

	EndIf

EndProcedure

; draw the bar between the views; a lighter edge on the side of the active view
Procedure DualView_DrawDivider()
	Protected lBack.l
	Protected lEdge.l
	Protected iWidth.i
	Protected iHeight.i

	If IsGadget(#GADGET_DualDivider) = 0
		ProcedureReturn
	EndIf

	lBack = RGB(212, 212, 212)
	lEdge = RGB(150, 150, 150)

	CompilerIf #CompileWindows

		If DarkMode::IsEnabled()
			lBack = DarkMode::#BackColor
			lEdge = DarkMode::#BorderColor
		Else
			lBack = GetSysColor_(#COLOR_BTNFACE)
		EndIf

	CompilerEndIf

	If StartDrawing(CanvasOutput(#GADGET_DualDivider))
		iWidth	= OutputWidth()
		iHeight	= OutputHeight()

		Box(0, 0, iWidth, iHeight, lBack)

		If DualView_RightActive()				; [ZC-DualClone] was *ActiveSource = *DualRight
			Box(iWidth - 2, 0, 2, iHeight, lEdge)
		Else
			Box(0, 0, 2, iHeight, lEdge)
		EndIf

		StopDrawing()
	EndIf

EndProcedure

; [ZC-DualView2] width of the left view for a given editor area width
Procedure DualView_LeftWidth(iEditWidth.i)
	Protected iAvail.i = iEditWidth - DesktopScaledX(#DualView_DividerWidth)
	Protected iLeft.i

	iLeft = iAvail * iDualSplit / 1000

	If iLeft > iAvail - 50 : iLeft = iAvail - 50 : EndIf
	If iLeft < 50 : iLeft = 50 : EndIf

	ProcedureReturn iLeft
EndProcedure

; [ZC-DualView2] the file tab bar only covers the left view in split view (the right one has its header)
Procedure DualView_TabBarWidth(iEditWidth.i)

	If DualView_IsOn() And (giZCDualBarWide = 0 Or bDualView_Own())		; [ZC-DualBarWide] unless it goes across both views (the default)  [ZC-DualOwn] each view its own bar
		ProcedureReturn DualView_LeftWidth(iEditWidth)
	EndIf

	ProcedureReturn iEditWidth
EndProcedure

; [ZC-DualOwn] added 22/12/2026 - each view with its own files: the main tab bar keeps every file (so a tab's number is
; still its file's number everywhere), the right view's group is only hidden in it; the right view's own bar is rebuilt
; from that group when something in it changed (names, colours, the file shown). Not in that mode: everything shown.
Procedure DualView_OwnRefresh()
	Protected *Main.TabBarGadget, *Right.TabBarGadget
	Protected iIndex.i, iPos.i, iSel.i = -1, sSig.s, bOwn.b
	Protected iLeftIndex.i = -1, bRight.b		; [ZC-DualOwn2]

	If IsGadget(#GADGET_DualTabs) = 0 Or IsGadget(#GADGET_FilesPanel) = 0
		ProcedureReturn
	EndIf

	bOwn = bDualView_Own()

	If bOwn
		*DualLeft\ZCSide	= 0
		*DualRight\ZCSide	= 1
	EndIf

	; the main bar: the right group's tabs hidden (or all shown again)
	If bOwn Or gbZCDualHidden
		iIndex = 0
		PushListPosition(FileList())

		ForEach FileList()
			bRight = Bool(bOwn And FileList()\ZCSide = 1 And DualView_IsCode(@FileList()))		; [ZC-DualOwn2] code files only (was ZCSide alone)
			ZC_SetTabBarGadgetItemHidden(#GADGET_FilesPanel, iIndex, bRight)

			If @FileList() = *DualLeft			; [ZC-DualOwn2]
				iLeftIndex = iIndex
			EndIf

			If bRight
				sSig + Str(@FileList()) + Chr(1) + GetTabBarGadgetItemText(#GADGET_FilesPanel, iIndex) + Chr(1) + Str(GetTabBarGadgetItemColor(#GADGET_FilesPanel, iIndex, #PB_Gadget_BackColor)) + Chr(1) + Str(GetTabBarGadgetItemColor(#GADGET_FilesPanel, iIndex, #PB_Gadget_FrontColor)) + Chr(2)
			EndIf

			iIndex + 1
		Next

		PopListPosition(FileList())

		; [ZC-DualOwn2] added 22/12/2026 - the right view is the one being worked in: its file is hidden in the main bar,
		; so the main bar shows the left view's file as its selected tab (a click on it goes back to the left view)
		If bOwn And *ActiveSource = *DualRight And iLeftIndex >= 0
			SetTabBarGadgetState(#GADGET_FilesPanel, iLeftIndex)
		EndIf

		UpdateTabBarGadget(#GADGET_FilesPanel)
		gbZCDualHidden = bOwn
	EndIf

	If bOwn = #False
		gsZCDualOwnSig = ""
		HideGadget(#GADGET_DualTabs, 1)
		ProcedureReturn
	EndIf

	; the right view's bar: the same font as the main one
	*Main	= GetGadgetData(#GADGET_FilesPanel)
	*Right	= GetGadgetData(#GADGET_DualTabs)

	If *Main And *Right And *Right\FontID <> *Main\FontID
		SetTabBarGadgetFont(#GADGET_DualTabs, *Main\FontID)
		gsZCDualOwnSig = ""
	EndIf

	If *Main And *Right And *Right\ZCMaxRows <> *Main\ZCMaxRows	; [ZC-DualRows] added 23/12/2026 - ... and the same row limit (the right bar is made after
		*Right\ZCMaxRows = *Main\ZCMaxRows							; the limit is first set, so it had none: 7 rows pushed the right editor down)
		*Right\ZCLastSel = #Null									; its selected tab brought into view
		gsZCDualOwnSig    = ""
	EndIf

	sSig + "@" + Str(*DualRight)

	If sSig <> gsZCDualOwnSig
		gsZCDualOwnSig = sSig
		ClearTabBarGadgetItems(#GADGET_DualTabs)
		iIndex	= 0
		iPos	= 0
		PushListPosition(FileList())

		ForEach FileList()

			If FileList()\ZCSide = 1 And DualView_IsCode(@FileList())		; [ZC-DualOwn2] code files only
				AddTabBarGadgetItem(#GADGET_DualTabs, CountTabBarGadgetItems(#GADGET_DualTabs), GetTabBarGadgetItemText(#GADGET_FilesPanel, iIndex), iDualView_TabImageID(iIndex), @FileList())	; [ZC-DualOwn3] 22/12/2026 + its icon / dot (was #Null)
				SetTabBarGadgetItemColor(#GADGET_DualTabs, iPos, #PB_Gadget_BackColor,	GetTabBarGadgetItemColor(#GADGET_FilesPanel, iIndex, #PB_Gadget_BackColor))
				SetTabBarGadgetItemColor(#GADGET_DualTabs, iPos, #PB_Gadget_FrontColor,	GetTabBarGadgetItemColor(#GADGET_FilesPanel, iIndex, #PB_Gadget_FrontColor))

				If @FileList() = *DualRight
					iSel = iPos
				EndIf

				iPos + 1
			EndIf

			iIndex + 1
		Next

		PopListPosition(FileList())

		If iSel >= 0
			SetTabBarGadgetState(#GADGET_DualTabs, iSel)
		EndIf

		UpdateTabBarGadget(#GADGET_DualTabs)
	EndIf

	HideGadget(#GADGET_DualHeader, 1)
	HideGadget(#GADGET_DualTabs, 0)
EndProcedure

; [ZC-DualOwn] a file of the right view's group goes back to the left view's group (its tab was dragged there)
Procedure DualView_OwnToLeft(*Source.SourceFile)
	Protected *Next.SourceFile

	If *Source = 0
		ProcedureReturn
	EndIf

	*Source\ZCSide = 0

	If *Source = *DualRight
		*Next = DualView_OwnNext(*Source, 1)

		If *Next = 0								; the right view's group is empty now: single view
			DualView_Single()
			ChangeCurrentElement(FileList(), *Source)
			ChangeActiveSourcecode()
			ProcedureReturn
		EndIf

		*DualRight = *Next
	EndIf

	*DualLeft = *Source
	ChangeCurrentElement(FileList(), *Source)
	ChangeActiveSourcecode()
	DualView_Sync()
	UpdateSourceContainer()

	If DualView_IsCode(*ActiveSource)
		SetActiveGadget(*ActiveSource\EditorGadget)
		AddStringShortcuts()
	EndIf

EndProcedure

; [ZC-DualView2] a colour part way to another (iPercent of lTo)
Procedure.l lDualView_Blend(lFrom.l, lTo.l, iPercent.i)	; [ZC-RetType] renamed, the prefix now matches the return type (was DualView_Blend)
	ProcedureReturn RGB((Red(lFrom) * (100 - iPercent) + Red(lTo) * iPercent) / 100, (Green(lFrom) * (100 - iPercent) + Green(lTo) * iPercent) / 100, (Blue(lFrom) * (100 - iPercent) + Blue(lTo) * iPercent) / 100)
EndProcedure

; [ZC-DualView2] header above the right view: one tab with the file name and an x (back to single view),
; in the tab bar's own colours and font. Lighter when the right view is the active one.
Procedure DualView_DrawHeader()
	Protected *TabBar.TabBarGadget
	Protected lBar.l, lFace.l, lBorder.l, lText.l
	Protected iWidth.i, iHeight.i
	Protected iTabW.i, iPad.i, iCross.i, iCX.i, iCY.i
	Protected iTabH.i, iTabY.i		; [ZC-DualTabRow]
	Protected sTitle.s
	Protected *Shown.SourceFile, iIndex.i, iItemBack.i, iItemText.i, iColor.i, iRadius.i	; [ZC-DualTabLook]

	iDualCloseX = -1

	If IsGadget(#GADGET_DualHeader) = 0 Or DualView_IsOn() = 0
		ProcedureReturn
	EndIf

	If bDualView_Own()			; [ZC-DualOwn] the right view has its own tab bar instead of this header
		DualView_OwnRefresh()
		ProcedureReturn
	EndIf

	lBar	= TabBarGadgetInclude\TabBarColor & $FFFFFF
	lFace	= TabBarGadgetInclude\FaceColor & $FFFFFF
	lBorder	= TabBarGadgetInclude\BorderColor & $FFFFFF
	lText	= TabBarGadgetInclude\TextColor & $FFFFFF

	If DualView_RightActive()								; [ZC-DualClone] was *ActiveSource = *DualRight
		lFace = lDualView_Blend(lFace, lText, 15)			; the active view's tab stands out
	EndIf

	If bDualDropHover										; [ZC-DualDrag] a tab is being dragged over this view
		lFace	= lDualView_Blend(lFace, lText, 35)		; [ZC-DualDrag]
		lBorder	= lText									; [ZC-DualDrag]
	EndIf												; [ZC-DualDrag]

	If *DualClone										; [ZC-DualClone]
		sTitle = GetSourceTitle(*DualClone)
		*Shown = *DualClone								; [ZC-DualTabLook]
	Else
		sTitle = GetSourceTitle(*DualRight)
		*Shown = *DualRight								; [ZC-DualTabLook]
	EndIf

	; [ZC-DualTabLook] the file's own tab colours, as RefreshSourceTitle() set them on its tab in the tab bar
	; (project file, form, normal file ... all darkened in dark mode)
	iItemBack = lFace
	iItemText = lText

	If *Shown
		PushListPosition(FileList())
		ChangeCurrentElement(FileList(), *Shown)
		iIndex = ListIndex(FileList())
		PopListPosition(FileList())

		If iIndex >= 0 And iIndex < CountTabBarGadgetItems(#GADGET_FilesPanel)
			iItemBack = GetTabBarGadgetItemColor(#GADGET_FilesPanel, iIndex, #PB_Gadget_BackColor)
			iItemText = GetTabBarGadgetItemColor(#GADGET_FilesPanel, iIndex, #PB_Gadget_FrontColor)
		EndIf

	EndIf

	If StartDrawing(CanvasOutput(#GADGET_DualHeader))
		*TabBar = GetGadgetData(#GADGET_FilesPanel)

		If *TabBar
			DrawingFont(*TabBar\FontID)
		EndIf

		iWidth	= OutputWidth()
		iHeight	= OutputHeight()
		iPad	= DesktopScaledX(8)
		iCross	= DesktopScaledX(8)
		iTabW	= TextWidth(sTitle) + iPad * 3 + iCross

		If iTabW > iWidth - 2 : iTabW = iWidth - 2 : EndIf

		; [ZC-DualTabRow] one tab row high, at the bottom (next to the left tab bar's last row, where the
		; editor starts) - it used to fill the whole height, which is huge when the tab bar has wrapped to several rows
		iTabH = TextHeight("Wg") + DesktopScaledY(8)
		iTabY = iHeight - iTabH

		If iTabY < 2 : iTabY = 2 : EndIf

		Box(0, 0, iWidth, iHeight, lBar)

		; [ZC-DualTabLook] drawn the same way TabBarGadget_DrawItem() draws a tab: a rounded box with a
		; top-to-bottom gradient of the tab's own colour (lighter active face, normal face, hover face
		; while a tab is dragged over), the tab bar's border colour, the bottom corners hidden below the edge
		; (was: a flat Box() in the bar's face colour)
		If *TabBar
			iRadius = *TabBar\Radius
		Else
			iRadius = DesktopScaledX(3)
		EndIf

		ResetGradientColors()
		LinearGradient(0, iTabY, 0, iHeight - 1)

		If bDualDropHover											; like #TabBarGadgetItem_HoverFace, a bit stronger
			iColor = TabBarGadget_ColorPlus(iItemBack | $FF000000, TabBarGadgetInclude\HoverColorPlus)
			iColor = TabBarGadget_ColorPlus(iColor, TabBarGadgetInclude\HoverColorPlus)
			GradientColor(0.0, TabBarGadget_ColorPlus(iColor, $FF202020))
			GradientColor(0.5, iColor)
			GradientColor(0.6, TabBarGadget_ColorMinus(iColor, $FF101010))
			GradientColor(1.0, TabBarGadget_ColorMinus(iColor, $FF303030))
		ElseIf DualView_RightActive()								; like #TabBarGadgetItem_ActiveFace
			iColor = TabBarGadget_ColorPlus(iItemBack | $FF000000, TabBarGadgetInclude\ActivColorPlus)
			GradientColor(0.0, TabBarGadget_ColorPlus(iColor, $FF101010))
			GradientColor(0.5, iColor)
			GradientColor(1.0, TabBarGadget_ColorMinus(iColor, $FF101010))
		Else														; like #TabBarGadgetItem_NormalFace
			iColor = iItemBack | $FF000000
			GradientColor(0.0, TabBarGadget_ColorPlus(iColor, $FF202020))
			GradientColor(0.5, iColor)
			GradientColor(0.6, TabBarGadget_ColorMinus(iColor, $FF101010))
			GradientColor(1.0, TabBarGadget_ColorMinus(iColor, $FF303030))
		EndIf

		DrawingMode(#PB_2DDrawing_Transparent | #PB_2DDrawing_AlphaBlend | #PB_2DDrawing_Gradient)
		RoundBox(1, iTabY, iTabW, iHeight - iTabY + iRadius, iRadius, iRadius)	; + iRadius: bottom corners out of sight
		DrawingMode(#PB_2DDrawing_Transparent | #PB_2DDrawing_AlphaBlend | #PB_2DDrawing_Outlined)
		RoundBox(1, iTabY, iTabW, iHeight - iTabY + iRadius, iRadius, iRadius, TabBarGadgetInclude\BorderColor | $FF000000)
		DrawingMode(#PB_2DDrawing_Transparent | #PB_2DDrawing_AlphaBlend | #PB_2DDrawing_NativeText)

		DrawText(1 + iPad, iTabY + (iHeight - iTabY - TextHeight(sTitle)) / 2, sTitle, iItemText | $FF000000)	; [ZC-DualTabRow] [ZC-DualTabLook] the tab's text colour

		; the x: back to single view
		iCX = 1 + iTabW - iPad - iCross
		iCY = iTabY + (iHeight - iTabY - iCross) / 2				; [ZC-DualTabRow] was (iHeight - iCross) / 2 + 1
		DrawingMode(#PB_2DDrawing_AlphaBlend)						; [ZC-DualTabLook]
		TabBarGadget_DrawCross(iCX, iCY, iCross, iItemText | $FF000000)	; [ZC-DualTabLook] the tab bar's own close cross (was two LineXY())
		iDualCloseX = iCX - iPad / 2

		StopDrawing()
	EndIf

EndProcedure

; [ZC-DualView2] RefreshSourceTitle(): the file name or its "changed" mark may be different now
Procedure DualView_TitleChanged(*Source.SourceFile)

	If *Source And (*Source = *DualRight Or *Source = *DualClone)		; [ZC-DualClone]
		DualView_DrawHeader()
	EndIf

EndProcedure

; lay out the two views; returns #False when in single view (the IDE then does its normal layout)
; [ZC-DualView2] changed: the right view has its header next to the tab bar, the bar goes from the top
Procedure DualView_Layout(iEditWidth.i, iEditHeight.i, iTop.i)
	Protected iAvail.i
	Protected iLeft.i
	Protected iDivider.i = DesktopScaledX(#DualView_DividerWidth)
	Protected *TabBar.TabBarGadget, iHead.i		; [ZC-DualBarWide]

	If DualView_IsOn() = 0
		ProcedureReturn #False
	EndIf

	CompilerIf #CompileWindows
		DualView_HookDivider()		; [ZC-DualDrag2] the bar's mouse messages are handled by DualView_DividerProc()
	CompilerEndIf

	iAvail	= iEditWidth - iDivider
	iLeft	= DualView_LeftWidth(iEditWidth)

	; [ZC-DualOwn] added 22/12/2026 - each view with its own files: the left view under the main tab bar (as wide as it),
	; the right view under its own tab bar; the divider the whole height between them
	If bDualView_Own()
		ResizeEditorGadget(DualView_LeftGadget(),	0,					iTop,	iLeft,			iEditHeight - iTop)
		ResizeGadget(#GADGET_DualDivider,			iLeft,				0,		iDivider,		iEditHeight)
		ResizeGadget(#GADGET_DualTabs,				iLeft + iDivider,	0,		iAvail - iLeft,	#PB_Ignore)
		DualView_OwnRefresh()
		UpdateTabBarGadget(#GADGET_DualTabs)
		iHead = GadgetHeight(#GADGET_DualTabs)
		ResizeEditorGadget(DualView_RightGadget(),	iLeft + iDivider,	iHead,	iAvail - iLeft,	iEditHeight - iHead)
		DualView_DrawDivider()
		ProcedureReturn #True
	EndIf

	; [ZC-DualBarWide] added 22/12/2026 - the file tab bar goes across both views (iTop is its height): the divider starts
	; under it, and the right view's tab (one row high) sits under it on the right, its editor below that
	If giZCDualBarWide
		*TabBar	= GetGadgetData(#GADGET_FilesPanel)
		iHead	= iTop

		If *TabBar And *TabBar\Rows > 1
			iHead = iTop / *TabBar\Rows
		EndIf

		ResizeEditorGadget(DualView_LeftGadget(),	0,					iTop,			iLeft,			iEditHeight - iTop)
		ResizeGadget(#GADGET_DualDivider,			iLeft,				iTop,			iDivider,		iEditHeight - iTop)
		ResizeGadget(#GADGET_DualHeader,			iLeft + iDivider,	iTop,			iAvail - iLeft,	iHead)
		ResizeEditorGadget(DualView_RightGadget(),	iLeft + iDivider,	iTop + iHead,	iAvail - iLeft,	iEditHeight - iTop - iHead)
		DualView_DrawDivider()
		DualView_DrawHeader()
		ProcedureReturn #True
	EndIf

	ResizeEditorGadget(DualView_LeftGadget(),	0,					iTop,	iLeft,					iEditHeight - iTop)		; [ZC-DualClone]
	ResizeGadget(#GADGET_DualDivider,			iLeft,				0,		iDivider,				iEditHeight)
	ResizeGadget(#GADGET_DualHeader,			iLeft + iDivider,	0,		iAvail - iLeft,			iTop)
	ResizeEditorGadget(DualView_RightGadget(),	iLeft + iDivider,	iTop,	iAvail - iLeft,			iEditHeight - iTop)		; [ZC-DualClone]

	DualView_DrawDivider()
	DualView_DrawHeader()
	ProcedureReturn #True
EndProcedure

; show the two views (or none), hide editors that were a view before and are not any more
Procedure DualView_Sync()
	Protected iNewLeft.i
	Protected iNewRight.i

	If DualView_IsOn()
		iNewLeft	= DualView_LeftGadget()		; [ZC-DualClone]
		iNewRight	= DualView_RightGadget()	; [ZC-DualClone]
	EndIf

	; VisibleScintillaGadget is the active editor: the IDE shows / hides that one itself

	If iDualShownLeft And iDualShownLeft <> iNewLeft And iDualShownLeft <> iNewRight And iDualShownLeft <> VisibleScintillaGadget

		If IsGadget(iDualShownLeft)
			HideEditorGadget(iDualShownLeft, 1)
		EndIf

	EndIf

	If iDualShownRight And iDualShownRight <> iNewLeft And iDualShownRight <> iNewRight And iDualShownRight <> VisibleScintillaGadget

		If IsGadget(iDualShownRight)
			HideEditorGadget(iDualShownRight, 1)
		EndIf

	EndIf

	If iNewLeft
		HideEditorGadget(iNewLeft, 0)
		HideEditorGadget(iNewRight, 0)
		HideGadget(#GADGET_DualDivider, 0)
		HideGadget(#GADGET_DualHeader, 0)		; [ZC-DualView2]
		DualView_DrawDivider()
		DualView_DrawHeader()					; [ZC-DualView2]
	Else
		HideGadget(#GADGET_DualDivider, 1)
		HideGadget(#GADGET_DualHeader, 1)		; [ZC-DualView2]
	EndIf

	iDualShownLeft	= iNewLeft
	iDualShownRight	= iNewRight
	DualView_OwnRefresh()					; [ZC-DualOwn] the right view's own bar, or all tabs shown again
EndProcedure

; [ZC-DualClone] ---------------------------------------------------------------------------------

; back from "same file in both views": the extra editor goes, the file keeps its own one
Procedure DualView_EndClone()
	Protected *Source.SourceFile = *DualClone

	If *Source = 0
		ProcedureReturn
	EndIf

	*DualClone = 0

	If *Source\EditorGadget = iCloneExtra			; the extra one was being worked in
		*Source\EditorGadget = iCloneOrig
	EndIf

	ScintillaSendMessage(iCloneOrig, #SCI_SETMODEVENTMASK, iCloneMask, 0)

	If VisibleScintillaGadget = iCloneExtra			; the IDE must not hide / use the editor that goes
		VisibleScintillaGadget = iCloneOrig
	EndIf

	If iDualShownLeft = iCloneExtra : iDualShownLeft = 0 : EndIf
	If iDualShownRight = iCloneExtra : iDualShownRight = 0 : EndIf

	If IsGadget(iCloneExtra)
		FreeEditorGadget(iCloneExtra)				; its hold on the shared document goes with it
	EndIf

	iCloneExtra	= 0
	iCloneLeft	= 0
	iCloneRight	= 0

	If *Source = *ActiveSource
		HideEditorGadget(iCloneOrig, 0)
	EndIf

EndProcedure

; tab menu "Clone to other view": the active file in both views
Procedure DualView_CloneView()
	Protected *Source.SourceFile = *ActiveSource
	Protected iDoc.i

	If DualView_IsCode(*Source) = 0
		ProcedureReturn
	EndIf

	DualView_EndClone()								; one clone at a time
	*DualLeft	= 0									; and no other file beside it
	*DualRight	= 0
	DualView_Sync()

	iCloneOrig = *Source\EditorGadget

	; a second editor, set up exactly like the file's own one (CreateEditorGadget() works on the
	; current FileList() element and puts the new editor into its EditorGadget field)
	ChangeCurrentElement(FileList(), *Source)
	OpenGadgetList(#GADGET_SourceContainer)
	CreateEditorGadget()
	CloseGadgetList()
	iCloneExtra = *Source\EditorGadget

	; it shows the same document as the file's own editor
	iDoc = ScintillaSendMessage(iCloneOrig, #SCI_GETDOCPOINTER, 0, 0)
	ScintillaSendMessage(iCloneExtra, #SCI_SETDOCPOINTER, 0, iDoc)

	HideLineNumbers(*Source, 1 - EnableLineNumbers)	; still on the new editor here
	UpdateLineNumbers(*Source)

	; starts where the file's own editor is
	ScintillaSendMessage(iCloneExtra, #SCI_SETFIRSTVISIBLELINE, ScintillaSendMessage(iCloneOrig, #SCI_GETFIRSTVISIBLELINE, 0, 0), 0)
	ScintillaSendMessage(iCloneExtra, #SCI_GOTOPOS, ScintillaSendMessage(iCloneOrig, #SCI_GETCURRENTPOS, 0, 0), 0)

	; only the editor being worked in reports changes, or the IDE would see each change twice
	iCloneMask = ScintillaSendMessage(iCloneOrig, #SCI_GETMODEVENTMASK, 0, 0)
	ScintillaSendMessage(iCloneExtra, #SCI_SETMODEVENTMASK, 0, 0)

	*Source\EditorGadget	= iCloneOrig
	*ActiveSource		= *Source
	*DualClone			= *Source
	iCloneLeft			= iCloneOrig
	iCloneRight			= iCloneExtra

	DualView_Sync()
	ResizeMainWindow()
	SetActiveGadget(iCloneOrig)
	AddStringShortcuts()
EndProcedure

; the user clicked into the other editor of the cloned file: that one becomes the file's editor
Procedure DualView_CloneFocus(iGadget.i)
	Protected iOld.i

	If *DualClone = 0 Or *ActiveSource <> *DualClone Or iGadget = *DualClone\EditorGadget
		ProcedureReturn
	EndIf

	If iGadget <> iCloneLeft And iGadget <> iCloneRight
		ProcedureReturn
	EndIf

	iOld = *DualClone\EditorGadget
	ScintillaSendMessage(iOld, #SCI_SETMODEVENTMASK, 0, 0)
	ScintillaSendMessage(iGadget, #SCI_SETMODEVENTMASK, iCloneMask, 0)

	*DualClone\EditorGadget	= iGadget
	VisibleScintillaGadget	= iGadget

	UpdateCursorPosition()
	DualView_DrawDivider()
	DualView_DrawHeader()
	AddStringShortcuts()
EndProcedure
; [ZC-DualFix] compiling with a file cloned froze the IDE: the clone is closed just before a
; compile / syntax check / create executable / build, and opened again when that is done

; is this menu item one that compiles?
Procedure DualView_IsCompileMenu(iMenuItem.i)

	Select iMenuItem
		Case #MENU_CompileRun, #MENU_SyntaxCheck, #MENU_DebuggerCompile, #MENU_NoDebuggerCompile, #MENU_CreateExecutable, #MENU_BuildAllTargets
			ProcedureReturn #True
		Case #MENU_BuildTarget_Start To #MENU_BuildTarget_End
			ProcedureReturn #True
	EndSelect

	ProcedureReturn #False
EndProcedure

; before the menu item runs: close the clone, return its file (0 = nothing closed)
Procedure DualView_PauseClone(iMenuItem.i)
	Protected *Source.SourceFile = *DualClone

	If *Source = 0 Or DualView_IsCompileMenu(iMenuItem) = #False
		ProcedureReturn 0
	EndIf

	DualView_EndClone()
	DualView_Sync()
	ResizeMainWindow()

	If *ActiveSource = *Source
		SetActiveGadget(*Source\EditorGadget)
	EndIf

	ProcedureReturn *Source
EndProcedure

; after the menu item: open the clone again, if that file is still open and still the active one
Procedure DualView_ResumeClone(*Source.SourceFile)
	Protected bFound.i = #False

	If *Source = 0 Or *DualClone
		ProcedureReturn
	EndIf

	PushListPosition(FileList())

	ForEach FileList()

		If @FileList() = *Source
			bFound = #True
			Break
		EndIf

	Next

	PopListPosition(FileList())

	If bFound And *ActiveSource = *Source And DualView_IsCode(*Source)
		DualView_CloneView()
	EndIf

EndProcedure
; [ZC-DualClone] end -----------------------------------------------------------------------------

; called by RemoveSource() before a source is closed: a closed view ends the split view
Procedure DualView_SourceClosed(*Source.SourceFile)
	Protected *Next.SourceFile		; [ZC-DualOwn]

	If *Source = *DualClone			; [ZC-DualClone] the extra editor goes first (the IDE then frees the file's own one)
		DualView_EndClone()
	EndIf

	If *Source = *DualPrevious
		*DualPrevious = 0
	EndIf

	If *Source = *DualLeft Or *Source = *DualRight

		; [ZC-DualOwn] each view with its own files: the view gets another file of its group (if it has one)
		If giZCDualOwn And *DualClone = 0
			*Next = DualView_OwnNext(*Source, *Source\ZCSide)

			If *Next

				If *Source = *DualRight
					*DualRight = *Next
				Else
					*DualLeft = *Next
				EndIf

				ProcedureReturn
			EndIf

			DualView_OwnReset()
		EndIf

		*DualLeft	= 0
		*DualRight	= 0
	EndIf

EndProcedure

; any other code source than *Exclude (for when there is no previous one)
Procedure DualView_OtherSource(*Exclude.SourceFile)
	Protected *Found.SourceFile = 0

	PushListPosition(FileList())

	ForEach FileList()

		If @FileList() <> *Exclude And DualView_IsCode(@FileList())
			*Found = @FileList()
			Break
		EndIf

	Next

	PopListPosition(FileList())
	ProcedureReturn *Found
EndProcedure

; tab menu "Show in other view": the active source goes into the right view (or the views swap)
Procedure DualView_ShowInOther()
	Protected *Source.SourceFile = *ActiveSource
	Protected *Other.SourceFile
	Protected bWasOff.b		; [ZC-DualOwn2]

	If DualView_IsCode(*Source) = 0
		ProcedureReturn
	EndIf

	DualView_EndClone()			; [ZC-DualClone] back to one editor per file first
	bWasOff = Bool(DualView_IsOn() = 0)		; [ZC-DualOwn2]

	If DualView_IsOn() And (*Source = *DualLeft Or *Source = *DualRight)

		; already a view: swap the two sides
		*Other		= *DualLeft
		*DualLeft	= *DualRight
		*DualRight	= *Other

	Else

		*Other = *DualPrevious

		If DualView_IsCode(*Other) = 0 Or *Other = *Source
			*Other = DualView_OtherSource(*Source)
		EndIf

		If *Other = 0
			MessageRequester(#ProductName$, Language("MenuItem","DualViewNeedTwo"), #PB_MessageRequester_Info)
			ProcedureReturn
		EndIf

		*DualLeft	= *Other
		*DualRight	= *Source

	EndIf

	If bWasOff And giZCDualOwn And giZCDualShare		; [ZC-DualOwn2] added 22/12/2026 - split view starts: share the open files
		DualView_OwnShare()
	EndIf

	DualView_Sync()
	ResizeMainWindow()
	SetActiveGadget(*ActiveSource\EditorGadget)
	AddStringShortcuts()					; [ZC-DualView2] Ctrl+C/X/V/A for the editor again
EndProcedure

; tab menu "Single view": only the active source stays
Procedure DualView_Single()
	DualView_EndClone()			; [ZC-DualClone]
	*DualLeft	= 0
	*DualRight	= 0
	DualView_OwnReset()			; [ZC-DualOwn] every file back in the one group

	DualView_Sync()
	ResizeMainWindow()

	If DualView_IsCode(*ActiveSource)
		SetActiveGadget(*ActiveSource\EditorGadget)
		AddStringShortcuts()				; [ZC-DualView2]
	EndIf

EndProcedure

; Scintilla #SCN_FOCUSIN: the user clicked into the other view. Make its source the active one,
; but from the main event loop (not from inside the Scintilla callback).
Procedure DualView_FocusIn(iGadget.i)

	If DualView_IsOn() And iGadget <> *ActiveSource\EditorGadget

		If iGadget = DualView_LeftGadget() Or iGadget = DualView_RightGadget()		; [ZC-DualClone]
			PostEvent(#PB_Event_Gadget, #WINDOW_Main, #GADGET_DualDivider, #DualView_FocusType, iGadget)
		EndIf

	EndIf

EndProcedure

; main window events of the bar: drag to resize, and the posted "clicked into the other view"
; [ZC-DualDrag2] -------------------------------------------------------------------------------
; Dragging the bar between the two views: only a grey line moves with the mouse (the IDE window is
; locked, so nothing repaints), and the views are resized once when the button is let go - the same
; as the Tools panel splitter and the Variable Viewer bar. Before, both editors, the header and the
; tab bar were resized and repainted on every mouse move. The bar's own window procedure handles the
; mouse straight away (not through the event loop), so the line keeps up. Windows only; elsewhere
; DualView_DividerEvent() still resizes while dragging.
CompilerIf #CompileWindows

	Global iDualDivOld.i			; the bar canvas' own window procedure
	Global hDualDivHooked.i			; the bar window that is hooked (a new one after the GUI is rebuilt)
	Global iDualDragGrab.i			; where on the bar it was taken (pixels)
	Global iDualDragPos.i			; how far the line is from the bar now (pixels)
	Global rcDualDiv.RECT			; the bar on the screen when the drag started

	; the left edge of the bar (logical units) if it is let go now, kept between 10 % and 90 %
	Procedure.i iDualView_DragLeft(iOffset.i)
		Protected iAvail.i	= GadgetWidth(#GADGET_SourceContainer) - DesktopScaledX(#DualView_DividerWidth)
		Protected iX.i		= GadgetX(#GADGET_DualDivider) + DesktopUnscaledX(iOffset)

		If iX < iAvail * 100 / 1000 : iX = iAvail * 100 / 1000 : EndIf
		If iX > iAvail * 900 / 1000 : iX = iAvail * 900 / 1000 : EndIf

		ProcedureReturn iX
	EndProcedure

	Procedure DualView_DividerProc(hWnd, uMsg, wParam, lParam)
		Protected iX.i
		Protected iAvail.i
		Protected iPos.i

		Select uMsg

			Case #WM_LBUTTONDOWN

				If DualView_IsOn()
					bDualDragging	= #True
					iDualDragGrab	= PeekW(@lParam)
					iDualDragPos	= 0
					GetWindowRect_(hWnd, @rcDualDiv)
					SetCapture_(hWnd)
					ZC_DragLineStart()			; lock the IDE window
					ZC_DragLineMove(rcDualDiv\left, rcDualDiv\top, rcDualDiv\right - rcDualDiv\left, rcDualDiv\bottom - rcDualDiv\top)
					ProcedureReturn 0
				EndIf

			Case #WM_MOUSEMOVE

				If bDualDragging
					iX		= iDualView_DragLeft(PeekW(@lParam) - iDualDragGrab)
					iPos	= DesktopScaledX(iX - GadgetX(#GADGET_DualDivider))

					If iPos <> iDualDragPos
						iDualDragPos = iPos
						ZC_DragLineMove(rcDualDiv\left + iDualDragPos, rcDualDiv\top, rcDualDiv\right - rcDualDiv\left, rcDualDiv\bottom - rcDualDiv\top)
					EndIf

					ProcedureReturn 0
				EndIf

			Case #WM_LBUTTONUP

				If bDualDragging
					bDualDragging = #False			; first, so WM_CAPTURECHANGED below is not a cancel
					ZC_DragLineEnd()
					ReleaseCapture_()

					; now resize once (what DualView_DividerEvent() did on every mouse move)
					iX		= GadgetX(#GADGET_DualDivider) + DesktopUnscaledX(iDualDragPos)
					iAvail	= GadgetWidth(#GADGET_SourceContainer) - DesktopScaledX(#DualView_DividerWidth)

					If iAvail > 0 And DualView_IsOn()
						iDualSplit = iX * 1000 / iAvail

						If iDualSplit < 100 : iDualSplit = 100 : EndIf
						If iDualSplit > 900 : iDualSplit = 900 : EndIf

						ResizeGadget(#GADGET_FilesPanel, 0, 0, DualView_TabBarWidth(GadgetWidth(#GADGET_SourceContainer)), #PB_Ignore)	; [ZC-DualView2] the tab bar follows  [ZC-DualBarWide] TabBarWidth (was LeftWidth)
						UpdateTabBarGadget(#GADGET_FilesPanel)
						DualView_Layout(GadgetWidth(#GADGET_SourceContainer), GadgetHeight(#GADGET_SourceContainer), GadgetHeight(#GADGET_FilesPanel))
					EndIf

					If DualView_IsCode(*ActiveSource)		; as the button-up event did: back into the editor
						SetActiveGadget(*ActiveSource\EditorGadget)
						AddStringShortcuts()
					EndIf

					ProcedureReturn 0
				EndIf

			Case #WM_CAPTURECHANGED

				If bDualDragging					; cut off (Alt+Tab...): nothing changes
					bDualDragging = #False
					ZC_DragLineEnd()
				EndIf

		EndSelect

		ProcedureReturn CallWindowProc_(iDualDivOld, hWnd, uMsg, wParam, lParam)
	EndProcedure

	; hook the bar once (and again if the GUI was rebuilt and the bar is a new window)
	Procedure DualView_HookDivider()

		If IsGadget(#GADGET_DualDivider) And hDualDivHooked <> GadgetID(#GADGET_DualDivider)
			hDualDivHooked	= GadgetID(#GADGET_DualDivider)
			iDualDivOld		= SetWindowLongPtr_(hDualDivHooked, #GWLP_WNDPROC, @DualView_DividerProc())
		EndIf

	EndProcedure

CompilerEndIf
; [ZC-DualDrag2] end ---------------------------------------------------------------------------

Procedure DualView_DividerEvent()
	Protected iGadget.i
	Protected iX.i
	Protected iAvail.i

	Select EventType()

		Case #DualView_FocusType
			iGadget = EventData()

			If *DualClone			; [ZC-DualClone] same file: switch between its two editors
				DualView_CloneFocus(iGadget)
			ElseIf DualView_IsOn() And iGadget <> *ActiveSource\EditorGadget

				If iGadget = *DualLeft\EditorGadget
					ChangeCurrentElement(FileList(), *DualLeft)
					ChangeActiveSourcecode()
				ElseIf iGadget = *DualRight\EditorGadget
					ChangeCurrentElement(FileList(), *DualRight)
					ChangeActiveSourcecode()
				EndIf

				AddStringShortcuts()			; [ZC-DualView2] Ctrl+C/X/V/A for the editor that was clicked

			EndIf

		Case #PB_EventType_LeftButtonDown
			bDualDragging = #True

		Case #PB_EventType_LeftButtonUp
			bDualDragging = #False

			If DualView_IsCode(*ActiveSource)
				SetActiveGadget(*ActiveSource\EditorGadget)
				AddStringShortcuts()			; [ZC-DualView2]
			EndIf

		Case #PB_EventType_MouseMove

			If bDualDragging And DualView_IsOn()
				iX		= GadgetX(#GADGET_DualDivider) + GetGadgetAttribute(#GADGET_DualDivider, #PB_Canvas_MouseX)
				iAvail	= GadgetWidth(#GADGET_SourceContainer) - DesktopScaledX(#DualView_DividerWidth)

				If iAvail > 0
					iDualSplit = iX * 1000 / iAvail

					If iDualSplit < 100 : iDualSplit = 100 : EndIf
					If iDualSplit > 900 : iDualSplit = 900 : EndIf

					ResizeGadget(#GADGET_FilesPanel, 0, 0, DualView_TabBarWidth(GadgetWidth(#GADGET_SourceContainer)), #PB_Ignore)	; [ZC-DualView2] the tab bar follows  [ZC-DualBarWide] TabBarWidth (was LeftWidth)
					UpdateTabBarGadget(#GADGET_FilesPanel)																			; [ZC-DualView2]
					DualView_Layout(GadgetWidth(#GADGET_SourceContainer), GadgetHeight(#GADGET_SourceContainer), GadgetHeight(#GADGET_FilesPanel))
				EndIf

			EndIf

	EndSelect

EndProcedure

; [ZC-DualDrag] ---------------------------------------------------------------------------------

; is the mouse pointer over this gadget (and is the gadget visible)?
Procedure DualView_CursorOver(iGadget.i)

	If IsGadget(iGadget) = 0
		ProcedureReturn #False
	EndIf

	CompilerIf #CompileWindows
		Protected Cursor.POINT
		Protected Rect.RECT

		If IsWindowVisible_(GadgetID(iGadget)) = 0
			ProcedureReturn #False
		EndIf

		GetCursorPos_(@Cursor)
		GetWindowRect_(GadgetID(iGadget), @Rect)

		If Cursor\x >= Rect\left And Cursor\x < Rect\right And Cursor\y >= Rect\top And Cursor\y < Rect\bottom
			ProcedureReturn #True
		EndIf

	CompilerElse
		Protected iX.i = WindowMouseX(#WINDOW_Main)
		Protected iY.i = WindowMouseY(#WINDOW_Main)
		Protected iGX.i = GadgetX(iGadget, #PB_Gadget_WindowCoordinate)
		Protected iGY.i = GadgetY(iGadget, #PB_Gadget_WindowCoordinate)

		If iX >= iGX And iX < iGX + GadgetWidth(iGadget) And iY >= iGY And iY < iGY + GadgetHeight(iGadget)
			ProcedureReturn #True
		EndIf

	CompilerEndIf

	ProcedureReturn #False
EndProcedure

; is the mouse pointer over the right half of this gadget?
Procedure DualView_CursorOverRightHalf(iGadget.i)

	If DualView_CursorOver(iGadget) = 0
		ProcedureReturn #False
	EndIf

	CompilerIf #CompileWindows
		Protected Cursor.POINT
		Protected Rect.RECT

		GetCursorPos_(@Cursor)
		GetWindowRect_(GadgetID(iGadget), @Rect)
		ProcedureReturn Bool(Cursor\x >= (Rect\left + Rect\right) / 2)
	CompilerElse
		ProcedureReturn Bool(WindowMouseX(#WINDOW_Main) >= GadgetX(iGadget, #PB_Gadget_WindowCoordinate) + GadgetWidth(iGadget) / 2)
	CompilerEndIf

EndProcedure

; where a dragged tab would land on the right: the right view (tab or editor), or in single view
; the right half of the editor
Procedure DualView_CursorOverRightDrop()

	If DualView_IsOn()
		ProcedureReturn Bool(DualView_CursorOver(#GADGET_DualHeader) Or DualView_CursorOver(DualView_RightGadget()))		; [ZC-DualClone]
	EndIf

	If DualView_IsCode(*ActiveSource)
		ProcedureReturn DualView_CursorOverRightHalf(*ActiveSource\EditorGadget)
	EndIf

	ProcedureReturn #False
EndProcedure

; put this file into the right view (it was dragged there)
Procedure DualView_MoveToRight(*Source.SourceFile)
	Protected *Other.SourceFile
	Protected bWasOff.b		; [ZC-DualOwn2]

	If DualView_IsCode(*Source) = 0
		ProcedureReturn
	EndIf

	DualView_EndClone()			; [ZC-DualClone]
	bWasOff = Bool(DualView_IsOn() = 0)		; [ZC-DualOwn2]

	If DualView_IsOn()

		If *Source = *DualRight
			ProcedureReturn
		EndIf

		If *Source = *DualLeft
			; the left file itself: the left view gets back the file it had before (or the right one)
			*Other = *DualPrevious

			If DualView_IsCode(*Other) = 0 Or *Other = *Source
				*Other = *DualRight
			EndIf

		Else
			*Other = *DualLeft
		EndIf

	Else
		*Other = *ActiveSource

		If *Other = *Source Or DualView_IsCode(*Other) = 0
			*Other = *DualPrevious
		EndIf

		If DualView_IsCode(*Other) = 0 Or *Other = *Source
			*Other = DualView_OtherSource(*Source)
		EndIf

		If *Other = 0
			MessageRequester(#ProductName$, Language("MenuItem","DualViewNeedTwo"), #PB_MessageRequester_Info)
			ProcedureReturn
		EndIf

	EndIf

	*DualLeft	= *Other
	*DualRight	= *Source

	If bWasOff And giZCDualOwn And giZCDualShare		; [ZC-DualOwn2] added 22/12/2026 - split view starts: share the open files
		DualView_OwnShare()
	EndIf

	If *ActiveSource <> *Source
		ChangeCurrentElement(FileList(), *Source)		; the dragged file is the one to work on
		ChangeActiveSourcecode()						; (also shows both views)
	Else
		DualView_Sync()
		ResizeMainWindow()
	EndIf

	SetActiveGadget(*ActiveSource\EditorGadget)
	AddStringShortcuts()
EndProcedure

; the two views change sides
Procedure DualView_SwapViews()
	Protected *Other.SourceFile

	If DualView_IsOn() = 0
		ProcedureReturn
	EndIf

	If *DualClone							; [ZC-DualClone] the same file: its two editors change sides
		Swap iCloneLeft, iCloneRight
	Else
		*Other		= *DualLeft
		*DualLeft	= *DualRight
		*DualRight	= *Other
	EndIf

	DualView_Sync()
	ResizeMainWindow()
	SetActiveGadget(*ActiveSource\EditorGadget)
	AddStringShortcuts()
EndProcedure

; main window events of the file tab bar (the tab bar handles them itself too): a tab pressed,
; dragged out of the bar and let go over the right view goes into that view
; [ZC-DualOwn] added 22/12/2026 - the right view's own tab bar: click = that file in the right view, x = close it,
; a tab dragged onto the left view = that file goes back to the left view's group
Procedure DualView_TabsEvent()
	Protected *TabBar.TabBarGadget = GetGadgetData(#GADGET_DualTabs)
	Protected *Source.SourceFile

	Select EventType()
		Case #TabBarGadget_EventType_Change
			*Source = GetTabBarGadgetItemData(#GADGET_DualTabs, #TabBarGadgetItem_Event)

			If *Source And *Source <> *ActiveSource
				ChangeCurrentElement(FileList(), *Source)
				ChangeActiveSourcecode()
			EndIf

			If DualView_IsCode(*ActiveSource)
				SetActiveGadget(*ActiveSource\EditorGadget)
				AddStringShortcuts()
			EndIf

		Case #TabBarGadget_EventType_CloseItem
			*Source = GetTabBarGadgetItemData(#GADGET_DualTabs, #TabBarGadgetItem_Event)

			If *Source And CheckSourceSaved(*Source) = 1	; -1 = Cancel, 0 = error
				RemoveSource(*Source)
			EndIf

		Case #TabBarGadget_EventType_Resize
			UpdateSourceContainer()							; its rows changed: the right view moves

		Case #PB_EventType_LeftButtonDown
			*gZCDualTabDown = 0

			If *TabBar And *TabBar\HoverItem And *TabBar\HoverItem <> @*TabBar\NewTabItem
				*gZCDualTabDown	= *TabBar\HoverItem\DataValue
				giDualDownX		= DesktopMouseX()
				giDualDownY		= DesktopMouseY()
			EndIf

		Case #PB_EventType_LeftButtonUp

			If *gZCDualTabDown And (Abs(DesktopMouseX() - giDualDownX) > DesktopScaledX(16) Or Abs(DesktopMouseY() - giDualDownY) > DesktopScaledY(16))

				If DualView_CursorOver(DualView_LeftGadget()) Or DualView_CursorOver(#GADGET_FilesPanel)
					*Source			= *gZCDualTabDown
					*gZCDualTabDown	= 0
					DualView_OwnToLeft(*Source)
				EndIf

			EndIf

			*gZCDualTabDown = 0
	EndSelect

EndProcedure

Procedure DualView_TabBarEvent()
	Protected *TabBar.TabBarGadget = GetGadgetData(#GADGET_FilesPanel)
	Protected iIndex.i = -1
	Protected bOver.i

	If *TabBar = 0
		ProcedureReturn
	EndIf

	Select EventType()

		Case #PB_EventType_LeftButtonDown
			bDualTabDown	= #False
			*DualDragSource	= 0
			giDualDownX		= DesktopMouseX()			; [ZC-DualDragSafe] added 21/12/2026
			giDualDownY		= DesktopMouseY()

			If *TabBar\HoverItem And *TabBar\HoverItem <> *TabBar\NewTabItem
				PushListPosition(*TabBar\Item())
				ChangeCurrentElement(*TabBar\Item(), *TabBar\HoverItem)
				iIndex = ListIndex(*TabBar\Item())
				PopListPosition(*TabBar\Item())

				If iIndex >= 0 And iIndex < ListSize(FileList())
					PushListPosition(FileList())
					SelectElement(FileList(), iIndex)
					*DualDragSource = @FileList()
					PopListPosition(FileList())
					bDualTabDown = DualView_IsCode(*DualDragSource)

					; [ZC-DualOwn2] added 22/12/2026 - the left view's tab (shown selected while the right view is worked in):
					; the tab bar sends no "changed" for it, so go back to the left view here
					If bDualView_Own() And *DualDragSource = *DualLeft And *ActiveSource <> *DualLeft
						ChangeCurrentElement(FileList(), *DualLeft)
						ChangeActiveSourcecode()

						If DualView_IsCode(*ActiveSource)
							SetActiveGadget(*ActiveSource\EditorGadget)
							AddStringShortcuts()
						EndIf

					EndIf

				EndIf

			EndIf

		Case #PB_EventType_MouseMove

			If bDualTabDown And DualView_IsOn()
				bOver = Bool(DualView_CursorOver(#GADGET_FilesPanel) = 0 And DualView_CursorOverRightDrop())

				If bOver <> bDualDropHover
					bDualDropHover = bOver
					DualView_DrawHeader()
				EndIf

			EndIf

		Case #PB_EventType_LeftButtonUp

			If bDualTabDown
				bDualTabDown = #False

				If bDualDropHover
					bDualDropHover = #False
					DualView_DrawHeader()
				EndIf

				; let go outside the tab bar, over the right view / right half: show it there - [ZC-DualDragSafe] changed
				; 21/12/2026: only after a real drag (moved more than 16 px). A plain click could count as one when
				; clicking a tab made the tab bar's rows move, leaving the pointer outside the bar

				If DualView_CursorOver(#GADGET_FilesPanel) = 0 And DualView_CursorOverRightDrop() And
				   (Abs(DesktopMouseX() - giDualDownX) > DesktopScaledX(16) Or Abs(DesktopMouseY() - giDualDownY) > DesktopScaledY(16))
					DualView_MoveToRight(*DualDragSource)
				EndIf

			EndIf

	EndSelect

EndProcedure
; [ZC-DualDrag] end -----------------------------------------------------------------------------

; [ZC-DualView2] header of the right view: click the x for single view, anywhere else to work in that view
Procedure DualView_HeaderEvent()
	Protected iX.i

	; [ZC-DualDrag] let go over the left side after dragging this tab: the two views swap

	If EventType() = #PB_EventType_LeftButtonUp And bDualHeadDown
		bDualHeadDown = #False

		If DualView_IsOn() And (DualView_CursorOver(#GADGET_FilesPanel) Or DualView_CursorOver(DualView_LeftGadget()))		; [ZC-DualClone]
			DualView_SwapViews()
		EndIf

		ProcedureReturn
	EndIf

	If EventType() = #PB_EventType_LeftButtonDown And DualView_IsOn()
		iX = GetGadgetAttribute(#GADGET_DualHeader, #PB_Canvas_MouseX)

		If iDualCloseX >= 0 And iX >= iDualCloseX
			DualView_Single()
		Else
			bDualHeadDown = #True			; [ZC-DualDrag]

			If *DualClone								; [ZC-DualClone] the clone's right-hand editor
				DualView_CloneFocus(iCloneRight)
			ElseIf *ActiveSource <> *DualRight
				ChangeCurrentElement(FileList(), *DualRight)
				ChangeActiveSourcecode()
			EndIf

			SetActiveGadget(*ActiveSource\EditorGadget)
			AddStringShortcuts()
		EndIf

	EndIf

EndProcedure
