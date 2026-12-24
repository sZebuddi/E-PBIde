; --------------------------------------------------------------------------------------------
;  Copyright (c) Fantaisie Software. All rights reserved.
;  Dual licensed under the GPL and Fantaisie Software licenses.
;  See LICENSE and LICENSE-FANTAISIE in the project root for license information.
; --------------------------------------------------------------------------------------------
;  [ZC-Licence] MODIFIED FILE - changed by Zeb & Claude (unofficial dark-mode IDE fork, not by Fantaisie Software).
;  Based on fantaisie-software/purebasic, branch devel, commit edb9c0e of 2026-10-08. Last modified 2026-12-10 ([ZC-ModernVar2] modern look: the two buttons at the top flat, no strip of another colour behind the title); 2026-12-09 ([ZC-VarTypeOnce2] sZC_VarSuffix(): no second type for a name that has one - the compact "name -> Proc()" rows; [ZC-VarTypeOnce] a name declared with its type shows it once, not "HomeURL.s.s"; [ZC-ModernVar] modern look: no grid lines, modern row height, the legend one footer row); 2026-12-03 19:15 ([ZC-VarTitleLine] the title stays on one line, "..." at the end, the whole of it as a tooltip); 2026-12-03 16:30 ([ZC-VarReadable] Name / Type keep a syntax colour only when it reads on the panel's background); 2026-12-03 15:30 ([ZC-VarPanelColors] the whole panel (background, title, legend) in the Tools panel colours - the legend was black in light mode); 2026-11-25 08:30 ([ZC-SBuild] the refresh signature built with the StringBuilder, timed on its own); 2026-11-25 08:16 ([ZC-SpeedVarW] the one-off 185 ms re-layout on the first fill skipped when the panel is already as wide as it needs); 2026-11-24 13:52 ([ZC-VarTipLeft] the hover box opens at the list's left; [ZC-VarProcName] compact view: name.type -> ProcName(); [ZC-VarLegend] legend for the Check dots under the list; [ZC-SpeedVarShow] 2026-11-23); 2026-11-22 ([ZC-VarFont] its own font option); 2026-11-21 ([ZC-VarStart] Variable panel start-up option); 2026-11-20 ([ZC-VarJumpArrow] double-click: line 4th from the top + fading arrow; [ZC-VarProcName] compact: locals show their procedure).
;  Every change is marked [ZC-...]; see CHANGES-DarkMode.txt. Changes released under the GPL v3.
;  [ZC-Credit] Extra term for these changes (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------

DataSection
  
  ; Those items that can be displayed in the variable viewer
  ;
  #VariableViewer_NbOptions = 8
  
  VariableViewer_OptionMap:
  Data.l #ITEM_Variable
  Data.l #ITEM_Array
  Data.l #ITEM_LinkedList
  Data.l #ITEM_Map
  Data.l #ITEM_Constant
  Data.l #ITEM_Prototype
  Data.l #ITEM_Structure
  Data.l #ITEM_Interface
  
EndDataSection

Structure VariableViewerData Extends ToolsPanelEntry
  IsEnabled.l
  ShowAllFiles.l
  ShowProject.l
  
  Current.l ; current displayed option index
  Type.l    ; current displayed #ITEM_ type
  
  Combo.i   ; combobox
  Filter.i  ; string gadget
  List.i    ; listicon gadget
  
  Prefs_ShowAllFiles.l
  Prefs_ShowProject.l
  
  ; gadget in preferences
  PrefsText.i
  PrefsSourceOnly.i
  PrefsProjectOnly.i
  PrefsProjectAllFiles.i
  PrefsAllFiles.i
EndStructure

Global *VariableViewer.VariableViewerData
Global *VariableViewerOptionMap.PTR = ?VariableViewer_OptionMap

Global NewList VariableViewerItems.s()

Procedure.s VariableViewer_OptionName(index)
  Protected i, Result$	; [ZC-Merge2] upstream #579 (our copy of this procedure sits here, near the top)
  
  Restore SourceItem_Names
  For i = 0 To *VariableViewerOptionMap\l[index]
    Read.s Result$
  Next i
  ProcedureReturn Result$
EndProcedure

; [ZC-OptVar] ---------------------------------------------------------------------------------
; [ZC-OptVar] Everything from here to "[ZC-VarDebug] end" is our docked Variable panel. It is built in only when
; [ZC-OptVar] #ZC_VarPanel = 1 (ZC_Features.pb, the Build Setup app's "Variable panel" tick box). Left out, the
; [ZC-OptVar] small stand-ins after it keep the rest of the IDE compiling; the stock Variable Viewer stays as it is.
; [ZC-OptVar] ---------------------------------------------------------------------------------
CompilerIf #ZC_VarPanel	; [ZC-OptVar]

; [ZC-VarDebug] -------------------------------------------------------------------------------
; [ZC-VarDebug] Debug window that mirrors the Variable Viewer list (for debugging only).
; [ZC-VarDebug] It opens when an entry is picked in the Variable Viewer's combo box, then
; [ZC-VarDebug] refreshes every time UpdateVariableViewer() runs. Closing it keeps it closed
; [ZC-VarDebug] until the combo box is changed again.
; [ZC-VarDebug] Block moved up here (above VariableViewer_AddFromTree) by [ZC-VarPrefix].
; [ZC-VarDebug] -------------------------------------------------------------------------------
Global iZCVarDebugWin.i		; [ZC-VarDebug] #True while the panel is shown [ZC-VarDock] (was the debug window number)
Global iZCVarDock.i			; [ZC-VarDock] container docked on the left of the IDE main window [ZC-VarDockL] (was right)

; [ZC-SpeedVarShow] added 23/11/2026 - what each row of the panel's list holds now, so ZC_VarDebug_Show() compares in
; memory and only sets the cells / colours that changed (was: 10 GetGadgetItemText + 3 SetGadgetItemColor per row,
; every refill - 1.4 s at start-up, 220-280 ms on edits). Rows run along the LAST dimension (only that one can ReDim).
Global Dim gsZCVarCell.s(9, 0)		; [ZC-SpeedVarShow] the 10 column texts of each row
Global Dim glZCVarCellColor.l(2, 0)	; [ZC-SpeedVarShow] front colours set on Name, Type, Check (-2 = not known)
Global giZCVarCellList.i			; [ZC-SpeedVarShow] the list gadget the cache belongs to (the GUI can be rebuilt)
Global giZCVarCellRows.i			; [ZC-SpeedVarShow] rows the cache knows (the list was cleared elsewhere if it differs)
Global NewMap giZCTextW.i()			; [ZC-SpeedVarShow] text -> width in pixels, for the list's current font
Global giZCTextWFont.i				; [ZC-SpeedVarShow] the font the widths were measured with
Global giZCTextDC.i					; [ZC-SpeedVarShow2] Windows: a DC with the list's font, held while ZC_VarDebug_ColumnWidths() measures (0 = none)
Global iZCVarDockBar.i		; [ZC-VarDock] canvas between editor and panel, drag it to resize
Global iZCVarDockTitle.i	; [ZC-VarDock] text at the top of the panel (counts)
Global iZCVarDockClose.i	; [ZC-VarDock] "x" button that hides the panel
Global iZCVarDockMode.i		; [ZC-VarCompact] button that switches compact / all columns
Global iZCVarLegend.i		; [ZC-VarLegend] added 24/11/2026 - canvas under the list: what the Check column's dots mean (compact view)
; [ZC-VarSide] Global giZCVarDockWidth moved to Common.pb (Preferences.pb reads it)
Global iZCVarDockLeft.i		; [ZC-VarDockL] left edge of the editor area (for dragging) - was iZCVarDockRight
Global iZCVarDockUsed.i		; [ZC-VarDockL] width taken by panel + bar, 0 when hidden (see iZC_VarDock_Used)
Global iZCVarDockTotal.i	; [ZC-VarDrag] width of panel + bar + editor at the last layout (limits for dragging)
Global iZCVarDockDrag.i		; [ZC-VarDock] #True while the bar is dragged
Global iZCVarDragStart.i		; [ZC-VarDrag2] panel width when the drag started
Global iZCVarDragShown.i = -1	; [ZC-VarDrag2] the panel width the line is drawn at (-1 = not drawn)
CompilerIf #CompileWindows	; [ZC-VarLinux]
Global rcZCVarDragBar.RECT		; [ZC-VarDrag2] the bar on the screen when the drag started
CompilerEndIf
Global NewMap iZCScanned.i()	; [ZC-VarSpeed] file -> Variable Viewer type it was scanned for (+1), so other files aren't scanned again
#ZC_VarDebugTimer = 60123		; [ZC-VarSpeed] (no longer used, see [ZC-VarTabs])
Global iZCVarFillDue.i			; [ZC-VarTabs] ElapsedMilliseconds() when the waiting refresh is due, 0 = none
Global *ZCVarLastSource			; [ZC-VarTabs] source the panel was last filled for
Global iZCVarLastType.i = -1	; [ZC-VarTabs] Variable Viewer type it was last filled for
Declare ZC_VarDebug_Timer()		; [ZC-VarSpeed] bound in ZC_VarDock_Create(), defined further down
Declare ZC_VarTip_Hide()			; [ZC-VarTip] used by the right-click menu and Close, defined further down
Declare ZC_VarTip_CanvasEvent()	; [ZC-VarTip2] bound in ZC_VarDock_Create(), defined further down
Declare ZC_VarDebug_ColumnWidths()	; [ZC-VarCols] used by ZC_VarDebug_Show(), defined further down
Declare.i iZC_VarFontHandle()		; [ZC-VarLegend] used by iZC_VarLegend_Paint(), defined further down
#ZC_VarTipTimer = 60124			; [ZC-VarTip] polls the mouse position for the hover info
#ZC_HoverSelect = #False		; [ZC-VarClickSel] #True = select the row under the mouse (hover), #False = select by clicking
Structure ZC_TipLineData	; [ZC-VarTip2] one line of a box (moved up here by [ZC-VarTip3])
	sLeft.s		; first column
	sRight.s	; second column (dimmer)
	iKind.i		; 0 = text, 1 = open structure, 2 = Microsoft Learn
	sValue.s	; structure name for kinds 1 and 2
	lColor.l	; [ZC-VarTipColor] text colour from Preferences > Colors, -1 = normal
EndStructure

Structure ZC_TipLevel		; [ZC-VarTip3] one box of the cascade (was one window, iZCVarTipWin / iZCVarTipCanvas)
	iWin.i					; borderless window (#PB_Any)
	iCanvas.i				; canvas it is drawn on
	iShown.i				; #True while visible
	List Lines.ZC_TipLineData()
	iFirst.i				; [ZC-VarTipScroll] first line shown
	iVisible.i				; [ZC-VarTipScroll] lines that fit
	iHot.i					; clickable line under the mouse, -1 = none
	iHotSince.i				; ElapsedMilliseconds() when the mouse came onto it
	iCol2.i					; x of the second column
	iOpenLine.i				; line whose structure is open in the next box, -1 = none
EndStructure

#ZC_TipLevels = 6			; [ZC-VarTip3] boxes deep
Global Dim ZCTip.ZC_TipLevel(#ZC_TipLevels - 1)	; [ZC-VarTip3]
Global iZCVarTipShown.i			; [ZC-VarTip] #True while it is visible
Global iZCVarTipRow.i = -1		; [ZC-VarTip] row the mouse is on, -1 = none
Global iZCVarTipDone.i = -1		; [ZC-VarTip] row already handled during this visit
Global iZCVarTipSince.i			; [ZC-VarTip] ElapsedMilliseconds() when the mouse came onto that row
Global iZCVarDebugList.i	; [ZC-VarDebug] ListIconGadget in it
Global NewMap sZCVarType.s()	; [ZC-VarPrefix] LCase(shown name) -> declared type(s), e.g. "s" or "s/i"

Structure ZC_VarRowData		; [ZC-VarSort] one row of the debug list
	iNo.i
	sName.s
	sType.s		; [ZC-VarTypeCol]
	sRawType.s	; [ZC-VarStruct] parser type(s), e.g. "rect", used for the structure menu
	sScope.s	; [ZC-VarInfo] Global / Protected / Shared / Static / Threaded / Main
	iLine.i		; [ZC-VarInfo] declaration line (or first use) in the active source, 0 = not in it
	iUses.i		; [ZC-VarInfo] how often the name appears in the active source
	sNew.s
	sCheck.s	; [ZC-VarInfo] problem found, e.g. "unused"
	sFile.s		; [ZC-VarFile] file name the variable comes from
	sPath.s		; [ZC-VarFile] folder of that file
	sFullFile.s	; [ZC-VarJump] full file name, for the jump
	sProc.s		; [ZC-VarLocal] procedure a local lives in, "" = global / main code
	sShown.s	; [ZC-VarProcName] the Name column's text: in compact view a local's procedure follows its name
EndStructure

Structure ZC_VarInfoData	; [ZC-VarInfo] what the scan of the active source found for one name
	iFirstLine.i	; first line it appears on (1 based)
	iDeclLine.i		; first line where it is declared (scope keyword or type given), 0 = never
	iUses.i			; number of times it appears
	iScope.i		; first #SCOPE_ seen, #SCOPE_UNKNOWN = none
	sName.s			; [ZC-VarLocal] name as first written
	sProc.s			; [ZC-VarLocal] procedure it is local to, "" = global / main code
	sType.s			; [ZC-VarLocal] first declared type (parser, lowercase)
	sFile.s			; [ZC-VarLocal] full file name
EndStructure

Global NewMap ZCVarInfo.ZC_VarInfoData()	; [ZC-VarInfo] scan results, key: file|procedure|name (all lowercase) [ZC-VarLocal]
Global NewMap sZCGlobalSet.s()			; [ZC-VarLocal] LCase(name) declared Global / Threaded -> file that declares it
Global NewMap iZCFilesNow.i()			; [ZC-VarLocal] files the panel shows this time
Global NewMap iZCGlobalsDone.i()		; [ZC-VarLocal] project files whose Global names are already in sZCGlobalSet()
Global NewMap sZCProcSet.s()			; [ZC-VarProcs] LCase(name) of a Procedure / Declare / Macro / Prototype -> file that has it
#ZC_VarHeaders$ = "No.|Name|Type|Scope|Procedure|Uses|Check|Line|File|Path"	; [ZC-VarCols] Prefixed column taken out [ZC-VarOrder] Name, Type first	; [ZC-VarInfo] column titles [ZC-VarFile] new order + File, Path
Global NewMap sZCVarFile.s()	; [ZC-VarFile] LCase(shown name) -> full path of the first file it was found in
Global iZCVarAppliedFont.i, iZCVarAppliedFront.i, iZCVarAppliedBack.i, iZCVarAppliedUse.i	; [ZC-VarNoFlash3] font / colours last put on the list
Global iZCVarLayLeft.i = -1		; [ZC-VarNoFlash2] where the panel was last laid out (see iZC_VarDock_Layout)
Global iZCVarLayTop.i, iZCVarLayWidth.i, iZCVarLayHeight.i, iZCVarLayDock.i
Global iZCVarHeadCol.i = -1		; [ZC-VarNoFlash] sorted column / direction / list the header texts were last set for
Global iZCVarHeadDesc.i
Global iZCVarHeadList.i
Global iZCVarHeadCompact.i = -1	; [ZC-VarCompact] compact or not, when the header texts were last set
Global Dim giZCVarFullW.i(9)	; [ZC-VarCompact] widths of Procedure / Uses / Line / File / Path to go back to when leaving compact
Global giZCVarMaxDone.i = -1	; [ZC-VarCompact2] the panel width the IDE was last laid out with [ZC-SpeedVarW] (set by iZC_VarDock_Layout() now)
Declare.i iZC_VarDock_Width(iWidth.i)	; [ZC-SpeedVarW] below: ZC_VarDebug_ColumnWidths() uses it first
#ZC_VarNameMaxChars	= 32		; [ZC-VarCompact2] compact view: the Name column at most this many characters wide ...
#ZC_VarTypeMaxChars	= 18		; [ZC-VarCompact2] ... and the Type column this many (longer ones end in "...")
Global sZCVarLastSig.s			; [ZC-VarSpeed2] what the list showed last time, to skip refilling it when nothing changed
Global NewMap sZCStructCache.s()	; [ZC-VarSpeed2] lookup table: LCase(structure) -> its fields (Chr(10) separated, Chr(1) = none found)
Global NewMap iZCOwnCache.i()		; [ZC-VarSpeed2] lookup table: LCase(structure) -> 1 = own (active source), 2 = not
Global NewMap sZCProtoCache.s()		; [ZC-VarProto] lookup table: LCase(type) -> "Prototype Name(...)", Chr(1) = not a prototype
Global sZCNoteFile.s		; [ZC-VarFile] file UpdateVariableViewer() is adding names from right now

Global NewList ZCVarRows.ZC_VarRowData()	; [ZC-VarSort] rows, so they can be sorted and shown again
Global iZCVarSortCol.i		; [ZC-VarSort] column sorted on, see #ZC_VarHeaders$ [ZC-VarInfo]
Global iZCVarSortDesc.i		; [ZC-VarSort] #True = descending
Global iZCVarPopup.i		; [ZC-VarStruct] structure fields popup menu (#PB_Any), 0 = none
Global iZCVarMenuID.i		; [ZC-VarStruct] next menu item number (kept high so it can't clash with the IDE's own)
Global NewMap sZCMenuLink.s()	; [ZC-VarLink] menu item number -> structure name to look up on Microsoft Learn

Procedure ZC_VarDebug_Note(*Item.SourceItem, sShown.s)	; [ZC-VarPrefix] remember a variable's declared type
	Protected sType.s, sKey.s

	If iZCVarDebugWin And FindMapElement(sZCVarFile(), LCase(sShown)) = 0	; [ZC-VarFile] first file it comes from (any item type)
		sZCVarFile(LCase(sShown)) = sZCNoteFile
	EndIf

	Select *VariableViewer\Type	; [ZC-VarType] also note types for Array / List / Map (only Variable gets the prefix)
		Case #ITEM_Variable, #ITEM_Array, #ITEM_LinkedList, #ITEM_Map
		Default
			ProcedureReturn
	EndSelect

	If iZCVarDebugWin
		sType	= StringField(*Item\Type$, 1, Chr(10))	; parsed type only (lowercase), not the guessed one

		If Right(*Item\Name$, 1) = "$"	; [ZC-VarPrefix2] name$ strings are ignored
			sType = ""
		EndIf

		If sType <> ""
			sKey = LCase(sShown)

			If FindMapElement(sZCVarType(), sKey) = 0
				sZCVarType(sKey) = sType
			ElseIf FindString("/" + sZCVarType() + "/", "/" + sType + "/") = 0
				sZCVarType() = sZCVarType() + "/" + sType	; same name declared with another type somewhere
			EndIf

		EndIf

	EndIf

EndProcedure

Procedure.s sZC_PrefixedName(sShown.s, sTypes.s)	; [ZC-VarPrefix] new name, or "" when no change is needed
	Protected sModule.s, sBase.s, sEnd.s, sLetter.s, iPos.i

	If sTypes = "" Or Left(sShown, 1) = "*"	; no declared type, or a pointer
		ProcedureReturn ""
	EndIf

	If FindString(sTypes, "/")
		ProcedureReturn "? types differ: " + sTypes
	EndIf

	sBase	= sShown
	iPos	= FindString(sBase, "::")

	If iPos	; keep any Module:: prefix as it is
		sModule	= Left(sBase, iPos + 1)
		sBase	= Mid(sBase, iPos + 2)
	EndIf

	If Right(sBase, 1) = "$"	; [ZC-VarPrefix2] name$ strings are ignored
		ProcedureReturn ""
	ElseIf Left(sTypes, 2) = "s{"	; fixed string .s{10}
		sLetter	= "s"
		sEnd	= "." + sTypes
	ElseIf Len(sTypes) = 1 And FindString("bacwuliqfds", sTypes)	; predefined types only
		sLetter	= sTypes
		sEnd	= "." + sTypes
	Else
		ProcedureReturn ""	; structure type etc. - not handled
	EndIf

	If sBase = ""
		ProcedureReturn ""
	EndIf

	If Len(sBase) > 1 And FindString("bacwuliqfds", Left(sBase, 1), 1, #PB_String_CaseSensitive) And Mid(sBase, 2, 1) <> LCase(Mid(sBase, 2, 1))
		; already has a type prefix (lowercase letter + capital)

		If Left(sBase, 1) = sLetter
			ProcedureReturn ""	; right prefix - no change
		EndIf

		sBase = Mid(sBase, 2)	; wrong prefix - swap it for the right one
	EndIf

	ProcedureReturn sModule + sLetter + UCase(Left(sBase, 1)) + Mid(sBase, 2) + sEnd
EndProcedure

; [ZC-VarProto] a variable of a Prototype type (e.g. pClose.ProtoClose) was shown as a Structure with
; "no fields found". Returns "Prototype Name(parameters)" when sType is a Prototype in one of the open
; sources, else "". Looked up once per refresh (sZCProtoCache).
Procedure.s sZC_FindPrototype(sType.s)
	Protected *Item.SourceItem
	Protected sKey.s = LCase(sType)
	Protected sFound.s

	If FindMapElement(sZCProtoCache(), sKey)

		If sZCProtoCache() = Chr(1)
			ProcedureReturn ""
		EndIf

		ProcedureReturn sZCProtoCache()
	EndIf

	PushListPosition(FileList())

	ForEach FileList()

		If @FileList() <> *ProjectInfo And FileList()\IsCode

			ForEach FileList()\Parser\Modules()
				*Item = RadixLookupValue(@FileList()\Parser\Modules()\Indexed[#ITEM_Prototype], sType)

				If *Item
					sFound = "Prototype " + *Item\Name$ + *Item\Prototype$
					Break 2
				EndIf

			Next

		EndIf

	Next

	PopListPosition(FileList())

	If sFound = ""
		sZCProtoCache(sKey) = Chr(1)
	Else
		sZCProtoCache(sKey) = sFound
	EndIf

	ProcedureReturn sFound
EndProcedure

Procedure.s sZC_TypeName(sShown.s, sTypes.s)	; [ZC-VarTypeCol] readable type name(s) for the Type column
	Protected sResult.s, sOne.s, sName.s, iPart.i

	If Right(sShown, 1) = "$"	; name$ is always a string
		ProcedureReturn "String"
	EndIf

	If sTypes = ""	; nothing declared: PB's default type
		sTypes = "i"
	EndIf

	For iPart = 1 To CountString(sTypes, "/") + 1	; "s/i" -> "String / Integer"
		sOne = StringField(sTypes, iPart, "/")

		Select sOne
			Case "b" : sName = "Byte"
			Case "a" : sName = "Ascii"
			Case "c" : sName = "Character"
			Case "w" : sName = "Word"
			Case "u" : sName = "Unicode"
			Case "l" : sName = "Long"
			Case "i" : sName = "Integer"
			Case "q" : sName = "Quad"
			Case "f" : sName = "Float"
			Case "d" : sName = "Double"
			Case "s" : sName = "String"
			Default

				If Left(sOne, 2) = "s{"
					sName = "Fixed String " + Mid(sOne, 2)	; s{10} -> Fixed String {10}
				ElseIf sZC_FindPrototype(sOne) <> ""			; [ZC-VarProto] a Prototype, not a Structure
					sName = "Prototype " + sOne
				Else
					sName = "Structure " + sOne	; structure name (parser keeps it lowercase)
				EndIf

		EndSelect

		If sResult <> ""
			sResult = sResult + " / "
		EndIf

		sResult = sResult + sName
	Next iPart

	If Left(sShown, 1) = "*" Or FindString(sShown, "::*")	; pointer (to a structure when one is given)

		If sTypes = "i"
			sResult = "Pointer"
		Else
			sResult = "Pointer to " + sResult
		EndIf

	EndIf

	ProcedureReturn sResult
EndProcedure

; [ZC-VarProcName] added 24/11/2026 - the PB type suffix for the Name column (compact view), from the Type column's words:
; Integer -> .i, Fixed String {10} -> .s{10}, Structure point / Pointer to Structure point -> .point, String / Integer -> .s/.i
; "" for a plain Pointer (its * says it) and for name$ (its $ says String)
Procedure.s sZC_VarSuffix(sName.s, sType.s)
	Protected sResult.s, sOne.s, iPart.i

	If Right(sName, 1) = "$" Or sType = "" Or sType = "Pointer"
		ProcedureReturn ""
	EndIf

	If FindString(sName, ".")	; [ZC-VarTypeOnce2] added 09/12/2026 - the name has its type already ("HomeURL.s"): not "HomeURL.s.s"
		ProcedureReturn ""
	EndIf

	If Left(sType, 11) = "Pointer to "
		sType = Mid(sType, 12)
	EndIf

	sType = ReplaceString(sType, " / ", "/")	; several types (they differ): each one gets a suffix

	For iPart = 1 To CountString(sType, "/") + 1
		sOne = StringField(sType, iPart, "/")

		Select sOne
			Case "Byte"			: sOne = "b"
			Case "Ascii"		: sOne = "a"
			Case "Character"	: sOne = "c"
			Case "Word"			: sOne = "w"
			Case "Unicode"		: sOne = "u"
			Case "Long"			: sOne = "l"
			Case "Integer"		: sOne = "i"
			Case "Quad"			: sOne = "q"
			Case "Float"		: sOne = "f"
			Case "Double"		: sOne = "d"
			Case "String"		: sOne = "s"
			Default

				If Left(sOne, 13) = "Fixed String "
					sOne = "s" + Mid(sOne, 14)		; s{10}
				ElseIf Left(sOne, 10) = "Prototype " Or Left(sOne, 10) = "Structure "
					sOne = Mid(sOne, 11)			; its name
				EndIf

		EndSelect

		If sResult <> ""
			sResult + "/"
		EndIf

		sResult + "." + sOne
	Next iPart

	ProcedureReturn sResult
EndProcedure

Procedure ZC_VarDebug_ScanParser(*Parser.ParserData, sFileKey.s, sFile.s)	; [ZC-VarInfo] walk one file's parsed items: line, uses and scope of every name
	; [ZC-VarJump] was ZC_VarDebug_Scan() for the active source only; now any file
	; [ZC-VarLocal] map key = file + "|" + procedure + "|" + name. Procedure is empty for globals and main code.
	; Inside a procedure a name is the global one only when it is declared Global / Threaded (sZCGlobalSet)
	; or Shared in that procedure; anything else there is a local of that procedure.
	Protected *Item.SourceItem, iLine.i, iEndKeyword.i, iWant.i, iDeclared.i, sKey.s
	Protected sProc.s, sLow.s, sType.s, iInProc.i, iLocal.i	; [ZC-VarLocal]
	Protected NewMap iShared.i()	; [ZC-VarLocal] names made Shared in the current procedure

	If *Parser = 0	; checked on its own before *Parser\ is read
		ProcedureReturn
	EndIf

	If *Parser\SourceItemArray = 0 Or *Parser\SourceItemCount = 0
		ProcedureReturn
	EndIf

	iWant = *VariableViewer\Type
	Parser_FirstItem(*Parser, *Item, iLine)

	While *Item

		Select *Item\Type
			Case #ITEM_Structure, #ITEM_Interface	; skip the fields (same as SortParserData does)

				If *Item\Type = #ITEM_Structure
					iEndKeyword = #KEYWORD_EndStructure
				Else
					iEndKeyword = #KEYWORD_EndInterface
				EndIf

				While *Item\Type <> #ITEM_Keyword Or *Item\Keyword <> iEndKeyword
					Parser_NextItem(*Parser, *Item, iLine)

					If *Item = 0
						Break 2
					EndIf

				Wend

			Case #ITEM_Macro	; skip macro bodies (same as SortParserData does)

				While *Item\Type <> #ITEM_MacroEnd
					Parser_NextItem(*Parser, *Item, iLine)

					If *Item = 0
						Break 2
					EndIf

				Wend

			Case #ITEM_Procedure	; [ZC-VarLocal] entering a procedure
				iInProc	= #True
				sProc	= *Item\Name$
				ClearMap(iShared())

			Case #ITEM_ProcedureEnd	; [ZC-VarLocal] back in the main code
				iInProc	= #False
				sProc	= ""
				ClearMap(iShared())

			Default

				; arrays / lists / maps are used as name(...) which the parser keeps as #ITEM_UnknownBraced
				; [ZC-VarProcs] changed - name(...) counts only when looking at arrays / lists / maps (was: every type
				; but Variable, so the Structure view listed every procedure call as a local), and never when the name is
				; a Procedure / Declare / Macro / Prototype (sZCProcSet, e.g. sCanonicalize(...) inside a Module)
				If *Item\ModulePrefix$ = "" And (*Item\Type = iWant Or (*Item\Type = #ITEM_UnknownBraced And (iWant = #ITEM_Array Or iWant = #ITEM_LinkedList Or iWant = #ITEM_Map) And FindMapElement(sZCProcSet(), LCase(*Item\Name$)) = 0))
					sLow	= LCase(*Item\Name$)	; [ZC-VarLocal]
					iLocal	= #False

					If iInProc

						If *Item\Scope = #SCOPE_SHARED Or *Item\Scope = #SCOPE_GLOBAL Or *Item\Scope = #SCOPE_THREADED
							iShared(sLow) = 1	; from here on it means the global one
						EndIf

						If FindMapElement(iShared(), sLow) = 0 And FindMapElement(sZCGlobalSet(), sLow) = 0
							iLocal = #True
						EndIf

					EndIf

					If iLocal
						sKey = sFileKey + "|" + LCase(sProc) + "|" + sLow	; [ZC-VarLocal] local of this procedure
					Else
						sKey = sFileKey + "||" + sLow						; [ZC-VarLocal] global / main code
					EndIf

					If FindMapElement(ZCVarInfo(), sKey) = 0
						AddMapElement(ZCVarInfo(), sKey)
						ZCVarInfo()\iScope	= #SCOPE_UNKNOWN
						ZCVarInfo()\sName	= *Item\Name$	; [ZC-VarLocal] as first written
						ZCVarInfo()\sFile	= sFile

						If iLocal
							ZCVarInfo()\sProc = sProc
						EndIf

					EndIf

					ZCVarInfo()\iUses + 1
					iDeclared = Bool(*Item\Type <> #ITEM_UnknownBraced And (*Item\Scope <> #SCOPE_UNKNOWN Or StringField(*Item\Type$, 1, Chr(10)) <> ""))

					If ZCVarInfo()\iFirstLine = 0
						ZCVarInfo()\iFirstLine = iLine + 1
					EndIf

					If iDeclared And ZCVarInfo()\iDeclLine = 0
						ZCVarInfo()\iDeclLine = iLine + 1
					EndIf

					If ZCVarInfo()\iScope = #SCOPE_UNKNOWN And *Item\Scope <> #SCOPE_UNKNOWN And (iLocal Or iInProc = #False)	; [ZC-VarLocal] a Shared line doesn't make the global "Shared"
						ZCVarInfo()\iScope = *Item\Scope
					EndIf

					If *Item\Type <> #ITEM_UnknownBraced And ZCVarInfo()\sType = ""	; [ZC-VarLocal] first declared type
						sType = StringField(*Item\Type$, 1, Chr(10))

						If Right(*Item\Name$, 1) = "$"
							sType = "s"
						EndIf

						ZCVarInfo()\sType = sType
					EndIf

				EndIf

		EndSelect

		Parser_NextItem(*Parser, *Item, iLine)
	Wend

	ClearMap(iShared())
EndProcedure

Procedure ZC_VarDebug_CollectGlobals(*Parser.ParserData, sFileKey.s)	; [ZC-VarLocal] note every name declared Global / Threaded in a file
	Protected *Item.SourceItem, iLine.i

	ForEach sZCGlobalSet()	; forget what this file declared last time

		If sZCGlobalSet() = sFileKey
			DeleteMapElement(sZCGlobalSet())
		EndIf

	Next sZCGlobalSet()

	ForEach sZCProcSet()	; [ZC-VarProcs] and the procedure names it had

		If sZCProcSet() = sFileKey
			DeleteMapElement(sZCProcSet())
		EndIf

	Next sZCProcSet()

	If *Parser = 0
		ProcedureReturn
	EndIf

	If *Parser\SourceItemArray = 0 Or *Parser\SourceItemCount = 0
		ProcedureReturn
	EndIf

	Parser_FirstItem(*Parser, *Item, iLine)

	While *Item

		Select *Item\Type
			Case #ITEM_Variable, #ITEM_Array, #ITEM_LinkedList, #ITEM_Map

				If *Item\ModulePrefix$ = "" And (*Item\Scope = #SCOPE_GLOBAL Or *Item\Scope = #SCOPE_THREADED)
					sZCGlobalSet(LCase(*Item\Name$)) = sFileKey
				EndIf

			Case #ITEM_Procedure, #ITEM_Declare, #ITEM_Macro, #ITEM_Prototype	; [ZC-VarProcs] a call to one of these is name(...) too, not a variable
				sZCProcSet(LCase(*Item\Name$)) = sFileKey

		EndSelect

		Parser_NextItem(*Parser, *Item, iLine)
	Wend

EndProcedure

Procedure.s sZC_ScopeName(iScope.i)	; [ZC-VarInfo] #SCOPE_ value in words

	Select iScope
		Case #SCOPE_GLOBAL		: ProcedureReturn "Global"
		Case #SCOPE_THREADED	: ProcedureReturn "Threaded"
		Case #SCOPE_LOCAL		: ProcedureReturn "Protected"
		Case #SCOPE_STATIC		: ProcedureReturn "Static"
		Case #SCOPE_SHARED		: ProcedureReturn "Shared"
	EndSelect

	ProcedureReturn "Main"	; no scope keyword: main code (Define or just used)
EndProcedure

Procedure.i iZC_FindParser(sFile.s)	; [ZC-VarJump] parsed data of an open source or a project file, 0 = not found
	Protected *Result.ParserData, iIndex.i

	If *ActiveSource And *ActiveSource <> *ProjectInfo And LCase(*ActiveSource\FileName$) = LCase(sFile)
		ProcedureReturn @*ActiveSource\Parser
	EndIf

	If sFile = ""	; unsaved file that isn't the active one: can't tell which
		ProcedureReturn 0
	EndIf

	ForEach FileList()	; open sources

		If @FileList() <> *ProjectInfo And LCase(FileList()\FileName$) = LCase(sFile)
			*Result = @FileList()\Parser
			Break
		EndIf

	Next FileList()

	ChangeCurrentElement(FileList(), *ActiveSource)	; important! the IDE expects FileList() on the active source

	If *Result = 0	; project files that aren't open
		iIndex = ListIndex(ProjectFiles())

		ForEach ProjectFiles()

			If LCase(ProjectFiles()\FileName$) = LCase(sFile)

				If ProjectFiles()\Source
					*Result = @ProjectFiles()\Source\Parser
				Else
					*Result = @ProjectFiles()\Parser
				EndIf

				Break
			EndIf

		Next ProjectFiles()

		If iIndex >= 0
			SelectElement(ProjectFiles(), iIndex)	; put it back where it was
		EndIf

	EndIf

	ProcedureReturn *Result
EndProcedure

Procedure ZC_VarDebug_Forget(sFileKey.s)	; [ZC-VarSpeed] drop one file's scan results before it is scanned again

	ForEach ZCVarInfo()

		If Left(MapKey(ZCVarInfo()), Len(sFileKey) + 1) = sFileKey + "|"
			DeleteMapElement(ZCVarInfo())
		EndIf

	Next ZCVarInfo()

EndProcedure

Procedure ZC_VarDebug_Scan()	; [ZC-VarJump] scan every file the listed names come from (each file once)
	; [ZC-VarSpeed] results are kept: only the active file (the one being edited) is scanned every time,
	; other files only the first time, or after the Variable Viewer type changed
	; [ZC-VarLocal] the active file is always included (for its locals), and the Global / Threaded names of
	; every file to scan are collected first, so uses inside procedures go to the right variable
	Protected NewList sToScan.s()
	Protected sFileKey.s, sActive.s, iWant.i, iIndex.i

	ClearMap(iZCFilesNow())

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or *ActiveSource\IsCode = 0
		ProcedureReturn
	EndIf

	iWant	= *VariableViewer\Type + 1	; +1 so 0 means "not scanned yet"
	sActive	= LCase(*ActiveSource\FileName$)

	iZCFilesNow(sActive) = 1	; [ZC-VarLocal]

	AddElement(sToScan())	; the file being edited is always scanned again
	sToScan() = *ActiveSource\FileName$

	ForEach sZCVarFile()
		sFileKey = LCase(sZCVarFile())

		If FindMapElement(iZCFilesNow(), sFileKey) = 0
			iZCFilesNow(sFileKey) = 1

			If FindMapElement(iZCScanned(), sFileKey) = 0 Or iZCScanned() <> iWant
				AddElement(sToScan()) : sToScan() = sZCVarFile()
			EndIf

		EndIf

	Next sZCVarFile()

	ForEach sToScan()	; [ZC-VarLocal] first: who declares what Global
		ZC_VarDebug_CollectGlobals(iZC_FindParser(sToScan()), LCase(sToScan()))
		iZCGlobalsDone(LCase(sToScan())) = 1
	Next sToScan()

	If *ActiveSource\ProjectFile	; [ZC-VarLocal] Globals declared in other project files count too (each file once)
		iIndex = ListIndex(ProjectFiles())

		ForEach ProjectFiles()

			If FindMapElement(iZCGlobalsDone(), LCase(ProjectFiles()\FileName$)) = 0
				iZCGlobalsDone(LCase(ProjectFiles()\FileName$)) = 1

				If ProjectFiles()\Source
					ZC_VarDebug_CollectGlobals(@ProjectFiles()\Source\Parser, LCase(ProjectFiles()\FileName$))
				Else
					ZC_VarDebug_CollectGlobals(@ProjectFiles()\Parser, LCase(ProjectFiles()\FileName$))
				EndIf

			EndIf

		Next ProjectFiles()

		If iIndex >= 0
			SelectElement(ProjectFiles(), iIndex)	; put it back where it was
		EndIf

	EndIf

	ForEach sToScan()	; then the full scans
		sFileKey = LCase(sToScan())
		ZC_VarDebug_Forget(sFileKey)
		ZC_VarDebug_ScanParser(iZC_FindParser(sToScan()), sFileKey, sToScan())
		iZCScanned(sFileKey) = iWant
	Next sToScan()

	ClearList(sToScan())
EndProcedure

Procedure ZC_VarDebug_DoubleClick()	; [ZC-VarInfo] double-click a row: jump to its line in the editor
	Protected iRow.i, iLine.i, sFile.s	; [ZC-VarJump] iLine, sFile

	iRow = GetGadgetState(iZCVarDebugList)
	ZC_VarTip_Hide()			; [ZC-VarTipStale] close the info box first: the jump refreshes the list under it
	iZCVarTipRow	= iRow		; [ZC-VarTipStale] and don't open it again for this row until the mouse moves to another one
	iZCVarTipDone	= iRow		; [ZC-VarTipStale]

	If iRow >= 0 And SelectElement(ZCVarRows(), iRow) And ZCVarRows()\iLine > 0 And *ActiveSource And *ActiveSource <> *ProjectInfo
		iLine	= ZCVarRows()\iLine	; [ZC-VarJump] keep them: switching file refreshes the rows
		sFile	= ZCVarRows()\sFullFile

		If LCase(sFile) <> LCase(*ActiveSource\FileName$)	; [ZC-VarJump] another file: open it / bring it to the front

			If sFile = "" Or LoadSourceFile(sFile, 1, 0) = 0
				ProcedureReturn
			EndIf

		EndIf

		SetActiveWindow(#WINDOW_Main)
		ChangeActiveLine(iLine, -4)		; [ZC-VarJumpArrow] changed - 4th line from the top, as the minimap (was -5: the 5th)
		SetActiveGadget(*ActiveSource\EditorGadget)

		CompilerIf #ZC_Minimap		; [ZC-VarJumpArrow] added - the minimap's fading yellow arrow by the line number
			ZC_MinimapArrowAt(*ActiveSource\EditorGadget, iLine - 1)
		CompilerEndIf

	EndIf

EndProcedure

; [ZC-VarCompact] a column's header text: in compact view the Check column is only a mark, headed "!"
Procedure.s sZC_VarHeadText(iCol.i)
	If giZCVarCompact And iCol = 6
		ProcedureReturn "!"
	EndIf

	ProcedureReturn StringField(#ZC_VarHeaders$, iCol + 1, "|")
EndProcedure

; [ZC-VarCompact] colour of the compact view's check mark: amber = used once (typo?), grey = unused, red = types differ
Procedure.l lZC_VarMarkColor(sCheck.s)
	If FindString(sCheck, "types differ")
		ProcedureReturn RGB(235, 60, 60)
	ElseIf FindString(sCheck, "typo")
		ProcedureReturn RGB(255, 180, 0)
	EndIf

	ProcedureReturn RGB(150, 150, 150)
EndProcedure

; [ZC-VarReadable] added 03/12/2026 - the background the list is drawn on (Tools panel colours, dark mode or the window's)
Procedure.l lZC_VarListBack()
	If ToolsPanelUseColors
		ProcedureReturn ToolsPanelBackColor
	EndIf

	CompilerIf #CompileWindows

		If DarkMode::IsEnabled()
			ProcedureReturn DarkMode::#BackColor
		EndIf

		ProcedureReturn GetSysColor_(#COLOR_WINDOW)
	CompilerElse
		ProcedureReturn RGB(255, 255, 255)
	CompilerEndIf

EndProcedure

; [ZC-VarReadable] added 03/12/2026 - lColor when it reads well on lBack (contrast ratio 3 or more, as for large text),
; else #PB_Default (the panel's own text colour). The editor's syntax colours are made for the editor's background:
; a blue scheme's red numbers on the dark blue panel could hardly be read.
Procedure.l lZC_VarReadable(lColor.l, lBack.l)
	Protected fFore.f, fBack.f, fRatio.f

	If lColor = #PB_Default Or lColor = -1
		ProcedureReturn #PB_Default
	EndIf

	fFore = 0.2126 * Red(lColor) + 0.7152 * Green(lColor) + 0.0722 * Blue(lColor)		; rough luminance 0 - 255
	fBack = 0.2126 * Red(lBack)  + 0.7152 * Green(lBack)  + 0.0722 * Blue(lBack)

	If fFore > fBack
		fRatio = (fFore + 13) / (fBack + 13)
	Else
		fRatio = (fBack + 13) / (fFore + 13)
	EndIf

	If fRatio < 3.0
		ProcedureReturn #PB_Default
	EndIf

	ProcedureReturn lColor
EndProcedure

Procedure ZC_VarDebug_Show()	; [ZC-VarSort] sort the rows on the chosen column and put them in the list
	Protected iOptions.i, iCol.i, sArrow.s, sLine.s, sUses.s	; [ZC-VarInfo] sLine, sUses
	Protected iSel.i, iTopRow.i	; [ZC-VarSpeed] [ZC-VarLinux] unused rcRow.RECT taken out (RECT is Windows only)
	Protected lTypeColor.l	; [ZC-VarTypeColor]
	Protected lListBack.l = lZC_VarListBack()	; [ZC-VarReadable] looked up once for all the rows
	Protected iRow.i, iOldCount.i, iText.i	; [ZC-VarNoFlash]
	Protected Dim aText.s(9)				; [ZC-VarNoFlash] the 10 column texts of a row
	Protected iNeed.i, iFill.i				; [ZC-SpeedVarShow]
	Protected qZCT0.q, qZCT1.q, qZCT2.q		; [ZC-SpeedVarShow] timing: sort / rows / column widths
	Protected bZCNoRedraw.b					; [ZC-SpeedVarShow2] drawing switched off while an empty list is filled
	Protected qZCQ0.q, qZCQ1.q, qZCAddT.q, qZCColT.q, qZCFreq.q	; [ZC-SpeedVarShow2] timing (Windows, #IsDebugMode): adds / colours

	qZCT0 = ElapsedMilliseconds()			; [ZC-SpeedVarShow]

	; [ZC-VarTipStale] the list is being filled again, so the row an info box belongs to may now hold
	; another name (or be gone): close the boxes, and don't reopen one for the row under the
	; mouse until the mouse moves to another row. Before, the box stayed on the screen.
	If iZCVarTipShown
		ZC_VarTip_Hide()
		iZCVarTipDone = iZCVarTipRow
	EndIf

	; [ZC-VarProcName] the Name column's text: compact view has no Procedure column, so a local's procedure follows
	; its name as ProcName() [ZC-VarProcName] 24/11/2026 (was in brackets) - after it, so a long one cut short with "..." still shows the name
	ForEach ZCVarRows()

		; [ZC-VarProcName] changed 24/11/2026 - compact view: written as in PB, name.type -> Procedure() (e.g. T.i -> DoOpen()),
		; a global just name.type (was: Name  (ProcName))
		If giZCVarCompact And ZCVarRows()\sProc <> ""
			ZCVarRows()\sShown = ZCVarRows()\sName + sZC_VarSuffix(ZCVarRows()\sName, ZCVarRows()\sType) + " -> " + ZCVarRows()\sProc + "()"
		ElseIf giZCVarCompact																		; [ZC-VarProcName] added
			ZCVarRows()\sShown = ZCVarRows()\sName + sZC_VarSuffix(ZCVarRows()\sName, ZCVarRows()\sType)
		Else
			ZCVarRows()\sShown = ZCVarRows()\sName
		EndIf

	Next ZCVarRows()

	If iZCVarSortDesc
		iOptions	= #PB_Sort_Descending | #PB_Sort_NoCase
		sArrow		= "  " + Chr($25BC)	; down triangle
	Else
		iOptions	= #PB_Sort_Ascending | #PB_Sort_NoCase
		sArrow		= "  " + Chr($25B2)	; up triangle
	EndIf

	Select iZCVarSortCol	; [ZC-VarFile] [ZC-VarLocal] column order: No. Scope Procedure Name Type Uses Prefixed Check Line File Path
		Case 0	: SortStructuredList(ZCVarRows(), iOptions, OffsetOf(ZC_VarRowData\iNo),		TypeOf(ZC_VarRowData\iNo))
		Case 1	: SortStructuredList(ZCVarRows(), iOptions, OffsetOf(ZC_VarRowData\sShown),		TypeOf(ZC_VarRowData\sShown))	; [ZC-VarOrder] No. Name Type Scope Procedure ...  [ZC-VarProcName] by the text shown (was sName)
		Case 2	: SortStructuredList(ZCVarRows(), iOptions, OffsetOf(ZC_VarRowData\sType),		TypeOf(ZC_VarRowData\sType))
		Case 3	: SortStructuredList(ZCVarRows(), iOptions, OffsetOf(ZC_VarRowData\sScope),		TypeOf(ZC_VarRowData\sScope))
		Case 4	: SortStructuredList(ZCVarRows(), iOptions, OffsetOf(ZC_VarRowData\sProc),		TypeOf(ZC_VarRowData\sProc))
		Case 5	: SortStructuredList(ZCVarRows(), iOptions, OffsetOf(ZC_VarRowData\iUses),		TypeOf(ZC_VarRowData\iUses))
		Case 6	: SortStructuredList(ZCVarRows(), iOptions, OffsetOf(ZC_VarRowData\sCheck),		TypeOf(ZC_VarRowData\sCheck))	; [ZC-VarCols] Prefixed gone, the rest moved up one
		Case 7	: SortStructuredList(ZCVarRows(), iOptions, OffsetOf(ZC_VarRowData\iLine),		TypeOf(ZC_VarRowData\iLine))
		Case 8	: SortStructuredList(ZCVarRows(), iOptions, OffsetOf(ZC_VarRowData\sFile),		TypeOf(ZC_VarRowData\sFile))
		Case 9	: SortStructuredList(ZCVarRows(), iOptions, OffsetOf(ZC_VarRowData\sPath),		TypeOf(ZC_VarRowData\sPath))
	EndSelect

	; [ZC-VarNoFlash] the header texts are only set when the sorting changed (each set repaints the header)
	If iZCVarHeadCol <> iZCVarSortCol Or iZCVarHeadDesc <> iZCVarSortDesc Or iZCVarHeadList <> iZCVarDebugList Or iZCVarHeadCompact <> giZCVarCompact	; [ZC-VarNoFlash] [ZC-VarCompact] or the view changed
		iZCVarHeadCompact	= giZCVarCompact	; [ZC-VarCompact]
		iZCVarHeadCol	= iZCVarSortCol		; [ZC-VarNoFlash]
		iZCVarHeadDesc	= iZCVarSortDesc	; [ZC-VarNoFlash]
		iZCVarHeadList	= iZCVarDebugList	; [ZC-VarNoFlash] a new list after the GUI was rebuilt

		For iCol = 0 To 9	; arrow on the sorted column's header only [ZC-VarCols] 10 columns

			If iCol = iZCVarSortCol
				SetGadgetItemText(iZCVarDebugList, -1, sZC_VarHeadText(iCol) + sArrow, iCol)	; [ZC-VarCompact] was StringField(#ZC_VarHeaders$ ...)
			Else
				SetGadgetItemText(iZCVarDebugList, -1, sZC_VarHeadText(iCol), iCol)			; [ZC-VarCompact]
			EndIf

		Next iCol

	EndIf																												; [ZC-VarNoFlash]

	iSel = GetGadgetState(iZCVarDebugList)	; [ZC-VarSpeed] keep the selected row and the scroll position

	; [ZC-VarNoFlash] changed: the rows are updated in place - only texts and colours that changed are set,
	; extra rows are added or removed at the end. Before, the list was emptied and filled again, and
	; the whole panel was repainted (a flash) every time, e.g. after a double-click jump to a line.
	; It also keeps the scroll position by itself now.
	; [ZC-VarNoFlash4] changed: no WM_SETREDRAW #False any more. Windows handles it by treating the list as
	; hidden, and while it is "hidden" it shows as a black hole - the blank panel while a new file's
	; variables were put in. It isn't needed: nothing is painted while this loop runs, so all the
	; changed rows are painted together afterwards anyway (double buffered, see ZC_VarDock_Create).

	iOldCount = CountGadgetItems(iZCVarDebugList)	; [ZC-VarNoFlash]

	; [ZC-SpeedVarShow] added 23/11/2026 - the cell cache: room for every row, and when it doesn't belong to this list
	; (GUI rebuilt, or the list was cleared elsewhere) the rows already there are read from the list once
	iNeed = ListSize(ZCVarRows())

	If iNeed < iOldCount
		iNeed = iOldCount
	EndIf

	If ArraySize(gsZCVarCell(), 2) < iNeed
		ReDim gsZCVarCell(9, iNeed)
		ReDim glZCVarCellColor(2, iNeed)
	EndIf

	If giZCVarCellList <> iZCVarDebugList Or giZCVarCellRows <> iOldCount

		For iRow = 0 To iOldCount - 1

			For iText = 0 To 9
				gsZCVarCell(iText, iRow) = GetGadgetItemText(iZCVarDebugList, iRow, iText)
			Next iText

			For iFill = 0 To 2
				glZCVarCellColor(iFill, iRow) = -2	; not known: set it
			Next iFill

		Next iRow

		giZCVarCellList = iZCVarDebugList
	EndIf

	qZCT1 = ElapsedMilliseconds()	; [ZC-SpeedVarShow]

	; [ZC-SpeedVarShow2] added 23/11/2026 - the list is empty (first fill, e.g. at start-up): no drawing until all rows
	; are in. Not done when it has rows ([ZC-VarNoFlash4]: then Windows shows it as a black hole while it is off).
	CompilerIf #CompileWindows

		If iOldCount = 0 And ListSize(ZCVarRows()) > 50
			SendMessage_(GadgetID(iZCVarDebugList), #WM_SETREDRAW, #False, 0)
			bZCNoRedraw = #True
		EndIf

		CompilerIf #IsDebugMode
			QueryPerformanceFrequency_(@qZCFreq)
		CompilerEndIf

	CompilerEndIf

	ForEach ZCVarRows()
		iRow	= ListIndex(ZCVarRows())	; [ZC-VarNoFlash]
		sLine	= ""	; [ZC-VarInfo] blank instead of 0 for names not in the active source
		sUses	= ""

		If ZCVarRows()\iLine
			sLine = Str(ZCVarRows()\iLine)
		EndIf

		If ZCVarRows()\iUses
			sUses = Str(ZCVarRows()\iUses)
		EndIf

		; [ZC-VarTypeCol] [ZC-VarInfo] [ZC-VarFile] [ZC-VarLocal] [ZC-VarCols] 10 columns (no Prefixed) [ZC-VarOrder] Name, Type, Scope, Procedure
		aText(0)	= Str(ZCVarRows()\iNo)
		aText(1)	= ZCVarRows()\sShown		; [ZC-VarProcName] was \sName
		aText(2)	= ZCVarRows()\sType
		aText(3)	= ZCVarRows()\sScope
		aText(4)	= ZCVarRows()\sProc
		aText(5)	= sUses
		aText(6)	= ZCVarRows()\sCheck

		If giZCVarCompact And aText(6) <> ""		; [ZC-VarCompact] only a mark: the words are in the hover box
			aText(6) = Chr($25CF)
		EndIf
		aText(7)	= sLine
		aText(8)	= ZCVarRows()\sFile
		aText(9)	= ZCVarRows()\sPath

		If iRow < iOldCount		; [ZC-VarNoFlash] an existing row: only what changed

			For iText = 0 To 9

				If gsZCVarCell(iText, iRow) <> aText(iText)		; [ZC-SpeedVarShow] was GetGadgetItemText(iZCVarDebugList, iRow, iText) <> aText(iText)
					SetGadgetItemText(iZCVarDebugList, iRow, aText(iText), iText)
					gsZCVarCell(iText, iRow) = aText(iText)		; [ZC-SpeedVarShow]
				EndIf

			Next iText

		Else

			CompilerIf #IsDebugMode And #CompileWindows		; [ZC-SpeedVarShow2] timing
				QueryPerformanceCounter_(@qZCQ0)
			CompilerEndIf

			AddGadgetItem(iZCVarDebugList, -1, aText(0) + #LF$ + aText(1) + #LF$ + aText(2) + #LF$ + aText(3) + #LF$ + aText(4) + #LF$ +
			                                   aText(5) + #LF$ + aText(6) + #LF$ + aText(7) + #LF$ + aText(8) + #LF$ + aText(9))

			CompilerIf #IsDebugMode And #CompileWindows		; [ZC-SpeedVarShow2] timing
				QueryPerformanceCounter_(@qZCQ1)
				qZCAddT + (qZCQ1 - qZCQ0)
			CompilerEndIf

			For iText = 0 To 9								; [ZC-SpeedVarShow] a new row: its texts and the normal colours
				gsZCVarCell(iText, iRow) = aText(iText)		; [ZC-SpeedVarShow]
			Next iText										; [ZC-SpeedVarShow]

			For iFill = 0 To 2								; [ZC-SpeedVarShow]
				glZCVarCellColor(iFill, iRow) = #PB_Default	; [ZC-SpeedVarShow]
			Next iFill										; [ZC-SpeedVarShow]

		EndIf

		; [ZC-VarTypeColor] Name and Type in the editor's own syntax colours (Preferences > Colors), Check in the bad-brace colour
		lTypeColor = -1

		Select Left(ZCVarRows()\sType, 3)
			Case "Poi"	: lTypeColor = Colors(#COLOR_Pointer)\DisplayValue		; Pointer / Pointer to ...
			Case "Str"	: lTypeColor = Colors(#COLOR_String)\DisplayValue		; String / Structure: told apart below
			Case "Fix"	: lTypeColor = Colors(#COLOR_String)\DisplayValue		; Fixed String
			Case ""		: lTypeColor = -1										; no type shown (constants etc.)
			Default		: lTypeColor = Colors(#COLOR_Number)\DisplayValue		; Byte, Long, Integer, Quad, Float, Double ...
		EndSelect

		If Left(ZCVarRows()\sType, 9) = "Structure"
			lTypeColor = Colors(#COLOR_Structure)\DisplayValue
		EndIf

		; [ZC-VarNoFlash] changed: the colour is always set (a reused row may have had another one): #PB_Default = normal
		If lTypeColor = -1							; [ZC-VarNoFlash]
			lTypeColor = #PB_Default				; [ZC-VarNoFlash]
		EndIf										; [ZC-VarNoFlash]

		lTypeColor = lZC_VarReadable(lTypeColor, lListBack)	; [ZC-VarReadable] the panel's own text colour if it wouldn't read

		CompilerIf #IsDebugMode And #CompileWindows		; [ZC-SpeedVarShow2] timing
			QueryPerformanceCounter_(@qZCQ0)
		CompilerEndIf

		; [ZC-SpeedVarShow] changed 23/11/2026 - each colour only set when it differs from the one the row has (was: always)
		If glZCVarCellColor(0, iRow) <> lTypeColor
			SetGadgetItemColor(iZCVarDebugList, iRow, #PB_Gadget_FrontColor, lTypeColor, 1)	; Name
			glZCVarCellColor(0, iRow) = lTypeColor
		EndIf

		If glZCVarCellColor(1, iRow) <> lTypeColor
			SetGadgetItemColor(iZCVarDebugList, iRow, #PB_Gadget_FrontColor, lTypeColor, 2)	; Type
			glZCVarCellColor(1, iRow) = lTypeColor
		EndIf

		If ZCVarRows()\sCheck <> "" And giZCVarCompact		; [ZC-VarCompact] the mark's colour says what kind
			lTypeColor = lZC_VarMarkColor(ZCVarRows()\sCheck)						; [ZC-SpeedVarShow] (lTypeColor reused for the Check colour)
		ElseIf ZCVarRows()\sCheck <> ""
			lTypeColor = Colors(#COLOR_BadBrace)\DisplayValue						; [ZC-SpeedVarShow] Check
		Else
			lTypeColor = #PB_Default												; [ZC-SpeedVarShow] [ZC-VarNoFlash]
		EndIf

		If glZCVarCellColor(2, iRow) <> lTypeColor									; [ZC-SpeedVarShow]
			SetGadgetItemColor(iZCVarDebugList, iRow, #PB_Gadget_FrontColor, lTypeColor, 6)
			glZCVarCellColor(2, iRow) = lTypeColor
		EndIf

		CompilerIf #IsDebugMode And #CompileWindows		; [ZC-SpeedVarShow2] timing
			QueryPerformanceCounter_(@qZCQ1)
			qZCColT + (qZCQ1 - qZCQ0)
		CompilerEndIf

	Next ZCVarRows()

	; [ZC-SpeedVarShow2] added - all rows in: drawing on again, and the whole list painted once
	CompilerIf #CompileWindows

		If bZCNoRedraw
			SendMessage_(GadgetID(iZCVarDebugList), #WM_SETREDRAW, #True, 0)
			InvalidateRect_(GadgetID(iZCVarDebugList), 0, #True)
		EndIf

	CompilerEndIf

	qZCT2 = ElapsedMilliseconds()	; [ZC-SpeedVarShow]

	; [ZC-VarNoFlash] rows left over from a longer list
	For iRow = iOldCount - 1 To ListSize(ZCVarRows()) Step -1
		RemoveGadgetItem(iZCVarDebugList, iRow)
	Next iRow

	giZCVarCellRows = ListSize(ZCVarRows())	; [ZC-SpeedVarShow] the rows the list (and the cache) has now

	ZC_VarDebug_ColumnWidths()	; [ZC-VarCols] fit the columns to what is in them now

	; [ZC-SpeedVarShow] added 23/11/2026 - where the time goes (%TEMP%\ZC-VarViewer.txt, #IsDebugMode only)
	CompilerIf #IsDebugMode
		ZC_DebugLog("VarViewer", "  show: " + Str(giZCVarCellRows) + " rows,  sort+cache " + Str(qZCT1 - qZCT0) + " ms,  rows " + Str(qZCT2 - qZCT1) + " ms,  widths " + Str(ElapsedMilliseconds() - qZCT2) + " ms")

		CompilerIf #CompileWindows		; [ZC-SpeedVarShow2] the rows split: adding them / setting colours (redraw off: yes/no)
			If qZCFreq
				ZC_DebugLog("VarViewer", "        adds " + Str(qZCAddT * 1000 / qZCFreq) + " ms,  colours " + Str(qZCColT * 1000 / qZCFreq) + " ms,  redraw off " + StringField("no,yes", 1 + bZCNoRedraw, ","))
			EndIf
		CompilerEndIf

	CompilerEndIf

	If iSel >= 0 And iSel < CountGadgetItems(iZCVarDebugList) And GetGadgetState(iZCVarDebugList) <> iSel	; [ZC-VarSpeed] [ZC-VarNoFlash] only if it moved
		SetGadgetState(iZCVarDebugList, iSel)
	EndIf

	; [ZC-VarNoFlash4] no WM_SETREDRAW #True / repaint here either: only the rows that changed repaint

	FreeArray(aText())	; [ZC-VarNoFlash]

EndProcedure

; [ZC-VarPick] 2026-11-03 added ---------------------------------------------------------------
; A name selected in the editor, or a shape clicked in the Flow Chart, selects that variable's whole
; row in the Variable Viewer panel and scrolls it to the 6th row from the top.

; [ZC-VarPick] the name as it is compared: lower case, without * $ # () and the type (.i .s ...)
Procedure.s sZC_VarPickKey(sName.s)
	Protected iDot.i

	sName	= LCase(Trim(sName))
	sName	= RemoveString(sName, "*")
	sName	= RemoveString(sName, "()")
	sName	= RemoveString(sName, "$")
	sName	= RemoveString(sName, "#")		; a constant picked without its #
	iDot	= FindString(sName, ".")

	If iDot > 1
		sName = Left(sName, iDot - 1)
	EndIf

	ProcedureReturn sName
EndProcedure


; [ZC-VarPick] #True when sKey is one name (letters, digits, _ # and module ::), not a piece of code
Procedure.i iZC_VarPickIsName(sKey.s)
	Protected iPos.i, sChar.s

	If sKey = "" Or Len(sKey) > 80
		ProcedureReturn #False
	EndIf

	For iPos = 1 To Len(sKey)
		sChar = Mid(sKey, iPos, 1)

		If FindString("abcdefghijklmnopqrstuvwxyz0123456789_#:", sChar) = 0
			ProcedureReturn #False
		EndIf

	Next

	ProcedureReturn Bool(FindString("0123456789", Left(sKey, 1)) = 0)	; not a number
EndProcedure


; [ZC-VarPick] select the row of sName and scroll it 6th from the top. sFile / iLine say where the name
; was picked: same-named locals are told apart by taking the row of that file declared nearest above
; iLine. Returns #True when a row was found.
Procedure.i iZC_VarPick(sName.s, sFile.s = "", iLine.i = 0)
	Protected sKey.s, sRowFile.s, iBest.i, iBestScore.i, iScore.i, iTarget.i

	If iZCVarDebugWin = 0 Or IsGadget(iZCVarDebugList) = 0
		ProcedureReturn #False
	EndIf

	sKey = sZC_VarPickKey(sName)

	If iZC_VarPickIsName(sKey) = #False
		ProcedureReturn #False
	EndIf

	sFile		= LCase(sFile)
	iBest		= -1
	iBestScore	= -1

	ForEach ZCVarRows()

		If sZC_VarPickKey(ZCVarRows()\sName) = sKey
			sRowFile	= LCase(ZCVarRows()\sFullFile)
			iScore		= 0

			If sRowFile = "" And *ActiveSource And *ActiveSource <> *ProjectInfo
				sRowFile = LCase(*ActiveSource\FileName$)		; not known = the active source
			EndIf

			If sFile <> "" And sRowFile = sFile
				iScore = 1

				If iLine > 0 And ZCVarRows()\iLine > 0 And ZCVarRows()\iLine <= iLine
					iScore = 2 + ZCVarRows()\iLine				; the nearest declaration above wins
				EndIf

			EndIf

			If iScore > iBestScore
				iBestScore	= iScore
				iBest		= ListIndex(ZCVarRows())		; the list shows ZCVarRows() in this order
			EndIf

		EndIf

	Next ZCVarRows()

	If iBest < 0 Or iBest >= CountGadgetItems(iZCVarDebugList)
		ProcedureReturn #False
	EndIf

	If GetGadgetState(iZCVarDebugList) <> iBest
		SetGadgetState(iZCVarDebugList, iBest)
	EndIf

	; 6th row from the top (or as near as the list allows)
	iTarget = iBest - 5

	If iTarget < 0
		iTarget = 0
	EndIf

	CompilerIf #CompileWindows
		Protected iTop.i, iRowH.i, rcItem.RECT

		iTop			= SendMessage_(GadgetID(iZCVarDebugList), #LVM_GETTOPINDEX, 0, 0)
		rcItem\left	= #LVIR_BOUNDS

		If SendMessage_(GadgetID(iZCVarDebugList), #LVM_GETITEMRECT, iBest, @rcItem)
			iRowH = rcItem\bottom - rcItem\top
		EndIf

		If iRowH > 0 And iTop <> iTarget
			SendMessage_(GadgetID(iZCVarDebugList), #LVM_SCROLL, 0, (iTarget - iTop) * iRowH)
			InvalidateRect_(GadgetID(iZCVarDebugList), 0, #False)	; the dark theme's grid lines with it
		EndIf
	CompilerEndIf

	ProcedureReturn #True
EndProcedure


; [ZC-VarPick] a Flow Chart shape was clicked: pick the first name in its code that is in the list
Procedure ZC_VarPickFromText(sText.s, sFile.s, iLine.i)
	Protected iPos.i, sChar.s, sWord.s

	sText + " "

	For iPos = 1 To Len(sText)
		sChar = Mid(sText, iPos, 1)

		If FindString("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_#*$", sChar)
			sWord + sChar
		ElseIf sChar = ":" And Mid(sText, iPos + 1, 1) = ":"
			sWord + "::"
			iPos + 1
		Else

			If sWord <> ""

				If iZC_VarPick(sWord, sFile, iLine)
					ProcedureReturn
				EndIf

				sWord = ""
			EndIf

		EndIf

	Next

EndProcedure


Procedure ZC_VarDebug_HeaderClick()	; [ZC-VarSort] header clicked: same column flips the order, new column starts ascending
	Protected iCol.i

	iCol = GetGadgetAttribute(iZCVarDebugList, #PB_ListIcon_ClickedColumn)

	If iCol = iZCVarSortCol
		iZCVarSortDesc ! 1
	Else
		iZCVarSortCol	= iCol
		iZCVarSortDesc	= #False
	EndIf

	ZC_VarDebug_Show()
EndProcedure

Procedure.i iZC_IsBasicType(sType.s)	; [ZC-VarStruct] #True for "", b a c w u l i q f d s and s{n}

	If sType = "" Or Left(sType, 2) = "s{" Or (Len(sType) = 1 And FindString("bacwuliqfds", sType))
		ProcedureReturn #True
	EndIf

	ProcedureReturn #False
EndProcedure

Procedure.i iZC_IsOwnStructure(sStruct.s)	; [ZC-VarLink] #True when the structure is defined in the active source
	Protected iFound.i

	If *ActiveSource And *ActiveSource <> *ProjectInfo

		ForEach *ActiveSource\Parser\Modules()

			If RadixLookupValue(@*ActiveSource\Parser\Modules()\Indexed[#ITEM_Structure], sStruct)
				iFound = #True
				Break
			EndIf

		Next *ActiveSource\Parser\Modules()

	EndIf

	ProcedureReturn iFound
EndProcedure

Procedure ZC_VarDebug_MenuClick()	; [ZC-VarLink] a "Look up ... on Microsoft Learn" item was clicked

	If FindMapElement(sZCMenuLink(), Str(EventMenu()))
		OpenWebBrowser("https://learn.microsoft.com/en-us/search/?terms=" + URLEncoder(sZCMenuLink() + " structure"))
	EndIf

EndProcedure

Procedure ZC_VarDebug_AddLink(sStruct.s)	; [ZC-VarLink] add the look-up item for a structure (not for our own ones)

	If iZC_IsOwnStructure(sStruct) = #False
		iZCVarMenuID + 1
		MenuItem(iZCVarMenuID, "Look up " + UCase(sStruct) + " on Microsoft Learn")
		sZCMenuLink(Str(iZCVarMenuID)) = UCase(sStruct)
		BindMenuEvent(iZCVarPopup, iZCVarMenuID, @ZC_VarDebug_MenuClick())
		MenuBar()
	EndIf

EndProcedure

Procedure ZC_VarDebug_AddFields(sStruct.s, iDepth.i)	; [ZC-VarStruct] add a structure's fields to the open popup menu
	Protected NewList sFields.s(), NewList sSub.s()
	Protected sEntry.s, sFieldType.s

	If sZC_FindPrototype(sStruct) <> ""	; [ZC-VarProto] a Prototype: just its declaration
		iZCVarMenuID + 1
		MenuItem(iZCVarMenuID, sZC_FindPrototype(sStruct))
		DisableMenuItem(iZCVarPopup, iZCVarMenuID, #True)
		ProcedureReturn
	EndIf

	If iDepth > 1	; [ZC-VarLink] submenus get their own look-up item at the top
		ZC_VarDebug_AddLink(sStruct)
	EndIf

	If FindStructure(sStruct, sFields()) = #False Or ListSize(sFields()) = 0
		iZCVarMenuID + 1
		MenuItem(iZCVarMenuID, "(no fields found)")
		DisableMenuItem(iZCVarPopup, iZCVarMenuID, #True)
	Else

		ForEach sFields()
			sEntry		= Trim(ReplaceString(sFields(), Chr(9), " "))	; e.g.  left.l   *next.node   Array cells.i(10)
			sFieldType	= LCase(StructureFieldType(sFields()))
			iZCVarMenuID + 1

			If iDepth < 4 And iZC_IsBasicType(sFieldType) = #False And FindStructure(sFieldType, sSub()) And ListSize(sSub()) > 0
				OpenSubMenu(sEntry)	; field is a structure too: its fields go in a submenu
				ZC_VarDebug_AddFields(sFieldType, iDepth + 1)
				CloseSubMenu()
			Else
				MenuItem(iZCVarMenuID, sEntry)
			EndIf

		Next sFields()

	EndIf

	ClearList(sFields())	; free the entries (Protected lists themselves go when the procedure ends)
	ClearList(sSub())
EndProcedure

Procedure ZC_VarDebug_RightClick()	; [ZC-VarStruct] right-click a structured var: popup with its structure's fields
	Protected iRow.i, sStruct.s

	ZC_VarTip_Hide()	; [ZC-VarTip] the menu takes over
	iRow = GetGadgetState(iZCVarDebugList)

	If iRow < 0 Or SelectElement(ZCVarRows(), iRow) = 0	; rows are in the same order as the list
		ProcedureReturn
	EndIf

	sStruct = StringField(ZCVarRows()\sRawType, 1, "/")	; first type if it has more than one

	If iZC_IsBasicType(sStruct)
		ProcedureReturn	; not a structure - no menu
	EndIf

	If iZCVarPopup And IsMenu(iZCVarPopup)
		FreeMenu(iZCVarPopup)
	EndIf

	ClearMap(sZCMenuLink())	; [ZC-VarLink]

	iZCVarMenuID	= 60000
	iZCVarPopup		= CreatePopupMenu(#PB_Any)

	If iZCVarPopup
		iZCVarMenuID + 1
		MenuItem(iZCVarMenuID, Chr($25A0) + "  Structure " + sStruct)	; heading [ZC-VarStruct2] left enabled (disabled grey was hard to read), square marks it
		MenuBar()
		ZC_VarDebug_AddLink(sStruct)	; [ZC-VarLink]
		ZC_VarDebug_AddFields(sStruct, 1)
		DisplayPopupMenu(iZCVarPopup, WindowID(#WINDOW_Main))	; [ZC-VarDock] was WindowID(iZCVarDebugWin)
	EndIf

EndProcedure

Procedure.i iZC_TextWidth(sText.s)	; [ZC-VarCols] width of a text in the list's own font, in pixels
	Protected iWidth.i, iFont.i		; [ZC-SpeedVarShow] iWidth moved up here (both OSes use it now)

	; [ZC-SpeedVarShow] added 23/11/2026 - each text measured once per font (was: every row, every refill - on Linux a
	; CreateImage + StartDrawing for each text). Emptied when the font changes, or if it ever gets very big.
	iFont = GetGadgetFont(iZCVarDebugList)

	If iFont <> giZCTextWFont Or MapSize(giZCTextW()) > 20000
		ClearMap(giZCTextW())
		giZCTextWFont = iFont
	EndIf

	If FindMapElement(giZCTextW(), sText)
		ProcedureReturn giZCTextW()
	EndIf

	CompilerIf #CompileWindows	; [ZC-VarLinux]
		Protected szZCText.SIZE		; [ZC-SpeedVarShow2]

		; [ZC-SpeedVarShow2] changed 23/11/2026 - measured on the DC ZC_VarDebug_ColumnWidths() holds (same font, same
		; width as LVM_GETSTRINGWIDTH, but no window message + new DC for every text); the message when there is none
		If giZCTextDC And GetTextExtentPoint32_(giZCTextDC, @sText, Len(sText), @szZCText)
			iWidth = szZCText\cx
		Else
			iWidth = SendMessage_(GadgetID(iZCVarDebugList), #LVM_GETSTRINGWIDTH, 0, @sText)	; [ZC-SpeedVarShow] was ProcedureReturn ...
		EndIf

	CompilerElse	; [ZC-VarLinux] Linux / macOS: measure it with the list's font
		Protected iImg.i = CreateImage(#PB_Any, 1, 1)	; [ZC-SpeedVarShow] iWidth declared above

		If iImg

			If StartDrawing(ImageOutput(iImg))
				DrawingFont(iFont)	; [ZC-SpeedVarShow] was GetGadgetFont(iZCVarDebugList)
				iWidth = TextWidth(sText)
				StopDrawing()
			EndIf

			FreeImage(iImg)
		EndIf

	CompilerEndIf

	giZCTextW(sText) = iWidth		; [ZC-SpeedVarShow] kept for next time
	ProcedureReturn iWidth			; [ZC-SpeedVarShow] (was inside each CompilerIf branch)
EndProcedure

Procedure.i iZC_ColWidth(iCol.i, sWidest.s)	; [ZC-VarCols] wide enough for sWidest and for the header with its sort arrow
	Protected iWidth.i, iHead.i

	iWidth	= iZC_TextWidth(sWidest)
	iHead	= iZC_TextWidth(sZC_VarHeadText(iCol) + "  " + Chr($25B2))	; [ZC-VarCompact2] the header as shown (was StringField(#ZC_VarHeaders$ ...): "Check" made the "!" column wide)

	If iHead > iWidth
		iWidth = iHead
	EndIf

	ProcedureReturn iWidth + DesktopScaledX(14)	; cell margins
EndProcedure

; [ZC-VarCompact2] compact view: the widest the panel may be - its columns side by side plus the scroll bar, so no
; empty space is left on the right; 0 = no limit (all columns shown, or no list yet). In the panel's own units.
Procedure.i iZC_VarCompactMaxW()
	Protected iCol.i, iSum.i

	If giZCVarCompact = 0 Or IsGadget(iZCVarDebugList) = 0
		ProcedureReturn 0
	EndIf

	CompilerIf #PB_Compiler_OS = #PB_OS_Windows		; real pixels, then back to the units the panel is laid out in
		; [ZC-VarCompact3] changed: the list's own frame and scroll bar measured (window rect - client rect) instead of
		; a guessed scroll bar + edges (too wide: the dark list shows no scroll bar when the rows fit), and pixels
		; turned into the panel's units by the list's own ratio instead of DesktopUnscaledX()
		Protected rcWin.RECT, rcClient.RECT, iWinW.i

		For iCol = 0 To 9
			iSum + SendMessage_(GadgetID(iZCVarDebugList), #LVM_GETCOLUMNWIDTH, iCol, 0)
		Next iCol

		GetWindowRect_(GadgetID(iZCVarDebugList), @rcWin)
		GetClientRect_(GadgetID(iZCVarDebugList), @rcClient)
		iWinW = rcWin\right - rcWin\left

		If iWinW <= 0 Or GadgetWidth(iZCVarDebugList) <= 0
			ProcedureReturn 0		; not laid out yet: no limit this time
		EndIf

		iSum + iWinW - (rcClient\right - rcClient\left)
		ProcedureReturn (iSum * GadgetWidth(iZCVarDebugList) + iWinW - 1) / iWinW		; rounded up
	CompilerElse

		For iCol = 0 To 9
			iSum + GetGadgetItemAttribute(iZCVarDebugList, 0, #PB_ListIcon_ColumnWidth, iCol)
		Next iCol

		ProcedureReturn iSum + 24
	CompilerEndIf

EndProcedure

; [ZC-VarNoFlash5] a column's width is only set when it differs: every width change makes the list
; erase and repaint itself completely (the blank after the rows were filled)
; bFit (Name / Type): it grows at once, but only shrinks when it would be clearly narrower, so going
; from file to file doesn't change it (and repaint everything) for a few pixels
Procedure ZC_VarDebug_SetWidth(iCol.i, iWidth.i, bFit.i = #False)
	Protected iNow.i = GetGadgetItemAttribute(iZCVarDebugList, 0, #PB_ListIcon_ColumnWidth, iCol)

	If bFit

		If iWidth > iNow Or iWidth < iNow - DesktopScaledX(40)
			SetGadgetItemAttribute(iZCVarDebugList, 0, #PB_ListIcon_ColumnWidth, iWidth, iCol)
		EndIf

	ElseIf iNow <> iWidth
		SetGadgetItemAttribute(iZCVarDebugList, 0, #PB_ListIcon_ColumnWidth, iWidth, iCol)
	EndIf

EndProcedure

Procedure ZC_VarDebug_ColumnWidths()	; [ZC-VarCols] fixed widths from the longest text a column can hold, Name / Type fit their contents,
	; Procedure / File / Path are left alone so they keep the width you drag them to
	Protected iMaxCheck.i
	Protected sWidestName.s, sWidestType.s			; [ZC-VarNoFlash5]
	Protected iNameW.i, iTypeW.i, iW.i				; [ZC-VarNoFlash5]
	Protected iCol.i								; [ZC-VarCompact]
	Protected iZCOldFont.i							; [ZC-SpeedVarShow2]

	If IsGadget(iZCVarDebugList) = 0
		ProcedureReturn
	EndIf

	; [ZC-SpeedVarShow2] added 23/11/2026 - one DC with the list's font for all the measuring below (released further down)
	CompilerIf #CompileWindows
		giZCTextDC = GetDC_(GadgetID(iZCVarDebugList))

		If giZCTextDC
			iZCOldFont = SelectObject_(giZCTextDC, SendMessage_(GadgetID(iZCVarDebugList), #WM_GETFONT, 0, 0))
		EndIf

	CompilerEndIf

	; [ZC-VarNoFlash5] changed: ZC_VarDebug_SetWidth() (only when different) instead of SetGadgetItemAttribute()
	ZC_VarDebug_SetWidth(0, iZC_ColWidth(0, "00000"))		; No.: 5 digits
	ZC_VarDebug_SetWidth(3, iZC_ColWidth(3, "Protected"))	; [ZC-VarOrder] now column 3	; Scope: longest word used (Protected / Threaded / Global / Static / Shared / Local / Main)

	; [ZC-VarCompact] compact view: Procedure, Uses, Line, File and Path at width 0 (their widths kept to go back to),
	; Check only as wide as its mark
	If giZCVarCompact

		For iCol = 4 To 9

			If iCol <> 6
				iW = GetGadgetItemAttribute(iZCVarDebugList, 0, #PB_ListIcon_ColumnWidth, iCol)

				If iW > 0
					giZCVarFullW(iCol) = iW
				EndIf

				ZC_VarDebug_SetWidth(iCol, 0)
			EndIf

		Next iCol

		ZC_VarDebug_SetWidth(6, iZC_ColWidth(6, Chr($25CF)))
	Else

		For iCol = 4 To 9	; [ZC-VarCompact] coming back from compact: the widths they had

			If iCol <> 6 And GetGadgetItemAttribute(iZCVarDebugList, 0, #PB_ListIcon_ColumnWidth, iCol) = 0 And giZCVarFullW(iCol) > 0
				ZC_VarDebug_SetWidth(iCol, giZCVarFullW(iCol))
			EndIf

		Next iCol

		ZC_VarDebug_SetWidth(5, iZC_ColWidth(5, "00000"))		; Uses: 5 digits
		ZC_VarDebug_SetWidth(7, iZC_ColWidth(7, "000000"))		; Line: 6 digits

		iMaxCheck = iZC_ColWidth(6, "types differ, unused (declared, never used)")	; Check: longest text it can show

		ZC_VarDebug_SetWidth(6, iMaxCheck)
	EndIf

	; Name, Type: as wide as their longest entry (or the header)
	; [ZC-VarNoFlash5] changed: measured here (was #LVSCW_AUTOSIZE_USEHEADER, which resizes - and so
	; repaints the whole list - every time, even when the width stays the same)
	PushListPosition(ZCVarRows())

	ForEach ZCVarRows()
		iW = iZC_TextWidth(ZCVarRows()\sShown)		; [ZC-VarProcName] the text shown (was \sName)

		If iW > iNameW
			iNameW		= iW
			sWidestName	= ZCVarRows()\sShown
		EndIf

		iW = iZC_TextWidth(ZCVarRows()\sType)

		If iW > iTypeW
			iTypeW		= iW
			sWidestType	= ZCVarRows()\sType
		EndIf

	Next ZCVarRows()

	PopListPosition(ZCVarRows())

	If ListSize(ZCVarRows())
		iNameW	= iZC_ColWidth(1, sWidestName)		; [ZC-VarCompact2] measured into variables first, so they can be capped
		iTypeW	= iZC_ColWidth(2, sWidestType)

		If giZCVarCompact	; [ZC-VarCompact2] capped: a very long name / type ends in "..." (all of it is in the hover box)
			iW = iZC_ColWidth(1, LSet("", #ZC_VarNameMaxChars, "0"))

			If iNameW > iW
				iNameW = iW
			EndIf

			iW = iZC_ColWidth(2, LSet("", #ZC_VarTypeMaxChars, "0"))

			If iTypeW > iW
				iTypeW = iW
			EndIf

		EndIf

		ZC_VarDebug_SetWidth(1, iNameW, #True)	; [ZC-VarOrder] Name now column 1
		ZC_VarDebug_SetWidth(2, iTypeW, #True)	; [ZC-VarOrder] Type now column 2
	EndIf

	; [ZC-SpeedVarShow2] added - measuring done: the DC back (iZC_TextWidth() uses the window message again without it)
	CompilerIf #CompileWindows

		If giZCTextDC
			SelectObject_(giZCTextDC, iZCOldFont)
			ReleaseDC_(GadgetID(iZCVarDebugList), giZCTextDC)
			giZCTextDC = 0
		EndIf

	CompilerEndIf

	; [ZC-VarCompact2] the columns' total width changed: lay the IDE out again so the panel fits them (once per change)
	If giZCVarCompact And iZCVarDebugWin And ListSize(ZCVarRows())	; (not while the GUI is still being made: no rows yet)
		iW = iZC_VarDock_Width(iZCVarDockTotal)		; [ZC-SpeedVarW] the width a new layout would give it (was the columns' width, capped)

		If iW <> giZCVarMaxDone
			giZCVarMaxDone = iW

			CompilerIf #IsDebugMode									; [ZC-SpeedVarShow2] added - is this the 205 ms of "widths"?
				Protected qZCResize.q = ElapsedMilliseconds()
			CompilerEndIf

			ResizeMainWindow()

			CompilerIf #IsDebugMode									; [ZC-SpeedVarShow2]
				ZC_DebugLog("VarViewer", "        widths: ResizeMainWindow() " + Str(ElapsedMilliseconds() - qZCResize) + " ms (compact view, panel width changed)")
			CompilerEndIf

		EndIf

	EndIf

EndProcedure

; [ZC-VarLegend] added 24/11/2026 - the legend under the list (compact view): a dot in each Check colour and what it
; means, in the list's own font and colours. Laid out for iWidth: the items wrap onto a new line when they don't fit.
; bDraw = #False only measures. Returns the height it needs (0 = it could not draw).
Procedure.i iZC_VarLegend_Paint(iWidth.i, bDraw.b)
	Protected iX.i, iY.i, iRowH.i, iTextH.i, iDot.i, iGap.i, iPad.i, iItem.i, iItemW.i, iHeight.i
	Protected lBack.l, lFront.l, lDot.l, sText.s

	If IsGadget(iZCVarLegend) = 0 Or IsGadget(iZCVarDebugList) = 0
		ProcedureReturn 0
	EndIf

	; the list's own colours (Windows: what the list really uses - Tools panel colours or dark mode)
	CompilerIf #CompileWindows
		lBack	= SendMessage_(GadgetID(iZCVarDebugList), #LVM_GETBKCOLOR,		0, 0)
		lFront	= SendMessage_(GadgetID(iZCVarDebugList), #LVM_GETTEXTCOLOR,	0, 0)

		If lBack = $FFFFFFFF	; CLR_NONE
			lBack = GetSysColor_(#COLOR_WINDOW)
		EndIf

		; [ZC-VarPanelColors] 03/12/2026 - the Tools panel colours when they are used: the list doesn't always report them
		; (in light mode it gave black, so the legend was black)
		If ToolsPanelUseColors
			lBack	= ToolsPanelBackColor
			lFront	= ToolsPanelFrontColor
		EndIf

	CompilerElse
		lBack	= GetGadgetColor(iZCVarDebugList, #PB_Gadget_BackColor)
		lFront	= GetGadgetColor(iZCVarDebugList, #PB_Gadget_FrontColor)

		If lBack = -1
			lBack = RGB(255, 255, 255)
		EndIf

		If lFront = -1
			lFront = RGB(0, 0, 0)
		EndIf

	CompilerEndIf

	If giZCModern	; [ZC-ModernVar] added 09/12/2026 - a footer row in the theme's panel colours
		lBack	= gstZCTheme\lPanel
		lFront	= gstZCTheme\lTextDim
	EndIf

	If StartDrawing(CanvasOutput(iZCVarLegend))
		DrawingFont(iZC_VarFontHandle())
		iTextH	= TextHeight("Ag")
		iRowH	= iTextH + DesktopScaledY(4)
		iDot	= iTextH / 2 + 1
		iGap	= DesktopScaledX(5)
		iPad	= DesktopScaledX(6)
		iX		= iPad
		iY		= DesktopScaledY(2)

		If giZCModern	; [ZC-ModernVar] one row, a little room above and below
			iY = DesktopScaledY(5)
		EndIf

		If bDraw
			Box(0, 0, OutputWidth(), OutputHeight(), lBack)

			If giZCModern	; [ZC-ModernVar] a 1 px line along the top: the footer stands apart from the list
				Box(0, 0, OutputWidth(), 1, gstZCTheme\lBorder)
			EndIf

			DrawingMode(#PB_2DDrawing_Transparent)
		EndIf

		For iItem = 0 To 2

			Select iItem	; the same words lZC_VarMarkColor() looks for, so the colours always match the dots
				Case 0 : sText = "types differ"
				Case 1 : sText = "used once - typo?"
				Case 2 : sText = "unused"
			EndSelect

			lDot	= lZC_VarMarkColor(sText)
			iItemW	= iDot + iGap + TextWidth(sText)

			If giZCModern = 0 And iX > iPad And iX + iItemW > iWidth - iPad	; no room left on this line: the next one ([ZC-ModernVar] modern: one row, the end cut off)
				iX = iPad
				iY + iRowH
			EndIf

			If bDraw
				Circle(iX + iDot / 2, iY + iRowH / 2, iDot / 2, lDot)
				DrawText(iX + iDot + iGap, iY + (iRowH - iTextH) / 2, sText, lFront)
			EndIf

			iX + iItemW + DesktopScaledX(16)
		Next iItem

		iHeight = iY + iRowH + DesktopScaledY(2)

		If giZCModern	; [ZC-ModernVar] the same room below as above
			iHeight = iY + iRowH + DesktopScaledY(5)
		EndIf

		StopDrawing()
	EndIf

	ProcedureReturn iHeight
EndProcedure

Procedure ZC_VarDebug_Resize()	; [ZC-VarDebug] title, x button and list fill the panel [ZC-VarDock] (was: the window)
	Protected iPanelW.i, iPanelH.i, iTop.i	; [ZC-VarResize] [ZC-VarDock] iPanelW, iPanelH, iTop [ZC-VarCols] iWidth gone
	Protected iLegendH.i					; [ZC-VarLegend] the legend's height (0 = not shown)

	If iZCVarDebugWin And IsGadget(iZCVarDock)
		iPanelW	= GadgetWidth(iZCVarDock)
		iPanelH	= GadgetHeight(iZCVarDock)
		iTop	= DesktopScaledY(24)	; title row

		ResizeGadget(iZCVarDockTitle,	DesktopScaledX(4),				DesktopScaledY(4),	iPanelW - DesktopScaledX(56),	DesktopScaledY(18))	; [ZC-VarCompact] was - 32
		ResizeGadget(iZCVarDockMode,	iPanelW - DesktopScaledX(48),	DesktopScaledY(1),	DesktopScaledX(22),				DesktopScaledY(22))	; [ZC-VarCompact] added
		ResizeGadget(iZCVarDockClose,	iPanelW - DesktopScaledX(24),	DesktopScaledY(1),	DesktopScaledX(22),				DesktopScaledY(22))
		; [ZC-VarLegend] added 24/11/2026 - compact view: the legend at the bottom, the list that much shorter
		If giZCVarCompact And IsGadget(iZCVarLegend)
			iLegendH = iZC_VarLegend_Paint(iPanelW, #False)
		EndIf

		HideGadget(iZCVarLegend, Bool(iLegendH = 0))	; [ZC-VarLegend]

		ResizeGadget(iZCVarDebugList,	0,								iTop,				iPanelW,						iPanelH - iTop - iLegendH)	; [ZC-VarLegend] - iLegendH

		If iLegendH																							; [ZC-VarLegend]
			ResizeGadget(iZCVarLegend,	0,								iPanelH - iLegendH,	iPanelW,						iLegendH)
			iZC_VarLegend_Paint(iPanelW, #True)
		EndIf

		; [ZC-VarCols] column widths no longer depend on the panel width, see ZC_VarDebug_ColumnWidths()
	EndIf

EndProcedure

; [ZC-VarPanelColors] added 03/12/2026 - the panel's background and title in the Tools panel colours, like its list
; (they kept the window's colours: wrong with any other colour scheme - reported by Michael Vogel); the legend is
; painted again with them. Ticked off in Preferences: the usual colours.
Procedure ZC_VarDock_ApplyColors()

	If IsGadget(iZCVarDock) = 0 Or IsGadget(iZCVarDockTitle) = 0
		ProcedureReturn
	EndIf

	If ToolsPanelUseColors
		SetGadgetColor(iZCVarDock,		#PB_Gadget_BackColor,	ToolsPanelBackColor)
		SetGadgetColor(iZCVarDockTitle,	#PB_Gadget_BackColor,	ToolsPanelBackColor)
		SetGadgetColor(iZCVarDockTitle,	#PB_Gadget_FrontColor,	ToolsPanelFrontColor)
	Else
		SetGadgetColor(iZCVarDock,		#PB_Gadget_BackColor,	#PB_Default)
		SetGadgetColor(iZCVarDockTitle,	#PB_Gadget_BackColor,	#PB_Default)
		SetGadgetColor(iZCVarDockTitle,	#PB_Gadget_FrontColor,	#PB_Default)
	EndIf

	CompilerIf #CompileWindows	; [ZC-ModernVar2] added 10/12/2026 - the top row all one colour

		If giZCModern
			SetGadgetColor(iZCVarDock,		#PB_Gadget_BackColor,	#PB_Default)
			SetGadgetColor(iZCVarDockTitle,	#PB_Gadget_BackColor,	#PB_Default)

			If ToolsPanelUseColors = 0 Or lZC_VarReadable(ToolsPanelFrontColor, gstZCTheme\lPanel) = #PB_Default	; a chosen colour stays if it reads there
				SetGadgetColor(iZCVarDockTitle,	#PB_Gadget_FrontColor,	gstZCTheme\lText)
			EndIf

		EndIf

	CompilerEndIf

	CompilerIf #CompileWindows	; [ZC-ModernVar] added 09/12/2026 - modern look: no grid lines, the modern row height

		If IsGadget(iZCVarDebugList)

			If giZCModern
				RemoveProp_(GadgetID(iZCVarDebugList), "DM_Grid")
			Else
				SetProp_(GadgetID(iZCVarDebugList), "DM_Grid", 1)
			EndIf

			ZC_ThemeRows(iZCVarDebugList)
			InvalidateRect_(GadgetID(iZCVarDebugList), #Null, #True)
		EndIf

	CompilerEndIf

	ZC_VarDebug_Resize()	; the legend painted again in the new colours
EndProcedure

Procedure ZC_VarDock_DrawBar()	; [ZC-VarDock] paint the drag bar like the split view's divider
	Protected lBack.l, lEdge.l

	If IsGadget(iZCVarDockBar) = 0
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

	If StartDrawing(CanvasOutput(iZCVarDockBar))
		Box(0,					0,	OutputWidth(),	OutputHeight(),	lBack)

		If giZCVarDockSide = 1																	; [ZC-VarSide] panel on the right: its edge is the bar's right edge
			Box(OutputWidth() - 2,	0,	2,				OutputHeight(),	lEdge)	; [ZC-VarSide]
		Else																					; [ZC-VarSide]
			Box(0,					0,	2,				OutputHeight(),	lEdge)	; edge on the panel side [ZC-VarDockL] panel is on the left now
		EndIf																					; [ZC-VarSide]

		StopDrawing()
	EndIf

EndProcedure

; [ZC-SpeedVarW] added 25/11/2026 - the panel's width in an area iWidth wide (moved out of iZC_VarDock_Layout(), so
; ZC_VarDebug_ColumnWidths() can tell whether a new layout would change anything)
Procedure.i iZC_VarDock_Width(iWidth.i)
	Protected iDock.i = giZCVarDockWidth

	If iDock > iWidth - DesktopScaledX(200)	; leave the editor at least 200 wide
		iDock = iWidth - DesktopScaledX(200)
	EndIf

	If iDock < DesktopScaledX(150)
		iDock = DesktopScaledX(150)
	EndIf

	If iZC_VarCompactMaxW() And iDock > iZC_VarCompactMaxW()	; [ZC-VarCompact2] compact: no wider than its columns
		iDock = iZC_VarCompactMaxW()
	EndIf

	ProcedureReturn iDock
EndProcedure

Procedure.i iZC_VarDock_Layout(iLeft.i, iTop.i, iWidth.i, iHeight.i)	; [ZC-VarDock] called by ResizeMainWindow(): place the panel, return the width left for the editor
	Protected iBar.i, iDock.i	; [ZC-VarDockL] iDockX no longer needed

	iZCVarDockUsed = 0	; [ZC-VarDockL]

	If iZCVarDebugWin = 0 Or IsGadget(iZCVarDock) = 0
		ProcedureReturn iWidth
	EndIf

	If iWidth < DesktopScaledX(360)	; window far too small (e.g. minimised): leave it all to the editor
		ProcedureReturn iWidth
	EndIf

	iBar	= DesktopScaledX(5)
	iDock	= iZC_VarDock_Width(iWidth)		; [ZC-SpeedVarW] worked out in one place now (was here)

	; [ZC-SpeedVarW] added 25/11/2026 - the width this layout gave the panel, noted: ZC_VarDebug_ColumnWidths() lays the
	; whole IDE out again (about 185 ms) only when the width it would get now differs from this - before, the first
	; fill always did it once (giZCVarMaxDone started at -1), even when nothing would move
	giZCVarMaxDone = iDock

	; [ZC-VarDockL] panel on the left, then the bar, then the editor (was: editor, bar, panel)
	; [ZC-VarSide] or, with the panel on the right: editor, bar, panel. iLeft is then moved to where the
	; panel goes, and iZCVarDockUsed stays 0 (the editor doesn't move, it just gets narrower)
	iZCVarDockLeft	= iLeft
	iZCVarDockTotal	= iWidth	; [ZC-VarDrag]

	If giZCVarDockSide = 1								; [ZC-VarSide]
		iLeft			= iLeft + iWidth - iDock		; [ZC-VarSide] the panel's left edge
		iZCVarDockUsed	= 0								; [ZC-VarSide]
	Else												; [ZC-VarSide]
		iZCVarDockUsed	= iDock + iBar
	EndIf												; [ZC-VarSide]


	; [ZC-VarNoFlash2] the IDE lays its window out again on many actions (tab change, jump to a line...),
	; and the panel was resized and its list erased (black) and repainted every time, even when nothing
	; moved. Now only when the panel's place or size really changed, and without erasing first.
	If iLeft <> iZCVarLayLeft Or iTop <> iZCVarLayTop Or iDock <> iZCVarLayWidth Or iHeight <> iZCVarLayHeight Or iZCVarDock <> iZCVarLayDock	; [ZC-VarNoFlash2]
		iZCVarLayLeft	= iLeft			; [ZC-VarNoFlash2]
		iZCVarLayTop	= iTop			; [ZC-VarNoFlash2]
		iZCVarLayWidth	= iDock			; [ZC-VarNoFlash2]
		iZCVarLayHeight	= iHeight		; [ZC-VarNoFlash2]
		iZCVarLayDock	= iZCVarDock	; [ZC-VarNoFlash2] a new panel after the GUI was rebuilt

		; [ZC-VarNoFlash4] no WM_SETREDRAW #False here any more (it shows the list as a black hole meanwhile)

		ResizeGadget(iZCVarDock,	iLeft,			iTop,	iDock,	iHeight)

		If giZCVarDockSide = 1																; [ZC-VarSide] bar on the panel's left
			ResizeGadget(iZCVarDockBar,	iLeft - iBar,	iTop,	iBar,	iHeight)	; [ZC-VarSide]
		Else																				; [ZC-VarSide]
			ResizeGadget(iZCVarDockBar,	iLeft + iDock,	iTop,	iBar,	iHeight)
		EndIf																				; [ZC-VarSide]

		ZC_VarDock_DrawBar()
		ZC_VarDebug_Resize()

		; [ZC-VarNoFlash4] (the WM_SETREDRAW #True + repaint that went with it is gone too; resizing repaints by itself)

	EndIf																																		; [ZC-VarNoFlash2]

	ProcedureReturn iWidth - iDock - iBar
EndProcedure

Procedure.i iZC_VarDock_Used()	; [ZC-VarDockL] ResizeMainWindow() moves the editor right by this much
	ProcedureReturn iZCVarDockUsed
EndProcedure

; [ZC-VarDrag2] the drag line is the Tools panel splitter's one ([ZC-SplitDrag3] in UserInterface.pb):
; the IDE window is locked while dragging, so nothing repaints, and a small grey line window moves
; with the mouse. Before, the bar itself was moved, and the log list and editor repainted behind it.
CompilerIf #CompileWindows	; [ZC-VarLinux] the drag line and the bar's window procedure use the Windows API

Procedure ZC_VarDrag_Show(iWidth.i)	; [ZC-VarDrag2] the line where the bar would be with this panel width

	Protected iMove.i = DesktopScaledX(iWidth - iZCVarDragStart)	; [ZC-VarSide] how far the bar has moved

	If giZCVarDockSide = 1	; [ZC-VarSide] panel on the right: a wider panel moves the bar to the left
		iMove = -iMove		; [ZC-VarSide]
	EndIf					; [ZC-VarSide]

	ZC_DragLineMove(rcZCVarDragBar\left + iMove, rcZCVarDragBar\top, rcZCVarDragBar\right - rcZCVarDragBar\left, rcZCVarDragBar\bottom - rcZCVarDragBar\top)	; [ZC-VarSide] iMove
	iZCVarDragShown = iWidth

EndProcedure

Procedure ZC_VarDrag_End()	; [ZC-VarDrag2] line away, window unlocked

	ZC_DragLineEnd()
	iZCVarDragShown	= -1
	iZCVarDockDrag	= #False
EndProcedure

; [ZC-VarDrag3] changed: the bar's mouse messages are handled straight in its window procedure, as
; the Tools panel splitter does ([ZC-SplitDrag]). They used to come as canvas events through the
; IDE's event loop, and the drag line fell behind the mouse. (Was ZC_VarDock_BarEvent().)
Global iZCVarDragGrab.i		; [ZC-VarDrag3] where on the bar it was taken (pixels)
Global iZCVarBarOld.i		; [ZC-VarDrag3] the canvas' own window procedure

Procedure ZC_VarDock_BarProc(hWnd, uMsg, wParam, lParam)	; [ZC-VarDock] drag the bar to make the panel wider / narrower
	Protected iMouse.i
	Protected iWidth.i

	Select uMsg

		; [ZC-VarDrag] while dragging only a line moves; the panel and the editor are resized once, when
		; the mouse button is let go (resizing the whole IDE on every mouse move made it lag for seconds)
		Case #WM_LBUTTONDOWN
			iZCVarDockDrag	= #True
			iZCVarDragStart	= giZCVarDockWidth
			iZCVarDragGrab	= PeekW(@lParam)									; x on the bar (pixels)
			GetWindowRect_(hWnd, @rcZCVarDragBar)
			SetCapture_(hWnd)
			ZC_DragLineStart()													; lock the IDE window
			ZC_VarDrag_Show(giZCVarDockWidth)									; the line over the bar
			ProcedureReturn 0

		Case #WM_MOUSEMOVE

			If iZCVarDockDrag
				iMouse = PeekW(@lParam)												; can be off the bar (negative too)

				If giZCVarDockSide = 1																	; [ZC-VarSide] panel on the right
					iWidth = iZCVarDragStart - DesktopUnscaledX(iMouse - iZCVarDragGrab)	; [ZC-VarSide] dragging left widens it
				Else																					; [ZC-VarSide]
					iWidth = iZCVarDragStart + DesktopUnscaledX(iMouse - iZCVarDragGrab)	; [ZC-VarDockL] panel on the left
				EndIf																					; [ZC-VarSide]


				If iWidth > iZCVarDockTotal - DesktopScaledX(200)	; same limits as iZC_VarDock_Layout()
					iWidth = iZCVarDockTotal - DesktopScaledX(200)
				EndIf

				If iWidth < DesktopScaledX(150)
					iWidth = DesktopScaledX(150)
				EndIf

				If iZC_VarCompactMaxW() And iWidth > iZC_VarCompactMaxW()	; [ZC-VarCompact2] compact: the bar stops at the last column
					iWidth = iZC_VarCompactMaxW()
				EndIf

				If iWidth <> iZCVarDragShown
					giZCVarDockWidth = iWidth
					ZC_VarDrag_Show(iWidth)
				EndIf

				ProcedureReturn 0
			EndIf

		Case #WM_LBUTTONUP

			If iZCVarDockDrag
				ZC_VarDrag_End()			; first, so WM_CAPTURECHANGED below is not a cancel
				ReleaseCapture_()
				ResizeMainWindow()			; now resize everything once
				ProcedureReturn 0
			EndIf

		Case #WM_CAPTURECHANGED

			If iZCVarDockDrag				; cut off (Alt+Tab...): put the width back
				ZC_VarDrag_End()
				giZCVarDockWidth = iZCVarDragStart
			EndIf

	EndSelect

	ProcedureReturn CallWindowProc_(iZCVarBarOld, hWnd, uMsg, wParam, lParam)
EndProcedure
CompilerElse	; [ZC-VarLinux] Linux / macOS: the bar is dragged with canvas events, and the panel
	; is resized when the mouse button is let go (no line follows the mouse there)

	Global iZCVarDragGrab.i		; [ZC-VarLinux] where on the bar it was taken (pixels)

	Procedure ZC_VarDock_BarEvent()	; [ZC-VarLinux] drag the bar to make the panel wider / narrower
		Protected iMouse.i, iWidth.i

		Select EventType()

			Case #PB_EventType_LeftButtonDown
				iZCVarDockDrag	= #True
				iZCVarDragStart	= giZCVarDockWidth
				iZCVarDragGrab	= GetGadgetAttribute(iZCVarDockBar, #PB_Canvas_MouseX)

			Case #PB_EventType_MouseMove

				If iZCVarDockDrag
					iMouse = GetGadgetAttribute(iZCVarDockBar, #PB_Canvas_MouseX)

					If giZCVarDockSide = 1																	; [ZC-VarSide] panel on the right
						iWidth = iZCVarDragStart - DesktopUnscaledX(iMouse - iZCVarDragGrab)	; [ZC-VarSide]
					Else																					; [ZC-VarSide]
						iWidth = iZCVarDragStart + DesktopUnscaledX(iMouse - iZCVarDragGrab)
					EndIf																					; [ZC-VarSide]

					If iWidth > iZCVarDockTotal - DesktopScaledX(200)	; same limits as on Windows
						iWidth = iZCVarDockTotal - DesktopScaledX(200)
					EndIf

					If iWidth < DesktopScaledX(150)
						iWidth = DesktopScaledX(150)
					EndIf

					If iZC_VarCompactMaxW() And iWidth > iZC_VarCompactMaxW()	; [ZC-VarCompact2] compact: the bar stops at the last column
						iWidth = iZC_VarCompactMaxW()
					EndIf

					giZCVarDockWidth = iWidth
				EndIf

			Case #PB_EventType_LeftButtonUp

				If iZCVarDockDrag
					iZCVarDockDrag = #False
					ResizeMainWindow()
				EndIf

		EndSelect

	EndProcedure

CompilerEndIf	; [ZC-VarLinux]

Procedure ZC_VarDebug_Close()	; [ZC-VarDebug] x button: hide the panel and free its data [ZC-VarDock] (was: close the window)

	If iZCVarDebugWin
		iZCVarDebugWin = #False
		giZCVarDockOpen = #False	; [ZC-VarSide] remembered for the next start
		HideGadget(iZCVarDock,		#True)
		HideGadget(iZCVarDockBar,	#True)
		ClearGadgetItems(iZCVarDebugList)
		ClearMap(sZCVarType())	; [ZC-VarPrefix]
		ClearMap(sZCVarFile())	; [ZC-VarFile]
		ClearList(ZCVarRows())	; [ZC-VarSort]
		ClearMap(ZCVarInfo())	; [ZC-VarInfo]
		ClearMap(iZCScanned())	; [ZC-VarSpeed]
		ClearMap(sZCGlobalSet())	; [ZC-VarLocal]
		ClearMap(iZCFilesNow())		; [ZC-VarLocal]
		ClearMap(iZCGlobalsDone())	; [ZC-VarLocal]
		ClearMap(sZCProcSet())		; [ZC-VarProcs]
		sZCVarLastSig = ""			; [ZC-VarSpeed2] fill it again when it is opened
		iZCVarFillDue		= 0	; [ZC-VarTabs] was RemoveWindowTimer(#WINDOW_Main, #ZC_VarDebugTimer)
		*ZCVarLastSource	= 0
		RemoveWindowTimer(#WINDOW_Main, #ZC_VarTipTimer)	; [ZC-VarTip]
		ZC_VarTip_Hide()									; [ZC-VarTip]

		If iZCVarPopup And IsMenu(iZCVarPopup)	; [ZC-VarStruct]
			FreeMenu(iZCVarPopup)
		EndIf

		iZCVarPopup = 0	; [ZC-VarStruct]
		ClearMap(sZCMenuLink())	; [ZC-VarLink]
		ResizeMainWindow()	; the editor gets the space back
	EndIf

EndProcedure

Procedure ZC_VarDebug_Shutdown()	; [ZC-VarShutdown] added 19/12/2026 - closing: stop the panel before the sources close
	; each closed source refreshed it (rows removed one by one = the slow emptying), and its 150 ms timer could
	; still run on lists freed later in ShutdownIDE(). giZCVarDockOpen is left alone: it opens again next start.

	If iZCVarDebugWin
		iZCVarDebugWin		= #False
		iZCVarFillDue		= 0
		*ZCVarLastSource	= 0
		RemoveWindowTimer(#WINDOW_Main, #ZC_VarTipTimer)
		ZC_VarTip_Hide()
		ClearGadgetItems(iZCVarDebugList)
		CompilerIf #CompileWindows	; [ZC-VarShutdown]
			UpdateWindow_(GadgetID(iZCVarDebugList))	; [ZC-VarShutdown] painted empty now: the IDE does not repaint while the project closes
		CompilerEndIf
	EndIf

EndProcedure

; [ZC-VarCompact] the button's text and tip for the view it switches to
Procedure ZC_VarDebug_ModeText()
	If giZCVarCompact
		SetGadgetText(iZCVarDockMode, Chr($00BB))		; >> : show all columns
		GadgetToolTip(iZCVarDockMode, "Show all columns")
	Else
		SetGadgetText(iZCVarDockMode, Chr($00AB))		; << : compact
		GadgetToolTip(iZCVarDockMode, "Compact: No. / Name / Type / Scope and a check mark - hover a row for the rest")
	EndIf
EndProcedure

; [ZC-VarCompact] the button: compact <-> all columns (remembered in the Preferences file)
Procedure ZC_VarDebug_ModeClick()
	giZCVarCompact = 1 - giZCVarCompact
	ZC_VarDebug_ModeText()

	If ListSize(ZCVarRows())
		ZC_VarDebug_Show()			; marks / words in the Check column, header, widths
	Else
		ZC_VarDebug_ColumnWidths()
	EndIf

	sZCVarLastSig = ""				; the next update fills it again anyway
	giZCVarMaxDone = -1				; [ZC-VarCompact2]
	ResizeMainWindow()				; [ZC-VarCompact2] the panel: narrower (compact) or as wide as it was dragged
EndProcedure

; [ZC-VarFont] added - the font the list should have: its own (Preferences), else the Tools panel's
Procedure.i iZC_VarFontHandle()

	If giZCVarFont And IsFont(giZCVarFont)
		ProcedureReturn FontID(giZCVarFont)
	EndIf

	ProcedureReturn ToolsPanelFontID
EndProcedure

; [ZC-VarFont] added - the font loaded from the Preferences and put on the list (the old one freed after,
; so the list never has a freed font), then the columns measured again
Procedure ZC_VarFont_Apply()
	Protected iOld.i = giZCVarFont

	giZCVarFontDirty	= #False
	giZCVarFont			= 0

	If giZCVarFontUse And gsZCVarFont <> ""
		giZCVarFont = LoadFont(#PB_Any, gsZCVarFont, giZCVarFontSize, giZCVarFontStyle)
	EndIf

	If iZCVarDebugList And IsGadget(iZCVarDebugList)
		SetGadgetFont(iZCVarDebugList, iZC_VarFontHandle())		; (#PB_Default when neither has one)
		iZCVarAppliedFont = iZC_VarFontHandle()
		ZC_VarDebug_ColumnWidths()
	EndIf

	If iOld And IsFont(iOld)
		FreeFont(iOld)	; cleanup: no longer on the list
	EndIf

EndProcedure

Procedure ZC_VarDock_Create()	; [ZC-VarDock] called once by CreateGUI() while the main window's gadget list is open
	Protected iOldGadgetList.i, iLevel.i	; [ZC-VarTip] [ZC-VarTip3] iLevel
	; was ZC_VarDebug_Open() making a separate window; the gadgets now stay, hidden until needed

	iZCVarDockBar = CanvasGadget(#PB_Any, 0, 0, 0, 0)
	SetGadgetAttribute(iZCVarDockBar, #PB_Canvas_Cursor, #PB_Cursor_LeftRight)
	HideGadget(iZCVarDockBar, #True)

	iZCVarDock = ContainerGadget(#PB_Any, 0, 0, 0, 0)

		iZCVarDockTitle	= TextGadget(#PB_Any, 0, 0, 0, 0, "Variable Viewer - debug")

		; [ZC-VarTitleLine] added 03/12/2026 - one line, cut with "..." when the panel is too narrow: at 150 % scaling the
		; long title wrapped onto a second line, and the one-line-high title strip showed half of it
		CompilerIf #CompileWindows
			SetWindowLongPtr_(GadgetID(iZCVarDockTitle), #GWL_STYLE, GetWindowLongPtr_(GadgetID(iZCVarDockTitle), #GWL_STYLE) | #SS_LEFTNOWORDWRAP | #SS_ENDELLIPSIS)
		CompilerEndIf

		iZCVarDockClose	= ButtonGadget(#PB_Any, 0, 0, 0, 0, "x")
		iZCVarDockMode	= ButtonGadget(#PB_Any, 0, 0, 0, 0, "")		; [ZC-VarCompact]
		ZC_VarDebug_ModeText()										; [ZC-VarCompact]
		ZC_FlatCtl_Add(iZCVarDockClose, #ZC_FlatCtl_Button)					; [ZC-ModernVar2]
		ZC_FlatCtl_Add(iZCVarDockMode, #ZC_FlatCtl_Button)
		giZCVarFullW(4)	= 140 : giZCVarFullW(5) = 45 : giZCVarFullW(7) = 50	; [ZC-VarCompact] widths to go back to
		giZCVarFullW(8)	= 140 : giZCVarFullW(9) = 200							; (as made below)

		CompilerIf #PB_Compiler_OS = #PB_OS_Windows	; [ZC-VarGrid] no Windows grid lines (they show thick and white until the
			iZCVarDebugList = ListIconGadget(#PB_Any, 0, 0, 0, 0, "No.", 40, #PB_ListIcon_FullRowSelect)	; first update):
			SetProp_(GadgetID(iZCVarDebugList), "DM_Grid", 1)	; DarkMode draws its own grey ones from the start instead
			SendMessage_(GadgetID(iZCVarDebugList), #LVM_SETEXTENDEDLISTVIEWSTYLE, $10000, $10000)	; [ZC-VarNoFlash] LVS_EX_DOUBLEBUFFER: repaints are drawn off-screen first, no flicker
			SetWindowLongPtr_(GadgetID(iZCVarDebugList), #GWL_STYLE, GetWindowLongPtr_(GadgetID(iZCVarDebugList), #GWL_STYLE) | #LVS_SHOWSELALWAYS)	; [ZC-VarPick] the picked row stays shown while the editor has the keyboard
		CompilerElse
			iZCVarDebugList = ListIconGadget(#PB_Any, 0, 0, 0, 0, "No.", 40, #PB_ListIcon_FullRowSelect | #PB_ListIcon_GridLines)
		CompilerEndIf

		; [ZC-VarFile] column order (widths are set by ZC_VarDebug_Resize)
		; [ZC-VarCols] Prefixed taken out. Procedure / File / Path start at these widths and then keep
		; whatever width they are dragged to; the others are set by ZC_VarDebug_ColumnWidths()
		AddGadgetColumn(iZCVarDebugList,	1,	"Name",			120)	; [ZC-VarOrder] Name, Type, Scope, Procedure
		AddGadgetColumn(iZCVarDebugList,	2,	"Type",			120)
		AddGadgetColumn(iZCVarDebugList,	3,	"Scope",		70)
		AddGadgetColumn(iZCVarDebugList,	4,	"Procedure",	140)	; [ZC-VarLocal]
		AddGadgetColumn(iZCVarDebugList,	5,	"Uses",			45)
		AddGadgetColumn(iZCVarDebugList,	6,	"Check",		120)
		AddGadgetColumn(iZCVarDebugList,	7,	"Line",			50)
		AddGadgetColumn(iZCVarDebugList,	8,	"File",			140)
		AddGadgetColumn(iZCVarDebugList,	9,	"Path",			200)
		ToolsPanel_ApplyColors(iZCVarDebugList)	; [ZC-VarColors] same colours and font as the tools panel (Preferences)
		ZC_VarDock_ApplyColors()				; [ZC-VarPanelColors] the panel's background and title too
		ZC_VarFont_Apply()						; [ZC-VarFont] its own font, if one is chosen (also sets iZCVarAppliedFont)
		iZCVarAppliedFont	= iZC_VarFontHandle()	; [ZC-VarNoFlash3] what the new list has now [ZC-VarFont] (was ToolsPanelFontID)
		iZCVarAppliedFront	= ToolsPanelFrontColor	; [ZC-VarNoFlash3]
		iZCVarAppliedBack	= ToolsPanelBackColor	; [ZC-VarNoFlash3]
		iZCVarAppliedUse	= ToolsPanelUseColors	; [ZC-VarNoFlash3]
		ZC_VarDebug_ColumnWidths()				; [ZC-VarCols]

		; [ZC-VarLegend] added 24/11/2026 - the legend under the list (1 x 1 so it can be measured before it is sized)
		iZCVarLegend = CanvasGadget(#PB_Any, 0, 0, 1, 1)
		GadgetToolTip(iZCVarLegend, "The dots in the Check column - hover a row for the full words")
		HideGadget(iZCVarLegend, #True)

	CloseGadgetList()

	HideGadget(iZCVarDock, #True)

	CompilerIf #CompileWindows	; [ZC-VarLinux]
	iZCVarBarOld = SetWindowLongPtr_(GadgetID(iZCVarDockBar), #GWLP_WNDPROC, @ZC_VarDock_BarProc())	; [ZC-VarDrag3] was BindGadgetEvent(iZCVarDockBar, @ZC_VarDock_BarEvent())
	CompilerElse
		BindGadgetEvent(iZCVarDockBar, @ZC_VarDock_BarEvent())	; [ZC-VarLinux] Linux / macOS: plain canvas events
	CompilerEndIf
	BindGadgetEvent(iZCVarDockClose,	@ZC_VarDebug_Close())
	BindGadgetEvent(iZCVarDockMode,		@ZC_VarDebug_ModeClick())											; [ZC-VarCompact]
	BindGadgetEvent(iZCVarDebugList,	@ZC_VarDebug_HeaderClick(),	#PB_EventType_ColumnClick)		; [ZC-VarSort]
	BindGadgetEvent(iZCVarDebugList,	@ZC_VarDebug_RightClick(),	#PB_EventType_RightClick)		; [ZC-VarStruct]
	BindGadgetEvent(iZCVarDebugList,	@ZC_VarDebug_DoubleClick(),	#PB_EventType_LeftDoubleClick)	; [ZC-VarInfo]
	BindEvent(#PB_Event_Timer,			@ZC_VarDebug_Timer(),		#WINDOW_Main)					; [ZC-VarSpeed]

	; [ZC-VarSide] changed: shown from the start only if it was open when the IDE was last closed (Preferences)
	; [ZC-VarStart] unless Preferences > ToolsPanel says always shown (1) or always hidden (2)
	Select giZCVarDockStart														; [ZC-VarStart]
		
		Case 1 : giZCVarDockOpen = #True												; [ZC-VarStart]
		Case 2 : giZCVarDockOpen = #False											; [ZC-VarStart]
		
	EndSelect																	; [ZC-VarStart]
	
	If giZCVarDockOpen																	; [ZC-VarSide]
		iZCVarDebugWin = #True	; [ZC-VarOpen] shown from the start (CreateGUI calls ResizeMainWindow() next, which places it)
		HideGadget(iZCVarDock,		#False)
		HideGadget(iZCVarDockBar,	#False)
	Else																				; [ZC-VarSide] stays hidden: picking a type in the Variable Viewer tool opens it
		iZCVarDebugWin = #False															; [ZC-VarSide]
	EndIf																				; [ZC-VarSide]

	; [ZC-VarTip] the hover info windows: borderless, never take the focus, owned by the main window
	; [ZC-VarTip3] one per level of the cascade
	iOldGadgetList = UseGadgetList(0)	; remember the main window's gadget list

	For iLevel = 0 To #ZC_TipLevels - 1
		ZCTip(iLevel)\iHot		= -1
		ZCTip(iLevel)\iOpenLine	= -1
		ZCTip(iLevel)\iWin		= OpenWindow(#PB_Any, 0, 0, 10, 10, "", #PB_Window_BorderLess | #PB_Window_NoActivate | #PB_Window_Invisible, WindowID(#WINDOW_Main))

		If ZCTip(iLevel)\iWin
			ZCTip(iLevel)\iCanvas = CanvasGadget(#PB_Any, 0, 0, 10, 10)
			BindGadgetEvent(ZCTip(iLevel)\iCanvas, @ZC_VarTip_CanvasEvent())	; [ZC-VarTip2] hover highlight and clicks
			CompilerIf #CompileWindows	; [ZC-VarLinux]
			SetWindowLongPtr_(WindowID(ZCTip(iLevel)\iWin), #GWL_EXSTYLE, GetWindowLongPtr_(WindowID(ZCTip(iLevel)\iWin), #GWL_EXSTYLE) | #WS_EX_NOACTIVATE)	; clicking doesn't take the focus from the editor
			CompilerEndIf
		EndIf

	Next iLevel

	UseGadgetList(iOldGadgetList)	; give CreateGUI() its gadget list back

	If iZCVarDebugWin												; [ZC-VarSide] (ZC_VarDebug_Open() starts it when opened later)
		AddWindowTimer(#WINDOW_Main, #ZC_VarTipTimer, 150)
	EndIf															; [ZC-VarSide]

EndProcedure

Procedure ZC_VarDebug_Open()	; [ZC-VarDebug] show the panel if it isn't shown yet [ZC-VarDock] (was: open a window)

	If iZCVarDebugWin = 0 And IsGadget(iZCVarDock)
		iZCVarDebugWin = #True
		giZCVarDockOpen = #True	; [ZC-VarSide] remembered for the next start
		HideGadget(iZCVarDock,		#False)
		HideGadget(iZCVarDockBar,	#False)
		AddWindowTimer(#WINDOW_Main, #ZC_VarTipTimer, 150)	; [ZC-VarTip]
		iZCVarLayLeft = -1	; [ZC-VarNoFlash2] lay it out for sure
		ResizeMainWindow()	; makes room on the left and places the panel [ZC-VarDockL]
	EndIf

EndProcedure

Procedure ZC_VarDebug_DoFill()	; [ZC-VarDebug] copy the Variable Viewer's list into the debug window [ZC-VarSpeed] was ZC_VarDebug_Fill()
	Protected iCount.i, iIndex.i, iChanged.i, sShown.s, sNew.s, sTyped.s, sTypeName.s, sRawType.s	; [ZC-VarType] sTyped [ZC-VarTypeCol] sTypeName [ZC-VarStruct] sRawType
	Protected sBase.s, sCheck.s, iProblems.i	; [ZC-VarInfo]
	Protected sFullName.s	; [ZC-VarJump]
	Protected sFilter.s, iLocals.i	; [ZC-VarLocal]
	Protected sActiveKey.s, sSig.s	; [ZC-VarSpeed2]
	Protected iT0.i, iT1.i, iT2.i, iT3.i, sTimes.s	; [ZC-VarTime]
	Protected iZCSB.i, qZCSig.q						; [ZC-SBuild] the signature's string builder, how long it took

	If iZCVarDebugWin
		ClearMap(sZCStructCache())	; [ZC-VarSpeed2] structures may have changed: look them up again when needed
		ClearMap(iZCOwnCache())
		ClearMap(sZCProtoCache())	; [ZC-VarProto]
		iT0 = ElapsedMilliseconds()	; [ZC-VarTime] how long each part of the update takes (shown in the title)
		ZC_VarDebug_Scan()	; [ZC-VarInfo] line / uses / scope from the active source
		iT1 = ElapsedMilliseconds()	; [ZC-VarTime]
		iCount = CountGadgetItems(*VariableViewer\List)
		ClearList(ZCVarRows())	; [ZC-VarSort] was ClearGadgetItems(iZCVarDebugList)

		For iIndex = 0 To iCount - 1
			sShown	= GetGadgetItemText(*VariableViewer\List, iIndex)
			sNew	= ""	; [ZC-VarPrefix]
			sTyped	= sShown	; [ZC-VarType] name as shown, plus its type when known
			sTypeName	= ""	; [ZC-VarTypeCol]
			sRawType	= ""	; [ZC-VarStruct]

			If FindMapElement(sZCVarType(), LCase(sShown)) And FindString(sShown, ".") = 0	; [ZC-VarType] [ZC-VarTypeOnce] not when the name has its type already
				sTyped = sShown + "." + sZCVarType()	; e.g. rc.rect  total.q  sum.mysum  (parser keeps types lowercase)
			EndIf

			Select *VariableViewer\Type	; [ZC-VarTypeCol] Type column for Variable / Array / List / Map
				Case #ITEM_Variable, #ITEM_Array, #ITEM_LinkedList, #ITEM_Map

					If FindMapElement(sZCVarType(), LCase(sShown))
						sTypeName	= sZC_TypeName(sShown, sZCVarType())
						sRawType	= sZCVarType()	; [ZC-VarStruct]
					Else
						sTypeName = sZC_TypeName(sShown, "")	; not declared -> Integer (or String for name$)
					EndIf

			EndSelect

			If *VariableViewer\Type = #ITEM_Variable And FindMapElement(sZCVarType(), LCase(sShown))	; [ZC-VarPrefix]
				sNew = sZC_PrefixedName(sShown, sZCVarType())

				If sNew <> ""
					iChanged + 1
				EndIf

			EndIf

			AddElement(ZCVarRows())	; [ZC-VarSort] row is kept, shown sorted by ZC_VarDebug_Show()
			ZCVarRows()\iNo		= iIndex + 1
			ZCVarRows()\sName	= sTyped	; [ZC-VarType] was sShown
			ZCVarRows()\sType	= sTypeName	; [ZC-VarTypeCol]
			ZCVarRows()\sRawType	= sRawType	; [ZC-VarStruct]
			ZCVarRows()\sNew		= sNew

			sBase	= sShown	; [ZC-VarInfo] name without any Module:: prefix, to find it in the scan
			sCheck	= ""

			If FindString(sBase, "::")
				sBase = StringField(sBase, 2, "::")
			EndIf

			If FindString(sRawType, "/")	; [ZC-VarInfo] checks
				sCheck = "types differ"
			EndIf

			sFullName = ""	; [ZC-VarJump] file this name comes from (the active source when not known)

			If FindMapElement(sZCVarFile(), LCase(sShown))
				sFullName = sZCVarFile()
			ElseIf *ActiveSource
				sFullName = *ActiveSource\FileName$
			EndIf

			ZCVarRows()\sFullFile = sFullName

			If FindMapElement(ZCVarInfo(), LCase(sFullName) + "||" + LCase(sBase))	; [ZC-VarJump] was LCase(sBase) [ZC-VarLocal] "||" = no procedure
				ZCVarRows()\sScope	= sZC_ScopeName(ZCVarInfo()\iScope)
				ZCVarRows()\iUses	= ZCVarInfo()\iUses

				If ZCVarInfo()\iDeclLine
					ZCVarRows()\iLine = ZCVarInfo()\iDeclLine
				Else
					ZCVarRows()\iLine = ZCVarInfo()\iFirstLine
				EndIf

				If ZCVarInfo()\iUses = 1

					If sCheck <> ""
						sCheck = sCheck + ", "
					EndIf

					If ZCVarInfo()\iDeclLine
						sCheck = sCheck + "unused (declared, never used)"
					Else
						sCheck = sCheck + "used once - typo?"
					EndIf

				EndIf

			EndIf

			ZCVarRows()\sCheck = sCheck

			If FindMapElement(sZCVarFile(), LCase(sShown))	; [ZC-VarFile]

				If sZCVarFile() = ""
					ZCVarRows()\sFile = "(not saved yet)"
				Else
					ZCVarRows()\sFile	= GetFilePart(sZCVarFile())
					ZCVarRows()\sPath	= GetPathPart(sZCVarFile())
				EndIf

			EndIf

			If sCheck <> ""
				iProblems + 1
			EndIf

		Next iIndex

		; [ZC-VarLocal] locals: variables that live inside a procedure (Fred's list only has globals / main code)
		sFilter		= GetGadgetText(*VariableViewer\Filter)
		iLocals		= 0
		sActiveKey	= ""	; [ZC-VarSpeed2]

		If *ActiveSource
			sActiveKey = LCase(*ActiveSource\FileName$)
		EndIf

		ForEach ZCVarInfo()

			If ZCVarInfo()\sProc = "" Or StringField(MapKey(ZCVarInfo()), 1, "|") <> sActiveKey	; [ZC-VarSpeed2] locals of the file being edited only (was: every file shown - 7000+ rows)
				Continue	; global / main code, or a local of another file
			EndIf

			If sFilter <> "" And FindString(ZCVarInfo()\sName, sFilter, 1, #PB_String_NoCase) = 0
				Continue	; same filter as the Variable Viewer's filter box
			EndIf

			iLocals + 1
			sRawType	= ZCVarInfo()\sType
			sNew		= ""
			sCheck		= ""

			AddElement(ZCVarRows())
			ZCVarRows()\iNo			= iCount + iLocals
			ZCVarRows()\sProc		= ZCVarInfo()\sProc
			ZCVarRows()\sRawType	= sRawType
			ZCVarRows()\sType		= sZC_TypeName(ZCVarInfo()\sName, sRawType)
			ZCVarRows()\iUses		= ZCVarInfo()\iUses
			ZCVarRows()\sFullFile	= ZCVarInfo()\sFile

			If sRawType <> "" And Right(ZCVarInfo()\sName, 1) <> "$" And FindString(ZCVarInfo()\sName, ".") = 0	; [ZC-VarTypeOnce] added 09/12/2026 - "HomeURL.s" stays, not "HomeURL.s.s"
				ZCVarRows()\sName = ZCVarInfo()\sName + "." + sRawType
			Else
				ZCVarRows()\sName = ZCVarInfo()\sName
			EndIf

			Select ZCVarInfo()\iScope
				Case #SCOPE_LOCAL	: ZCVarRows()\sScope = "Protected"	; (procedure parameters too)
				Case #SCOPE_STATIC	: ZCVarRows()\sScope = "Static"
				Default				: ZCVarRows()\sScope = "Local"		; Define, or just used in the procedure
			EndSelect

			If ZCVarInfo()\iDeclLine
				ZCVarRows()\iLine = ZCVarInfo()\iDeclLine
			Else
				ZCVarRows()\iLine = ZCVarInfo()\iFirstLine
			EndIf

			If *VariableViewer\Type = #ITEM_Variable And sRawType <> ""
				sNew = sZC_PrefixedName(ZCVarInfo()\sName, sRawType)

				If sNew <> ""
					iChanged + 1
				EndIf

			EndIf

			ZCVarRows()\sNew = sNew

			If ZCVarInfo()\iUses = 1

				If ZCVarInfo()\iDeclLine
					sCheck = "unused (declared, never used)"
				Else
					sCheck = "used once - typo?"
				EndIf

			EndIf

			ZCVarRows()\sCheck = sCheck

			If sCheck <> ""
				iProblems + 1
			EndIf

			If ZCVarInfo()\sFile = ""
				ZCVarRows()\sFile = "(not saved yet)"
			Else
				ZCVarRows()\sFile	= GetFilePart(ZCVarInfo()\sFile)
				ZCVarRows()\sPath	= GetPathPart(ZCVarInfo()\sFile)
			EndIf

		Next ZCVarInfo()

		; [ZC-VarSpeed2] only refill the list when something in it changed (refilling thousands of rows is the slow part)
		qZCSig = ElapsedMilliseconds()	; [ZC-SBuild] the signature timed on its own
		sSig = Str(*VariableViewer\Type) + Str(ToolsPanelFrontColor) + Str(ToolsPanelBackColor) + #LF$

		; [ZC-SBuild] changed 25/11/2026 - built with PureBasic's StringBuilder (6.40 and later): sSig + ... on every row
		; copied the whole, ever longer, signature again each time (thousands of rows: slow on every refresh)
		CompilerIf #PB_Compiler_Version >= 640
			iZCSB = CreateStringBuilder(#PB_Any)
		CompilerEndIf

		If iZCSB

			CompilerIf #PB_Compiler_Version >= 640
				AppendStringBuilderString(iZCSB, sSig)

				ForEach ZCVarRows()
					AppendStringBuilderString(iZCSB, ZCVarRows()\sName + "|" + ZCVarRows()\sType + "|" + ZCVarRows()\sScope + "|" + ZCVarRows()\sProc + "|" + Str(ZCVarRows()\iUses) + "|" + ZCVarRows()\sCheck + "|" + Str(ZCVarRows()\iLine) + "|" + ZCVarRows()\sFullFile + #LF$)
				Next ZCVarRows()

				sSig = GetStringBuilderString(iZCSB)
				FreeStringBuilder(iZCSB)	; cleanup
			CompilerEndIf

		Else	; an older compiler (or no memory): as before

			ForEach ZCVarRows()
				sSig = sSig + ZCVarRows()\sName + "|" + ZCVarRows()\sType + "|" + ZCVarRows()\sScope + "|" + ZCVarRows()\sProc + "|" + Str(ZCVarRows()\iUses) + "|" + ZCVarRows()\sCheck + "|" + Str(ZCVarRows()\iLine) + "|" + ZCVarRows()\sFullFile + #LF$
			Next ZCVarRows()

		EndIf

		qZCSig = ElapsedMilliseconds() - qZCSig		; [ZC-SBuild]

		iT2 = ElapsedMilliseconds()	; [ZC-VarTime]
		iT3 = -1					; [ZC-VarTime] -1 = list not refilled (nothing changed)

		If giZCVarFontDirty			; [ZC-VarFont] its font changed in the Preferences: put it on, then fill the list again
			ZC_VarFont_Apply()		; [ZC-VarFont]
			sZCVarLastSig = ""		; [ZC-VarFont]
		EndIf						; [ZC-VarFont]

		If sSig <> sZCVarLastSig
			sZCVarLastSig = sSig
			; [ZC-VarNoFlash3] changed: only when the Preferences font / colours really changed. Setting the font
			; made Windows clear the whole list to black and lay it out again - on every refill (e.g. after a
			; double-click jump that opens another file)
			If iZC_VarFontHandle() <> iZCVarAppliedFont Or ToolsPanelFrontColor <> iZCVarAppliedFront Or ToolsPanelBackColor <> iZCVarAppliedBack Or ToolsPanelUseColors <> iZCVarAppliedUse	; [ZC-VarNoFlash3]
				iZCVarAppliedFont	= iZC_VarFontHandle()	; [ZC-VarNoFlash3] [ZC-VarFont] (was ToolsPanelFontID; the If above too)
				iZCVarAppliedFront	= ToolsPanelFrontColor	; [ZC-VarNoFlash3]
				iZCVarAppliedBack	= ToolsPanelBackColor	; [ZC-VarNoFlash3]
				iZCVarAppliedUse	= ToolsPanelUseColors	; [ZC-VarNoFlash3]
				ToolsPanel_ApplyColors(iZCVarDebugList)	; [ZC-VarColors] again, so a change in Preferences shows up too
				ZC_VarDock_ApplyColors()				; [ZC-VarPanelColors] the panel's background, title and legend too

				If giZCVarFont									; [ZC-VarFont] ToolsPanel_ApplyColors() puts the Tools panel's font on: ours again
					SetGadgetFont(iZCVarDebugList, iZC_VarFontHandle())	; [ZC-VarFont]
				EndIf											; [ZC-VarFont]
			EndIf																																								; [ZC-VarNoFlash3]
			ZC_VarDebug_Show()	; [ZC-VarSort]
			iT3 = ElapsedMilliseconds() - iT2	; [ZC-VarTime]
		EndIf

		sTimes = "   scan " + Str(iT1 - iT0) + " ms, rows " + Str(iT2 - iT1) + " ms (signature " + Str(qZCSig) + "), list "	; [ZC-VarTime] [ZC-SBuild] + signature

		If iT3 >= 0
			sTimes = sTimes + Str(iT3) + " ms"
		Else
			sTimes = sTimes + "unchanged"
		EndIf

		ZC_DebugLog("VarViewer", "panel " + GetFilePart(*ActiveSource\FileName$) + ":" + sTimes)	; [ZC-SpeedStartup] the docked panel's own work

		; [ZC-VarSpeed] sZCVarFile() is now cleared by ZC_VarDebug_BeginUpdate(), ZCVarInfo() is kept (scan cache)

		If *VariableViewer\Type = #ITEM_Variable	; [ZC-VarPrefix] show how many need changing
			SetGadgetText(iZCVarDockTitle, "Variable Viewer - debug   [" + VariableViewer_OptionName(*VariableViewer\Current) + ": " + Str(iCount) + ",  locals: " + Str(iLocals) + ",  to check: " + Str(iProblems) + "]" + sTimes)	; [ZC-VarInfo] to check [ZC-VarLocal] locals
		Else
			SetGadgetText(iZCVarDockTitle, "Variable Viewer - debug   [" + VariableViewer_OptionName(*VariableViewer\Current) + ": " + Str(iCount) + ",  locals: " + Str(iLocals) + ",  to check: " + Str(iProblems) + "]" + sTimes)	; [ZC-VarInfo] to check [ZC-VarLocal] locals
		EndIf

		GadgetToolTip(iZCVarDockTitle, GetGadgetText(iZCVarDockTitle))	; [ZC-VarTitleLine] the whole title, when it is cut with "..."

	EndIf

EndProcedure
Procedure ZC_VarDebug_Fill()	; [ZC-VarSpeed] called by UpdateVariableViewer(): while typing, refresh once 300 ms after the last change
	; [ZC-VarTabs] another tab (source) or another Variable Viewer type: refresh straight away.
	; The wait is now checked by the 150 ms hover timer (the one-shot timer missed tab changes).

	If iZCVarDebugWin = 0
		ProcedureReturn
	EndIf

	If *ActiveSource <> *ZCVarLastSource Or *VariableViewer\Type <> iZCVarLastType
		*ZCVarLastSource	= *ActiveSource
		iZCVarLastType		= *VariableViewer\Type
		iZCVarFillDue		= 0
		ZC_VarDebug_DoFill()
	Else
		iZCVarFillDue = ElapsedMilliseconds() + 300	; asking again moves it on
	EndIf

EndProcedure

; [ZC-VarTip] ---------------------------------------------------------------------------------
; [ZC-VarTip] Hover info: rest the mouse on a row for a moment and a small info box shows what
; [ZC-VarTip] there is to know about it (structure fields, what a Check means). Rows with nothing
; [ZC-VarTip] extra to say show nothing. A timer polls where the mouse is (ListIcon gadgets give
; [ZC-VarTip] PB no mouse-move events).
; [ZC-VarTip3] Boxes cascade like submenus: resting on (or clicking) a > line opens that structure
; [ZC-VarTip3] in a new box beside it; the boxes before it stay open. Resting on another line of a
; [ZC-VarTip3] box closes the boxes after it. Leaving all boxes and the row closes them all.
; [ZC-VarTip3] (replaces the one-box-with-Back version of [ZC-VarTip2] .. [ZC-VarTipStay])
; [ZC-VarTip] ---------------------------------------------------------------------------------
Global iZCVarTipRowShown.i = -1	; [ZC-VarTip2] list row the boxes belong to
Global iZCVarTipAway.i			; [ZC-VarTip2] ElapsedMilliseconds() when the mouse left row and boxes, 0 = not away
Global iZCVarTipLineH.i			; [ZC-VarTip2] line height in canvas pixels
Global iZCVarTipPad.i			; [ZC-VarTip2] inner margin in canvas pixels

Procedure ZC_VarTip_HideFrom(iLevel.i)	; [ZC-VarTip3] hide this box and all boxes after it
	Protected i.i

	For i = iLevel To #ZC_TipLevels - 1

		If ZCTip(i)\iShown And IsWindow(ZCTip(i)\iWin)
			HideWindow(ZCTip(i)\iWin, #True)
		EndIf

		ZCTip(i)\iShown		= #False
		ZCTip(i)\iHot		= -1
		ZCTip(i)\iOpenLine	= -1
		ClearList(ZCTip(i)\Lines())
	Next i

	If iLevel > 0
		ZCTip(iLevel - 1)\iOpenLine = -1	; the parent has no open child any more
	EndIf

EndProcedure

Procedure ZC_VarTip_Hide()	; [ZC-VarTip] hide all boxes

	ZC_VarTip_HideFrom(0)
	iZCVarTipShown		= #False
	iZCVarTipRowShown	= -1
	iZCVarTipAway		= 0
EndProcedure

Procedure ZC_VarTip_AddLine(iLevel.i, sLeft.s, sRight.s, iKind.i = 0, sValue.s = "", lColor.l = -1)	; [ZC-VarTip2] [ZC-VarTip3] per box
	AddElement(ZCTip(iLevel)\Lines())
	ZCTip(iLevel)\Lines()\sLeft		= sLeft
	ZCTip(iLevel)\Lines()\sRight	= sRight
	ZCTip(iLevel)\Lines()\iKind		= iKind
	ZCTip(iLevel)\Lines()\sValue	= sValue
	ZCTip(iLevel)\Lines()\lColor	= lColor
EndProcedure

Procedure.l lZC_TypeColor(sWords.s)	; [ZC-VarTipColor] editor colour for a type in words (same rules as the list), -1 = none

	If FindString(sWords, "Pointer")	; also "Array of Pointer ..."
		ProcedureReturn Colors(#COLOR_Pointer)\DisplayValue
	ElseIf FindString(sWords, "Structure")
		ProcedureReturn Colors(#COLOR_Structure)\DisplayValue
	ElseIf FindString(sWords, "String")
		ProcedureReturn Colors(#COLOR_String)\DisplayValue
	ElseIf sWords <> ""
		ProcedureReturn Colors(#COLOR_Number)\DisplayValue
	EndIf

	ProcedureReturn -1
EndProcedure

Procedure ZC_VarTip_AddStruct(iLevel.i, sStruct.s, sHeadRight.s)	; [ZC-VarTip2] heading, look-up line and one level of fields
	Protected NewList sFields.s()
	Protected sEntry.s, sFieldName.s, sFieldType.s, sKind.s, sWords.s, iPointer.i

	Protected sKey.s, i.i	; [ZC-VarSpeed2]

	If sZC_FindPrototype(sStruct) <> ""			; [ZC-VarProto] a Prototype: its declaration, no fields / look-up line
		ZC_VarTip_AddLine(iLevel, sZC_FindPrototype(sStruct), sHeadRight, 0, "", Colors(#COLOR_Structure)\DisplayValue)
		ZC_VarTip_AddLine(iLevel, "   (a procedure type: holds the address of a procedure to call)", "")
		ProcedureReturn
	EndIf

	ZC_VarTip_AddLine(iLevel, "Structure " + sStruct, sHeadRight, 0, "", Colors(#COLOR_Structure)\DisplayValue)
	sKey = LCase(sStruct)

	If FindMapElement(iZCOwnCache(), sKey) = 0	; [ZC-VarSpeed2] looked up once per refresh
		iZCOwnCache(sKey) = 2 - iZC_IsOwnStructure(sStruct)
	EndIf

	If iZCOwnCache(sKey) = 2
		ZC_VarTip_AddLine(iLevel, "Look up " + UCase(sStruct) + " on Microsoft Learn", "", 2, sStruct)
	EndIf

	If FindMapElement(sZCStructCache(), sKey) = 0	; [ZC-VarSpeed2] FindStructure() only the first time per refresh

		If FindStructure(sStruct, sFields()) And ListSize(sFields())
			sZCStructCache(sKey) = ""

			ForEach sFields()
				sZCStructCache(sKey) = sZCStructCache(sKey) + sFields() + Chr(10)
			Next sFields()

		Else
			sZCStructCache(sKey) = Chr(1)
		EndIf

	EndIf

	If sZCStructCache(sKey) = Chr(1)
		ZC_VarTip_AddLine(iLevel, "   (no fields found)", "")
		ProcedureReturn
	EndIf

	ClearList(sFields())

	For i = 1 To CountString(sZCStructCache(sKey), Chr(10))
		AddElement(sFields())
		sFields() = StringField(sZCStructCache(sKey), i, Chr(10))
	Next i

	ForEach sFields()
		sEntry		= Trim(ReplaceString(sFields(), Chr(9), " "))
		sFieldName	= StructureFieldName(sFields())
		sFieldType	= LCase(StructureFieldType(sFields()))
		sKind		= StructureFieldKind(sFields())	; "Array", "List", "Map" or ""
		iPointer	= Bool(Left(RemoveString(sEntry, " "), 1) = "*" Or FindString(sEntry, " *"))

		If iPointer
			sWords = sZC_TypeName("*" + sFieldName, sFieldType)
		Else
			sWords = sZC_TypeName(sFieldName, sFieldType)
		EndIf

		If sKind <> ""
			sWords = sKind + " of " + sWords
		EndIf

		If iZC_IsBasicType(sFieldType) = #False	; a structure (also pointer / array / list of one): opens in the next box
			ZC_VarTip_AddLine(iLevel, "   " + sEntry, sWords + "   " + Chr($25BA), 1, sFieldType, lZC_TypeColor(sWords))
		Else
			ZC_VarTip_AddLine(iLevel, "   " + sEntry, sWords, 0, "", lZC_TypeColor(sWords))
		EndIf

	Next sFields()

	ClearList(sFields())
EndProcedure

Procedure ZC_VarTip_Draw(iLevel.i, iX.i = -1, iY.i = -1, iPaintOnly.i = #False)	; [ZC-VarTip3] size one box to its lines, paint it, and place it at iX, iY (screen pixels; -1 = keep)
	CompilerIf #CompileWindows	; [ZC-VarLinux] Windows API - on Linux / macOS this does nothing (no hover info boxes there yet)

	; [ZC-VarSpeed2] iPaintOnly: only repaint (highlight moved) - no measuring, resizing or moving
	Protected iWidth.i, iHeight.i, iDrawY.i, iLine.i, lBack.l, lText.l, lEdge.l, lDim.l, lHot.l, lLink.l
	Protected rcWork.RECT, rcTip.RECT

	lBack	= GetSysColor_(#COLOR_INFOBK)
	lText	= GetSysColor_(#COLOR_INFOTEXT)
	lEdge	= RGB(118, 118, 118)
	lDim	= lText
	lHot	= GetSysColor_(#COLOR_HIGHLIGHT)
	lLink	= RGB(0, 102, 204)

	If DarkMode::IsEnabled()
		lBack	= DarkMode::#ControlColor
		lText	= DarkMode::#TextColor
		lEdge	= DarkMode::#BorderColor
		lDim	= RGB(160, 160, 160)
		lHot	= RGB(62, 62, 66)
		lLink	= RGB(110, 170, 255)
	EndIf

	If ToolsPanelUseColors	; [ZC-VarColors] the tools panel colours from Preferences win
		lBack	= ToolsPanelBackColor
		lText	= ToolsPanelFrontColor
		lDim	= RGB((Red(lText) * 2 + Red(lBack)) / 3, (Green(lText) * 2 + Green(lBack)) / 3, (Blue(lText) * 2 + Blue(lBack)) / 3)
	EndIf

	If iPaintOnly = #False	; [ZC-VarSpeed2]

	iZCVarTipPad		= DesktopScaledX(6)
	ZCTip(iLevel)\iCol2	= 0

	If StartDrawing(CanvasOutput(ZCTip(iLevel)\iCanvas))	; measure
		DrawingFont(GetGadgetFont(iZCVarDebugList))
		iZCVarTipLineH = TextHeight("Wg") + DesktopScaledY(3)

		ForEach ZCTip(iLevel)\Lines()

			If ZCTip(iLevel)\Lines()\sRight <> "" And TextWidth(ZCTip(iLevel)\Lines()\sLeft) > ZCTip(iLevel)\iCol2
				ZCTip(iLevel)\iCol2 = TextWidth(ZCTip(iLevel)\Lines()\sLeft)
			EndIf

		Next

		ZCTip(iLevel)\iCol2 + iZCVarTipPad * 3

		ForEach ZCTip(iLevel)\Lines()

			If ZCTip(iLevel)\Lines()\sRight = ""

				If TextWidth(ZCTip(iLevel)\Lines()\sLeft) > iWidth
					iWidth = TextWidth(ZCTip(iLevel)\Lines()\sLeft)
				EndIf

			ElseIf ZCTip(iLevel)\iCol2 + TextWidth(ZCTip(iLevel)\Lines()\sRight) > iWidth
				iWidth = ZCTip(iLevel)\iCol2 + TextWidth(ZCTip(iLevel)\Lines()\sRight)
			EndIf

		Next

		StopDrawing()
	EndIf

	iWidth + iZCVarTipPad * 2

	; [ZC-VarTipScroll] no taller than the screen: show what fits, the mouse wheel scrolls the rest
	SystemParametersInfo_(#SPI_GETWORKAREA, 0, @rcWork, 0)
	ZCTip(iLevel)\iVisible = ListSize(ZCTip(iLevel)\Lines())

	If ZCTip(iLevel)\iVisible > (rcWork\bottom - rcWork\top - iZCVarTipPad * 2) / iZCVarTipLineH
		ZCTip(iLevel)\iVisible = (rcWork\bottom - rcWork\top - iZCVarTipPad * 2) / iZCVarTipLineH
	EndIf

	If ZCTip(iLevel)\iFirst > ListSize(ZCTip(iLevel)\Lines()) - ZCTip(iLevel)\iVisible
		ZCTip(iLevel)\iFirst = ListSize(ZCTip(iLevel)\Lines()) - ZCTip(iLevel)\iVisible
	EndIf

	If ZCTip(iLevel)\iFirst < 0
		ZCTip(iLevel)\iFirst = 0
	EndIf

	iHeight = ZCTip(iLevel)\iVisible * iZCVarTipLineH + iZCVarTipPad * 2

	ResizeWindow(ZCTip(iLevel)\iWin, #PB_Ignore, #PB_Ignore, DesktopUnscaledX(iWidth), DesktopUnscaledY(iHeight))
	ResizeGadget(ZCTip(iLevel)\iCanvas, 0, 0, DesktopUnscaledX(iWidth), DesktopUnscaledY(iHeight))

	EndIf	; [ZC-VarSpeed2] measuring / resizing

	If StartDrawing(CanvasOutput(ZCTip(iLevel)\iCanvas))	; paint
		DrawingFont(GetGadgetFont(iZCVarDebugList))
		Box(0, 0, OutputWidth(), OutputHeight(), lEdge)
		Box(1, 1, OutputWidth() - 2, OutputHeight() - 2, lBack)
		DrawingMode(#PB_2DDrawing_Transparent)
		iDrawY	= iZCVarTipPad
		iLine	= 0

		ForEach ZCTip(iLevel)\Lines()

			If iLine < ZCTip(iLevel)\iFirst Or iLine >= ZCTip(iLevel)\iFirst + ZCTip(iLevel)\iVisible	; scrolled out of the box
				iLine + 1
				Continue
			EndIf

			If iLine = ZCTip(iLevel)\iHot Or iLine = ZCTip(iLevel)\iOpenLine	; under the mouse, or its structure is open in the next box
				Box(2, iDrawY - DesktopScaledY(1), OutputWidth() - 4, iZCVarTipLineH, lHot)
			EndIf

			If ZCTip(iLevel)\Lines()\iKind = 2
				DrawText(iZCVarTipPad, iDrawY, ZCTip(iLevel)\Lines()\sLeft, lLink)
			ElseIf ZCTip(iLevel)\Lines()\lColor <> -1	; [ZC-VarTipColor]
				DrawText(iZCVarTipPad, iDrawY, ZCTip(iLevel)\Lines()\sLeft, ZCTip(iLevel)\Lines()\lColor)
			Else
				DrawText(iZCVarTipPad, iDrawY, ZCTip(iLevel)\Lines()\sLeft, lText)
			EndIf

			If ZCTip(iLevel)\Lines()\sRight <> ""

				If ZCTip(iLevel)\Lines()\lColor <> -1
					DrawText(iZCVarTipPad + ZCTip(iLevel)\iCol2, iDrawY, ZCTip(iLevel)\Lines()\sRight, ZCTip(iLevel)\Lines()\lColor)
				Else
					DrawText(iZCVarTipPad + ZCTip(iLevel)\iCol2, iDrawY, ZCTip(iLevel)\Lines()\sRight, lDim)
				EndIf

			EndIf

			iDrawY	+ iZCVarTipLineH
			iLine	+ 1
		Next

		If ZCTip(iLevel)\iFirst > 0	; [ZC-VarTipScroll] more above / below
			DrawText(OutputWidth() - iZCVarTipPad - TextWidth(Chr($25B2)), iZCVarTipPad, Chr($25B2), lDim)
		EndIf

		If ZCTip(iLevel)\iFirst + ZCTip(iLevel)\iVisible < ListSize(ZCTip(iLevel)\Lines())
			DrawText(OutputWidth() - iZCVarTipPad - TextWidth(Chr($25BC)), iZCVarTipPad + (ZCTip(iLevel)\iVisible - 1) * iZCVarTipLineH, Chr($25BC), lDim)
		EndIf

		StopDrawing()
	EndIf

	If iPaintOnly	; [ZC-VarSpeed2] nothing to move
		ProcedureReturn
	EndIf

	If iX = -1	; keep where it is
		GetWindowRect_(WindowID(ZCTip(iLevel)\iWin), @rcTip)
		iX = rcTip\left
		iY = rcTip\top
	EndIf

	If iX + iWidth > rcWork\right	; keep it on the screen
		iX = rcWork\right - iWidth
	EndIf

	If iY + iHeight > rcWork\bottom
		iY = rcWork\bottom - iHeight
	EndIf

	If iY < rcWork\top
		iY = rcWork\top
	EndIf

	SetWindowPos_(WindowID(ZCTip(iLevel)\iWin), 0, iX, iY, 0, 0, #SWP_NOSIZE | #SWP_NOZORDER | #SWP_NOACTIVATE)

	If ZCTip(iLevel)\iShown = #False
		HideWindow(ZCTip(iLevel)\iWin, #False, #PB_Window_NoActivate)
		ZCTip(iLevel)\iShown = #True
	EndIf

	CompilerEndIf	; [ZC-VarLinux]
EndProcedure

Procedure ZC_VarTip_Show(iRow.i)	; [ZC-VarTip] build the first box for a row and show it next to the mouse
	CompilerIf #CompileWindows	; [ZC-VarLinux] Windows API - on Linux / macOS this does nothing (no hover info boxes there yet)

	Protected sStruct.s, ptMouse.POINT
	Protected rcZCList.RECT	; [ZC-VarTipLeft] the list on the screen

	If ZCTip(0)\iWin = 0 Or SelectElement(ZCVarRows(), iRow) = 0
		ProcedureReturn
	EndIf

	ZC_VarTip_HideFrom(0)	; [ZC-VarTip3]
	ZCTip(0)\iFirst = 0
	sStruct = StringField(ZCVarRows()\sRawType, 1, "/")

	If giZCVarCompact	; [ZC-VarCompact] what the hidden columns hold, at the top of the box

		If ZCVarRows()\sProc <> ""
			ZC_VarTip_AddLine(0, "Procedure", ZCVarRows()\sProc)
		Else
			ZC_VarTip_AddLine(0, "Procedure", "(global / main code)")
		EndIf

		If ZCVarRows()\iUses
			ZC_VarTip_AddLine(0, "Uses", Str(ZCVarRows()\iUses))
		EndIf

		If ZCVarRows()\sCheck <> ""
			ZC_VarTip_AddLine(0, "Check", ZCVarRows()\sCheck, 0, "", lZC_VarMarkColor(ZCVarRows()\sCheck))
		EndIf

		If ZCVarRows()\iLine
			ZC_VarTip_AddLine(0, "Line", Str(ZCVarRows()\iLine))
		EndIf

		If ZCVarRows()\sFile <> ""
			ZC_VarTip_AddLine(0, "File", ZCVarRows()\sFile)
		EndIf

		If ZCVarRows()\sPath <> ""
			ZC_VarTip_AddLine(0, "Path", ZCVarRows()\sPath)
		EndIf

	EndIf

	If iZC_IsBasicType(sStruct) = #False	; structure (or pointer to one): its fields

		If ListSize(ZCTip(0)\Lines())	; [ZC-VarCompact] a gap after the compact lines
			ZC_VarTip_AddLine(0, "", "")
		EndIf

		If Left(ZCVarRows()\sType, 7) = "Pointer"	; [ZC-VarTipOpen]
			ZC_VarTip_AddStruct(0, sStruct, "(through a pointer)")
		Else
			ZC_VarTip_AddStruct(0, sStruct, "")
		EndIf

	EndIf

	If ZCVarRows()\sCheck <> ""	; what the Check column means

		If ListSize(ZCTip(0)\Lines())
			ZC_VarTip_AddLine(0, "", "")
		EndIf

		If FindString(ZCVarRows()\sCheck, "types differ")
			ZC_VarTip_AddLine(0, "Declared with different types:", ZCVarRows()\sType)
		EndIf

		If FindString(ZCVarRows()\sCheck, "unused")
			ZC_VarTip_AddLine(0, "Declared but never used again", "safe to delete?")
		EndIf

		If FindString(ZCVarRows()\sCheck, "typo")
			ZC_VarTip_AddLine(0, "Never declared and used only once", "a typo?")
		EndIf

	EndIf

	If ListSize(ZCTip(0)\Lines()) = 0	; nothing worth showing for this row
		ZC_VarTip_Hide()
		ProcedureReturn
	EndIf

	GetCursorPos_(@ptMouse)	; just below the mouse, close enough to move into
	GetWindowRect_(GadgetID(iZCVarDebugList), @rcZCList)	; [ZC-VarTipLeft]

	; [ZC-VarTipLeft] changed 24/11/2026 - always at the left of the list, just past the No. column (was: right of the
	; mouse, so it jumped about and could cover the row's own name): the row's number stays readable, the box in one place
	ZC_VarTip_Draw(0, rcZCList\left + GetGadgetItemAttribute(iZCVarDebugList, 0, #PB_ListIcon_ColumnWidth, 0), ptMouse\y + DesktopScaledY(6))
	iZCVarTipShown		= #True
	iZCVarTipRowShown	= iRow
	iZCVarTipAway		= 0
	CompilerEndIf	; [ZC-VarLinux]
EndProcedure

Procedure ZC_VarTip_Open(iLevel.i, iLine.i)	; [ZC-VarTip3] do what a line does: open its structure in the next box, or Microsoft Learn
	CompilerIf #CompileWindows	; [ZC-VarLinux] Windows API - on Linux / macOS this does nothing (no hover info boxes there yet)

	Protected sValue.s, sField.s, sFrom.s, iChild.i, rcParent.RECT, rcWork.RECT, iX.i, iY.i

	If iLine < 0 Or SelectElement(ZCTip(iLevel)\Lines(), iLine) = 0
		ProcedureReturn
	EndIf

	sValue = ZCTip(iLevel)\Lines()\sValue

	Select ZCTip(iLevel)\Lines()\iKind
		Case 1	; a structure: open it in the next box, lined up with this line
			iChild = iLevel + 1

			If iChild >= #ZC_TipLevels Or ZCTip(iLevel)\iOpenLine = iLine
				ProcedureReturn	; deepest box reached, or already open
			EndIf

			sField = StructureFieldName(Trim(ZCTip(iLevel)\Lines()\sLeft))
			FirstElement(ZCTip(iLevel)\Lines())
			sFrom = Mid(ZCTip(iLevel)\Lines()\sLeft, Len("Structure ") + 1)

			ZC_VarTip_HideFrom(iChild)
			ZCTip(iChild)\iFirst = 0
			ZC_VarTip_AddStruct(iChild, sValue, "from " + sFrom + "\" + sField)
			ZCTip(iLevel)\iOpenLine = iLine
			ZC_VarTip_Draw(iLevel, -1, -1, #True)	; shows which line is open [ZC-VarSpeed2] repaint only

			GetWindowRect_(WindowID(ZCTip(iLevel)\iWin), @rcParent)
			iX = rcParent\right - DesktopScaledX(2)
			iY = rcParent\top + iZCVarTipPad + (iLine - ZCTip(iLevel)\iFirst) * iZCVarTipLineH - iZCVarTipPad
			ZC_VarTip_Draw(iChild, iX, iY)

			; no room on the right: put it on the left of the parent instead
			SystemParametersInfo_(#SPI_GETWORKAREA, 0, @rcWork, 0)
			GetWindowRect_(WindowID(ZCTip(iChild)\iWin), @rcParent)

			If rcParent\left < iX
				GetWindowRect_(WindowID(ZCTip(iLevel)\iWin), @rcWork)
				SetWindowPos_(WindowID(ZCTip(iChild)\iWin), 0, rcWork\left - (rcParent\right - rcParent\left) + DesktopScaledX(2), rcParent\top + iZCVarTipLineH * 3, 0, 0, #SWP_NOSIZE | #SWP_NOZORDER | #SWP_NOACTIVATE)	; [ZC-VarSpeed2] 3 lines lower, so the box it covers stays readable where it matters
			EndIf

		Case 2	; Microsoft Learn
			OpenWebBrowser("https://learn.microsoft.com/en-us/search/?terms=" + URLEncoder(UCase(sValue) + " structure"))
	EndSelect

	CompilerEndIf	; [ZC-VarLinux]
EndProcedure

Procedure ZC_VarTip_CanvasEvent()	; [ZC-VarTip2] mouse over / click inside a box [ZC-VarTip3] any of them
	Protected iLevel.i, iLine.i, i.i

	iLevel = -1

	For i = 0 To #ZC_TipLevels - 1

		If ZCTip(i)\iCanvas = EventGadget()
			iLevel = i
			Break
		EndIf

	Next i

	If iLevel < 0 Or iZCVarTipLineH = 0
		ProcedureReturn
	EndIf

	iLine = ZCTip(iLevel)\iFirst + (GetGadgetAttribute(ZCTip(iLevel)\iCanvas, #PB_Canvas_MouseY) - iZCVarTipPad) / iZCVarTipLineH

	If iLine < 0 Or SelectElement(ZCTip(iLevel)\Lines(), iLine) = 0 Or ZCTip(iLevel)\Lines()\iKind = 0
		iLine = -1	; not on a clickable line
	EndIf

	Select EventType()

		Case #PB_EventType_MouseWheel	; [ZC-VarTipScroll] scroll a long box, 3 lines a notch
			ZCTip(iLevel)\iFirst - GetGadgetAttribute(ZCTip(iLevel)\iCanvas, #PB_Canvas_WheelDelta) * 3
			ZCTip(iLevel)\iHot = -1
			ZC_VarTip_HideFrom(iLevel + 1)	; its child box no longer lines up
			ZC_VarTip_Draw(iLevel)

		Case #PB_EventType_MouseMove, #PB_EventType_MouseLeave

			If EventType() = #PB_EventType_MouseLeave
				iLine = -1
			EndIf

			If iLine <> ZCTip(iLevel)\iHot	; highlight follows the mouse
				ZCTip(iLevel)\iHot		= iLine
				ZCTip(iLevel)\iHotSince	= ElapsedMilliseconds()
				ZC_VarTip_Draw(iLevel, -1, -1, #True)	; [ZC-VarSpeed2] repaint only
			EndIf

		Case #PB_EventType_LeftButtonDown	; [ZC-VarTipOpen] act on the press
			ZC_VarTip_Open(iLevel, iLine)
	EndSelect

EndProcedure

Procedure ZC_VarDebug_HoverSelect(iRow.i)	; [ZC-VarHead] select a row WITHOUT scrolling it into view (SetGadgetState scrolls)
	CompilerIf #CompileWindows	; [ZC-VarLinux] Windows API - on Linux / macOS this does nothing (no hover info boxes there yet)

	Protected lvi.LVITEM

	lvi\stateMask	= #LVIS_SELECTED | #LVIS_FOCUSED
	lvi\state		= #LVIS_SELECTED | #LVIS_FOCUSED
	SendMessage_(GadgetID(iZCVarDebugList), #LVM_SETITEMSTATE, iRow, @lvi)	; single-selection list: the old row is deselected
	CompilerEndIf	; [ZC-VarLinux]
EndProcedure

Procedure ZC_VarTip_Poll()	; [ZC-VarTip] every 150 ms: which row is the mouse on, and has it rested there long enough?
	CompilerIf #CompileWindows	; [ZC-VarLinux] Windows API - on Linux / macOS this does nothing (no hover info boxes there yet)

	Protected ptMouse.POINT, ptScreen.POINT, rcList.RECT, rcTip.RECT, hti.LVHITTESTINFO, hList.i, iRow.i, hFore.i
	Protected rcHead.RECT, hHead.i	; [ZC-VarHead]
	Protected iLevel.i, i.i, iForeOK.i	; [ZC-VarTip3]

	If iZCVarDebugWin = 0 Or IsGadget(iZCVarDebugList) = 0
		ProcedureReturn
	EndIf

	; [ZC-SpeedVarTip] working in another program and no box open: nothing to check (it ran every 150 ms)
	If iZCVarTipShown = 0 And GetActiveWindow() = -1		; [ZC-SpeedVarTip]
		ProcedureReturn										; [ZC-SpeedVarTip]
	EndIf													; [ZC-SpeedVarTip]

	hList = GadgetID(iZCVarDebugList)
	GetCursorPos_(@ptScreen)

	If iZCVarTipShown	; [ZC-VarTip3] mouse in one of the boxes (deepest first): keep them
		iLevel = -1

		For i = #ZC_TipLevels - 1 To 0 Step -1

			If ZCTip(i)\iShown
				GetWindowRect_(WindowID(ZCTip(i)\iWin), @rcTip)

				If ptScreen\x >= rcTip\left And ptScreen\x < rcTip\right And ptScreen\y >= rcTip\top And ptScreen\y < rcTip\bottom
					iLevel = i
					Break
				EndIf

			EndIf

		Next i

		If iLevel >= 0
			iZCVarTipAway = 0

			If ElapsedMilliseconds() - ZCTip(iLevel)\iHotSince >= 450	; the mouse rested on a line of this box

				If ZCTip(iLevel)\iHot >= 0 And ZCTip(iLevel)\iHot <> ZCTip(iLevel)\iOpenLine And SelectElement(ZCTip(iLevel)\Lines(), ZCTip(iLevel)\iHot)

					If ZCTip(iLevel)\Lines()\iKind = 1	; a > line: open it like a submenu
						ZC_VarTip_Open(iLevel, ZCTip(iLevel)\iHot)
					EndIf

				ElseIf ZCTip(iLevel)\iOpenLine >= 0 And ZCTip(iLevel)\iHot <> ZCTip(iLevel)\iOpenLine
					ZC_VarTip_HideFrom(iLevel + 1)	; resting somewhere else in this box: close the boxes after it
					ZC_VarTip_Draw(iLevel, -1, -1, #True)	; [ZC-VarSpeed2] repaint only
				EndIf

			EndIf

			ProcedureReturn
		EndIf

	EndIf

	ptMouse\x = ptScreen\x
	ptMouse\y = ptScreen\y
	ScreenToClient_(hList, @ptMouse)
	GetClientRect_(hList, @rcList)
	iRow	= -1
	hHead	= SendMessage_(hList, #LVM_GETHEADER, 0, 0)	; [ZC-VarHead] the column header is inside the list's client area

	If hHead And IsWindowVisible_(hHead)
		GetWindowRect_(hHead, @rcHead)
		MapWindowPoints_(0, hList, @rcHead, 2)
		rcList\top = rcHead\bottom	; mouse over the header counts as off the list (so resizing columns works)
	EndIf

	hFore	= GetForegroundWindow_()
	iForeOK	= Bool(hFore = WindowID(#WINDOW_Main))

	For i = 0 To #ZC_TipLevels - 1	; [ZC-VarTip3] or one of the boxes

		If ZCTip(i)\iWin And hFore = WindowID(ZCTip(i)\iWin)
			iForeOK = #True
		EndIf

	Next i

	; only while the IDE is the active program and the mouse is inside the list
	If iForeOK And ptMouse\x >= 0 And ptMouse\y >= rcList\top And ptMouse\x < rcList\right And ptMouse\y < rcList\bottom
		hti\pt\x	= ptMouse\x
		hti\pt\y	= ptMouse\y
		iRow		= SendMessage_(hList, #LVM_SUBITEMHITTEST, 0, @hti)	; -1 over the header or empty space [ZC-VarNameOnly] was #LVM_HITTEST (row only)

		If iRow >= 0 And (hti\flags & #LVHT_ONITEM) = 0	; [ZC-VarHead] only when really on a row
			iRow = -1
		EndIf

		If iRow >= 0 And hti\iSubItem <> 1	; [ZC-VarNameOnly] the info box only for the Name column (column 1), not the whole row
			iRow = -1
		EndIf

	EndIf

	If iZCVarTipShown	; [ZC-VarTip2] boxes open: give the mouse a moment to cross other rows on its way into them

		If iRow = iZCVarTipRowShown
			iZCVarTipAway = 0
		ElseIf iZCVarTipAway = 0
			iZCVarTipAway = ElapsedMilliseconds()
		ElseIf ElapsedMilliseconds() - iZCVarTipAway > 450
			ZC_VarTip_Hide()
			iZCVarTipRow	= iRow	; start waiting on the row it is on now
			iZCVarTipSince	= ElapsedMilliseconds()
			iZCVarTipDone	= -1

			If iRow >= 0	; [ZC-VarHoverSel] select it too
				CompilerIf #ZC_HoverSelect	; [ZC-VarClickSel] off: rows are selected by clicking again
					ZC_VarDebug_HoverSelect(iRow)	; [ZC-VarHead] no scrolling
				CompilerEndIf
			EndIf

		EndIf

		ProcedureReturn
	EndIf

	If iRow <> iZCVarTipRow	; moved to another row (or off the list): start the wait again
		iZCVarTipRow	= iRow
		iZCVarTipSince	= ElapsedMilliseconds()

		If iRow >= 0	; [ZC-VarHoverSel] the row under the mouse is selected (highlighted) straight away
			CompilerIf #ZC_HoverSelect	; [ZC-VarClickSel] off: rows are selected by clicking again
				ZC_VarDebug_HoverSelect(iRow)	; [ZC-VarHead] no scrolling
			CompilerEndIf
		EndIf

	ElseIf iRow >= 0 And iZCVarTipDone <> iRow And ElapsedMilliseconds() - iZCVarTipSince >= 450
		iZCVarTipDone = iRow	; once per visit, so a row with nothing to show isn't rebuilt every poll
		ZC_VarTip_Show(iRow)
	EndIf

	If iRow < 0
		iZCVarTipDone = -1
	EndIf

	CompilerEndIf	; [ZC-VarLinux]
EndProcedure
; [ZC-VarTip] end -----------------------------------------------------------------------------

Procedure ZC_VarDebug_Timer()	; [ZC-VarSpeed] the timer fired: refresh the panel now

	If EventTimer() = #ZC_VarTipTimer	; [ZC-VarTip] [ZC-VarTabs] also runs the waiting refresh

		If iZCVarFillDue And ElapsedMilliseconds() >= iZCVarFillDue
			iZCVarFillDue = 0

			If iZCVarDebugWin And *VariableViewer\IsEnabled
				ZC_VarDebug_DoFill()
			EndIf

		EndIf

		ZC_VarTip_Poll()
	EndIf

EndProcedure

Procedure ZC_VarDebug_BeginUpdate()	; [ZC-VarSpeed] UpdateVariableViewer() starts collecting names: forget the last lot
	ClearMap(sZCVarType())
	ClearMap(sZCVarFile())
EndProcedure
; [ZC-VarDebug] end ---------------------------------------------------------------------------

CompilerElse	; [ZC-OptVar] the Variable panel left out: stand-ins for what the rest of the IDE uses

	Global iZCVarDebugWin.i		; [ZC-OptVar] always 0: the panel is never shown (ZC_Zones.pb, ScintillaHighlighting.pb, ZC_FlowChart.pb)
	Global iZCVarDebugList.i	; [ZC-OptVar] always 0: no list
	Global sZCNoteFile.s		; [ZC-OptVar] set by UpdateVariableViewer(), not used

	Structure ZC_VarRowData		; [ZC-OptVar] only the fields ZC_FlowChart.pb reads
		iLine.i
		sFullFile.s
	EndStructure
	Global NewList ZCVarRows.ZC_VarRowData()	; [ZC-OptVar] stays empty

	Procedure ZC_VarDebug_Note(*Item.SourceItem, sShown.s)	; [ZC-OptVar] nothing to note
	EndProcedure

	Procedure ZC_VarDebug_BeginUpdate()	; [ZC-OptVar]
	EndProcedure

	Procedure ZC_VarDebug_Fill()	; [ZC-OptVar]
	EndProcedure

	Procedure ZC_VarDebug_Open()	; [ZC-OptVar] picking an entry in the Variable Viewer opens nothing
	EndProcedure

	Procedure ZC_VarDock_Create()	; [ZC-OptVar] no panel to make
	EndProcedure

	Procedure.i iZC_VarDock_Layout(iLeft.i, iTop.i, iWidth.i, iHeight.i)	; [ZC-OptVar] the editor keeps all the width
		ProcedureReturn iWidth
	EndProcedure

	Procedure.i iZC_VarDock_Used()	; [ZC-OptVar] nothing on the left
		ProcedureReturn 0
	EndProcedure

	Procedure.i iZC_VarPick(sName.s, sFile.s = "", iLine.i = 0)	; [ZC-OptVar] no row to pick
		ProcedureReturn 0
	EndProcedure

	Procedure ZC_VarPickFromText(sText.s, sFile.s, iLine.i)	; [ZC-OptVar]
	EndProcedure

CompilerEndIf	; [ZC-OptVar]

Procedure VariableViewer_AddFromTree(*Node.RadixNode, ModuleName$)
  Protected *Item.SourceItem
  Static NewList *SourceItems()
  
  RadixEnumerateAll(*Node, *SourceItems())
  
  ForEach *SourceItems()
    *Item.SourceItem = *SourceItems()
    AddElement(VariableViewerItems())
    VariableViewerItems() = ModulePrefix(*Item\Name$, ModuleName$)
    ZC_VarDebug_Note(*Item, VariableViewerItems())	; [ZC-VarPrefix] remember its declared type
  Next *SourceItems()
EndProcedure


Procedure ZC_UpdateVariableViewer_Inner()	; [ZC-PanelTime] 20/12/2026 renamed: the timing wrapper UpdateVariableViewer() follows
  Protected Type, Filter$, OldCount, index, *Last, i
	Protected qZCStart.q = ElapsedMilliseconds()		; [ZC-SpeedStartup] how long it takes, %TEMP%\ZC-VarViewer.txt (#IsDebugMode)
  
  If *VariableViewer\IsEnabled And *ActiveSource
    If *ActiveSource = *ProjectInfo Or *ActiveSource\IsCode = 0
      ClearGadgetItems(*VariableViewer\List)
      ZC_VarDebug_Fill()	; [ZC-VarDebug] mirror the (empty) list
      
    Else
      
      ;StartGadgetFlickerFix(*VariableViewer\List)
      
      Type = *VariableViewer\Type
      ClearList(VariableViewerItems())
      ZC_VarDebug_BeginUpdate()	; [ZC-VarSpeed] fresh type / file notes for this update
      
      ; Generate the sorted index for the active source
      ; does nothing if the data is already indexed
      SortParserData(@*ActiveSource\Parser, *ActiveSource)
      
      ; add ActiveSource items
      ForEach *ActiveSource\Parser\Modules()
        If Left(MapKey(*ActiveSource\Parser\Modules()), 6) <> "IMPL::"
          sZCNoteFile = *ActiveSource\FileName$	; [ZC-VarFile]
          VariableViewer_AddFromTree(*ActiveSource\Parser\Modules()\Indexed[Type], *ActiveSource\Parser\Modules()\Name$)
        EndIf
      Next *ActiveSource\Parser\Modules()
      
      ; Add items from project sources
      If *VariableViewer\ShowProject And *ActiveSource\ProjectFile
        ForEach ProjectFiles()
          ForEach ProjectFiles()\Parser\Modules()
            If Left(MapKey(ProjectFiles()\Parser\Modules()), 6) <> "IMPL::"
              If ProjectFiles()\Source = 0
                sZCNoteFile = ProjectFiles()\FileName$	; [ZC-VarFile]
                VariableViewer_AddFromTree(ProjectFiles()\Parser\Modules()\Indexed[Type], ProjectFiles()\Parser\Modules()\Name$)
              ElseIf ProjectFiles()\Source And ProjectFiles()\Source <> *ActiveSource
                sZCNoteFile = ProjectFiles()\FileName$	; [ZC-VarFile]
                VariableViewer_AddFromTree(ProjectFiles()\Source\Parser\Modules()\Indexed[Type], ProjectFiles()\Parser\Modules()\Name$)
              EndIf
            EndIf
          Next ProjectFiles()\Parser\Modules()
        Next ProjectFiles()
      EndIf
      
      ; Add items from open files
      If *VariableViewer\ShowAllFiles
        ForEach FileList()
          If @FileList() <> *ProjectInfo And @FileList() <> *ActiveSource And (*VariableViewer\ShowProject = 0 Or FileList()\ProjectFile = 0)
            ForEach FileList()\Parser\Modules()
              If Left(MapKey(FileList()\Parser\Modules()), 6) <> "IMPL::"
                sZCNoteFile = FileList()\FileName$	; [ZC-VarFile]
                VariableViewer_AddFromTree(FileList()\Parser\Modules()\Indexed[Type], FileList()\Parser\Modules()\Name$)
              EndIf
            Next FileList()\Parser\Modules()
          EndIf
        Next FileList()
        ChangeCurrentElement(FileList(), *ActiveSource) ; important!
      EndIf
      
      ; Filter and sort the list
      Filter$ = GetGadgetText(*VariableViewer\Filter)
      If Filter$
        ForEach VariableViewerItems()
          If FindString(VariableViewerItems(), Filter$, 1, #PB_String_NoCase) = 0
            DeleteElement(VariableViewerItems())
          EndIf
        Next VariableViewerItems()
      EndIf
      SortList(VariableViewerItems(), #PB_Sort_Ascending | #PB_Sort_NoCase)
      
      ; Update the gadget and eliminate doubles
      OldCount = CountGadgetItems(*VariableViewer\List)
      index    = 0
      *Last    = @""
      
      ForEach VariableViewerItems()
        ; The PeekI is because @StringList() is a pointer to the list element
        If CompareMemoryString(*Last, PeekI(@VariableViewerItems()), #PB_String_NoCaseAscii) <> #PB_String_Equal
          *Last = PeekI(@VariableViewerItems())
          
          If index < OldCount
            ; [ZC-SpeedVarList] changed: only rows whose text changed are set (each set repaints the row;
            ; every row was set on every update, though while typing nearly all stay the same)
            If GetGadgetItemText(*VariableViewer\List, index) <> VariableViewerItems()	; [ZC-SpeedVarList]
              SetGadgetItemText(*VariableViewer\List, index, VariableViewerItems())
            EndIf																	; [ZC-SpeedVarList]
          Else
            AddGadgetItem(*VariableViewer\List, index, VariableViewerItems())
          EndIf
          index + 1
        EndIf
      Next VariableViewerItems()
      
      ; remove any additional items
      If index < OldCount
        For i = OldCount-1 To index Step -1
          RemoveGadgetItem(*VariableViewer\List, i)
        Next i
      EndIf
      
      ZC_VarDebug_Fill()	; [ZC-VarDebug] mirror the list into the debug window
      
      ClearList(VariableViewerItems())
      ;StopGadgetFlickerFix(*VariableViewer\List)
    EndIf
  EndIf
  
	If *ActiveSource				; [ZC-SpeedStartup]
		ZC_DebugTime("VarViewer", "UpdateVariableViewer " + GetFilePart(*ActiveSource\FileName$), qZCStart)
	EndIf

EndProcedure

; [ZC-PanelTime] added 20/12/2026 - a timing wrapper round the real one above (only logs while a project loads and 10 s after)
Procedure UpdateVariableViewer()
	Protected qT.q = ElapsedMilliseconds()

	ZC_UpdateVariableViewer_Inner()
	ZC_PanelTime("UpdateVariableViewer", qT)
EndProcedure

Procedure VariableViewer_CreateFunction(*Entry.VariableViewerData)
  Protected i
  
  *Entry\Combo = ComboBoxGadget(#PB_Any, 0, 0, 0, 0)
  For i = 0 To #VariableViewer_NbOptions-1
    AddGadgetItem(*Entry\Combo, -1, Language("Preferences","Option_"+VariableViewer_OptionName(i)))
  Next i
  
  *Entry\Filter = StringGadget(#PB_Any, 0, 0, 0, 0, #Empty$)
  *Entry\List = ListViewGadget(#PB_Any, 0, 0, 0, 0)
  
  If *Entry\IsSeparateWindow = 0 Or NoIndependentToolsColors = 0
    ToolsPanel_ApplyColors(*Entry\List)
  EndIf
  
  If *Entry\Current < 0 Or *Entry\Current >= #VariableViewer_NbOptions
    *Entry\Current = 0
  EndIf
  
  SetGadgetState(*Entry\Combo, *Entry\Current)
  *Entry\Type = *VariableViewerOptionMap\l[*Entry\Current]
  *Entry\IsEnabled = 1
  
  UpdateVariableViewer()
EndProcedure

Procedure VariableViewer_DestroyFunction(*Entry.VariableViewerData)
  
  FreeGadget(*Entry\Combo)
  FreeGadget(*Entry\Filter)
  FreeGadget(*Entry\List)
  
  *Entry\IsEnabled = 0
  
EndProcedure

Procedure VariableViewer_ResizeHandler(*Entry.VariableViewerData, PanelWidth, PanelHeight)
  Protected ComboHeight, FilterHeight
  
  If *Entry\IsSeparateWindow
    ComboHeight = GetRequiredHeight(*Entry\Combo)
    FilterHeight = GetRequiredHeight(*Entry\Combo)
    ResizeGadget(*Entry\Combo, 5, 5, PanelWidth-10, ComboHeight)
    ResizeGadget(*Entry\Filter, 5, ComboHeight + 7, PanelWidth - 10, FilterHeight)
    ResizeGadget(*Entry\List, 5, 10 + ComboHeight + FilterHeight + 3, PanelWidth - 10, PanelHeight - 15 - ComboHeight - FilterHeight)
  Else
    ComboHeight = GetRequiredHeight(*Entry\Combo)
    FilterHeight = GetRequiredHeight(*Entry\Combo)
    ResizeGadget(*Entry\Combo, 0, 0, PanelWidth, ComboHeight)
    ResizeGadget(*Entry\Filter, 0, ComboHeight + 1, PanelWidth, FilterHeight)
    ResizeGadget(*Entry\List, 0, ComboHeight + FilterHeight + 2, PanelWidth, PanelHeight-ComboHeight-FilterHeight-2)
  EndIf
  
EndProcedure

Procedure VariableViewer_EventHandler(*Entry.VariableViewerData, EventGadgetID)
  Protected State
  
  If EventGadgetID = *Entry\List
    If EventType() = #PB_EventType_LeftDoubleClick And GetGadgetState(*Entry\List) <> -1
      If *ActiveSource <> *ProjectInfo
        InsertCodeString(GetGadgetItemText(*Entry\List, GetGadgetState(*Entry\List), 0))
      EndIf
    ElseIf EventType() = #PB_EventType_DragStart And GetGadgetState(*Entry\List) <> -1
      DragText(GetGadgetItemText(*Entry\List, GetGadgetState(*Entry\List), 0), #PB_Drag_Copy)
    EndIf
    
  ElseIf EventGadgetID = *Entry\Combo
    State = GetGadgetState(*Entry\Combo)
    If State <> -1 And State <> *Entry\Current
      *Entry\Current = State
      *Entry\Type    = *VariableViewerOptionMap\l[State]
      SetGadgetState(*Entry\List, -1) ; we change the content, do not preserve the state
      ZC_VarDebug_Open()	; [ZC-VarDebug] picking an entry opens the debug window
      UpdateVariableViewer()
    EndIf
    
  ElseIf EventGadgetID = *Entry\Filter
    If EventType() = #PB_EventType_Change And Len(GetGadgetText(*Entry\Filter)) <> 1
      SetGadgetState(*Entry\List, -1) ; we change the content, do not preserve the state
      UpdateVariableViewer()
      
    EndIf
    
  EndIf
  
EndProcedure

Procedure VariableViewer_PreferenceLoad(*Entry.VariableViewerData)
  Protected Current$, i
  
  PreferenceGroup("VariableViewer")
  *Entry\ShowAllFiles   = ReadPreferenceLong("ShowAllFiles", 0)
  *Entry\ShowProject    = ReadPreferenceLong("ShowProject", 1)
  
  Current$ = UCase(ReadPreferenceString("Current", "Variable"))
  *Entry\Current = 0
  
  For i = 0 To #VariableViewer_NbOptions-1
    If Current$ = UCase(VariableViewer_OptionName(i))
      *Entry\Current = i
      Break
    EndIf
  Next i
  
EndProcedure

Procedure VariableViewer_PreferenceSave(*Entry.VariableViewerData)
  
  PreferenceComment("")
  PreferenceGroup("VariableViewer")
  WritePreferenceLong("ShowAllFiles", *Entry\ShowAllFiles)
  WritePreferenceLong("ShowProject", *Entry\ShowProject)
  WritePreferenceString("Current", VariableViewer_OptionName(*Entry\Current))
  
EndProcedure

Procedure VariableViewer_PreferenceStart(*Entry.VariableViewerData)
  
  *Entry\Prefs_ShowAllFiles = *Entry\ShowAllFiles
  *Entry\Prefs_ShowProject  = *Entry\ShowProject
  
EndProcedure

Procedure VariableViewer_PreferenceApply(*Entry.VariableViewerData)
  
  *Entry\ShowAllFiles = *Entry\Prefs_ShowAllFiles
  *Entry\ShowProject  = *Entry\Prefs_ShowProject
  
EndProcedure

Procedure VariableViewer_PreferenceCreate(*Entry.VariableViewerData)
  Protected PrefsText, TextHeight, TextWidth, Height, Width, Top
  
  PrefsText                   = TextGadget(#PB_Any, 0, 0, 0, 0, Language("Preferences","AddFrom"))
  *Entry\PrefsSourceOnly      = OptionGadget(#PB_Any, 0, 0, 0, 0, Language("Preferences","SourceOnly"))
  *Entry\PrefsProjectOnly     = OptionGadget(#PB_Any, 0, 0, 0, 0, Language("Preferences","ProjectOnly"))
  *Entry\PrefsProjectAllFiles = OptionGadget(#PB_Any, 0, 0, 0, 0, Language("Preferences","ProjectAllFiles"))
  *Entry\PrefsAllFiles        = OptionGadget(#PB_Any, 0, 0, 0, 0, Language("Preferences","AllFiles"))
  
  GetRequiredSize(PrefsText, @TextWidth, @TextHeight)
  GetRequiredSize(*Entry\PrefsSourceOnly, @Width, @Height)
  
  Width = Max(Width, GetRequiredWidth(*Entry\PrefsSourceOnly))
  Width = Max(Width, GetRequiredWidth(*Entry\PrefsProjectOnly))
  Width = Max(Width, GetRequiredWidth(*Entry\PrefsProjectAllFiles))
  Width = Max(Width, GetRequiredWidth(*Entry\PrefsAllFiles))
  Width = Max(Width+15, TextWidth) ; indent
  
  Top = 10
  ResizeGadget(PrefsText, 10, Top, Width, TextHeight): Top + TextHeight + 2
  ResizeGadget(*Entry\PrefsSourceOnly,      25, Top, Width-15, Height): Top + Height
  ResizeGadget(*Entry\PrefsProjectOnly,     25, Top, Width-15, Height): Top + Height
  ResizeGadget(*Entry\PrefsProjectAllFiles, 25, Top, Width-15, Height): Top + Height
  ResizeGadget(*Entry\PrefsAllFiles,        25, Top, Width-15, Height): Top + Height
  
  *VariableViewer\PreferencesWidth  = Max(320, Width+20) ; update the values so the scrollarea is properly sized
  *VariableViewer\PreferencesHeight = Top+10
  
  If *Entry\Prefs_ShowProject = 0 And *Entry\Prefs_ShowAllFiles = 0
    SetGadgetState(*Entry\PrefsSourceOnly, 1)
  ElseIf *Entry\Prefs_ShowProject And *Entry\Prefs_ShowAllFiles = 0
    SetGadgetState(*Entry\PrefsProjectOnly, 1)
  ElseIf *Entry\Prefs_ShowProject And *Entry\Prefs_ShowAllFiles
    SetGadgetState(*Entry\PrefsProjectAllFiles, 1)
  Else
    SetGadgetState(*Entry\PrefsAllFiles, 1)
  EndIf
  
EndProcedure

Procedure VariableViewer_PreferenceDestroy(*Entry.VariableViewerData)
  
  If GetGadgetState(*Entry\PrefsSourceOnly)
    *Entry\Prefs_ShowProject  = 0
    *Entry\Prefs_ShowAllFiles = 0
  ElseIf GetGadgetState(*Entry\PrefsProjectOnly)
    *Entry\Prefs_ShowProject  = 1
    *Entry\Prefs_ShowAllFiles = 0
  ElseIf GetGadgetState(*Entry\PrefsProjectAllFiles)
    *Entry\Prefs_ShowProject  = 1
    *Entry\Prefs_ShowAllFiles = 1
  Else
    *Entry\Prefs_ShowProject  = 0
    *Entry\Prefs_ShowAllFiles = 1
  EndIf
  
EndProcedure

Procedure VariableViewer_PreferenceEvents(*Entry.VariableViewerData, EventGadgetID)
  ;
  ; no events processed
  ;
EndProcedure

Procedure VariableViewer_PreferenceChanged(*Entry.VariableViewerData, IsConfigOpen)
  
  If IsConfigOpen
    If GetGadgetState(*Entry\PrefsSourceOnly)
      If *Entry\ShowProject Or *Entry\ShowAllFiles: ProcedureReturn 1: EndIf
    ElseIf GetGadgetState(*Entry\PrefsProjectOnly)
      If *Entry\ShowProject = 0 Or *Entry\ShowAllFiles: ProcedureReturn 1: EndIf
    ElseIf GetGadgetState(*Entry\PrefsProjectAllFiles)
      If *Entry\ShowProject = 0 Or *Entry\ShowAllFiles = 0: ProcedureReturn 1: EndIf
    Else
      If *Entry\ShowProject Or *Entry\ShowAllFiles = 0: ProcedureReturn 1: EndIf
    EndIf
    
  Else
    If *Entry\ShowAllFiles <> *Entry\Prefs_ShowAllFiles Or *Entry\ShowProject <> *Entry\Prefs_ShowProject
      ProcedureReturn 1
    EndIf
    
  EndIf
  
  ProcedureReturn 0
EndProcedure

;- Initialisation code
; This will make this Tool available to the editor
;
Define VariableViewer_VT.ToolsPanelFunctions

VariableViewer_VT\CreateFunction      = @VariableViewer_CreateFunction()
VariableViewer_VT\DestroyFunction     = @VariableViewer_DestroyFunction()
VariableViewer_VT\ResizeHandler       = @VariableViewer_ResizeHandler()
VariableViewer_VT\EventHandler        = @VariableViewer_EventHandler()
VariableViewer_VT\PreferenceLoad      = @VariableViewer_PreferenceLoad()
VariableViewer_VT\PreferenceSave      = @VariableViewer_PreferenceSave()
VariableViewer_VT\PreferenceStart     = @VariableViewer_PreferenceStart()
VariableViewer_VT\PreferenceApply     = @VariableViewer_PreferenceApply()
VariableViewer_VT\PreferenceCreate    = @VariableViewer_PreferenceCreate()
VariableViewer_VT\PreferenceDestroy   = @VariableViewer_PreferenceDestroy()
VariableViewer_VT\PreferenceEvents    = @VariableViewer_PreferenceEvents()
VariableViewer_VT\PreferenceChanged   = @VariableViewer_PreferenceChanged()


AddElement(AvailablePanelTools())

AvailablePanelTools()\FunctionsVT          = @VariableViewer_VT
AvailablePanelTools()\NeedPreferences      = 1
AvailablePanelTools()\NeedConfiguration    = 1
AvailablePanelTools()\PreferencesWidth     = 320
AvailablePanelTools()\PreferencesHeight    = 200
AvailablePanelTools()\NeedDestroyFunction  = 1
AvailablePanelTools()\ToolID$              = "VariableViewer"
AvailablePanelTools()\PanelTitle$          = "VariableViewerShort"
AvailablePanelTools()\ToolName$            = "VariableViewerLong"

*VariableViewer = @AvailablePanelTools()  ; needed for the update function
