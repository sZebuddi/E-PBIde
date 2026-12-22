; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-CallMap] New file - added by Zeb & Claude, 2026-11-20
;  Last updated : 26/11/2026 14:20 UK   (version 3 [ZC-Lang5] its texts in the IDE's language);  25/11/2026 09:14 UK   ([ZC-DlgLang] version 2 the window's texts in the IDE's language);  20/11/2026 23:10 UK   (version 1)
;
;  Tools > Call Map: a procedure of the active file in the middle, the procedures (and the main code) that
;  call it on the left, and the procedures it calls on the right, joined by curved arrows.
;    - it opens on the procedure name under the cursor, else the procedure the cursor is in, else the main code
;    - click a box: that procedure goes to the middle (Back / Backspace goes back)
;    - double-click a box: the editor goes there with the minimap's fading arrow - a caller box goes to
;      the first line where it makes the call, the others to the procedure's first line
;    - the mouse wheel scrolls when there are more boxes than fit; Refresh reads the file again
;    - a procedure that calls itself gets a loop over its box
;  Only the active file is looked at (the Procedures panel's list for where procedures start and end).
;  Comments and strings are skipped; a name followed by "(" that is a Procedure / Macro of the file is a call.
;  Its window is #PB_Any (Dialog library, ZC_CallMap.xml) and gets its events by BindEvent(), so the IDE's event
;  loop needs nothing. Included by PureBasic.pb near the end; UserInterface.pb calls ZC_CallMapOpen().
; --------------------------------------------------------------------------------------------

#ZC_Ver_CallMap$	= "3"				; [ZC-DlgLang] 2 the window texts in the IDE language; version: + 1 each change (in the title bar)  [ZC-Lang5] 3 texts in the IDE's language
#ZC_Cm_Main$		= "(main code)"		; the name of the code outside any procedure
#ZC_Cm_MainKey$		= "(main)"			; ... and its key (brackets: can't be a procedure name, has no "|")
#ZC_Cm_MaxBox		= 260				; widest a box gets (pixels at 100%), longer names end in "..."

Structure stZCCmProc		; a Procedure / Macro of the file
	sName.s					; as listed (e.g. "Crawler::sTrimURL")
	sKey.s					; LCase of the name without its module, how calls find it
	iLine.i					; first line (0 based)
	iLineEnd.i				; last line (0 based)
EndStructure

Structure stZCCmBox			; a box drawn on the canvas, for the mouse
	iX.i : iY.i : iW.i : iH.i
	iKind.i					; -1 caller, 0 the middle one, 1 called
	sKey.s					; its procedure (or #ZC_Cm_MainKey$)
	iJump.i					; line a double-click goes to (0 based)
EndStructure

Global giZCCmDlg.i, giZCCmXml.i, giZCCmWin.i, giZCCmCanvas.i, giZCCmInfo.i, giZCCmBack.i, giZCCmRefresh.i
Global giZCCmGadget.i	= -1			; the editor that was read
Global gsZCCmFile.s						; ... its file name (for the title)
Global gsZCCmCentre.s					; key of the procedure in the middle
Global giZCCmScroll.i					; how far the boxes are scrolled up (pixels)
Global giZCCmHover.i	= -1			; index of the box under the mouse, -1 = none
Global NewList ZCCmProcs.stZCCmProc()	; the file's procedures
Global NewMap giZCCmIndex.i()			; key -> place in ZCCmProcs() (+ 1, so 0 = not one)
Global NewMap giZCCmCalls.i()			; "caller|called" -> how many times
Global NewMap giZCCmFirst.i()			; "caller|called" -> first line (0 based) of that call
Global NewList ZCCmBoxes.stZCCmBox()	; the boxes as drawn last
Global NewList gsZCCmBack.s()			; where Back goes (keys)

Declare ZC_CallMap_Close()

; ---------------------------------------------------------------------------------------------
; reading the file

; one line of the editor's text with its comment and strings taken out (Scintilla's text is UTF-8)
Procedure.s sZC_Cm_CodeOfLine(iGadget.i, iLine.i)
	Protected iLen.i, *pBuf, sText.s, sOut.s, iIdx.i, sChar.s, bString.b

	iLen = ScintillaSendMessage(iGadget, #SCI_LINELENGTH, iLine, 0)

	If iLen <= 0
		ProcedureReturn ""
	EndIf

	*pBuf = AllocateMemory(iLen + 2)

	If *pBuf = 0
		ProcedureReturn ""
	EndIf

	ScintillaSendMessage(iGadget, #SCI_GETLINE, iLine, *pBuf)
	sText = PeekS(*pBuf, iLen, #PB_UTF8 | #PB_ByteLength)
	FreeMemory(*pBuf)

	For iIdx = 1 To Len(sText)
		sChar = Mid(sText, iIdx, 1)

		If sChar = #DQUOTE$
			bString = 1 - bString
			sOut + " "
		ElseIf bString
			sOut + " "				; inside a string: not code
		ElseIf sChar = ";"
			Break					; the comment
		Else
			sOut + sChar
		EndIf

	Next

	ProcedureReturn sOut
EndProcedure

; the calls on line iLine (code sCode) made by sCaller, into giZCCmCalls() / giZCCmFirst()
Procedure ZC_Cm_NoteCalls(sCaller.s, sCode.s, iLine.i)
	Protected iIdx.i, iLen.i = Len(sCode), sChar.s, sWord.s, iNext.i, sEdge.s

	iIdx = 1

	While iIdx <= iLen
		sChar = Mid(sCode, iIdx, 1)

		If FindString("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_", sChar)
			sWord = ""

			While iIdx <= iLen And FindString("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_0123456789$", Mid(sCode, iIdx, 1))
				sWord + Mid(sCode, iIdx, 1)
				iIdx + 1
			Wend

			iNext = iIdx

			While iNext <= iLen And (Mid(sCode, iNext, 1) = " " Or Mid(sCode, iNext, 1) = #TAB$)
				iNext + 1
			Wend

			If Mid(sCode, iNext, 1) = "(" And FindMapElement(giZCCmIndex(), LCase(sWord))
				sEdge = sCaller + "|" + LCase(sWord)

				If FindMapElement(giZCCmCalls(), sEdge) = 0
					giZCCmFirst(sEdge) = iLine
				EndIf

				giZCCmCalls(sEdge) + 1
			EndIf

		Else
			iIdx + 1
		EndIf

	Wend

EndProcedure

; the active file read: its procedures, and who calls whom; #False = nothing to show
Procedure.b bZC_Cm_Read()
	Protected iGadget.i, iLines.i, iLine.i, sCode.s, sKey.s, sFirst.s, iAt.i
	Protected Dim asOwner.s(0)

	ClearList(ZCCmProcs())
	ClearMap(giZCCmIndex())
	ClearMap(giZCCmCalls())
	ClearMap(giZCCmFirst())

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or *ActiveSource\IsCode = 0
		giZCCmGadget = -1
		FreeArray(asOwner())
		ProcedureReturn #False
	EndIf

	iGadget			= *ActiveSource\EditorGadget
	giZCCmGadget	= iGadget
	gsZCCmFile		= GetFilePart(*ActiveSource\FileName$)

	If gsZCCmFile = ""
		gsZCCmFile = "(not saved yet)"
	EndIf

	; the procedures, from the Procedures panel's list
	PushListPosition(ProcedureList())

	ForEach ProcedureList()

		If (ProcedureList()\Type = 0 Or ProcedureList()\Type = 1) And ProcedureList()\Line > 0
			sKey	= LCase(ProcedureList()\Name$)
			iAt		= FindString(sKey, "::")

			If iAt
				sKey = Mid(sKey, iAt + 2)
			EndIf

			If FindMapElement(giZCCmIndex(), sKey) = 0
				AddElement(ZCCmProcs())
				ZCCmProcs()\sName		= ProcedureList()\Name$
				ZCCmProcs()\sKey		= sKey
				ZCCmProcs()\iLine		= ProcedureList()\Line - 1
				ZCCmProcs()\iLineEnd	= ProcedureList()\LineEnd - 1
				giZCCmIndex(sKey)		= ListSize(ZCCmProcs())
			EndIf

		EndIf

	Next

	PopListPosition(ProcedureList())

	; which procedure each line belongs to ("" = the main code)
	iLines = ScintillaSendMessage(iGadget, #SCI_GETLINECOUNT, 0, 0)
	ReDim asOwner(iLines)

	ForEach ZCCmProcs()

		For iLine = ZCCmProcs()\iLine To ZCCmProcs()\iLineEnd

			If iLine >= 0 And iLine < iLines
				asOwner(iLine) = ZCCmProcs()\sKey
			EndIf

		Next

	Next

	; the calls, line by line (a procedure's own first line - its name - and Declare / Prototype lines skipped)
	For iLine = 0 To iLines - 1
		sCode	= sZC_Cm_CodeOfLine(iGadget, iLine)
		sFirst	= LCase(StringField(Trim(ReplaceString(sCode, #TAB$, " ")), 1, " "))
		sFirst	= StringField(sFirst, 1, ".")

		If Trim(sCode) = "" Or sFirst = "procedure" Or sFirst = "procedurec" Or sFirst = "proceduredll" Or sFirst = "procedurecdll" Or sFirst = "macro" Or sFirst = "declare" Or sFirst = "declarec" Or sFirst = "declaredll" Or sFirst = "declarecdll" Or sFirst = "prototype" Or sFirst = "prototypec"
			Continue
		EndIf

		If asOwner(iLine) = ""
			ZC_Cm_NoteCalls(#ZC_Cm_MainKey$, sCode, iLine)
		Else
			ZC_Cm_NoteCalls(asOwner(iLine), sCode, iLine)
		EndIf

	Next

	FreeArray(asOwner())
	ProcedureReturn Bool(ListSize(ZCCmProcs()) > 0)
EndProcedure

; the name shown for key sKey
Procedure.s sZC_Cm_Name(sKey.s)
	If sKey = #ZC_Cm_MainKey$
		ProcedureReturn #ZC_Cm_Main$
	EndIf

	If FindMapElement(giZCCmIndex(), sKey) And SelectElement(ZCCmProcs(), giZCCmIndex() - 1)
		ProcedureReturn ZCCmProcs()\sName
	EndIf

	ProcedureReturn sKey
EndProcedure

; the first line of key sKey (0 based; the main code: its first call, else 0)
Procedure.i iZC_Cm_Line(sKey.s)
	If sKey <> #ZC_Cm_MainKey$ And FindMapElement(giZCCmIndex(), sKey) And SelectElement(ZCCmProcs(), giZCCmIndex() - 1)
		ProcedureReturn ZCCmProcs()\iLine
	EndIf

	ProcedureReturn 0
EndProcedure

; ---------------------------------------------------------------------------------------------
; drawing

; a box with round corners as the current path
Procedure ZC_Cm_RoundBox(fX.f, fY.f, fW.f, fH.f, fR.f)
	MovePathCursor(fX + fR, fY)
	AddPathArc(fX + fW, fY, fX + fW, fY + fH, fR)
	AddPathArc(fX + fW, fY + fH, fX, fY + fH, fR)
	AddPathArc(fX, fY + fH, fX, fY, fR)
	AddPathArc(fX, fY, fX + fW, fY, fR)
	ClosePath()
EndProcedure

; a curved arrow from (fX1, fY1) to (fX2, fY2), going right, with its head at the end
Procedure ZC_Cm_Arrow(fX1.f, fY1.f, fX2.f, fY2.f, lColor.l, fWidth.f)
	Protected fMid.f = (fX1 + fX2) / 2, fHead.f = 4 + fWidth * 2

	VectorSourceColor(lColor)
	MovePathCursor(fX1, fY1)
	AddPathCurve(fMid, fY1, fMid, fY2, fX2 - fHead, fY2)
	StrokePath(fWidth)
	MovePathCursor(fX2, fY2)
	AddPathLine(fX2 - fHead * 1.6, fY2 - fHead * 0.8)
	AddPathLine(fX2 - fHead * 1.6, fY2 + fHead * 0.8)
	ClosePath()
	FillPath()
EndProcedure

; a colour as RGBA for the vector drawing
Procedure.l lZC_Cm_RGBA(lColor.l, iAlpha.i = 255)
	ProcedureReturn RGBA(Red(lColor), Green(lColor), Blue(lColor), iAlpha)
EndProcedure

; one box: its name, and a small line under it
Procedure ZC_Cm_DrawBox(*Box.stZCCmBox, sName.s, sSmall.s, bHover.b)
	Protected lBack.l = Colors(#COLOR_GlobalBackground)\DisplayValue, lText.l = Colors(#COLOR_NormalText)\DisplayValue
	Protected lFill.l, lEdge.l, fPad.f = DesktopScaledX(10), fW.f

	If *Box\iKind = 0
		lFill = RGB((Red(lBack) * 3 + 255) / 4, (Green(lBack) * 3 + 235) / 4, Blue(lBack) * 3 / 4)		; the middle one: yellow tint
		lEdge = RGB(255, 235, 0)
	ElseIf *Box\iKind < 0
		lFill = RGB((Red(lBack) * 5 + Red(Colors(#COLOR_BasicKeyword)\DisplayValue)) / 6, (Green(lBack) * 5 + Green(Colors(#COLOR_BasicKeyword)\DisplayValue)) / 6, (Blue(lBack) * 5 + Blue(Colors(#COLOR_BasicKeyword)\DisplayValue)) / 6)
		lEdge = Colors(#COLOR_BasicKeyword)\DisplayValue
	Else
		lFill = RGB((Red(lBack) * 5 + 255) / 6, (Green(lBack) * 5 + 150) / 6, (Blue(lBack) * 5 + 60) / 6)
		lEdge = RGB(255, 150, 60)
	EndIf

	If bHover
		lFill = RGB((Red(lFill) * 3 + Red(lText)) / 4, (Green(lFill) * 3 + Green(lText)) / 4, (Blue(lFill) * 3 + Blue(lText)) / 4)
	EndIf

	ZC_Cm_RoundBox(*Box\iX, *Box\iY, *Box\iW, *Box\iH, DesktopScaledX(6))
	VectorSourceColor(lZC_Cm_RGBA(lFill))
	FillPath(#PB_Path_Preserve)
	VectorSourceColor(lZC_Cm_RGBA(lEdge))

	If *Box\iKind = 0
		StrokePath(DesktopScaledX(2))
	Else
		StrokePath(DesktopScaledX(1))
	EndIf

	; the text, cut to fit
	fW = *Box\iW - fPad * 2

	While Len(sName) > 3 And VectorTextWidth(sName) > fW
		sName = Left(sName, Len(sName) - 4) + "..."
	Wend

	VectorSourceColor(lZC_Cm_RGBA(lText))
	MovePathCursor(*Box\iX + fPad, *Box\iY + *Box\iH * 0.12)
	DrawVectorText(sName)
	VectorSourceColor(lZC_Cm_RGBA(lText, 150))
	MovePathCursor(*Box\iX + fPad, *Box\iY + *Box\iH * 0.54)
	DrawVectorText(sSmall)
EndProcedure

; the whole map drawn again
Procedure ZC_Cm_Draw()
	Protected NewList sLeft.s(), NewList sRight.s()
	Protected iW.i, iH.i, fRowH.f, fBoxH.f, fBoxW.f, fGap.f, fColL.f, fColM.f, fColR.f, fY.f, fTop.f, fCount.f
	Protected sEdge.s, sKey.s, iIdx.i, bSelf.b, lBack.l, fCX.f, fCY.f, fWidth.f, sText.s, iCalls.i, sFrom.s, sTo.s

	If giZCCmCanvas = 0 Or IsGadget(giZCCmCanvas) = 0
		FreeList(sLeft()) : FreeList(sRight())
		ProcedureReturn
	EndIf

	ClearList(ZCCmBoxes())

	; who calls the middle one, whom it calls
	ForEach giZCCmCalls()
		sEdge	= MapKey(giZCCmCalls())
		sFrom	= StringField(sEdge, 1, "|")		; "caller|called"
		sTo		= StringField(sEdge, 2, "|")

		If sFrom = gsZCCmCentre And sTo = gsZCCmCentre
			bSelf = #True
		ElseIf sTo = gsZCCmCentre
			AddElement(sLeft()) : sLeft() = sFrom
		ElseIf sFrom = gsZCCmCentre
			AddElement(sRight()) : sRight() = sTo
		EndIf

	Next

	SortList(sLeft(), #PB_Sort_Ascending | #PB_Sort_NoCase)
	SortList(sRight(), #PB_Sort_Ascending | #PB_Sort_NoCase)

	If StartVectorDrawing(CanvasVectorOutput(giZCCmCanvas)) = 0
		FreeList(sLeft()) : FreeList(sRight())
		ProcedureReturn
	EndIf

	iW		= VectorOutputWidth()
	iH		= VectorOutputHeight()
	lBack	= Colors(#COLOR_GlobalBackground)\DisplayValue

	VectorSourceColor(lZC_Cm_RGBA(lBack))
	FillVectorOutput()

	If EditorFontID
		VectorFont(EditorFontID)
	EndIf

	fRowH	= VectorTextHeight("Ag")
	fBoxH	= fRowH * 2.3
	fGap	= fRowH * 0.8
	fBoxW	= DesktopScaledX(#ZC_Cm_MaxBox)

	If fBoxW > iW / 3.6
		fBoxW = iW / 3.6
	EndIf

	fColL	= DesktopScaledX(20)
	fColM	= (iW - fBoxW) / 2
	fColR	= iW - fBoxW - DesktopScaledX(20)

	; the middle one, level with the middle of the window
	AddElement(ZCCmBoxes())
	ZCCmBoxes()\iX		= fColM
	ZCCmBoxes()\iY		= (iH - fBoxH) / 2
	ZCCmBoxes()\iW		= fBoxW
	ZCCmBoxes()\iH		= fBoxH
	ZCCmBoxes()\iKind	= 0
	ZCCmBoxes()\sKey	= gsZCCmCentre
	ZCCmBoxes()\iJump	= iZC_Cm_Line(gsZCCmCentre)
	fCX					= fColM
	fCY					= (iH - fBoxH) / 2 + fBoxH / 2

	; the callers on the left, the called on the right, each column centred (scrolled when too tall)
	fCount	= ListSize(sLeft())
	fTop	= (iH - (fCount * fBoxH + (fCount - 1) * fGap)) / 2

	If fTop < fGap : fTop = fGap - giZCCmScroll : EndIf

	fY = fTop

	ForEach sLeft()
		AddElement(ZCCmBoxes())
		ZCCmBoxes()\iX = fColL : ZCCmBoxes()\iY = fY : ZCCmBoxes()\iW = fBoxW : ZCCmBoxes()\iH = fBoxH
		ZCCmBoxes()\iKind	= -1
		ZCCmBoxes()\sKey	= sLeft()
		ZCCmBoxes()\iJump	= giZCCmFirst(sLeft() + "|" + gsZCCmCentre)		; the call itself
		fY + fBoxH + fGap
	Next

	fCount	= ListSize(sRight())
	fTop	= (iH - (fCount * fBoxH + (fCount - 1) * fGap)) / 2

	If fTop < fGap : fTop = fGap - giZCCmScroll : EndIf

	fY = fTop

	ForEach sRight()
		AddElement(ZCCmBoxes())
		ZCCmBoxes()\iX = fColR : ZCCmBoxes()\iY = fY : ZCCmBoxes()\iW = fBoxW : ZCCmBoxes()\iH = fBoxH
		ZCCmBoxes()\iKind	= 1
		ZCCmBoxes()\sKey	= sRight()
		ZCCmBoxes()\iJump	= iZC_Cm_Line(sRight())
		fY + fBoxH + fGap
	Next

	; the arrows first, under the boxes (the one under the mouse thicker)
	iIdx = 0

	ForEach ZCCmBoxes()

		If ZCCmBoxes()\iKind <> 0
			fWidth = DesktopScaledX(1.5)

			If iIdx = giZCCmHover
				fWidth = DesktopScaledX(3)
			EndIf

			If ZCCmBoxes()\iKind < 0
				ZC_Cm_Arrow(ZCCmBoxes()\iX + ZCCmBoxes()\iW, ZCCmBoxes()\iY + fBoxH / 2, fCX, fCY, lZC_Cm_RGBA(Colors(#COLOR_BasicKeyword)\DisplayValue, 200), fWidth)
			Else
				ZC_Cm_Arrow(fCX + fBoxW, fCY, ZCCmBoxes()\iX, ZCCmBoxes()\iY + fBoxH / 2, lZC_Cm_RGBA(RGB(255, 150, 60), 200), fWidth)
			EndIf

		EndIf

		iIdx + 1
	Next

	; calls itself: a loop over the middle box
	If bSelf
		VectorSourceColor(RGBA(255, 235, 0, 220))
		MovePathCursor(fCX + fBoxW * 0.65, fCY - fBoxH / 2)
		AddPathCurve(fCX + fBoxW * 0.65, fCY - fBoxH * 1.6, fCX + fBoxW * 0.35, fCY - fBoxH * 1.6, fCX + fBoxW * 0.35, fCY - fBoxH / 2 - DesktopScaledY(6))
		StrokePath(DesktopScaledX(1.5))
		MovePathCursor(fCX + fBoxW * 0.35, fCY - fBoxH / 2)
		AddPathLine(fCX + fBoxW * 0.35 - DesktopScaledX(5), fCY - fBoxH / 2 - DesktopScaledY(8))
		AddPathLine(fCX + fBoxW * 0.35 + DesktopScaledX(5), fCY - fBoxH / 2 - DesktopScaledY(8))
		ClosePath()
		FillPath()
		VectorSourceColor(RGBA(255, 235, 0, 220))
		MovePathCursor(fCX + fBoxW * 0.5 - VectorTextWidth("calls itself") / 2, fCY - fBoxH * 1.6 - fRowH)
		DrawVectorText("calls itself")
	EndIf

	; the boxes
	iIdx = 0

	ForEach ZCCmBoxes()
		sKey = ZCCmBoxes()\sKey

		Select ZCCmBoxes()\iKind
			Case 0
				iCalls = 0

				If sKey = #ZC_Cm_MainKey$
					sText = sZC_Tr("outside any procedure")	; [ZC-Lang5] in the IDE's language
				Else
					sText = sZC_TrF("line %1", Str(ZCCmBoxes()\iJump + 1))	; [ZC-Lang5] in the IDE's language
				EndIf

			Case -1
				iCalls = giZCCmCalls(sKey + "|" + gsZCCmCentre)
				sText = sZC_TrF("calls it %1x  (line %2)", Str(iCalls), Str(ZCCmBoxes()\iJump + 1))	; [ZC-Lang5] in the IDE's language
			Default
				iCalls = giZCCmCalls(gsZCCmCentre + "|" + sKey)
				sText = sZC_TrF("called %1x  (line %2)", Str(iCalls), Str(ZCCmBoxes()\iJump + 1))	; [ZC-Lang5] in the IDE's language
		EndSelect

		ZC_Cm_DrawBox(@ZCCmBoxes(), sZC_Cm_Name(sKey), sText, Bool(iIdx = giZCCmHover))
		iIdx + 1
	Next

	; nothing on a side: say so
	VectorSourceColor(lZC_Cm_RGBA(Colors(#COLOR_NormalText)\DisplayValue, 110))

	If ListSize(sLeft()) = 0
		MovePathCursor(fColL, fCY - fRowH / 2)
		DrawVectorText("nothing calls it")
	EndIf

	If ListSize(sRight()) = 0
		MovePathCursor(fColR, fCY - fRowH / 2)
		DrawVectorText("calls no procedure of this file")
	EndIf

	StopVectorDrawing()

	SetGadgetText(giZCCmInfo, sZC_Cm_Name(gsZCCmCentre) + "  -  " + sZC_TrF("called by %1, calls %2", Str(ListSize(sLeft())), Str(ListSize(sRight()))) + "      " + sZC_Tr("click: to the middle   double-click: go to the code   Backspace: back"))	; [ZC-Lang5] in the IDE's language
	SetWindowTitle(giZCCmWin, sZC_Tr("Call Map") + "  v" + #ZC_Ver_CallMap$ + #ZC_BuildKind$ + "  -  " + gsZCCmFile)	; [ZC-Lang5] in the IDE's language
	DisableGadget(giZCCmBack, Bool(ListSize(gsZCCmBack()) = 0))
	FreeList(sLeft())
	FreeList(sRight())
EndProcedure

; ---------------------------------------------------------------------------------------------
; the mouse and keys

; the box under canvas point (iX, iY), -1 = none (and ZCCmBoxes() on it)
Procedure.i iZC_Cm_BoxAt(iX.i, iY.i)
	Protected iIdx.i

	ForEach ZCCmBoxes()

		If iX >= ZCCmBoxes()\iX And iX < ZCCmBoxes()\iX + ZCCmBoxes()\iW And iY >= ZCCmBoxes()\iY And iY < ZCCmBoxes()\iY + ZCCmBoxes()\iH
			ProcedureReturn iIdx
		EndIf

		iIdx + 1
	Next

	ProcedureReturn -1
EndProcedure

; procedure sKey to the middle (the one there now remembered for Back)
Procedure ZC_Cm_Centre(sKey.s, bRemember.b = #True)
	If sKey = gsZCCmCentre
		ProcedureReturn
	EndIf

	If bRemember
		LastElement(gsZCCmBack())
		AddElement(gsZCCmBack())
		gsZCCmBack() = gsZCCmCentre
	EndIf

	gsZCCmCentre	= sKey
	giZCCmScroll	= 0
	giZCCmHover		= -1
	ZC_Cm_Draw()
EndProcedure

; Back: the one before to the middle
Procedure ZC_Cm_GoBack()
	Protected sKey.s

	If LastElement(gsZCCmBack())
		sKey = gsZCCmBack()
		DeleteElement(gsZCCmBack())
		ZC_Cm_Centre(sKey, #False)
	EndIf

EndProcedure

; the editor to line iLine (0 based), 4th from the top, with the minimap's fading arrow
Procedure ZC_Cm_Jump(iLine.i)
	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or *ActiveSource\EditorGadget <> giZCCmGadget
		SetGadgetText(giZCCmInfo, sZC_TrF("Another file is in the editor now - go back to %1 (or Refresh to map this one)", gsZCCmFile))	; [ZC-Lang5] in the IDE's language
		ProcedureReturn
	EndIf

	SetActiveWindow(#WINDOW_Main)
	ChangeActiveLine(iLine + 1, -4)
	SetActiveGadget(*ActiveSource\EditorGadget)

	CompilerIf #ZC_Minimap		; [ZC-Features]
		ZC_MinimapArrowAt(*ActiveSource\EditorGadget, iLine)
	CompilerEndIf

EndProcedure

Procedure ZC_Cm_OnCanvas()
	Protected iX.i, iY.i, iBox.i, iDelta.i

	iX = GetGadgetAttribute(giZCCmCanvas, #PB_Canvas_MouseX)
	iY = GetGadgetAttribute(giZCCmCanvas, #PB_Canvas_MouseY)

	Select EventType()
		Case #PB_EventType_MouseMove
			iBox = iZC_Cm_BoxAt(iX, iY)

			If iBox <> giZCCmHover
				giZCCmHover = iBox
				ZC_Cm_Draw()
			EndIf

		Case #PB_EventType_MouseLeave

			If giZCCmHover <> -1
				giZCCmHover = -1
				ZC_Cm_Draw()
			EndIf

		Case #PB_EventType_LeftClick

			If iZC_Cm_BoxAt(iX, iY) >= 0 And ZCCmBoxes()\iKind <> 0
				ZC_Cm_Centre(ZCCmBoxes()\sKey)
			EndIf

		Case #PB_EventType_LeftDoubleClick

			If iZC_Cm_BoxAt(iX, iY) >= 0
				ZC_Cm_Jump(ZCCmBoxes()\iJump)
			EndIf

		Case #PB_EventType_MouseWheel
			iDelta			= GetGadgetAttribute(giZCCmCanvas, #PB_Canvas_WheelDelta)
			giZCCmScroll	- iDelta * DesktopScaledY(40)

			If giZCCmScroll < 0
				giZCCmScroll = 0
			EndIf

			ZC_Cm_Draw()

		Case #PB_EventType_KeyDown

			If GetGadgetAttribute(giZCCmCanvas, #PB_Canvas_Key) = #PB_Shortcut_Back
				ZC_Cm_GoBack()
			EndIf

		Case #PB_EventType_Resize
			ZC_Cm_Draw()
	EndSelect

EndProcedure

Procedure ZC_Cm_OnBack()
	ZC_Cm_GoBack()
	SetActiveGadget(giZCCmCanvas)
EndProcedure

; Refresh: the active file read again (the middle one kept when it is still there)
Procedure ZC_Cm_OnRefresh()
	bZC_Cm_Read()
	ClearList(gsZCCmBack())

	If gsZCCmCentre <> #ZC_Cm_MainKey$ And FindMapElement(giZCCmIndex(), gsZCCmCentre) = 0
		gsZCCmCentre = #ZC_Cm_MainKey$
	EndIf

	giZCCmScroll	= 0
	giZCCmHover		= -1
	ZC_Cm_Draw()
	SetActiveGadget(giZCCmCanvas)
EndProcedure

Procedure ZC_Cm_OnSize()
	ZC_Cm_Draw()
EndProcedure

Procedure ZC_Cm_OnClose()
	ZC_CallMap_Close()
EndProcedure

; ---------------------------------------------------------------------------------------------
; open / close

; the procedure to start on: the name under the cursor, else the one the cursor is in, else the main code
Procedure.s sZC_Cm_StartKey()
	Protected iGadget.i = *ActiveSource\EditorGadget, iPos.i, iStart.i, iEnd.i, sWord.s, iLine.i, *pText

	iPos	= ScintillaSendMessage(iGadget, #SCI_GETCURRENTPOS, 0, 0)
	iStart	= ScintillaSendMessage(iGadget, #SCI_WORDSTARTPOSITION, iPos, #True)
	iEnd	= ScintillaSendMessage(iGadget, #SCI_WORDENDPOSITION, iPos, #True)

	If iEnd > iStart And iEnd - iStart < 200
		*pText = ScintillaSendMessage(iGadget, #SCI_GETCHARACTERPOINTER, 0, 0)		; the text as one UTF-8 block

		If *pText
			sWord = PeekS(*pText + iStart, iEnd - iStart, #PB_UTF8 | #PB_ByteLength)
		EndIf

		If FindMapElement(giZCCmIndex(), LCase(sWord))
			ProcedureReturn LCase(sWord)
		EndIf

	EndIf

	iLine = ScintillaSendMessage(iGadget, #SCI_LINEFROMPOSITION, iPos, 0)

	ForEach ZCCmProcs()

		If iLine >= ZCCmProcs()\iLine And iLine <= ZCCmProcs()\iLineEnd
			ProcedureReturn ZCCmProcs()\sKey
		EndIf

	Next

	ProcedureReturn #ZC_Cm_MainKey$
EndProcedure

; closes the window and frees everything
Procedure ZC_CallMap_Close()
	If giZCCmDlg

		If IsWindow(giZCCmWin)
			UnbindEvent(#PB_Event_CloseWindow,	@ZC_Cm_OnClose(),	giZCCmWin)
			UnbindEvent(#PB_Event_SizeWindow,	@ZC_Cm_OnSize(),	giZCCmWin)
			UnbindGadgetEvent(giZCCmCanvas,		@ZC_Cm_OnCanvas())
			UnbindGadgetEvent(giZCCmBack,		@ZC_Cm_OnBack())
			UnbindGadgetEvent(giZCCmRefresh,	@ZC_Cm_OnRefresh())
		EndIf

		FreeDialog(giZCCmDlg)
		giZCCmDlg = 0
	EndIf

	If giZCCmXml
		FreeXML(giZCCmXml)
		giZCCmXml = 0
	EndIf

	giZCCmWin		= 0
	giZCCmCanvas	= 0
	giZCCmGadget	= -1
	ClearList(ZCCmProcs())
	ClearList(ZCCmBoxes())
	ClearList(gsZCCmBack())
	ClearMap(giZCCmIndex())
	ClearMap(giZCCmCalls())
	ClearMap(giZCCmFirst())
EndProcedure

; Tools > Call Map
Procedure ZC_CallMapOpen()
	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or *ActiveSource\IsCode = 0
		ProcedureReturn
	EndIf

	If giZCCmDlg And IsWindow(giZCCmWin)		; already open: map the active file again, on the cursor's procedure
		bZC_Cm_Read()
		ClearList(gsZCCmBack())
		gsZCCmCentre	= sZC_Cm_StartKey()
		giZCCmScroll	= 0
		ZC_Cm_Draw()
		SetActiveWindow(giZCCmWin)
		ProcedureReturn
	EndIf

	giZCCmXml = iZC_DlgLang_CatchXML(#PB_Any, ?ZCCmXmlStart, ?ZCCmXmlEnd - ?ZCCmXmlStart)	; [ZC-DlgLang] was CatchXML(): the texts in the IDE's language

	If giZCCmXml = 0 Or XMLStatus(giZCCmXml) <> #PB_XML_Success

		If giZCCmXml
			MessageRequester("Call Map", "ZC_CallMap.xml error: " + XMLError(giZCCmXml), #PB_MessageRequester_Error)
			FreeXML(giZCCmXml)
			giZCCmXml = 0
		EndIf

		ProcedureReturn
	EndIf

	giZCCmDlg = CreateDialog(#PB_Any)

	If giZCCmDlg = 0 Or OpenXMLDialog(giZCCmDlg, giZCCmXml, "callmap", WindowX(#WINDOW_Main) + 60, WindowY(#WINDOW_Main) + 60, DesktopUnscaledX(1000), DesktopUnscaledY(620), WindowID(#WINDOW_Main)) = 0

		If giZCCmDlg
			MessageRequester("Call Map", "Dialog error: " + DialogError(giZCCmDlg), #PB_MessageRequester_Error)
			FreeDialog(giZCCmDlg)
			giZCCmDlg = 0
		EndIf

		FreeXML(giZCCmXml)
		giZCCmXml = 0
		ProcedureReturn
	EndIf

	giZCCmWin		= DialogWindow(giZCCmDlg)
	giZCCmCanvas	= DialogGadget(giZCCmDlg, "cnvMap")
	giZCCmInfo		= DialogGadget(giZCCmDlg, "txtInfo")
	giZCCmBack		= DialogGadget(giZCCmDlg, "btnBack")
	giZCCmRefresh	= DialogGadget(giZCCmDlg, "btnRefresh")

	BindEvent(#PB_Event_CloseWindow,	@ZC_Cm_OnClose(),	giZCCmWin)
	BindEvent(#PB_Event_SizeWindow,		@ZC_Cm_OnSize(),	giZCCmWin)
	BindGadgetEvent(giZCCmCanvas,		@ZC_Cm_OnCanvas())
	BindGadgetEvent(giZCCmBack,			@ZC_Cm_OnBack())
	BindGadgetEvent(giZCCmRefresh,		@ZC_Cm_OnRefresh())

	bZC_Cm_Read()
	gsZCCmCentre = sZC_Cm_StartKey()
	ZC_Cm_Draw()
	SetActiveGadget(giZCCmCanvas)
EndProcedure

DataSection
	ZCCmXmlStart:
	IncludeBinary #PB_Compiler_FilePath + "ZC_CallMap.xml"	; [ZC-CallMap]
	ZCCmXmlEnd:
EndDataSection
