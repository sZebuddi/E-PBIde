; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-Fuzzy] New file - added by Zeb & Claude, 2026-11-15
;  Last updated : 17/11/2026 06:10 UK   (version 2 [ZC-Switches] the on/off switch is in Preferences > Editor; iZCFuzzyComplete is in Common.pb);  15/11/2026 22:10 UK   (version 1)
;
;  Fuzzy AutoComplete: when nothing starts with the typed word, the AutoComplete list shows the
;  names CLOSE to it instead, closest first - so "OpnWindw" still offers OpenWindow(.
;    - the list is filled again with every name starting with the word's first letter
;      (first two for #constants and *pointers), then each is scored
;    - the score is how many letters must be added, dropped, changed or swapped round to make the
;      word into the start of the name (Damerau-Levenshtein, "optimal string alignment")
;    - allowed: 1 for words of 3-4 letters, 2 for 5-7, 3 for 8 or more; words under 3 letters
;      are left to the normal AutoComplete
;    - when something does start with the word, AutoComplete works exactly as before
;  Included by AutoComplete.pb straight after its globals (it fills their *AutoCompleteDisplay()).
;  Built in unless the compile line has ZC_Fuzzy=0 (ZC_Features.pb).
; --------------------------------------------------------------------------------------------

#ZC_Fuzzy_MinLen	= 3		; fuzzy only once the word has this many letters
#ZC_Fuzzy_MaxHits	= 50	; most names shown
#ZC_Fuzzy_MaxWord	= 40	; longer words are not checked (the size of the table below)

; [ZC-Switches] Global iZCFuzzyComplete (1 = on) moved to Common.pb: Preferences.pb reads it before this file
Global bZCFuzzyFull.b		= #False	; #True = AutoCompleteList() was filled by the first letter, for the fuzzy search

Structure ZC_FuzzyHit
	iKey.i		; distance * 1000 + length: the closest, then the shortest, first
	sName.s		; the cleaned name, in capitals (to sort the same scores A-Z)
	iText.i		; the string address of the AutoCompleteList() element (what *AutoCompleteDisplay() holds)
EndStructure

; the letters to fill the list with: the first one, or two for "#..." and "*..."
Procedure.s sZC_Fuzzy_Start(sWord.s)
	Protected sFirst.s = Left(sWord, 1)

	If sFirst = "#" Or sFirst = "*"
		ProcedureReturn Left(sWord, 2)
	EndIf

	ProcedureReturn sFirst
EndProcedure

; a list entry without what AutoComplete adds after the name: "(", "()", "_(", "::", spaces
Procedure.s sZC_Fuzzy_Clean(sName.s)
	Protected sLast.s = Right(sName, 1)

	While sName <> "" And FindString("( ):_", sLast)
		sName	= Left(sName, Len(sName) - 1)
		sLast	= Right(sName, 1)
	Wend

	ProcedureReturn sName
EndProcedure

; how far sWord is from the START of sName (both in capitals); iMax + 1 = further than iMax
Procedure.i iZC_Fuzzy_Distance(sWord.s, sName.s, iMax.i)
	Static Dim aD.i(#ZC_Fuzzy_MaxWord + 1, #ZC_Fuzzy_MaxWord + 8)
	Static Dim aW.i(#ZC_Fuzzy_MaxWord + 1)
	Static Dim aC.i(#ZC_Fuzzy_MaxWord + 8)
	Protected iN.i = Len(sWord), iM.i = Len(sName), iI.i, iJ.i, iValue.i, iRowMin.i, iBest.i

	If iN = 0 Or iN > #ZC_Fuzzy_MaxWord
		ProcedureReturn iMax + 1
	EndIf

	If iM > iN + iMax
		iM = iN + iMax								; only the start of the name counts
	EndIf

	For iI = 1 To iN
		aW(iI) = Asc(Mid(sWord, iI, 1))
	Next

	For iJ = 1 To iM
		aC(iJ) = Asc(Mid(sName, iJ, 1))
	Next

	For iJ = 0 To iM
		aD(0, iJ) = iJ
	Next

	For iI = 1 To iN
		aD(iI, 0)	= iI
		iRowMin		= iI

		For iJ = 1 To iM
			iValue = aD(iI - 1, iJ - 1) + Bool(aW(iI) <> aC(iJ))	; same or changed letter

			If aD(iI - 1, iJ) + 1 < iValue
				iValue = aD(iI - 1, iJ) + 1							; a letter too many in the word
			EndIf

			If aD(iI, iJ - 1) + 1 < iValue
				iValue = aD(iI, iJ - 1) + 1							; a letter missing from the word
			EndIf

			If iI > 1 And iJ > 1

				If aW(iI) = aC(iJ - 1) And aW(iI - 1) = aC(iJ) And aD(iI - 2, iJ - 2) + 1 < iValue
					iValue = aD(iI - 2, iJ - 2) + 1					; two letters swapped round
				EndIf

			EndIf

			aD(iI, iJ) = iValue

			If iValue < iRowMin
				iRowMin = iValue
			EndIf

		Next

		If iRowMin > iMax
			ProcedureReturn iMax + 1						; can only get worse: stop now
		EndIf

	Next

	iBest = aD(iN, 0)

	For iJ = 1 To iM

		If aD(iN, iJ) < iBest
			iBest = aD(iN, iJ)
		EndIf

	Next

	ProcedureReturn iBest
EndProcedure

; puts the AutoCompleteList() names close to sWord into *AutoCompleteDisplay(), closest first; returns how many
Procedure.i iZC_Fuzzy_FillDisplay(sWord.s)
	Protected NewList stHit.ZC_FuzzyHit()
	Protected NewMap bSeen.b()
	Protected sUWord.s = UCase(sWord), sKey.s, iLen.i = Len(sWord), iMax.i, iDist.i, iCount.i, iKeyLen.i

	ClearList(*AutoCompleteDisplay())

	If iZCFuzzyComplete And iLen >= #ZC_Fuzzy_MinLen And iLen <= #ZC_Fuzzy_MaxWord

		If iLen <= 4
			iMax = 1
		ElseIf iLen <= 7
			iMax = 2
		Else
			iMax = 3
		EndIf

		ForEach AutoCompleteList()
			sKey = UCase(sZC_Fuzzy_Clean(AutoCompleteList()))

			If sKey <> "" And FindMapElement(bSeen(), sKey) = 0
				bSeen(sKey)	= #True
				iDist		= iZC_Fuzzy_Distance(sUWord, sKey, iMax)

				If iDist <= iMax
					iKeyLen = Len(sKey)

					If iKeyLen > 999
						iKeyLen = 999
					EndIf

					AddElement(stHit())
					stHit()\iKey	= iDist * 1000 + iKeyLen
					stHit()\sName	= sKey
					stHit()\iText	= PeekI(@AutoCompleteList())		; the element's string stays put while the list lives
				EndIf

			EndIf

		Next

		; A-Z first, then by score: the list sort keeps the A-Z order within the same score
		SortStructuredList(stHit(), #PB_Sort_Ascending, OffsetOf(ZC_FuzzyHit\sName), #PB_String)
		SortStructuredList(stHit(), #PB_Sort_Ascending, OffsetOf(ZC_FuzzyHit\iKey), #PB_Integer)

		ForEach stHit()

			If iCount >= #ZC_Fuzzy_MaxHits
				Break
			EndIf

			AddElement(*AutoCompleteDisplay())
			*AutoCompleteDisplay() = stHit()\iText
			iCount + 1
		Next

	EndIf

	FreeList(stHit())
	FreeMap(bSeen())
	ProcedureReturn iCount
EndProcedure
