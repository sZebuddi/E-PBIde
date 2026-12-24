; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
; [ZC-Minimap] New file - not part of the official PureBasic source. Added by Zeb & Claude.
; Last updated:	2026-12-03 16:00 UK   (version 24) [ZC-MapPeekArea] the hover preview only over the code on the strip, not the empty part below it.
;				2026-12-03 15:30 UK   (version 23) [ZC-MapNameSize] the procedure names' size from Preferences > Editor (7 - 12 pt); a darker amber on a light background.
;				2026-11-30 07:13 UK   (version 22) [ZC-MapYellow] procedure names on the strip in yellow (amber on a light background).
;				2026-11-29 00:55 UK   (version 21) [ZC-SpeedWorth] the Linter's teal [Speed?] bulb and notes in the preview.
;				2026-11-24 23:49 UK   (version 20) [ZC-NavMenu] Highlight All's marks shown too (orange, on the left edge).
;				2026-11-24 17:29 UK   (version 19) [ZC-LintColours] the hover preview: each Linter tag in its own colour (its own copies of the colours: it is included before ZC_Rules.pb).
;				2026-11-24 16:56 UK   (version 18) [ZC-LintTags] the hover preview colours the Linter's new tags ([Leak] / [Risk] red, [Clash] / [Advisory] / [Style] amber).
;				2026-11-23 UK         [ZC-ScrollProf] temporary timing logs in ZC_MapDraw (debug mode only, version unchanged).
;				2026-11-22 19:10 UK   (version 17) the hover preview shows the Linter's arrows and notes, in their colours.
;				2026-11-22 15:45 UK   (version 16) numbers and #Constants in their own colours on the strip; a Data line faint under its values.
;				2026-11-22 15:10 UK   (version 15) the hover preview colours lines not yet coloured (they were drawn blank).
;				2026-11-20 22:50 UK   (version 14) v13's hover code preview taken out again (ZC_MinimapPeekAt / ZC_MinimapPeekWordEnd).
;				2026-11-20 22:39 UK   (version 13) the preview above a line for the editor's hover - taken out in v14.
;				2026-11-20 22:35 UK   (version 12) Procedures panel preview: the whole procedure (up to 30 lines), a Preferences option.
;				2026-11-20 22:20 UK   (version 11) rest the mouse on a Procedures panel entry: that procedure in the preview.
;				2026-11-20 21:05 UK   (version 10) ZC_MinimapArrowAt(): the jump arrow for other parts of the IDE (Variable Viewer).
;				2026-11-20 22:55 UK   (version 9) change marks red and wider (blue was hard to see).
;				2026-11-20 22:40 UK   (version 8) a new file's lines count as changed; names outlined, not on a box.
;				2026-11-20 22:15 UK   (version 7) lines changed since the last save marked on the strip's left edge.
;				2026-11-20 21:50 UK   (version 6) the clicked line goes 4th from the top; the arrow stays longer.
;				2026-11-20 21:30 UK   (version 5) a click puts the caret on that line and a yellow arrow by its number, fading out.
;				2026-11-20 20:15 UK   (version 4) no tooltip on the strip (it popped up too often): the version is in the hover preview's corner.
;				2026-11-20 18:30 UK   (version 3) procedure names on the strip, the hover preview in the editor's colours.
;				2026-11-20 17:30 UK   (version 2) more colours, the hover preview, a narrow strip option.
;				2026-11-20 16:30 UK   (version 1) the first one.
;
; The code minimap: a slim strip on the right of the editor with the whole source in miniature.
;   - each line a thin bar (its indent and length), so the shape of the code shows, coloured by
;     what it is ([ZC-Minimap2]): Procedure / Macro / Module lines in the keyword colour with a faint
;     line across above each Procedure, If / Select / loops a softer keyword colour, declarations
;     (Global, Structure, Enumeration ...) in the PB keyword colour, # constants in the constant
;     colour, strings in the string colour, comments (whole lines and after code) in the comment colour
;   - rest the mouse on an entry in the Procedures panel: the same preview shows that procedure from its first
;     line, beside the panel ([ZC-Minimap11], Windows only)
;   - hover over it: a small window beside it shows the lines there in the editor's font ([ZC-Minimap2]),
;     coloured as in the editor ([ZC-Minimap3])
;   - the name of each Procedure / Macro / Module written small on the strip, where there is room ([ZC-Minimap3])
;   - lines added or changed since the file was last saved (or opened): a red mark on the strip's left edge
;     ([ZC-Minimap7]); undo back to the saved text and they go again. Each line is looked up in the lines the
;     file had when saved, so a line moved or copied unchanged is not marked, and a deleted line has no mark.
;   - the part of the source on screen: a light box over the map
;   - marks: bookmarks (Marker colour), errors (red), warnings (orange), breakpoints (red dot),
;     the debugger's line (green), the caret line (a thin line across), and on the left edge
;     every copy of the selected word (the IDE's "selection repeat" marks) in yellow
;   - click or drag on it: the editor scrolls there; the mouse wheel over it scrolls the editor
;   - a click (not a drag) also puts the caret on that line - the one lit in the hover preview - and a
;     yellow arrow next to its line number, which fades out after a few seconds ([ZC-Minimap5])
;   - on / off: Preferences > Editor > "Show the code minimap"; left out of a build: #ZC_Minimap = 0
;     also there ([ZC-Minimap2]): "narrow minimap" (64 wide, not 96) and "hover preview" on / off,
;     and ([ZC-Minimap3]) "procedure names on the minimap" on / off
;
; The bars are drawn into an image only when the text changes (iZCEditCount, [ZC-SpeedScan]),
; the size changes, or another source is shown; each update after that just puts the image on
; the canvas and draws the box and marks over it, at most every #ZC_MapTick ms.
; Not shown in split view ([ZC-DualView]), the project page or the Form Designer.
; --------------------------------------------------------------------------------------------

#ZC_Ver_Minimap$	= "24"		; [ZC-MapPeekArea] 24; [ZC-MapNameSize] 23 (was left at 20 since v20); [ZC-Minimap] version: + 1 each change (in the strip's tooltip: it has no window of its own)

#ZC_MapWidth		= 96		; width of the strip ...
#ZC_MapWidthNarrow	= 64		; ... and when "narrow minimap" is ticked ([ZC-Minimap2])
#ZC_MapPeekLines	= 11		; [ZC-Minimap2] lines in the hover preview (the hovered one in the middle)
#ZC_MapPeekW		= 520		; [ZC-Minimap2] width of the hover preview
#ZC_MapPanelLines	= 14		; [ZC-Minimap11] lines shown for a Procedures panel entry (from the procedure's first line)
#ZC_MapPanelMax		= 30		; [ZC-Minimap12] ... or the whole procedure, at most this many lines (Preferences > Editor)
#ZC_MapHoverRestMs	= 350		; [ZC-Minimap11] ms the mouse rests on a Procedures panel entry before its preview shows
#ZC_MapLabelPt		= 7			; [ZC-Minimap3] size (points) of the procedure names on the strip - [ZC-MapNameSize] now the default: giZCMapNamePt is used
#ZC_MapArrowMarker	= 14		; [ZC-Minimap5] Scintilla marker for the jump arrow (12 - 14 are free in Common.pb's #MARKER_ list)
#ZC_MapArrowHold	= 3000		; [ZC-Minimap5] ms the arrow stays at full strength ...  [ZC-Minimap6] was 1500 (faded too soon)
#ZC_MapArrowFade	= 4000		; [ZC-Minimap5] ... and ms it takes to fade out after that  [ZC-Minimap6] was 3500
#ZC_MapClickRow		= 3			; [ZC-Minimap6] a clicked line goes this many lines below the top (4th line, as usual in the IDE)
#ZC_MapClickSlack	= 4			; [ZC-Minimap5] pixels the mouse may move between down and up and still be a click

; [ZC-Minimap5] Scintilla's RGBA image markers (in case the residents don't have them)
CompilerIf Defined(SCI_RGBAIMAGESETWIDTH, #PB_Constant) = #False
	#SCI_RGBAIMAGESETWIDTH		= 2624
CompilerEndIf
CompilerIf Defined(SCI_RGBAIMAGESETHEIGHT, #PB_Constant) = #False
	#SCI_RGBAIMAGESETHEIGHT		= 2625
CompilerEndIf
CompilerIf Defined(SCI_MARKERDEFINERGBAIMAGE, #PB_Constant) = #False
	#SCI_MARKERDEFINERGBAIMAGE	= 2626
CompilerEndIf
CompilerIf Defined(LB_ITEMFROMPOINT, #PB_Constant) = #False	; [ZC-Minimap11] not in PB's Windows residents
	#LB_ITEMFROMPOINT			= $01A9
CompilerEndIf
#ZC_MapPeekBytes	= 600		; [ZC-Minimap3] bytes of one line drawn in the hover preview (the rest is off its edge)

; [ZC-Minimap3] a procedure name to write on the strip
Structure stZCMapLabel
	iLine.i					; its line
	iStart.i				; where the line starts in the text (bytes)
EndStructure
#ZC_MapTick			= 60		; ms between updates (only when something asked for one) ...
#ZC_MapIdleTicks	= 10		; ... and an update anyway every 10 ticks (bookmarks / breakpoints have no event)
#ZC_MapRowMax		= 2.0		; height of one line when the whole source fits (pixels at 100%)
#ZC_MapCols			= 110		; this many columns fill the strip's width (longer lines are cut)
#ZC_MapTabCols		= 4			; columns per tab
#ZC_MapSpanMax		= #ZC_MapCols	; [ZC-Minimap16] coloured parts per line (strings / numbers / constants): enough for the whole width (was 16)

; [ZC-Minimap16] one coloured part of a line (columns iS to iE) noted - only what falls on the strip's width
Macro ZC_MapAddSpan(MStart, MEnd, MColor)
	If iSpans <= #ZC_MapSpanMax And MStart < #ZC_MapCols
		aiSpanS(iSpans) = MStart : aiSpanE(iSpans) = MEnd : aiSpanC(iSpans) = MColor
		iSpans + 1
	EndIf
EndMacro

Global giZCMapCanvas.i		= 0			; the CanvasGadget, 0 = not made yet
Global giZCMapImage.i		= 0			; the bars of the source shown
Global gbZCMapDirty.b		= #True		; something changed: draw at the next tick
Global gbZCMapRebuild.b		= #True		; the bars must be drawn again
Global gbZCMapDrag.b		= #False	; the mouse button is down on the strip
Global giZCMapGadget.i		= -1		; the editor gadget the bars were made for
Global giZCMapEdits.i		= -1		; ... and its edit count then
Global giZCMapImgW.i		= 0			; ... and the size then
Global giZCMapImgH.i		= 0
Global giZCMapLines.i		= 0			; ... and its number of lines
Global giZCMapIdle.i		= 0			; ticks since the last update
Global gbZCMapShown.b		= #False	; the strip is on screen
Global giZCMapPeekWin.i		= 0			; [ZC-Minimap2] the hover preview: its window, 0 = not made yet
Global giZCMapPeekCanvas.i	= 0			; ... its canvas
Global giZCMapPeekLine.i	= -1		; ... the line it shows now, -1 = none
Global gbZCMapPeekShown.b	= #False	; ... on screen
Global gsZCMapPeekKey.s		= ""		; [ZC-Minimap11] what it shows (editor, line, first, count): drawn again only when this changes
Global gbZCMapPeekFromPanel.b	= #False	; [ZC-Minimap11] shown for the Procedures panel (not the strip)
Global giZCMapHoverRow.i	= -1		; [ZC-Minimap11] Procedures panel row under the mouse, -1 = none
Global giZCMapHoverSince.i	= 0			; [ZC-Minimap11] ... since when

Declare ZC_MapProcHoverTick()			; [ZC-Minimap11] called by the timer, which comes first
Global giZCMapLabelFont.i	= 0			; [ZC-Minimap3] the small font of the procedure names, 0 = not loaded yet
Global giZCMapDownY.i		= 0			; [ZC-Minimap5] where the mouse button went down on the strip
Global giZCMapArrowGadget.i	= -1		; [ZC-Minimap5] the editor with the jump arrow, -1 = none
Global giZCMapArrowLine.i	= -1		; [ZC-Minimap5] ... its line
Global giZCMapArrowSince.i	= 0			; [ZC-Minimap5] ... ElapsedMilliseconds() when it was put there
Global giZCMapArrowAlpha.i	= -1		; [ZC-Minimap5] ... the strength it was last drawn at

; [ZC-Minimap7] the lines each editor had at its last save point: key = editor gadget, inner map key = line text
Structure stZCMapSaved
	Map iLines.i()			; line text (right-trimmed) -> 1
EndStructure
Global NewMap ZCMapSaved.stZCMapSaved()

; ---------------------------------------------------------------------------------------------
; a colour mixed with another: iPart / 100 of iColA, the rest iColB (RGB only)
Procedure.i iZC_MapMix(iColA.i, iColB.i, iPart.i)
	Protected iR.i	= (Red(iColA)	* iPart + Red(iColB)	* (100 - iPart)) / 100
	Protected iG.i	= (Green(iColA)	* iPart + Green(iColB)	* (100 - iPart)) / 100
	Protected iB.i	= (Blue(iColA)	* iPart + Blue(iColB)	* (100 - iPart)) / 100
	
	ProcedureReturn RGB(iR, iG, iB)
EndProcedure

; [ZC-Minimap2] the strip's width: narrow or not (Preferences > Editor)
Procedure.i iZC_MapWidth()
	If iZCMapNarrow
		ProcedureReturn #ZC_MapWidthNarrow
	EndIf

	ProcedureReturn #ZC_MapWidth
EndProcedure

; the editor gadget the strip is for, -1 = none (no source, a form, the project page)
Procedure.i iZC_MapEditor()
	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo
		ProcedureReturn -1
	EndIf
	
	If *ActiveSource\IsForm <> 0
		ProcedureReturn -1
	EndIf
	
	ProcedureReturn *ActiveSource\EditorGadget
EndProcedure

; y of a source line on the strip (fRow: height of one line), and the other way round
Procedure.f fZC_MapY(iLine.i, fRow.f)
	ProcedureReturn iLine * fRow
EndProcedure

Procedure.i iZC_MapLineAt(fY.f, fRow.f)
	If fRow <= 0
		ProcedureReturn 0
	EndIf
	
	ProcedureReturn Int(fY / fRow)
EndProcedure

; height of one line on the strip, so the whole source fits (at most #ZC_MapRowMax at 100%)
Procedure.f fZC_MapRow(iLines.i, iHeight.i)
	Protected fRow.f = #ZC_MapRowMax * DesktopResolutionY()
	
	If iLines > 0 And iLines * fRow > iHeight
		fRow = iHeight / iLines
	EndIf
	
	ProcedureReturn fRow
EndProcedure

; ---------------------------------------------------------------------------------------------
; the kind of a line from its first word ([ZC-Minimap2]): 0 code, 1 Procedure / Macro / Module lines,
; 2 If / Select / loops, 3 declarations (Global, Structure, Enumeration ...), 4 a constant line (#...)
Procedure.i iZC_MapKind(sWord.s)
	Select sWord
		Case "procedure", "procedurec", "proceduredll", "procedurecdll", "endprocedure", "macro", "endmacro", "module", "endmodule", "declaremodule", "enddeclaremodule"
			ProcedureReturn 1
		Case "if", "else", "elseif", "endif", "select", "case", "default", "endselect", "for", "foreach", "next", "while", "wend", "repeat", "until", "forever", "break", "continue", "procedurereturn", "end", "goto", "gosub", "return"
			ProcedureReturn 2
		Case "global", "define", "protected", "static", "shared", "threaded", "structure", "endstructure", "enumeration", "enumerationbinary", "endenumeration", "newlist", "newmap", "dim", "redim", "declare", "interface", "endinterface", "prototype", "import", "endimport", "datasection", "enddatasection", "data", "compilerif", "compilerelse", "compilerelseif", "compilerendif", "compilerselect", "compilercase", "compilerendselect", "xincludefile", "includefile", "includebinary", "usemodule", "unusemodule", "enableexplicit", "disableexplicit"
			ProcedureReturn 3
	EndSelect
	
	ProcedureReturn 0
EndProcedure

; [ZC-Minimap7] one line of the text (bytes iStart to iEnd) as the key it is compared by: CR and trailing blanks off
Procedure.s sZC_MapLineKey(*pText, iStart.i, iEnd.i)
	Protected iByte.i

	While iEnd > iStart		; trailing CR / spaces / tabs off
		iByte = PeekA(*pText + iEnd - 1)

		If iByte = 13 Or iByte = 32 Or iByte = 9
			iEnd - 1
		Else
			Break
		EndIf

	Wend

	If iEnd <= iStart
		ProcedureReturn ""
	EndIf

	ProcedureReturn PeekS(*pText + iStart, iEnd - iStart, #PB_UTF8 | #PB_ByteLength)
EndProcedure

; [ZC-Minimap7] called on Scintilla's SCN_SAVEPOINTREACHED (saved, opened, or undone back to the saved text):
; the lines of editor iGadget now are the ones the changes are measured against
Procedure ZC_MinimapSavePoint(iGadget.i)
	Protected *pText, iLen.i, iPos.i, iStart.i, sKey.s

	If IsGadget(iGadget) = 0
		ProcedureReturn
	EndIf

	If FindMapElement(ZCMapSaved(), Str(iGadget))
		ClearMap(ZCMapSaved()\iLines())
	Else
		AddMapElement(ZCMapSaved(), Str(iGadget))
	EndIf

	iLen	= ScintillaSendMessage(iGadget, #SCI_GETLENGTH, 0, 0)
	*pText	= ScintillaSendMessage(iGadget, #SCI_GETCHARACTERPOINTER, 0, 0)

	If *pText And iLen > 0

		While iPos <= iLen

			If iPos = iLen Or PeekA(*pText + iPos) = 10
				sKey = sZC_MapLineKey(*pText, iStart, iPos)

				If sKey <> ""
					ZCMapSaved()\iLines(sKey) = 1
				EndIf

				iStart = iPos + 1
			EndIf

			iPos + 1
		Wend

	EndIf

	gbZCMapRebuild	= #True		; the marks drawn again
	gbZCMapDirty	= #True
EndProcedure

; [ZC-Minimap3] the name after Procedure(.type) / Macro / Module on the line starting at byte iPos of the text
Procedure.s sZC_MapProcName(*pText, iPos.i, iLen.i)
	Protected iByte.i, sName.s, iStep.i = 0		; iStep: 0 spaces before, 1 the keyword, 2 .type, 3 spaces, 4 the name

	While iPos < iLen And Len(sName) < 60
		iByte = PeekA(*pText + iPos)

		If iByte = 10 Or iByte = 13 Or iByte = '(' Or iByte = ';'
			Break
		EndIf

		Select iStep
			Case 0

				If iByte <> 32 And iByte <> 9
					iStep = 1
				EndIf

			Case 1

				If iByte = '.'
					iStep = 2
				ElseIf iByte = 32 Or iByte = 9
					iStep = 3
				EndIf

			Case 2

				If iByte = 32 Or iByte = 9
					iStep = 3
				EndIf

			Case 3

				If iByte <> 32 And iByte <> 9
					iStep = 4
				EndIf

		EndSelect

		If iStep = 4

			If iByte = 32 Or iByte = 9 Or iByte = ':'
				Break
			EndIf

			sName + Chr(iByte)
		EndIf

		iPos + 1
	Wend

	ProcedureReturn sName
EndProcedure

; ---------------------------------------------------------------------------------------------
; the bars of every line, into giZCMapImage (iW x iH pixels)
; [ZC-Minimap2] changed - coloured by the kind of line (iZC_MapKind), strings in the string colour and
; comments after code in the comment colour, and a faint line across above each Procedure
Procedure ZC_MapBuildImage(iGadget.i, iW.i, iH.i)
	Protected *pText, iLen.i, iPos.i, iLine.i, iCol.i, iIndent.i, iEnd.i, bFirst.b, iByte.i, iKind.i
	Protected iBack.i, fRow.f, fColW.f, fY.f, fBarH.f, sWord.s, iWordPos.i, iQuote.i, iComment.i, iSpans.i, iIdx.i, iS.i, iE.i
	Protected Dim aiKindColor.i(4)
	Protected Dim aiSpanS.i(#ZC_MapSpanMax)		; [ZC-Minimap16] was (15)
	Protected Dim aiSpanE.i(#ZC_MapSpanMax)		; [ZC-Minimap16] was (15)
	Protected Dim aiSpanC.i(#ZC_MapSpanMax)		; [ZC-Minimap16] was (15)
	Protected iColString.i, iColComment.i, iColSep.i
	Protected iColNumber.i, iColConst.i, iColData.i, iNumStart.i, iConStart.i, iPrevByte.i, iNext.i, bData.b, bHex.b, bIdent.b		; [ZC-Minimap16]
	Protected iLineStart.i, fLabelY.f, fLabelNext.f = -100, iLabelH.i, sLabel.s, iLabelW.i, iColLabel.i		; [ZC-Minimap3]
	Protected NewList lstLabels.stZCMapLabel()		; [ZC-Minimap3] the procedure lines, named once the bars are drawn
	Protected bSaved.b, iColChanged.i, fMarkH.f		; [ZC-Minimap7]
	
	If giZCMapImage And IsImage(giZCMapImage)
		FreeImage(giZCMapImage)
	EndIf
	
	giZCMapImage = 0
	
	If iW < 4 Or iH < 4
		ProcedureReturn
	EndIf
	
	giZCMapImage = CreateImage(#PB_Any, iW, iH, 24, Colors(#COLOR_GlobalBackground)\DisplayValue)
	
	If giZCMapImage = 0
		ProcedureReturn
	EndIf
	
	iBack			= Colors(#COLOR_GlobalBackground)\DisplayValue
	aiKindColor(0)	= iZC_MapMix(Colors(#COLOR_NormalText)\DisplayValue,	iBack, 55)		; code, a little softer than the text
	aiKindColor(1)	= Colors(#COLOR_BasicKeyword)\DisplayValue						; Procedure / Macro / Module: full strength
	aiKindColor(2)	= iZC_MapMix(Colors(#COLOR_BasicKeyword)\DisplayValue,	iBack, 70)		; If / Select / loops
	aiKindColor(3)	= iZC_MapMix(Colors(#COLOR_PureKeyword)\DisplayValue,	iBack, 75)		; declarations
	aiKindColor(4)	= iZC_MapMix(Colors(#COLOR_Constant)\DisplayValue,		iBack, 80)		; constants
	iColString		= iZC_MapMix(Colors(#COLOR_String)\DisplayValue,		iBack, 85)
	iColComment		= iZC_MapMix(Colors(#COLOR_Comment)\DisplayValue,		iBack, 70)
	iColSep			= iZC_MapMix(Colors(#COLOR_BasicKeyword)\DisplayValue,	iBack, 30)
	iColNumber		= iZC_MapMix(Colors(#COLOR_Number)\DisplayValue,		iBack, 85)		; [ZC-Minimap16] numbers
	iColConst		= iZC_MapMix(Colors(#COLOR_Constant)\DisplayValue,		iBack, 80)		; [ZC-Minimap16] #Constants in a line
	iColData		= iZC_MapMix(Colors(#COLOR_PureKeyword)\DisplayValue,	iBack, 35)		; [ZC-Minimap16] a Data line under its values: faint
	iColChanged		= RGB(255, 60, 60)													; [ZC-Minimap7] changed since the save  [ZC-Minimap9] red (was blue 90,140,255: hard to see)
	bSaved			= Bool(FindMapElement(ZCMapSaved(), Str(iGadget)) <> 0)				; [ZC-Minimap7] (selects this editor's saved lines)

	; [ZC-Minimap8] a new file never saved has no save point yet (Scintilla starts at one without saying so):
	; all its lines are new, so they are all marked
	If bSaved = #False And *ActiveSource And *ActiveSource <> *ProjectInfo And *ActiveSource\FileName$ = ""
		AddMapElement(ZCMapSaved(), Str(iGadget))		; an empty set of saved lines (selected now)
		bSaved = #True
	EndIf
	
	iLen			= ScintillaSendMessage(iGadget, #SCI_GETLENGTH, 0, 0)
	giZCMapLines	= ScintillaSendMessage(iGadget, #SCI_GETLINECOUNT, 0, 0)
	fRow			= fZC_MapRow(giZCMapLines, iH)
	fColW			= (iW - 6) / #ZC_MapCols
	fBarH			= fRow * 0.75
	
	If fBarH < 1
		fBarH = 1
	EndIf
	
	*pText = ScintillaSendMessage(iGadget, #SCI_GETCHARACTERPOINTER, 0, 0)	; the text as one UTF-8 block (valid until it is changed)
	
	If *pText = 0 Or iLen = 0
		FreeArray(aiKindColor()) : FreeArray(aiSpanS()) : FreeArray(aiSpanE()) : FreeArray(aiSpanC())
		FreeList(lstLabels())		; [ZC-Minimap3]
		ProcedureReturn
	EndIf
	
	If StartDrawing(ImageOutput(giZCMapImage))
		
		While iPos < iLen
			iLineStart	= iPos		; [ZC-Minimap3]
			iCol		= 0
			iIndent		= -1
			bFirst		= #True
			iKind		= 0
			iQuote		= -1		; column where a string started, -1 = not in one
			iComment	= -1		; column where a comment after code started
			iSpans		= 0
			iNumStart	= -1		; [ZC-Minimap16] column where a number started, -1 = not in one
			iConStart	= -1		; [ZC-Minimap16] column where a #Constant started
			iPrevByte	= 32		; [ZC-Minimap16] the byte before (a number must not follow a name: x1, Sprite3D)
			bData		= #False	; [ZC-Minimap16] a Data line

			; one line: its indent, its length in columns, its kind, and where its strings / numbers / constants / comment are
			While iPos < iLen
				iByte = PeekA(*pText + iPos)

				; [ZC-Minimap16] a number / constant ends at the first character that cannot be part of it
				bHex	= Bool((iByte >= '0' And iByte <= '9') Or (iByte >= 'a' And iByte <= 'f') Or (iByte >= 'A' And iByte <= 'F'))
				bIdent	= Bool((iByte >= 'a' And iByte <= 'z') Or (iByte >= 'A' And iByte <= 'Z') Or (iByte >= '0' And iByte <= '9') Or iByte = '_' Or iByte >= 128)

				If iNumStart >= 0 And bHex = #False And iByte <> '.'
					ZC_MapAddSpan(iNumStart, iCol, iColNumber)
					iNumStart = -1
				EndIf

				If iConStart >= 0 And bIdent = #False

					If iByte = '$'		; #Name$ - the $ is its last character
						ZC_MapAddSpan(iConStart, iCol + 1, iColConst)
					Else
						ZC_MapAddSpan(iConStart, iCol, iColConst)
					EndIf

					iConStart = -1
				EndIf

				If iByte = 10
					Break
				EndIf
				
				If iByte = 9
					iCol = (iCol / #ZC_MapTabCols + 1) * #ZC_MapTabCols
				ElseIf iByte = 32 Or iByte = 13
					If iByte = 32 : iCol + 1 : EndIf
				Else
					
					If bFirst		; the first character of the line: what kind of line is it?
						bFirst	= #False
						iIndent	= iCol
						
						If iByte = ';'
							iComment = iCol
						ElseIf iByte = '#'
							iKind = 4
						Else
							sWord		= ""
							iWordPos	= iPos
							
							While iWordPos < iLen And Len(sWord) < 20
								iByte = PeekA(*pText + iWordPos)
								
								If (iByte >= 'a' And iByte <= 'z') Or (iByte >= 'A' And iByte <= 'Z')
									sWord + Chr(iByte)
								Else
									Break
								EndIf
								
								iWordPos + 1
							Wend
							
							iKind = iZC_MapKind(LCase(sWord))
							bData = Bool(LCase(sWord) = "data")		; [ZC-Minimap16]
							iByte = PeekA(*pText + iPos)
						EndIf
						
					EndIf
					
					If iComment < 0		; strings and a comment after code (not inside a comment)
						
						If iByte = '"'
							
							If iQuote < 0
								iQuote = iCol
							Else
								
								ZC_MapAddSpan(iQuote, iCol + 1, iColString)		; [ZC-Minimap16] was If iSpans <= 15 ... (16 strings at most)
								iQuote = -1
							EndIf

						ElseIf iByte = ';' And iQuote < 0
							iComment = iCol

						ElseIf iQuote < 0 And iNumStart < 0 And iConStart < 0		; [ZC-Minimap16] a number / #Constant starting here?
							iNext = 0

							If iPos + 1 < iLen
								iNext = PeekA(*pText + iPos + 1)
							EndIf

							If iByte = '#' And ((iNext >= 'a' And iNext <= 'z') Or (iNext >= 'A' And iNext <= 'Z') Or iNext = '_')
								iConStart = iCol

							ElseIf iPrevByte <> '_' And (iPrevByte < 'a' Or iPrevByte > 'z') And (iPrevByte < 'A' Or iPrevByte > 'Z') And (iPrevByte < '0' Or iPrevByte > '9')

								If (iByte >= '0' And iByte <= '9') Or (iByte = '$' And ((iNext >= '0' And iNext <= '9') Or (iNext >= 'a' And iNext <= 'f') Or (iNext >= 'A' And iNext <= 'F')))
									iNumStart = iCol		; 12, 1.5, $FF
								EndIf

							EndIf

						EndIf

					EndIf

					If iByte < 128 Or iByte >= 192		; one column per character (not per UTF-8 continuation byte)
						iCol + 1
					EndIf

				EndIf

				iPrevByte = iByte		; [ZC-Minimap16] (a blank too: a number may follow it)
				iPos + 1
			Wend

			; [ZC-Minimap16] the last line of the text (no LF after it): a number / constant still open ends here
			If iNumStart >= 0 : ZC_MapAddSpan(iNumStart, iCol, iColNumber) : EndIf
			If iConStart >= 0 : ZC_MapAddSpan(iConStart, iCol, iColConst) : EndIf
			
			If iIndent >= 0 And iIndent < #ZC_MapCols		; not an empty line
				iEnd	= iCol
				fY		= fZC_MapY(iLine, fRow)
				
				If iEnd > #ZC_MapCols
					iEnd = #ZC_MapCols
				EndIf
				
				If fY < iH
					
					If iKind = 1 And fY >= 2 And LCase(Left(sWord, 3)) <> "end"		; a faint line across above each Procedure / Macro / Module
						Box(0, fY - fRow * 0.5, iW, 1, iColSep)
					EndIf
					
					If iComment = iIndent		; a comment line
						Box(3 + iIndent * fColW, fY, (iEnd - iIndent) * fColW + 1, fBarH, iColComment)
					ElseIf iEnd > iIndent

						If bData		; [ZC-Minimap16] a Data line: faint under its values, so the values' own colours show what the data is
							Box(3 + iIndent * fColW, fY, (iEnd - iIndent) * fColW + 1, fBarH, iColData)
						Else
							Box(3 + iIndent * fColW, fY, (iEnd - iIndent) * fColW + 1, fBarH, aiKindColor(iKind))
						EndIf

						
						For iIdx = 0 To iSpans - 1		; the strings over it  [ZC-Minimap16] numbers and #Constants too
							iS = aiSpanS(iIdx) : iE = aiSpanE(iIdx)
							
							If iE > #ZC_MapCols : iE = #ZC_MapCols : EndIf
							
							If iS < iE
								Box(3 + iS * fColW, fY, (iE - iS) * fColW + 1, fBarH, aiSpanC(iIdx))
							EndIf
							
						Next
						
						If iComment > iIndent And iComment < iEnd		; a comment after the code
							Box(3 + iComment * fColW, fY, (iEnd - iComment) * fColW + 1, fBarH, iColComment)
						EndIf
						
					EndIf
					
				EndIf
				
			EndIf
			
			; [ZC-Minimap7] a line not in the saved text: a mark on the left edge
			If bSaved And iIndent >= 0
				fY = fZC_MapY(iLine, fRow)

				If fY < iH And FindMapElement(ZCMapSaved()\iLines(), sZC_MapLineKey(*pText, iLineStart, iPos)) = 0
					fMarkH = fRow

					If fMarkH < 2
						fMarkH = 2
					EndIf

					Box(1, fY, DesktopScaledX(4), fMarkH, iColChanged)		; [ZC-Minimap8] was Box(0, fY, 2 ...)  [ZC-Minimap9] 4 wide (was 3): 2 pixels, half under the strip's edge line - too thin to see at 4K
				EndIf

			EndIf

			; [ZC-Minimap3] a Procedure / Macro / Module line (not its End...): its name is written below
			If iKind = 1 And iZCMapNames And iComment <> iIndent And LCase(Left(sWord, 3)) <> "end" And LCase(Left(sWord, 7)) <> "declare"
				AddElement(lstLabels())
				lstLabels()\iLine	= iLine
				lstLabels()\iStart	= iLineStart
			EndIf

			iLine + 1
			iPos + 1		; past the LF
		Wend

		; [ZC-Minimap3] the procedure names, small, over the bars: each on a dark backing so it reads,
		; skipped where it would cover the one above it
		If ListSize(lstLabels())

			If giZCMapLabelFont = 0
				giZCMapLabelFont = LoadFont(#PB_Any, EditorFontName$, giZCMapNamePt)	; [ZC-MapNameSize] was #ZC_MapLabelPt
			EndIf

			If giZCMapLabelFont And IsFont(giZCMapLabelFont)
				DrawingFont(FontID(giZCMapLabelFont))
				iLabelH		= TextHeight("Ag")
				; [ZC-MapYellow] 30/11/2026 - procedure names in yellow so they stand out (was the keyword / text colour mix);
				; a darker amber on a light background, where bright yellow would be hard to read
				If Red(iBack) + Green(iBack) + Blue(iBack) < 384
					iColLabel = RGB(240, 210, 60)
				Else
					iColLabel = RGB(128, 72, 0)		; [ZC-MapNameSize] darker (was RGB(176, 120, 0): too faint on a light yellow back)
				EndIf

				ForEach lstLabels()
					fLabelY = fZC_MapY(lstLabels()\iLine, fRow) - iLabelH / 2

					If fLabelY < 0
						fLabelY = 0
					EndIf

					If fLabelY >= fLabelNext And fLabelY + iLabelH <= iH
						sLabel = sZC_MapProcName(*pText, lstLabels()\iStart, iLen)

						If sLabel <> ""
							iLabelW = TextWidth(sLabel)

							If iLabelW > iW - 12
								iLabelW = iW - 12
							EndIf

							; [ZC-Minimap8] changed: outlined in the background colour instead of on a see-through box,
							; so the bars still show around the letters (a box hid all of a small file)
							DrawingMode(#PB_2DDrawing_Transparent)
							ClipOutput(0, 0, iW - 6, iH)		; a long name is cut, not drawn over the marks
							DrawText(5, fLabelY,		sLabel, iBack)
							DrawText(7, fLabelY,		sLabel, iBack)
							DrawText(6, fLabelY - 1,	sLabel, iBack)
							DrawText(6, fLabelY + 1,	sLabel, iBack)
							DrawText(6, fLabelY, sLabel, iColLabel)
							UnclipOutput()
							DrawingMode(#PB_2DDrawing_Default)
							fLabelNext = fLabelY + iLabelH + 1
						EndIf

					EndIf

				Next

			EndIf

		EndIf

		StopDrawing()
	EndIf

	FreeArray(aiKindColor()) : FreeArray(aiSpanS()) : FreeArray(aiSpanE()) : FreeArray(aiSpanC())
	FreeList(lstLabels())		; [ZC-Minimap3]
EndProcedure

; ---------------------------------------------------------------------------------------------
; marks of one Scintilla marker on the strip, as short ticks in iColor (iX, iWide: where on the strip)
Procedure ZC_MapMarkerTicks(iGadget.i, iMarker.i, iColor.i, fRow.f, iX.i, iWide.i, iH.i, bDot.b = #False)
	Protected iLine.i, iCount.i, fY.f, fTick.f = fRow
	
	If fTick < 2
		fTick = 2
	EndIf
	
	iLine = ScintillaSendMessage(iGadget, #SCI_MARKERNEXT, 0, 1 << iMarker)
	
	While iLine >= 0 And iCount < 5000
		fY = fZC_MapY(iLine, fRow)
		
		If fY < iH
			
			If bDot
				Circle(iX + iWide / 2, fY + fTick / 2, iWide / 2 + 1, iColor)
			Else
				Box(iX, fY, iWide, fTick, iColor)
			EndIf
			
		EndIf
		
		iCount + 1
		iLine = ScintillaSendMessage(iGadget, #SCI_MARKERNEXT, iLine + 1, 1 << iMarker)
	Wend
	
EndProcedure

; the strip: the bars, the box of what is on screen, and the marks
Procedure ZC_MapDraw()
	Protected iGadget.i = iZC_MapEditor(), iW.i, iH.i, fRow.f, iFirst.i, iLast.i, iOnScreen.i
	Protected iBack.i, iEdge.i, fTop.f, fBot.f, iCaretLine.i, iLen.i, iPos.i, iEnd.i, iCount.i, fTick.f
	Protected qZCProfDraw.q = ElapsedMilliseconds(), qZCProfBuild.q		; [ZC-ScrollProf] added 23/11/2026 - the whole draw, and the bars image

	If giZCMapCanvas = 0 Or IsGadget(giZCMapCanvas) = 0
		ProcedureReturn
	EndIf
	
	If StartDrawing(CanvasOutput(giZCMapCanvas)) = 0
		ProcedureReturn
	EndIf
	
	iW		= OutputWidth()
	iH		= OutputHeight()
	iBack	= Colors(#COLOR_GlobalBackground)\DisplayValue
	Box(0, 0, iW, iH, iBack)
	
	If iGadget < 0 Or IsGadget(iGadget) = 0
		StopDrawing()
		ProcedureReturn
	EndIf
	
	; the bars: drawn again only when something they show changed
	If gbZCMapRebuild Or giZCMapGadget <> iGadget Or giZCMapImgW <> iW Or giZCMapImgH <> iH Or giZCMapEdits <> iZCEditCount(Str(iGadget)) Or giZCMapImage = 0
		StopDrawing()													; (an image can't be drawn into while the canvas is)
		qZCProfBuild = ElapsedMilliseconds()							; [ZC-ScrollProf] added 23/11/2026
		ZC_MapBuildImage(iGadget, iW, iH)
		ZC_DebugTime("Scroll", "  minimap: bars image built  (ZC_MapBuildImage, " + Str(giZCMapLines) + " lines)", qZCProfBuild, 5)	; [ZC-ScrollProf]
		giZCMapGadget	= iGadget
		giZCMapEdits	= iZCEditCount(Str(iGadget))
		giZCMapImgW		= iW
		giZCMapImgH		= iH
		gbZCMapRebuild	= #False
		
		If StartDrawing(CanvasOutput(giZCMapCanvas)) = 0
			ProcedureReturn
		EndIf
		
	EndIf
	
	If giZCMapImage And IsImage(giZCMapImage)
		DrawImage(ImageID(giZCMapImage), 0, 0)
	EndIf
	
	fRow		= fZC_MapRow(giZCMapLines, iH)
	fTick		= fRow
	
	If fTick < 2
		fTick = 2
	EndIf
	
	; the part on screen (folded lines: from the first to the last line seen)
	iOnScreen	= ScintillaSendMessage(iGadget, #SCI_LINESONSCREEN, 0, 0)
	iFirst		= ScintillaSendMessage(iGadget, #SCI_GETFIRSTVISIBLELINE, 0, 0)
	iLast		= ScintillaSendMessage(iGadget, #SCI_DOCLINEFROMVISIBLE, iFirst + iOnScreen, 0)
	iFirst		= ScintillaSendMessage(iGadget, #SCI_DOCLINEFROMVISIBLE, iFirst, 0)
	fTop		= fZC_MapY(iFirst, fRow)
	fBot		= fZC_MapY(iLast + 1, fRow)
	
	If fBot - fTop < 6
		fBot = fTop + 6
	EndIf
	
	iEdge = Colors(#COLOR_NormalText)\DisplayValue
	DrawingMode(#PB_2DDrawing_AlphaBlend)
	Box(0, fTop, iW, fBot - fTop, RGBA(Red(iEdge), Green(iEdge), Blue(iEdge), 38))
	DrawingMode(#PB_2DDrawing_Outlined | #PB_2DDrawing_AlphaBlend)
	Box(0, fTop, iW, fBot - fTop, RGBA(Red(iEdge), Green(iEdge), Blue(iEdge), 110))
	DrawingMode(#PB_2DDrawing_Default)
	
	; the caret line: a thin line across
	iCaretLine = ScintillaSendMessage(iGadget, #SCI_LINEFROMPOSITION, ScintillaSendMessage(iGadget, #SCI_GETCURRENTPOS, 0, 0), 0)
	Box(0, fZC_MapY(iCaretLine, fRow), iW, 1, Colors(#COLOR_Cursor)\DisplayValue)
	
	; every copy of the selected word (the IDE's selection repeat marks): yellow on the left edge
	iLen = ScintillaSendMessage(iGadget, #SCI_GETLENGTH, 0, 0)
	
	While iPos < iLen And iCount < 3000
		iEnd = ScintillaSendMessage(iGadget, #SCI_INDICATOREND, #INDICATOR_SelectionRepeat, iPos)
		
		If iEnd <= iPos
			Break
		EndIf
		
		If ScintillaSendMessage(iGadget, #SCI_INDICATORVALUEAT, #INDICATOR_SelectionRepeat, iPos)
			Box(0, fZC_MapY(ScintillaSendMessage(iGadget, #SCI_LINEFROMPOSITION, iPos, 0), fRow), 3, fTick, RGB(255, 210, 0))
			iCount + 1
		EndIf
		
		iPos = iEnd
	Wend
	
	; [ZC-NavMenu] added 24/11/2026 - Highlight All's marks (Edit > Highlight All): orange, beside the yellow ones
	iPos	= 0
	iCount	= 0

	While iPos < iLen And iCount < 3000
		iEnd = ScintillaSendMessage(iGadget, #SCI_INDICATOREND, #INDICATOR_ZCHighlight, iPos)

		If iEnd <= iPos
			Break
		EndIf

		If ScintillaSendMessage(iGadget, #SCI_INDICATORVALUEAT, #INDICATOR_ZCHighlight, iPos)
			Box(3, fZC_MapY(ScintillaSendMessage(iGadget, #SCI_LINEFROMPOSITION, iPos, 0), fRow), 3, fTick, RGB(255, 140, 0))
			iCount + 1
		EndIf

		iPos = iEnd
	Wend

	; marks on the right edge
	ZC_MapMarkerTicks(iGadget, #MARKER_Marker,				Colors(#COLOR_Marker)\DisplayValue,	fRow, iW - 5, 5, iH)
	ZC_MapMarkerTicks(iGadget, #MARKER_Warning,				RGB(255, 150, 0),					fRow, iW - 5, 5, iH)
	ZC_MapMarkerTicks(iGadget, #MARKER_Error,				RGB(235, 50, 50),					fRow, iW - 5, 5, iH)
	ZC_MapMarkerTicks(iGadget, #MARKER_BreakpointSymbol,	RGB(220, 40, 40),					fRow, iW - 10, 4, iH, #True)
	ZC_MapMarkerTicks(iGadget, #MARKER_CurrentLine,			RGB(60, 220, 90),					fRow, 0, iW, iH)
	
	; a thin line on the left, so the strip stands apart from the editor
	Box(0, 0, 1, iH, iZC_MapMix(iEdge, iBack, 25))
	
	StopDrawing()
	giZCMapIdle = 0
	ZC_DebugTime("Scroll", "minimap: whole draw  (ZC_MapDraw, " + Str(iCount) + " selection marks)", qZCProfDraw, 5)	; [ZC-ScrollProf] added 23/11/2026
EndProcedure

; ---------------------------------------------------------------------------------------------
; the timer: draws when something asked for it, and now and then anyway
; ---------------------------------------------------------------------------------------------
; [ZC-Minimap5] the jump arrow: a yellow arrow in the marker margin (by the line number) as an RGBA image marker,
; drawn again weaker and weaker until it is gone

; the arrow image at strength iAlpha (0 - 255), defined as the marker of editor iGadget
Procedure ZC_MapArrowDefine(iGadget.i, iAlpha.i)
	Protected iW.i, iH.i, *pPixels, iX.i, iY.i, fCy.f, fHalf.f, iHead.i, iPos.i, bIn.b

	iW = ScintillaSendMessage(iGadget, #SCI_GETMARGINWIDTHN, 1, 0) - 2
	iH = ScintillaSendMessage(iGadget, #SCI_TEXTHEIGHT, 0, 0) - 2

	If iW < 8 : iW = 8 : EndIf
	If iH < 8 : iH = 8 : EndIf

	*pPixels = AllocateMemory(iW * iH * 4)

	If *pPixels = 0
		ProcedureReturn
	EndIf

	fCy		= (iH - 1) / 2.0
	iHead	= iW * 45 / 100			; the head starts here, the shaft is left of it

	For iY = 0 To iH - 1

		For iX = 0 To iW - 1

			If iX >= iHead		; the head: a triangle, its point at the right edge
				fHalf	= (iW - 1 - iX) * (iH / 2.0) / (iW - 1 - iHead + 0.001)
				bIn		= Bool(Abs(iY - fCy) <= fHalf)
			Else				; the shaft: a band through the middle
				bIn		= Bool(Abs(iY - fCy) <= iH * 0.17)
			EndIf

			If bIn
				iPos = (iY * iW + iX) * 4
				PokeA(*pPixels + iPos,		255)		; R
				PokeA(*pPixels + iPos + 1,	235)		; G
				PokeA(*pPixels + iPos + 2,	0)			; B
				PokeA(*pPixels + iPos + 3,	iAlpha)		; A (the rest stays 0: see-through)
			EndIf

		Next

	Next

	ScintillaSendMessage(iGadget, #SCI_RGBAIMAGESETWIDTH,		iW,	0)
	ScintillaSendMessage(iGadget, #SCI_RGBAIMAGESETHEIGHT,		iH,	0)
	ScintillaSendMessage(iGadget, #SCI_MARKERDEFINERGBAIMAGE,	#ZC_MapArrowMarker, *pPixels)		; (Scintilla copies the pixels)
	FreeMemory(*pPixels)
EndProcedure

; the arrow taken away (faded out, another one put, the editor gone, shutdown)
Procedure ZC_MapArrowRemove()
	If giZCMapArrowGadget >= 0 And IsGadget(giZCMapArrowGadget)
		ScintillaSendMessage(giZCMapArrowGadget, #SCI_MARKERDELETEALL, #ZC_MapArrowMarker, 0)
	EndIf

	giZCMapArrowGadget	= -1
	giZCMapArrowLine	= -1
	giZCMapArrowAlpha	= -1
EndProcedure

; the arrow put by line iLine of editor iGadget (and the caret on that line, at its indent)
Procedure ZC_MapArrowShow(iGadget.i, iLine.i)
	Protected iTop.i		; [ZC-Minimap6]
	
	ZC_MapArrowRemove()
	ScintillaSendMessage(iGadget, #SCI_GOTOPOS, ScintillaSendMessage(iGadget, #SCI_GETLINEINDENTPOSITION, iLine, 0), 0)
	iTop = ScintillaSendMessage(iGadget, #SCI_VISIBLEFROMDOCLINE, iLine, 0) - #ZC_MapClickRow		; [ZC-Minimap6] the 4th line from the top (was: the middle, from the click's scroll)
	
	If iTop < 0
		iTop = 0
	EndIf
	
	ScintillaSendMessage(iGadget, #SCI_SETFIRSTVISIBLELINE, iTop, 0)
	gbZCMapDirty = #True
	ZC_MapArrowDefine(iGadget, 255)
	ScintillaSendMessage(iGadget, #SCI_MARKERADD, iLine, #ZC_MapArrowMarker)
	giZCMapArrowGadget	= iGadget
	giZCMapArrowLine	= iLine
	giZCMapArrowSince	= ElapsedMilliseconds()
	giZCMapArrowAlpha	= 255
EndProcedure

; [ZC-Minimap10] the jump arrow for other parts of the IDE (the Variable Viewer's double-click): by line iLine
; (0 based) of editor iGadget. Only the arrow - the caller has put the line where it wants it. Needs the strip's
; timer to fade it, so with the minimap switched off there is no arrow.
Procedure ZC_MinimapArrowAt(iGadget.i, iLine.i)
	If giZCMapCanvas = 0 Or IsGadget(giZCMapCanvas) = 0 Or IsGadget(iGadget) = 0 Or iLine < 0
		ProcedureReturn
	EndIf

	ZC_MapArrowRemove()
	ZC_MapArrowDefine(iGadget, 255)
	ScintillaSendMessage(iGadget, #SCI_MARKERADD, iLine, #ZC_MapArrowMarker)
	giZCMapArrowGadget	= iGadget
	giZCMapArrowLine	= iLine
	giZCMapArrowSince	= ElapsedMilliseconds()
	giZCMapArrowAlpha	= 255
EndProcedure

; every tick: hold, then fade (drawn again only when the strength changed enough to see)
Procedure ZC_MapArrowTick()
	Protected iAge.i, iAlpha.i

	If giZCMapArrowGadget < 0
		ProcedureReturn
	EndIf

	If IsGadget(giZCMapArrowGadget) = 0
		giZCMapArrowGadget = -1
		ProcedureReturn
	EndIf

	iAge = ElapsedMilliseconds() - giZCMapArrowSince

	If iAge >= #ZC_MapArrowHold + #ZC_MapArrowFade
		ZC_MapArrowRemove()
		ProcedureReturn
	EndIf

	If iAge <= #ZC_MapArrowHold
		ProcedureReturn
	EndIf

	iAlpha = 255 - (iAge - #ZC_MapArrowHold) * 255 / #ZC_MapArrowFade

	If Abs(iAlpha - giZCMapArrowAlpha) >= 12
		giZCMapArrowAlpha = iAlpha
		ZC_MapArrowDefine(giZCMapArrowGadget, iAlpha)
	EndIf

EndProcedure

Procedure ZC_MapTimer()
	ZC_MapArrowTick()		; [ZC-Minimap5] first: it fades even while the strip is hidden
	ZC_MapProcHoverTick()	; [ZC-Minimap11] the Procedures panel's hover preview (works while the strip is hidden too)

	If giZCMapCanvas = 0 Or IsGadget(giZCMapCanvas) = 0 Or gbZCMapShown = #False
		ProcedureReturn
	EndIf

	If giZCBulkLoad And gbZCLoadOneShown And *ActiveSource And *ActiveSource\EditorGadget <> VisibleScintillaGadget	; [ZC-LoadHidden] 19/12/2026 while a project loads: the first (shown) file is drawn, the hidden ones are not (the strip stayed white); the wish stays, it draws again at the end
		ProcedureReturn
	EndIf
	
	giZCMapIdle + 1
	
	If gbZCMapDirty Or giZCMapIdle >= #ZC_MapIdleTicks
		gbZCMapDirty = #False
		ZC_MapDraw()
	EndIf
	
EndProcedure

; scroll the editor so that the line at canvas height iY is in the middle of the view
Procedure ZC_MapScrollTo(iY.i)
	Protected iGadget.i = iZC_MapEditor(), fRow.f, iLine.i, iOnScreen.i, iVisible.i
	
	If iGadget < 0 Or IsGadget(iGadget) = 0
		ProcedureReturn
	EndIf
	
	fRow	= fZC_MapRow(giZCMapLines, giZCMapImgH)		; iY is in canvas pixels, as the drawing
	iLine	= iZC_MapLineAt(iY, fRow)
	
	If iLine >= giZCMapLines
		iLine = giZCMapLines - 1
	EndIf
	
	If iLine < 0
		iLine = 0
	EndIf
	
	iOnScreen	= ScintillaSendMessage(iGadget, #SCI_LINESONSCREEN, 0, 0)
	iVisible	= ScintillaSendMessage(iGadget, #SCI_VISIBLEFROMDOCLINE, iLine, 0) - iOnScreen / 2
	
	If iVisible < 0
		iVisible = 0
	EndIf
	
	ScintillaSendMessage(iGadget, #SCI_SETFIRSTVISIBLELINE, iVisible, 0)
	gbZCMapDirty = #True
EndProcedure

; ---------------------------------------------------------------------------------------------
; [ZC-Minimap2] the hover preview: a small window beside the strip with the lines under the mouse

; [ZC-Minimap3] one line drawn in the editor's colours: the text cut into runs of one Scintilla style,
; each run drawn in that style's colour, tabs as spaces (Scintilla's text is UTF-8); returns where it ended (x)
; (call inside StartDrawing, with the font set and DrawingMode Transparent)
Procedure.i iZC_MapPeekDrawLine(iGadget.i, iLine.i, iX.i, iY.i, iMaxX.i)
	Protected *pText, iStart.i, iEnd.i, iPos.i, iRunStart.i, iStyle.i, iRunStyle.i, iByte.i, iCol.i, sRun.s, sChar.s, iIdx.i, sOut.s

	*pText	= ScintillaSendMessage(iGadget, #SCI_GETCHARACTERPOINTER, 0, 0)
	iStart	= ScintillaSendMessage(iGadget, #SCI_POSITIONFROMLINE, iLine, 0)
	iEnd	= ScintillaSendMessage(iGadget, #SCI_GETLINEENDPOSITION, iLine, 0)

	If *pText = 0 Or iEnd <= iStart
		ProcedureReturn iX
	EndIf

	If iEnd - iStart > #ZC_MapPeekBytes
		iEnd = iStart + #ZC_MapPeekBytes
	EndIf

	iPos		= iStart
	iRunStart	= iStart
	iRunStyle	= ScintillaSendMessage(iGadget, #SCI_GETSTYLEAT, iStart, 0)

	While iPos <= iEnd And iX < iMaxX

		If iPos < iEnd
			iByte	= PeekA(*pText + iPos)
			iStyle	= ScintillaSendMessage(iGadget, #SCI_GETSTYLEAT, iPos, 0)
		EndIf

		; a run ends where the style changes (not inside a UTF-8 character) or at the end of the line
		If iPos = iEnd Or (iStyle <> iRunStyle And (iByte < 128 Or iByte >= 192))

			If iPos > iRunStart
				sRun	= PeekS(*pText + iRunStart, iPos - iRunStart, #PB_UTF8 | #PB_ByteLength)
				sOut	= ""

				For iIdx = 1 To Len(sRun)
					sChar = Mid(sRun, iIdx, 1)

					If sChar = #TAB$
						sOut + Space(#ZC_MapTabCols - iCol % #ZC_MapTabCols)
						iCol = (iCol / #ZC_MapTabCols + 1) * #ZC_MapTabCols
					Else
						sOut + sChar
						iCol + 1
					EndIf

				Next

				iX = DrawText(iX, iY, sOut, ScintillaSendMessage(iGadget, #SCI_STYLEGETFORE, iRunStyle, 0))
			EndIf

			iRunStart	= iPos
			iRunStyle	= iStyle
		EndIf

		iPos + 1
	Wend

	ProcedureReturn iX
EndProcedure

; [ZC-Minimap3] sZC_MapLineText() (v2: one line as plain text) taken out - the preview now uses iZC_MapPeekDrawLine()

; [ZC-Minimap17] the Linter's marks in the preview: its margin arrows (ZC_Rules.pb uses markers 12 - 14 and these
; colours; ZC_Rules.pb is included after this file, so the numbers are repeated here - keep them in step)
#ZC_MapLintDanger	= 12			; = #ZC_Rules_Marker		[Leak] / [Risk] red ([ZC-LintTags] was [Danger])
#ZC_MapLintStyle	= 13			; = #ZC_Rules_MarkerStyle	[Style] amber
#ZC_MapLintSpeed	= 14			; = #ZC_Rules_MarkerSpeed	[Speed] blue
#ZC_MapLintRed		= $4646FF		; = #ZC_Rules_Red (BGR)
#ZC_MapLintAmber	= $00B0FF		; = #ZC_Rules_Amber
#ZC_MapLintBlue		= $FFA050		; = #ZC_Rules_Blue
#ZC_MapLintOrange	= $288CFF		; [ZC-LintColours] = #ZC_Rules_TagOrange [Clash]
#ZC_MapLintYellow	= $3CD2F0		; [ZC-LintColours] = #ZC_Rules_TagYellow [Advisory]
#ZC_MapLintGreen	= $78C86E		; [ZC-LintColours] = #ZC_Rules_TagGreen [Style]
#ZC_MapLintMaybe	= 10			; [ZC-SpeedWorth] = #ZC_Rules_MarkerMaybe	[Speed?] teal
#ZC_MapLintTeal		= $B0BE38		; [ZC-SpeedWorth] = #ZC_Rules_Teal
#ZC_MapPeekNoteMax	= 4				; the Linter's note lines shown under one line, at most

; [ZC-Minimap17] the colour of the Linter's arrow on line iLine (the most serious note), -1 = none
Procedure.i iZC_MapPeekLint(iGadget.i, iLine.i)
	Protected iMask.i = ScintillaSendMessage(iGadget, #SCI_MARKERGET, iLine, 0)

	If iMask & (1 << #ZC_MapLintDanger)
		ProcedureReturn #ZC_MapLintRed
	ElseIf iMask & (1 << #ZC_MapLintStyle)
		ProcedureReturn #ZC_MapLintAmber
	ElseIf iMask & (1 << #ZC_MapLintSpeed) And Not (iGadget = giZCMapArrowGadget And iLine = giZCMapArrowLine)	; (14 is also the jump arrow's marker)
		ProcedureReturn #ZC_MapLintBlue
	ElseIf iMask & (1 << #ZC_MapLintMaybe)		; [ZC-SpeedWorth]
		ProcedureReturn #ZC_MapLintTeal
	EndIf

	ProcedureReturn -1
EndProcedure

; [ZC-Minimap17] the Linter's notes under line iLine (one per text line), "" = none
Procedure.s sZC_MapPeekNotes(iGadget.i, iLine.i)
	Protected iLen.i, *pBuf, sText.s

	If iZC_MapPeekLint(iGadget, iLine) < 0		; only the Linter's (another feature's note isn't ours to show)
		ProcedureReturn ""
	EndIf

	iLen = ScintillaSendMessage(iGadget, #SCI_ANNOTATIONGETTEXT, iLine, 0)

	If iLen <= 0
		ProcedureReturn ""
	EndIf

	*pBuf = AllocateMemory(iLen + 1)

	If *pBuf
		ScintillaSendMessage(iGadget, #SCI_ANNOTATIONGETTEXT, iLine, *pBuf)
		sText = PeekS(*pBuf, iLen, #PB_UTF8 | #PB_ByteLength)
		FreeMemory(*pBuf)		; cleanup
	EndIf

	ProcedureReturn sText
EndProcedure

; [ZC-Minimap17] how many note rows the preview gives line iLine
Procedure.i iZC_MapPeekNoteRows(iGadget.i, iLine.i)
	Protected sNotes.s = sZC_MapPeekNotes(iGadget, iLine), iRows.i

	If sNotes = ""
		ProcedureReturn 0
	EndIf

	iRows = CountString(sNotes, #LF$) + 1

	If iRows > #ZC_MapPeekNoteMax
		iRows = #ZC_MapPeekNoteMax
	EndIf

	ProcedureReturn iRows
EndProcedure

; [ZC-Minimap17] a small arrow pointing right (as the editor's margin arrow), its tip at x + 7
Procedure ZC_MapPeekArrow(iX.i, iY.i, iH.i, iColor.i)
	Protected iRow.i, iMid.i = iH / 2, iHalf.i = 4

	For iRow = -iHalf To iHalf		; one row of pixels each, shorter towards the top and bottom: a triangle pointing right
		Line(iX, iY + iMid + iRow, 8 - Abs(iRow) * 7 / iHalf, 1, iColor)
	Next

EndProcedure

; the preview hidden (mouse gone, drag, strip hidden)
Procedure ZC_MapPeekHide()
	If giZCMapPeekWin And IsWindow(giZCMapPeekWin)
		HideWindow(giZCMapPeekWin, #True)
	EndIf

	giZCMapPeekLine		= -1
	gbZCMapPeekShown	= #False
	gsZCMapPeekKey		= ""		; [ZC-Minimap11]
	gbZCMapPeekFromPanel	= #False	; [ZC-Minimap11]
EndProcedure

; [ZC-Minimap11] the preview window drawn and placed - shared by the strip's hover and the Procedures panel's hover.
; iLine (0 based) of editor iGadget is lit; iCount lines from iFirst are shown. The window goes to the left
; (iSide = -1) or right (iSide = 1) of screen x iAnchorX, with the lit line at screen height iAnchorY,
; kept on the desktop and no higher than iTopY.
Procedure ZC_MapPeekPaint(iGadget.i, iLine.i, iFirst.i, iCount.i, iAnchorX.i, iAnchorY.i, iSide.i, iTopY.i)
	Protected iLines.i, iIdx.i, iRowH.i, iWinH.i, iY.i, sKey.s
	Protected iBack.i, iText.i, iNum.i, iHi.i, sNum.s, iNumW.i, iWinX.i, iWinY.i, iDeskH.i, iOldList.i
	Protected iExtra.i, iAbove.i, iNotes.i, iLint.i, sNotes.s, iRow.i, sNote.s, iNoteCol.i		; [ZC-Minimap17]
	Protected iEndPos.i															; [ZC-Minimap15]

	If IsGadget(iGadget) = 0
		ProcedureReturn
	EndIf

	iLines = ScintillaSendMessage(iGadget, #SCI_GETLINECOUNT, 0, 0)

	If iLines <= 0
		ProcedureReturn
	EndIf

	If iLine >= iLines : iLine = iLines - 1 : EndIf
	If iLine < 0 : iLine = 0 : EndIf
	If iFirst > iLines - iCount : iFirst = iLines - iCount : EndIf
	If iFirst < 0 : iFirst = 0 : EndIf

	; made the first time it is needed: a borderless window owned by the main window, never active
	If giZCMapPeekWin = 0 Or IsWindow(giZCMapPeekWin) = 0
		iOldList = UseGadgetList(WindowID(#WINDOW_Main))		; (OpenWindow changes the gadget list: the one before is put back below)
		giZCMapPeekWin = OpenWindow(#PB_Any, 0, 0, #ZC_MapPeekW, 100, "", #PB_Window_BorderLess | #PB_Window_Invisible | #PB_Window_NoActivate, WindowID(#WINDOW_Main))

		If giZCMapPeekWin = 0
			UseGadgetList(iOldList)
			ProcedureReturn
		EndIf

		giZCMapPeekCanvas	= CanvasGadget(#PB_Any, 0, 0, #ZC_MapPeekW, 100)
		UseGadgetList(iOldList)
		gsZCMapPeekKey		= ""
		gbZCMapPeekShown	= #False
	EndIf

	; the height of one line in the editor's font
	If StartDrawing(CanvasOutput(giZCMapPeekCanvas)) = 0
		ProcedureReturn
	EndIf

	If EditorFontID
		DrawingFont(EditorFontID)
	EndIf

	iRowH = TextHeight("Ag") + 1
	StopDrawing()

	; [ZC-Minimap17] the Linter's note rows under the lines (they make the preview taller), and how many come before
	; the lit line (it stays level with the mouse)
	For iIdx = iFirst To iFirst + iCount - 1

		If iIdx >= iLines
			Break
		EndIf

		iRow	= iZC_MapPeekNoteRows(iGadget, iIdx)
		iExtra	+ iRow

		If iIdx < iLine
			iAbove + iRow
		EndIf

	Next

	iWinH = DesktopUnscaledY(iRowH * (iCount + iExtra + 1) + 8)		; [ZC-Minimap4] + 1 row: the version line at the bottom  [ZC-Minimap17] + the note rows

	; beside the anchor, the lit line level with it, kept on the desktop
	If iSide < 0
		iWinX = iAnchorX - #ZC_MapPeekW - 6
	Else
		iWinX = iAnchorX + 6
	EndIf

	iWinY = iAnchorY - DesktopUnscaledY(4 + (iLine - iFirst + iAbove) * iRowH + iRowH / 2)		; [ZC-Minimap17] + iAbove

	If ExamineDesktops()
		iDeskH = DesktopUnscaledY(DesktopHeight(0))

		If iWinY + iWinH > iDeskH - 40
			iWinY = iDeskH - 40 - iWinH
		EndIf

	EndIf

	If iWinY < iTopY
		iWinY = iTopY
	EndIf

	If iWinX < 0
		iWinX = 0
	EndIf

	If WindowHeight(giZCMapPeekWin) <> iWinH
		ResizeWindow(giZCMapPeekWin, iWinX, iWinY, #ZC_MapPeekW, iWinH)
		ResizeGadget(giZCMapPeekCanvas, 0, 0, #ZC_MapPeekW, iWinH)
		gsZCMapPeekKey = ""		; the canvas was cleared: draw it again
	Else
		ResizeWindow(giZCMapPeekWin, iWinX, iWinY, #PB_Ignore, #PB_Ignore)
	EndIf

	sKey = Str(iGadget) + "," + Str(iLine) + "," + Str(iFirst) + "," + Str(iCount) + "," + Str(iExtra)		; [ZC-Minimap17] + iExtra: a save that changes the notes draws it again

	If sKey <> gsZCMapPeekKey		; the text drawn again only when what it shows changed
		gsZCMapPeekKey	= sKey
		giZCMapPeekLine	= iLine
		iBack			= Colors(#COLOR_GlobalBackground)\DisplayValue
		iText			= Colors(#COLOR_NormalText)\DisplayValue
		iNum			= iZC_MapMix(iText, iBack, 45)
		iHi				= iZC_MapMix(Colors(#COLOR_BasicKeyword)\DisplayValue, iBack, 22)

		; [ZC-Minimap15] lines far from the view are not coloured yet (the IDE colours on demand, as Scintilla asks):
		; ask for the preview's lines now, so they are not drawn blank (e.g. a big DataSection on a newly opened file)
		iEndPos = ScintillaSendMessage(iGadget, #SCI_GETLINEENDPOSITION, iFirst + iCount - 1, 0)

		If ScintillaSendMessage(iGadget, #SCI_GETENDSTYLED, 0, 0) < iEndPos
			ScintillaSendMessage(iGadget, #SCI_COLOURISE, ScintillaSendMessage(iGadget, #SCI_POSITIONFROMLINE, iFirst, 0), iEndPos)
		EndIf

		If StartDrawing(CanvasOutput(giZCMapPeekCanvas))
			Box(0, 0, OutputWidth(), OutputHeight(), iBack)

			If EditorFontID
				DrawingFont(EditorFontID)
			EndIf

			DrawingMode(#PB_2DDrawing_Transparent)
			iNumW	= TextWidth(Str(iLines)) + 10 + 10		; [ZC-Minimap17] + 10: room for the Linter's arrow
			iY		= 4

			For iIdx = iFirst To iFirst + iCount - 1

				If iIdx >= iLines
					Break
				EndIf

				If iIdx = iLine		; the lit line: a band behind it
					DrawingMode(#PB_2DDrawing_Default)
					Box(0, iY, OutputWidth(), iRowH, iHi)
					DrawingMode(#PB_2DDrawing_Transparent)
				EndIf

				; [ZC-Minimap17] the Linter's arrow on the left, in its level's colour
				iLint = iZC_MapPeekLint(iGadget, iIdx)

				If iLint >= 0
					DrawingMode(#PB_2DDrawing_Default)
					ZC_MapPeekArrow(3, iY, iRowH, iLint)
					DrawingMode(#PB_2DDrawing_Transparent)
				EndIf

				sNum = Str(iIdx + 1)
				DrawText(iNumW - 6 - TextWidth(sNum), iY, sNum, iNum)
				iZC_MapPeekDrawLine(iGadget, iIdx, iNumW + 4, iY, OutputWidth() - 2)		; [ZC-Minimap3] in the editor's colours
				iY + iRowH

				; [ZC-Minimap17] its notes under it, each in its own level's colour (as in the editor)
				sNotes = sZC_MapPeekNotes(iGadget, iIdx)

				If sNotes <> ""
					iNotes = CountString(sNotes, #LF$) + 1

					If iNotes > #ZC_MapPeekNoteMax
						iNotes = #ZC_MapPeekNoteMax
					EndIf

					For iRow = 1 To iNotes
						sNote = StringField(sNotes, iRow, #LF$)

						Select StringField(sNote, 1, "]")		; [ZC-LintColours] changed 24/11/2026 - each tag its own colour (was red / amber / blue by [ZC-LintTags])
							Case "[Leak", "[Risk"	: iNoteCol = #ZC_MapLintRed
							Case "[Clash"			: iNoteCol = #ZC_MapLintOrange
							Case "[Advisory"		: iNoteCol = #ZC_MapLintYellow
							Case "[Style"			: iNoteCol = #ZC_MapLintGreen
							Case "[Speed?"			: iNoteCol = #ZC_MapLintTeal	; [ZC-SpeedWorth]
							Default					: iNoteCol = #ZC_MapLintBlue
						EndSelect

						If iRow = #ZC_MapPeekNoteMax And CountString(sNotes, #LF$) + 1 > #ZC_MapPeekNoteMax
							sNote = "... + " + Str(CountString(sNotes, #LF$) + 2 - #ZC_MapPeekNoteMax) + " more"
						EndIf

						DrawText(iNumW + 16, iY, sNote, iNoteCol)
						iY + iRowH
					Next

				EndIf

			Next

			DrawingMode(#PB_2DDrawing_Default)
			Box(iNumW, 0, 1, OutputHeight(), iZC_MapMix(iText, iBack, 20))			; between numbers and text
			DrawingMode(#PB_2DDrawing_Outlined)
			Box(0, 0, OutputWidth(), OutputHeight(), iZC_MapMix(iText, iBack, 50))	; the frame
			DrawingMode(#PB_2DDrawing_Transparent)		; [ZC-Minimap4] the version, dim, in the bottom right corner
			DrawText(OutputWidth() - TextWidth("minimap v" + #ZC_Ver_Minimap$) - 6, OutputHeight() - iRowH - 2, "minimap v" + #ZC_Ver_Minimap$, iZC_MapMix(iText, iBack, 30))
			StopDrawing()
		EndIf

	EndIf

	If gbZCMapPeekShown = #False
		HideWindow(giZCMapPeekWin, #False, #PB_Window_NoActivate)
		gbZCMapPeekShown = #True
	EndIf

EndProcedure

; the preview shown for the line at canvas height iMouseY (pixels)
; [ZC-Minimap11] changed - the drawing and placing moved to ZC_MapPeekPaint() (shared with the Procedures panel)
Procedure ZC_MapPeekShow(iMouseY.i)
	Protected iGadget.i = iZC_MapEditor(), iLine.i

	If iZCMapPreview = 0 Or iGadget < 0 Or IsGadget(iGadget) = 0 Or giZCMapLines <= 0 Or gbZCMapDrag
		ZC_MapPeekHide()
		ProcedureReturn
	EndIf

	gbZCMapPeekFromPanel	= #False		; [ZC-Minimap11] the strip's preview now
	iLine					= iZC_MapLineAt(iMouseY, fZC_MapRow(giZCMapLines, giZCMapImgH))

	; [ZC-MapPeekArea] added 03/12/2026 - below the last line (a short file leaves the rest of the strip empty): no preview
	; (it showed the last lines, far down beside the editor, level with the mouse)
	If iLine >= giZCMapLines
		ZC_MapPeekHide()
		ProcedureReturn
	EndIf

	; left of the strip, the lit line in the middle, level with the mouse
	ZC_MapPeekPaint(iGadget, iLine, iLine - #ZC_MapPeekLines / 2, #ZC_MapPeekLines,
	                GadgetX(giZCMapCanvas, #PB_Gadget_ScreenCoordinate),
	                GadgetY(giZCMapCanvas, #PB_Gadget_ScreenCoordinate) + DesktopUnscaledY(iMouseY), -1,
	                GadgetY(giZCMapCanvas, #PB_Gadget_ScreenCoordinate))
EndProcedure

; [ZC-Minimap11] the Procedures panel: rest the mouse on an entry and the preview shows that procedure from its
; first line, beside the panel (on the editor's side). Looked at on each tick of the strip's timer; Windows only
; (it asks the list which row is under the mouse). Uses the "hover preview" switch in Preferences > Editor.
Procedure ZC_MapProcHoverTick()
	CompilerIf #CompileWindows
		Protected ptMouse.POINT, ptClient.POINT, hitInfo.LVHITTESTINFO, iHwnd.i, iRow.i, iResult.i, iGadget.i
		Protected iPanelX.i, iSide.i, iAnchorX.i, iLine.i = -1
		Protected iCount.i = #ZC_MapPanelLines		; [ZC-Minimap12]

		If iZCMapPreview = 0 Or IsGadget(#GADGET_ProcedureBrowser) = 0 Or IsWindowVisible_(GadgetID(#GADGET_ProcedureBrowser)) = 0
			giZCMapHoverRow = -1

			If gbZCMapPeekFromPanel
				ZC_MapPeekHide()
			EndIf

			ProcedureReturn
		EndIf

		GetCursorPos_(@ptMouse)
		iHwnd = WindowFromPoint_((ptMouse\x & $FFFFFFFF) | (ptMouse\y << 32))		; (a POINT goes by value: x in the low half)
		iRow	= -1

		If iHwnd = GadgetID(#GADGET_ProcedureBrowser) And GetActiveWindow() = #WINDOW_Main
			ptClient\x = ptMouse\x
			ptClient\y = ptMouse\y
			ScreenToClient_(iHwnd, @ptClient)

			If GadgetType(#GADGET_ProcedureBrowser) = #PB_GadgetType_ListIcon
				hitInfo\pt\x	= ptClient\x
				hitInfo\pt\y	= ptClient\y
				iRow			= SendMessage_(iHwnd, #LVM_HITTEST, 0, @hitInfo)
			Else
				iResult = SendMessage_(iHwnd, #LB_ITEMFROMPOINT, 0, (ptClient\x & $FFFF) | ((ptClient\y & $FFFF) << 16))

				If (iResult >> 16) & $FFFF = 0		; high word 0: on an item
					iRow = iResult & $FFFF
				EndIf

			EndIf

		EndIf

		If iRow <> giZCMapHoverRow		; another row (or none): wait for the mouse to rest on it
			giZCMapHoverRow		= iRow
			giZCMapHoverSince	= ElapsedMilliseconds()

			If gbZCMapPeekFromPanel
				ZC_MapPeekHide()
			EndIf

			ProcedureReturn
		EndIf

		If iRow < 0 Or gbZCMapPeekShown Or ElapsedMilliseconds() - giZCMapHoverSince < #ZC_MapHoverRestMs
			ProcedureReturn
		EndIf

		iGadget = iZC_MapEditor()

		If iGadget < 0 Or IsGadget(iGadget) = 0 Or iRow >= ListSize(ProcedureList())
			ProcedureReturn
		EndIf

		PushListPosition(ProcedureList())

		If SelectElement(ProcedureList(), iRow)
			iLine = ProcedureList()\Line - 1		; (1 based in the list)

			; [ZC-Minimap12] the whole procedure (Line to LineEnd), at most #ZC_MapPanelMax lines, when ticked in Preferences
			If iZCMapPeekWhole And ProcedureList()\LineEnd >= ProcedureList()\Line
				iCount = ProcedureList()\LineEnd - ProcedureList()\Line + 1

				If iCount > #ZC_MapPanelMax
					iCount = #ZC_MapPanelMax
				EndIf

				If iCount < 3
					iCount = 3
				EndIf

			EndIf
		EndIf

		PopListPosition(ProcedureList())

		If iLine < 0
			ProcedureReturn
		EndIf

		; on the editor's side of the panel: right of it when the panel is left of the window's middle
		iPanelX = GadgetX(#GADGET_ProcedureBrowser, #PB_Gadget_ScreenCoordinate)

		If iPanelX + GadgetWidth(#GADGET_ProcedureBrowser) / 2 < WindowX(#WINDOW_Main) + WindowWidth(#WINDOW_Main) / 2
			iSide		= 1
			iAnchorX	= iPanelX + GadgetWidth(#GADGET_ProcedureBrowser)
		Else
			iSide		= -1
			iAnchorX	= iPanelX
		EndIf

		gbZCMapPeekFromPanel = #True
		ZC_MapPeekPaint(iGadget, iLine, iLine, iCount, iAnchorX, DesktopUnscaledY(ptMouse\y), iSide,
		                GadgetY(#GADGET_ProcedureBrowser, #PB_Gadget_ScreenCoordinate))
	CompilerEndIf
EndProcedure

; mouse on the strip: click or drag scrolls the editor, the wheel scrolls it too
Procedure ZC_MapCanvasEvent()
	Protected iGadget.i = iZC_MapEditor()
	Protected iLine.i		; [ZC-Minimap5]
	
	Select EventType()
		Case #PB_EventType_LeftButtonDown
			gbZCMapDrag = #True
			giZCMapDownY = GetGadgetAttribute(giZCMapCanvas, #PB_Canvas_MouseY)		; [ZC-Minimap5] to tell a click from a drag
			ZC_MapPeekHide()		; [ZC-Minimap2] no preview while dragging
			ZC_MapScrollTo(GetGadgetAttribute(giZCMapCanvas, #PB_Canvas_MouseY))
			
		Case #PB_EventType_MouseMove
			
			If gbZCMapDrag
				ZC_MapScrollTo(GetGadgetAttribute(giZCMapCanvas, #PB_Canvas_MouseY))
			Else
				ZC_MapPeekShow(GetGadgetAttribute(giZCMapCanvas, #PB_Canvas_MouseY))		; [ZC-Minimap2] the hover preview
			EndIf

		Case #PB_EventType_MouseLeave		; [ZC-Minimap2] added
			ZC_MapPeekHide()
			
		Case #PB_EventType_LeftButtonUp
			gbZCMapDrag = #False

			If iGadget >= 0 And IsGadget(iGadget)

				; [ZC-Minimap5] a click (not a drag): the caret and a fading arrow on the line clicked
				If Abs(GetGadgetAttribute(giZCMapCanvas, #PB_Canvas_MouseY) - giZCMapDownY) <= #ZC_MapClickSlack And giZCMapLines > 0
					iLine = iZC_MapLineAt(giZCMapDownY, fZC_MapRow(giZCMapLines, giZCMapImgH))

					If iLine >= giZCMapLines
						iLine = giZCMapLines - 1
					EndIf

					If iLine < 0
						iLine = 0
					EndIf

					ZC_MapArrowShow(iGadget, iLine)
				EndIf

				SetActiveGadget(iGadget)		; typing goes on in the editor
			EndIf

		Case #PB_EventType_MouseWheel
			
			If iGadget >= 0 And IsGadget(iGadget)
				ScintillaSendMessage(iGadget, #SCI_LINESCROLL, 0, -3 * GetGadgetAttribute(giZCMapCanvas, #PB_Canvas_WheelDelta))
				gbZCMapDirty = #True
			EndIf
			
	EndSelect
	
EndProcedure

; ---------------------------------------------------------------------------------------------
; called by UpdateSourceContainer(): the strip on the right of the editor area (iX, iY, iW, iH)
; returns the width left for the editor (iW when the strip is off or not shown)
Procedure.i iZC_MinimapLayout(iX.i, iY.i, iW.i, iH.i)
	Protected iMapW.i = iZC_MapWidth()		; [ZC-Minimap2] changed - was #ZC_MapWidth
	Protected iOldW.i, iOldH.i						; [ZC-MapResizeFill] added: the strip's size before a resize
	
	If iZCMinimap = 0 Or iZC_MapEditor() < 0 Or iW < iMapW * 3 Or iH < 20
		ZC_MinimapHide()
		ProcedureReturn iW
	EndIf
	
	If giZCMapCanvas = 0 Or IsGadget(giZCMapCanvas) = 0
		OpenGadgetList(#GADGET_SourceContainer)
		giZCMapCanvas = CanvasGadget(#PB_Any, iX + iW - iMapW, iY, iMapW, iH)
		CloseGadgetList()
		
		If giZCMapCanvas = 0
			ProcedureReturn iW
		EndIf
		
		; [ZC-Minimap4] no tooltip any more (it popped up every time the mouse rested on the strip): the version is drawn in the hover preview's corner
		BindGadgetEvent(giZCMapCanvas, @ZC_MapCanvasEvent())
		AddWindowTimer(#WINDOW_Main, #TIMER_ZCMinimap, #ZC_MapTick)
		BindEvent(#PB_Event_Timer, @ZC_MapTimer(), #WINDOW_Main, #TIMER_ZCMinimap)
	Else
		iOldW = GadgetWidth(giZCMapCanvas)			; [ZC-MapResizeFill] added
		iOldH = GadgetHeight(giZCMapCanvas)
		CompilerIf #CompileWindows	; [ZC-CanvasHold] added 21/12/2026: shown once, already drawn - a resized canvas showed
			SendMessage_(GadgetID(giZCMapCanvas), #WM_SETREDRAW, #False, 0)	; its new white picture before we drew on it
		CompilerEndIf

		ResizeGadget(giZCMapCanvas, iX + iW - iMapW, iY, iMapW, iH)

		If iOldW <> iMapW Or iOldH <> iH	; [ZC-MapResizeFill] a grown canvas is white until the

			If StartDrawing(CanvasOutput(giZCMapCanvas))
				Box(0, 0, OutputWidth(), OutputHeight(), Colors(#COLOR_GlobalBackground)\DisplayValue)	; timer redraws it: the background and

				If giZCMapImage And IsImage(giZCMapImage)	; the last picture at once
					DrawImage(ImageID(giZCMapImage), 0, 0)
				EndIf

				StopDrawing()
			EndIf

		EndIf

		CompilerIf #CompileWindows	; [ZC-CanvasHold]
			SendMessage_(GadgetID(giZCMapCanvas), #WM_SETREDRAW, #True, 0)
			RedrawWindow_(GadgetID(giZCMapCanvas), 0, 0, #RDW_INVALIDATE | #RDW_UPDATENOW)
		CompilerEndIf

	EndIf
	
	HideGadget(giZCMapCanvas, #False)
	gbZCMapShown	= #True
	gbZCMapDirty	= #True
	ProcedureReturn iW - iMapW
EndProcedure

; the strip hidden (switched off, split view, the project page, a form)
Procedure ZC_MinimapHide()
	If giZCMapCanvas And IsGadget(giZCMapCanvas)
		HideGadget(giZCMapCanvas, #True)
	EndIf
	
	ZC_MapPeekHide()		; [ZC-Minimap2] added
	gbZCMapShown = #False
EndProcedure

; something in the editor changed (caret, scroll, text): draw at the next tick
Procedure ZC_MinimapNudge()
	gbZCMapDirty = #True
EndProcedure

; the colours or the Preferences changed: the bars are drawn again
Procedure ZC_MinimapRefresh()
	ZC_MapPeekHide()		; [ZC-Minimap2] (its colours / font may have changed)

	If giZCMapLabelFont And IsFont(giZCMapLabelFont)		; [ZC-Minimap3] loaded again from the (maybe new) editor font
		FreeFont(giZCMapLabelFont)
	EndIf

	giZCMapLabelFont = 0
	gbZCMapRebuild	= #True
	gbZCMapDirty	= #True
EndProcedure

; at shutdown: the timer stopped, the image and the canvas freed
Procedure ZC_MinimapFree()
	If giZCMapCanvas And IsGadget(giZCMapCanvas)
		RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCMinimap)
		UnbindEvent(#PB_Event_Timer, @ZC_MapTimer(), #WINDOW_Main, #TIMER_ZCMinimap)
		UnbindGadgetEvent(giZCMapCanvas, @ZC_MapCanvasEvent())
		FreeGadget(giZCMapCanvas)
	EndIf
	
	giZCMapCanvas	= 0
	gbZCMapShown	= #False

	If giZCMapPeekWin And IsWindow(giZCMapPeekWin)		; [ZC-Minimap2] the hover preview closed
		CloseWindow(giZCMapPeekWin)
	EndIf

	giZCMapPeekWin		= 0
	giZCMapPeekCanvas	= 0
	giZCMapPeekLine		= -1
	gbZCMapPeekShown	= #False
	
	If giZCMapImage And IsImage(giZCMapImage)
		FreeImage(giZCMapImage)
	EndIf
	
	giZCMapImage = 0

	ZC_MapArrowRemove()		; [ZC-Minimap5]

	ForEach ZCMapSaved()		; [ZC-Minimap7] the saved lines of every editor
		ClearMap(ZCMapSaved()\iLines())
	Next

	ClearMap(ZCMapSaved())

	If giZCMapLabelFont And IsFont(giZCMapLabelFont)		; [ZC-Minimap3] the small font freed
		FreeFont(giZCMapLabelFont)
	EndIf

	giZCMapLabelFont = 0
EndProcedure
