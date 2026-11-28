; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-ModTpl] New file - added by Zeb & Claude, 2026-11-11
;  Last updated : 26/11/2026 16:26 UK   ([ZC-OwnBuf] the XIncludeFile / UseModule lines go in from their own buffer);  26/11/2026 14:20 UK   ([ZC-Lang5] its texts in the IDE's language);  25/11/2026 09:14 UK   ([ZC-DlgLang] the window's texts in the IDE's language);  11/11/2026 UK   (v6: timing log, skip list, live progress, Cancel stops the scan; v5: newest copy of each module only; v4: tree colours, auto XIncludeFile / UseModule; v3: start-up fills from a cache, the real scan follows 3 s later; v2: scan + Preview in threads, identical copies once)
;
;  Your module files in the Templates panel: one folder per module holding XIncludeFile,
;  UseModule and every public procedure. Built straight into the panel's list when the IDE
;  starts and when the options window's OK is clicked - never written to Templates.prefs, so
;  it works with the IDE open and your own templates are never touched.
;  Grown from Zeb's "Pure Modules To Templates" (2017); the engine is Module_ZCModuleTemplates.pbi,
;  shared with the standalone ZCModuleTemplates.pb.
;
;  Hooks elsewhere (all marked [ZC-ModTpl]):
;      ZC_Features.pb                  - #ZC_ModTemplates (stage 5)
;      Common.pb                       - #GADGET_Preferences_ZCModTplOpts, XIncludeFile ZC_ModuleTemplatesOpts.pbi
;      ZC_ModuleTemplatesOpts.pbi      - the engine include, Structure ZC_ModTplOpts, Global stZCModTpl, Declares
;      Preferences.pb                  - [ModuleTemplates] read / write, the button, hidden when switched off
;      dialogs/Preferences.xml         - the "Module templates..." button (Editor page)
;      Language.pb                     - "ZCModTplOpts"
;      Templates.pb                    - Template\bZCModule, skipped by Template_Save(), ZC_ModTpl_Refresh() after loading
;      PureBasic.pb                    - XIncludeFile of this file, after Templates.pb
; --------------------------------------------------------------------------------------------

; [ZC-ModTpl] the options window's gadgets
Structure ZC_ModTplWin
	iWin.i
	iChkEnabled.i
	iStrFolders.i
	iBtnFolders.i
	iStrRoot.i
	iOptDeclare.i
	iOptPattern.i
	iStrPattern.i
	iChkRecursive.i
	iChkParamNames.i
	iChkNewestOnly.i		; [ZC-ModTpl] v5
	iStrSkip.i				; [ZC-ModTpl] v6
	iTreePreview.i
	iTxtStatus.i
	iChkAddInclude.i		; [ZC-ModTpl] v4
	iChkAddUse.i
	iChkColours.i
	iCnvFolder.i
	iCnvProc.i
	iBtnFolderColour.i
	iBtnProcColour.i
	iFolderColour.i			; the colours picked so far (kept only on OK)
	iProcColour.i
EndStructure

; [ZC-ModTpl] a module folder's name without its "  (count)" and file part, so its open/closed
; state is kept when the number of procedures changes
Procedure.s sZC_ModTplKey(sName.s)
	Protected iPos.i = FindString(sName, "  (")

	If iPos
		ProcedureReturn Left(sName, iPos - 1)
	EndIf
	ProcedureReturn sName
EndProcedure

; [ZC-ModTpl] v2 - the scan runs in a thread (the IDE is built with /THREAD), so a big folder never
; holds up the IDE: the thread fills gllZCModTplResult() and posts #ZC_Event_ModTplDone, then
; ZC_ModTpl_Apply() puts the result into the Templates list on the main thread
#ZC_Event_ModTplDone = #PB_Event_FirstCustomValue + 273		; [ZC-ModTpl] v2 (+ 272 is [ZC-FlowTron])

Global giZCModTplThread.i										; [ZC-ModTpl] v2 - the scan thread, 0 = none
Global gbZCModTplAgain.b										; settings changed while it ran: scan again after
Global gbZCModTplBound.b										; BindEvent() done
Global giZCModTplFound.i										; the thread's module count
Global gstZCModTplScan.ZCModTpl::SETTINGS						; the thread's copy of the settings
Global NewList gllZCModTplResult.ZCModTpl::TEMPLATEITEM()		; the thread's result (main thread reads it only after the event)

; [ZC-ModTpl] take our entries out of the Templates list and, with llNew() not empty, put the new
; ones in after your own templates; then refill the panel if it is open
Procedure ZC_ModTpl_Merge(List llNew.ZCModTpl::TEMPLATEITEM())
	Protected bTree.b, bHadOld.b, bSkip.b, sRoot.s
	NewMap mExpanded.b()
	
	bTree = Bool(IsGadget(#GADGET_Template_Tree))
	If bTree
		Template_SaveState()										; the panel's open folders and selection -> the list
	EndIf
	
	sRoot = LCase(Trim(stZCModTpl\stSettings\sRootName))
	If sRoot = ""
		sRoot = LCase(ZCModTpl::#DefaultRootName)
	EndIf
	
	; 1. the old module entries, remembering which of their folders were open
	ForEach Template()
		
		If Template()\bZCModule
			bHadOld = #True
			
			If Template()\IsDirectory And Template()\IsExpanded
				mExpanded(sZC_ModTplKey(Template()\Name$)) = #True
			EndIf
			DeleteElement(Template())
			
		EndIf
		
	Next
	
	If ListSize(llNew()) > 0
		
		; 2. a saved folder of the same name (from the standalone tool) or the 2017 tool's "Modules ---":
		;    taken out too, so it isn't shown twice (and Template_Save() then drops it from the file)
		ForEach Template()
			
			If Template()\Sublevel = 0
				bSkip = Bool(Template()\IsDirectory And (LCase(Template()\Name$) = sRoot Or Template()\Name$ = ZCModTpl::#LegacyRootName))
			EndIf
			
			If bSkip
				DeleteElement(Template())
			EndIf
			
		Next
		
		; 3. the new entries, after your own templates
		LastElement(Template())
		ForEach llNew()
			AddElement(Template())
			Template()\Name$		= llNew()\sName
			Template()\IsDirectory	= llNew()\bIsDirectory
			Template()\Sublevel		= llNew()\iSublevel
			Template()\Comment$		= llNew()\sComment
			Template()\Code$		= Template_Escape(llNew()\sCode)	; the panel keeps Code$ escaped, as in the file
			Template()\bZCModule	= #True
			Template()\iZCKind		= llNew()\iKind					; [ZC-ModTpl] v4
			Template()\sZCModule	= llNew()\sModule
			Template()\sZCFile		= llNew()\sFile
			
			If llNew()\bIsDirectory
				
				If bHadOld
					Template()\IsExpanded = Bool(FindMapElement(mExpanded(), sZC_ModTplKey(llNew()\sName)))
				Else
					Template()\IsExpanded = llNew()\bIsExpanded		; first time: the root folder open
				EndIf
				
			EndIf
			
		Next
		
	EndIf
	
	If bTree
		Template_FillTree()
	EndIf
	
	FreeMap(mExpanded())
EndProcedure

; [ZC-ModTpl] v3 - the last scan is kept in a small file beside Templates.prefs, so at start-up the panel
; fills from it at once; the real scan then runs a few seconds after the IDE is up and only refills the
; panel when something has changed
#ZC_ModTplCacheHead$	= "ZCMODTPLCACHE:2"						; [ZC-ModTpl] v3 - first line of the cache file
#ZC_ModTplStartDelay	= 3000										; ms the start-up scan waits, so the IDE loads first

Global giZCModTplDelay.i										; [ZC-ModTpl] v3 - ms the next scan thread waits first
Global gbZCModTplStarted.b										; the start-up refresh has been done
Global NewList gllZCModTplShown.ZCModTpl::TEMPLATEITEM()		; what the panel shows now (cache or last scan)

; [ZC-ModTpl] v6 - the timing log, beside Templates.prefs
Procedure.s sZC_ModTplLogFile()
	CompilerIf #ZC_DebugBuild									; [ZC-Versions] the log is a debug-build aid: a release build writes none
		ProcedureReturn GetPathPart(TemplatesFile$) + "ZC_ModuleTemplates.log"
	CompilerElse
		ProcedureReturn ""
	CompilerEndIf
EndProcedure

Procedure.s sZC_ModTplCacheFile()
	ProcedureReturn GetPathPart(TemplatesFile$) + "ZC_ModuleTemplates.cache"
EndProcedure

; [ZC-ModTpl] v3 - the settings in one line: a cache made with other settings is not used
Procedure.s sZC_ModTplSignature(*stSet.ZCModTpl::SETTINGS)
	ProcedureReturn *stSet\sFolders + "|" + *stSet\sPattern + "|" + Str(*stSet\iDetect) + "|" + Str(*stSet\bRecursive) + "|" + Str(*stSet\bParamNamesOnly) + "|" + *stSet\sRootName + "|" + Str(*stSet\bNewestOnly) + "|" + *stSet\sSkipFolders	; [ZC-ModTpl] v5 - + newest only, v6 - + skip list
EndProcedure

; [ZC-ModTpl] v3 - one entry per line, fields split by tabs (the engine never leaves a tab in them)
Procedure ZC_ModTplSaveCache(List llItems.ZCModTpl::TEMPLATEITEM())
	Protected iFile.i = CreateFile(#PB_Any, sZC_ModTplCacheFile())
	
	If iFile
		WriteStringN(iFile, #ZC_ModTplCacheHead$,							#PB_UTF8)
		WriteStringN(iFile, sZC_ModTplSignature(@stZCModTpl\stSettings),	#PB_UTF8)
		
		ForEach llItems()
			WriteStringN(iFile, Str(llItems()\bIsDirectory) + #TAB$ + Str(llItems()\bIsExpanded) + #TAB$ + Str(llItems()\iSublevel) + #TAB$ +
							llItems()\sName + #TAB$ + llItems()\sComment + #TAB$ + llItems()\sCode + #TAB$ + Str(llItems()\iKind) + #TAB$ + llItems()\sModule + #TAB$ + llItems()\sFile, #PB_UTF8)	; [ZC-ModTpl] v4 - + kind, module, file
		Next
		CloseFile(iFile)
	EndIf
EndProcedure

; [ZC-ModTpl] v3 - returns the number of entries read (0 = no cache, or made with other settings)
Procedure.i iZC_ModTplLoadCache(List llItems.ZCModTpl::TEMPLATEITEM())
	Protected iFile.i, sLine.s
	
	ClearList(llItems())
	iFile = ReadFile(#PB_Any, sZC_ModTplCacheFile(), #PB_File_SharedRead)
	If iFile
		
		If ReadString(iFile, #PB_UTF8) = #ZC_ModTplCacheHead$ And ReadString(iFile, #PB_UTF8) = sZC_ModTplSignature(@stZCModTpl\stSettings)
			
			While Not Eof(iFile)
				sLine = ReadString(iFile, #PB_UTF8)
				
				If CountString(sLine, #TAB$) = 8									; [ZC-ModTpl] v4 - 9 fields (was 6)
					AddElement(llItems())
					llItems()\bIsDirectory	= Val(StringField(sLine, 1, #TAB$))
					llItems()\bIsExpanded	= Val(StringField(sLine, 2, #TAB$))
					llItems()\iSublevel		= Val(StringField(sLine, 3, #TAB$))
					llItems()\sName			= StringField(sLine, 4, #TAB$)
					llItems()\sComment		= StringField(sLine, 5, #TAB$)
					llItems()\sCode			= StringField(sLine, 6, #TAB$)
					llItems()\iKind			= Val(StringField(sLine, 7, #TAB$))
					llItems()\sModule		= StringField(sLine, 8, #TAB$)
					llItems()\sFile			= StringField(sLine, 9, #TAB$)
				EndIf
				
			Wend
			
		EndIf
		CloseFile(iFile)
		
	EndIf
	
	ProcedureReturn ListSize(llItems())
EndProcedure

; [ZC-ModTpl] v3 - #True when two results are the same (open/closed folders not counted)
Procedure.b bZC_ModTplSame(List llA.ZCModTpl::TEMPLATEITEM(), List llB.ZCModTpl::TEMPLATEITEM())
	
	If ListSize(llA()) <> ListSize(llB())
		ProcedureReturn #False
	EndIf
	
	ResetList(llB())
	ForEach llA()
		NextElement(llB())
		
		If llA()\sName <> llB()\sName Or llA()\sCode <> llB()\sCode Or llA()\sComment <> llB()\sComment Or llA()\iSublevel <> llB()\iSublevel Or llA()\bIsDirectory <> llB()\bIsDirectory
			ProcedureReturn #False
		EndIf
		
	Next
	
	ProcedureReturn #True
EndProcedure

; [ZC-ModTpl] v2 - runs in its own thread: scan, then tell the main thread
Procedure ZC_ModTpl_ScanThread(iUnused.i)
	
	If giZCModTplDelay > 0
		Delay(giZCModTplDelay)											; [ZC-ModTpl] v3 - start-up: let the IDE finish loading first
	EndIf
	
	ClearList(gllZCModTplResult())
	giZCModTplFound = ZCModTpl::iBuildTemplates(@gstZCModTplScan, gllZCModTplResult())
	PostEvent(#ZC_Event_ModTplDone)
EndProcedure

Procedure ZC_ModTpl_StartScan(iDelay.i = 0)
	CopyStructure(@stZCModTpl\stSettings, @gstZCModTplScan, ZCModTpl::SETTINGS)	; the thread works on its own copy
	gstZCModTplScan\sLogFile	= sZC_ModTplLogFile()							; [ZC-ModTpl] v6
	gstZCModTplScan\bCancel		= #False
	If iDelay > 0
		gstZCModTplScan\sLogTag = "start-up"
	Else
		gstZCModTplScan\sLogTag = "rescan"
	EndIf
	gbZCModTplAgain		= #False
	giZCModTplDelay		= iDelay
	giZCModTplThread	= CreateThread(@ZC_ModTpl_ScanThread(), 0)
	
	If giZCModTplThread = 0
		giZCModTplDelay = 0
		ZC_ModTpl_ScanThread(0)										; no thread: do it here (the event still arrives)
	EndIf
EndProcedure

; [ZC-ModTpl] v2 - the scan thread has finished (bound to #ZC_Event_ModTplDone, main thread)
Procedure ZC_ModTpl_Apply()
	
	If giZCModTplThread
		WaitThread(giZCModTplThread)								; it has posted its event: this returns at once
		giZCModTplThread = 0
	EndIf
	
	If gbZCModTplAgain												; the options changed while it ran: this result is old
		ZC_ModTpl_StartScan()
	ElseIf stZCModTpl\bEnabled And giZCModTplFound > 0
		
		; [ZC-ModTpl] v3 - the panel is only refilled (and the cache saved) when something changed
		If bZC_ModTplSame(gllZCModTplResult(), gllZCModTplShown()) = #False
			ZC_ModTpl_Merge(gllZCModTplResult())
			CopyList(gllZCModTplResult(), gllZCModTplShown())
			ZC_ModTplSaveCache(gllZCModTplResult())
		EndIf

	ElseIf stZCModTpl\bEnabled And ListSize(gllZCModTplShown()) > 0

		; [ZC-ModTpl] v3 - the scan found nothing now (folder gone, files moved): take the cached ones out too
		ZC_ModTpl_Merge(gllZCModTplResult())						; (empty)
		ClearList(gllZCModTplShown())
		DeleteFile(sZC_ModTplCacheFile())

	EndIf
	
	ClearList(gllZCModTplResult())
EndProcedure

; [ZC-ModTpl] (re)build the module entries - called by Templates.pb after loading, and on the options window's OK
Procedure ZC_ModTpl_Refresh()
	NewList llNone.ZCModTpl::TEMPLATEITEM()
	
	If gbZCModTplBound = #False
		BindEvent(#ZC_Event_ModTplDone, @ZC_ModTpl_Apply())
		gbZCModTplBound = #True
	EndIf
	
	If stZCModTpl\bEnabled = #False
		ZC_ModTpl_Merge(llNone())									; switched off: just take them out
		ClearList(gllZCModTplShown())
	ElseIf giZCModTplThread
		gbZCModTplAgain = #True										; one is running: scan again when it ends
	ElseIf gbZCModTplStarted = #False
		
		; [ZC-ModTpl] v3 - start-up: the last scan from the cache at once, the real scan a little later
		If iZC_ModTplLoadCache(gllZCModTplShown()) > 0
			ZC_ModTpl_Merge(gllZCModTplShown())
		EndIf
		ZC_ModTpl_StartScan(#ZC_ModTplStartDelay)
		
	Else
		ZC_ModTpl_StartScan()
	EndIf
	
	gbZCModTplStarted = #True
	FreeList(llNone())
EndProcedure

;-- [ZC-ModTpl] v4 - tree colours

; called by Template_FillTree() for each row it adds (Template() is that row's entry)
Procedure ZC_ModTpl_ItemColour(iRow.i)

	If stZCModTpl\bColours = #False
		ProcedureReturn
	EndIf

	If Template()\IsDirectory
		SetGadgetItemColor(#GADGET_Template_Tree, iRow, #PB_Gadget_FrontColor, stZCModTpl\iFolderColour)
	ElseIf Template()\bZCModule And Template()\iZCKind = ZCModTpl::#Kind_Procedure
		SetGadgetItemColor(#GADGET_Template_Tree, iRow, #PB_Gadget_FrontColor, stZCModTpl\iProcColour)
	EndIf
EndProcedure

;-- [ZC-ModTpl] v4 - auto include

; a file name made safe to search for in a regular expression
Procedure.s sZC_ModTplRegexSafe(sText.s)
	Protected iPos.i, sChar.s, sResult.s

	For iPos = 1 To Len(sText)
		sChar = Mid(sText, iPos, 1)

		If FindString("\.^$|?*+()[]{}", sChar)
			sResult + "\"
		EndIf
		sResult + sChar
	Next

	ProcedureReturn sResult
EndProcedure

; #True when the pattern is found in the text (multi-line, any case)
Procedure.b bZC_ModTplHas(sText.s, sPattern.s)
	Protected iRegex.i, bFound.b

	iRegex = CreateRegularExpression(#PB_Any, sPattern, #PB_RegularExpression_NoCase | #PB_RegularExpression_MultiLine)
	If iRegex
		bFound = Bool(MatchRegularExpression(iRegex, sText))
		FreeRegularExpression(iRegex)
	EndIf

	ProcedureReturn bFound
EndProcedure

; called by Template_Insert() after it has inserted the selected entry (Template() is that entry):
; a module procedure gets its XIncludeFile / UseModule added near the top of the source if missing
Procedure ZC_ModTpl_EnsureIncludes()
	Protected *Text, iLength.i, iLine.i, iLineCount.i, iPos.i, iGadget.i
	Protected sText.s, sLine.s, sTrim.s, sName.s, sFile.s, sAdd.s, sNL.s

	If Template()\bZCModule = #False Or Template()\iZCKind <> ZCModTpl::#Kind_Procedure
		ProcedureReturn
	EndIf
	If (stZCModTpl\bAddInclude = #False And stZCModTpl\bAddUse = #False) Or *ActiveSource = 0 Or *ActiveSource = *ProjectInfo
		ProcedureReturn
	EndIf

	sName	= Template()\sZCModule
	sFile	= Template()\sZCFile
	iGadget	= *ActiveSource\EditorGadget

	; -- the source as it is now
	iLength	= ScintillaSendMessage(iGadget, #SCI_GETLENGTH, 0, 0)
	*Text	= AllocateMemory(iLength + 1)
	If *Text = 0
		ProcedureReturn
	EndIf
	ScintillaSendMessage(iGadget, #SCI_GETTEXT, iLength + 1, *Text)

	If *ActiveSource\Parser\Encoding = 0
		sText = PeekS(*Text, iLength, #PB_Ascii)
	Else
		sText = PeekS(*Text, iLength, #PB_UTF8 | #PB_ByteLength)
	EndIf
	FreeMemory(*Text)

	; -- the module is declared in this very source: nothing to add
	If bZC_ModTplHas(sText, "^[ \t]*DeclareModule[ \t]+" + sName + "\b")
		ProcedureReturn
	EndIf

	; -- what is missing ("IncludeFile" also matches XIncludeFile; a statement may follow a ":")
	Select ScintillaSendMessage(iGadget, #SCI_GETEOLMODE, 0, 0)
		Case #SC_EOL_CR	: sNL = #CR$
		Case #SC_EOL_LF	: sNL = #LF$
		Default			: sNL = #CRLF$
	EndSelect

	If stZCModTpl\bAddInclude And bZC_ModTplHas(sText, "(^|:)[ \t]*X?IncludeFile[ \t]+[^;\r\n]*" + sZC_ModTplRegexSafe(GetFilePart(sFile))) = #False
		sAdd + "XIncludeFile " + #DQUOTE$ + sFile + #DQUOTE$ + sNL
	EndIf

	If stZCModTpl\bAddUse And bZC_ModTplHas(sText, "(^|:)[ \t]*UseModule[ \t]+" + sName + "\b") = #False
		sAdd + "UseModule " + sName + sNL
	EndIf

	If sAdd = ""
		ProcedureReturn
	EndIf

	; -- where: after the opening comments / blank lines, EnableExplicit and any includes already there
	iLineCount = ScintillaSendMessage(iGadget, #SCI_GETLINECOUNT, 0, 0)
	iLine = 0
	While iLine < iLineCount
		sLine	= StringField(sText, iLine + 1, #LF$)
		sTrim	= LCase(Trim(Trim(RemoveString(sLine, #CR$)), #TAB$))

		If sTrim = "" Or Left(sTrim, 1) = ";" Or Left(sTrim, 14) = "enableexplicit" Or Left(sTrim, 12) = "xincludefile" Or Left(sTrim, 11) = "includefile" Or Left(sTrim, 10) = "usemodule "
			iLine + 1
		Else
			Break
		EndIf

	Wend

	If iLine < iLineCount
		iPos = ScintillaSendMessage(iGadget, #SCI_POSITIONFROMLINE, iLine, 0)
	Else
		iPos = iLength													; the source is only comments: add at the end
		If iLength > 0
			sAdd = sNL + sAdd
		EndIf
	EndIf

	; the editor is ASCII or UTF-8 depending on the file's encoding setting
	ZC_SendEditorText(iGadget, #SCI_INSERTTEXT, iPos, sAdd, *ActiveSource\Parser\Encoding)	; [ZC-OwnBuf] changed - was ToAscii() / ToUTF8(), whose shared buffer can turn the new lines into junk
EndProcedure

;-- Options window

; [ZC-ModTpl] v4 - a small square of the colour beside its button
Procedure ZC_ModTplSwatch(iCanvas.i, iColour.i)

	If StartDrawing(CanvasOutput(iCanvas))
		Box(0, 0, OutputWidth(), OutputHeight(), RGB(90, 90, 90))
		Box(1, 1, OutputWidth() - 2, OutputHeight() - 2, iColour)
		StopDrawing()
	EndIf
EndProcedure

Procedure ZC_ModTplToWindow(*stW.ZC_ModTplWin, *stOpt.ZC_ModTplOpts)
	SetGadgetState(*stW\iChkEnabled,	*stOpt\bEnabled)
	SetGadgetText(*stW\iStrFolders,		*stOpt\stSettings\sFolders)
	SetGadgetText(*stW\iStrRoot,		*stOpt\stSettings\sRootName)
	SetGadgetText(*stW\iStrSkip,		*stOpt\stSettings\sSkipFolders)		; [ZC-ModTpl] v6
	SetGadgetText(*stW\iStrPattern,		*stOpt\stSettings\sPattern)
	SetGadgetState(*stW\iChkRecursive,	*stOpt\stSettings\bRecursive)
	SetGadgetState(*stW\iChkParamNames,	*stOpt\stSettings\bParamNamesOnly)
	SetGadgetState(*stW\iChkNewestOnly,	*stOpt\stSettings\bNewestOnly)		; [ZC-ModTpl] v5

	If *stOpt\stSettings\iDetect = ZCModTpl::#Detect_FilePattern
		SetGadgetState(*stW\iOptPattern, #True)
	Else
		SetGadgetState(*stW\iOptDeclare, #True)
	EndIf
	DisableGadget(*stW\iStrPattern, Bool(GetGadgetState(*stW\iOptPattern) = 0))

	; [ZC-ModTpl] v4
	SetGadgetState(*stW\iChkAddInclude,	*stOpt\bAddInclude)
	SetGadgetState(*stW\iChkAddUse,		*stOpt\bAddUse)
	SetGadgetState(*stW\iChkColours,	*stOpt\bColours)
	*stW\iFolderColour	= *stOpt\iFolderColour
	*stW\iProcColour	= *stOpt\iProcColour
	ZC_ModTplSwatch(*stW\iCnvFolder,	*stW\iFolderColour)
	ZC_ModTplSwatch(*stW\iCnvProc,		*stW\iProcColour)
EndProcedure

Procedure ZC_ModTplFromWindow(*stW.ZC_ModTplWin, *stOpt.ZC_ModTplOpts)
	*stOpt\bAddInclude					= Bool(GetGadgetState(*stW\iChkAddInclude))		; [ZC-ModTpl] v4
	*stOpt\bAddUse						= Bool(GetGadgetState(*stW\iChkAddUse))
	*stOpt\bColours						= Bool(GetGadgetState(*stW\iChkColours))
	*stOpt\iFolderColour				= *stW\iFolderColour
	*stOpt\iProcColour					= *stW\iProcColour
	*stOpt\bEnabled						= Bool(GetGadgetState(*stW\iChkEnabled))
	*stOpt\stSettings\sFolders			= Trim(GetGadgetText(*stW\iStrFolders))
	*stOpt\stSettings\sRootName			= Trim(GetGadgetText(*stW\iStrRoot))
	*stOpt\stSettings\sSkipFolders		= Trim(GetGadgetText(*stW\iStrSkip))		; [ZC-ModTpl] v6
	*stOpt\stSettings\sPattern			= Trim(GetGadgetText(*stW\iStrPattern))
	*stOpt\stSettings\bRecursive		= Bool(GetGadgetState(*stW\iChkRecursive))
	*stOpt\stSettings\bParamNamesOnly	= Bool(GetGadgetState(*stW\iChkParamNames))
	*stOpt\stSettings\bNewestOnly		= Bool(GetGadgetState(*stW\iChkNewestOnly))		; [ZC-ModTpl] v5

	If *stOpt\stSettings\sRootName = ""
		*stOpt\stSettings\sRootName = ZCModTpl::#DefaultRootName
	EndIf

	If GetGadgetState(*stW\iOptPattern)
		*stOpt\stSettings\iDetect = ZCModTpl::#Detect_FilePattern
	Else
		*stOpt\stSettings\iDetect = ZCModTpl::#Detect_DeclareModule
	EndIf
EndProcedure

; [ZC-ModTpl] v2 - the Preview scan runs in a thread too, so the window stays alive on a big folder
Global giZCModTplPrevThread.i, giZCModTplPrevFound.i, giZCModTplPrevProcs.i, giZCModTplPrevDups.i, gsZCModTplPrevError.s
Global gstZCModTplPrevSet.ZCModTpl::SETTINGS
Global NewList gllZCModTplPreview.ZCModTpl::TEMPLATEITEM()

Procedure ZC_ModTpl_PreviewThread(iUnused.i)
	ClearList(gllZCModTplPreview())
	giZCModTplPrevFound	= ZCModTpl::iBuildTemplates(@gstZCModTplPrevSet, gllZCModTplPreview())
	giZCModTplPrevProcs	= ZCModTpl::iProcedureCount()					; the engine's counts are per thread: read them here
	giZCModTplPrevDups	= ZCModTpl::iDuplicateCount()
	gsZCModTplPrevError	= ZCModTpl::sLastError()
EndProcedure

; [ZC-ModTpl] start a preview scan with the window's (not yet saved) settings
Procedure ZC_ModTplPreviewStart(*stW.ZC_ModTplWin, iBtnPreview.i)
	Protected stOpt.ZC_ModTplOpts
	
	If giZCModTplPrevThread
		ProcedureReturn												; one is already running
	EndIf
	
	ZC_ModTplFromWindow(*stW, @stOpt)
	CopyStructure(@stOpt\stSettings, @gstZCModTplPrevSet, ZCModTpl::SETTINGS)
	gstZCModTplPrevSet\sLogFile	= sZC_ModTplLogFile()							; [ZC-ModTpl] v6
	gstZCModTplPrevSet\sLogTag	= "preview"
	gstZCModTplPrevSet\bCancel	= #False
	ClearGadgetItems(*stW\iTreePreview)
	SetGadgetText(*stW\iTxtStatus, sZC_Tr("Scanning..."))	; [ZC-Lang5] in the IDE's language
	DisableGadget(iBtnPreview, #True)
	
	giZCModTplPrevThread = CreateThread(@ZC_ModTpl_PreviewThread(), 0)
	If giZCModTplPrevThread = 0
		ZC_ModTpl_PreviewThread(0)									; no thread: do it here
		giZCModTplPrevThread = -1									; finished - ZC_ModTplPreviewDone() shows it
	EndIf
EndProcedure

; [ZC-ModTpl] the preview thread has finished: show its result
Procedure ZC_ModTplPreviewDone(*stW.ZC_ModTplWin, iBtnPreview.i)
	Protected sStatus.s
	
	giZCModTplPrevThread = 0
	DisableGadget(iBtnPreview, #False)
	
	ForEach gllZCModTplPreview()
		AddGadgetItem(*stW\iTreePreview, -1, gllZCModTplPreview()\sName, 0, gllZCModTplPreview()\iSublevel)
	Next
	If CountGadgetItems(*stW\iTreePreview) > 0
		SetGadgetItemState(*stW\iTreePreview, 0, #PB_Tree_Expanded)
	EndIf
	
	If giZCModTplPrevFound > 0
		sStatus = sZC_TrF("%1 module(s), %2 procedure(s)", Str(giZCModTplPrevFound), Str(giZCModTplPrevProcs))	; [ZC-Lang5] in the IDE's language
		If giZCModTplPrevDups > 0
			sStatus + ", " + sZC_TrF("%1 other copies left out", Str(giZCModTplPrevDups))	; [ZC-Lang5] in the IDE's language
		EndIf
		SetGadgetText(*stW\iTxtStatus, sStatus + ". " + sZC_Tr("Click an entry to see the code it inserts."))	; [ZC-Lang5] in the IDE's language
	Else
		SetGadgetText(*stW\iTxtStatus, ReplaceString(gsZCModTplPrevError, #LF$, "  "))
	EndIf
EndProcedure

Procedure ZC_ModTplAddFolder(*stW.ZC_ModTplWin)
	Protected sPath.s, sCurrent.s = Trim(GetGadgetText(*stW\iStrFolders))

	sPath = PathRequester(sZC_Tr("Add a modules folder"), Trim(StringField(sCurrent, 1, ";")))	; [ZC-Lang5] in the IDE's language
	If sPath <> ""

		If sCurrent = ""
			SetGadgetText(*stW\iStrFolders, sPath)
		ElseIf FindString(";" + LCase(sCurrent) + ";", ";" + LCase(sPath) + ";") = 0
			SetGadgetText(*stW\iStrFolders, sCurrent + ";" + sPath)
		EndIf

	EndIf
EndProcedure

; [ZC-ModTpl] Preferences > Editor > "Module templates..."
Procedure ZC_ModTplOptions(iParentWin.i)
	Protected iXml.i, iDlg.i, iEvent.i, iRow.i, iX.i, iY.i, bDone.b, bOk.b, iColour.i
	Protected iBtnPreview.i, iBtnOk.i, iBtnCancel.i, stW.ZC_ModTplWin

	iXml = iZC_DlgLang_CatchXML(#PB_Any, ?ZCModTplXmlStart, ?ZCModTplXmlEnd - ?ZCModTplXmlStart)	; [ZC-DlgLang] was CatchXML(): the texts in the IDE's language

	If iXml = 0
		ProcedureReturn
	ElseIf XMLStatus(iXml) <> #PB_XML_Success
		MessageRequester("Module templates", "ZC_ModuleTemplates.xml error: " + XMLError(iXml), #PB_MessageRequester_Error)
		FreeXML(iXml)
		ProcedureReturn
	EndIf

	iDlg = CreateDialog(#PB_Any)

	If iDlg = 0 Or OpenXMLDialog(iDlg, iXml, "modtplopts", #PB_Ignore, #PB_Ignore, #PB_Ignore, #PB_Ignore, WindowID(iParentWin)) = 0

		If iDlg
			MessageRequester("Module templates", "Dialog error: " + DialogError(iDlg), #PB_MessageRequester_Error)
			FreeDialog(iDlg)
		EndIf
		FreeXML(iXml)
		ProcedureReturn

	EndIf

	stW\iWin			= DialogWindow(iDlg)
	SetWindowTitle(stW\iWin, sZC_Tr("Module templates") + "  v" + #ZC_Ver_ModTpl$ + #ZC_BuildKind$)	; [ZC-ModTpl] v7 [ZC-Versions] - which version is running	; [ZC-Lang5] in the IDE's language
	stW\iChkEnabled		= DialogGadget(iDlg, "ChkEnabled")
	stW\iStrFolders		= DialogGadget(iDlg, "StrFolders")
	stW\iBtnFolders		= DialogGadget(iDlg, "BtnFolders")
	stW\iStrRoot		= DialogGadget(iDlg, "StrRoot")
	stW\iStrSkip		= DialogGadget(iDlg, "StrSkip")		; [ZC-ModTpl] v6
	stW\iOptDeclare		= DialogGadget(iDlg, "OptDeclare")
	stW\iOptPattern		= DialogGadget(iDlg, "OptPattern")
	stW\iStrPattern		= DialogGadget(iDlg, "StrPattern")
	stW\iChkRecursive	= DialogGadget(iDlg, "ChkRecursive")
	stW\iChkParamNames	= DialogGadget(iDlg, "ChkParamNames")
	stW\iChkNewestOnly	= DialogGadget(iDlg, "ChkNewestOnly")		; [ZC-ModTpl] v5
	stW\iTreePreview	= DialogGadget(iDlg, "TreePreview")
	stW\iTxtStatus		= DialogGadget(iDlg, "TxtStatus")
	stW\iChkAddInclude	= DialogGadget(iDlg, "ChkAddInclude")		; [ZC-ModTpl] v4
	stW\iChkAddUse		= DialogGadget(iDlg, "ChkAddUse")
	stW\iChkColours		= DialogGadget(iDlg, "ChkColours")
	stW\iCnvFolder		= DialogGadget(iDlg, "CnvFolder")
	stW\iCnvProc		= DialogGadget(iDlg, "CnvProc")
	stW\iBtnFolderColour	= DialogGadget(iDlg, "BtnFolderColour")
	stW\iBtnProcColour	= DialogGadget(iDlg, "BtnProcColour")
	iBtnPreview			= DialogGadget(iDlg, "BtnPreview")
	iBtnOk				= DialogGadget(iDlg, "BtnOk")
	iBtnCancel			= DialogGadget(iDlg, "BtnCancel")

	GadgetToolTip(stW\iStrFolders,	sZC_Tr("Several folders allowed, separated by ;"))	; [ZC-Lang5] in the IDE's language
	GadgetToolTip(stW\iStrRoot,		sZC_Tr("The top-level Templates folder these go in - keep it different from your own folders' names"))	; [ZC-Lang5] in the IDE's language

	ZC_ModTplToWindow(@stW, @stZCModTpl)

	; centred on the Preferences window
	iX = WindowX(iParentWin) + (WindowWidth(iParentWin)  - WindowWidth(stW\iWin))  / 2
	iY = WindowY(iParentWin) + (WindowHeight(iParentWin) - WindowHeight(stW\iWin)) / 2
	ResizeWindow(stW\iWin, iX, iY, #PB_Ignore, #PB_Ignore)
	HideWindow(stW\iWin, #False)

	AddKeyboardShortcut(stW\iWin, #PB_Shortcut_Escape, 1)
	SetActiveGadget(iBtnOk)
	DisableWindow(iParentWin, #True)

	Repeat

		iEvent = WaitWindowEvent(100)	; [ZC-ModTpl] v2 - wakes every 100 ms to see if the preview scan has finished

		If giZCModTplPrevThread And (giZCModTplPrevThread = -1 Or IsThread(giZCModTplPrevThread) = 0)
			ZC_ModTplPreviewDone(@stW, iBtnPreview)
		EndIf

		; [ZC-ModTpl] v6 - progress while the preview scans
		If giZCModTplPrevThread > 0
			SetGadgetText(stW\iTxtStatus, sZC_Tr("Scanning...") + "  " + sZC_TrF("%1 folders, %2 files found, %3 read", Str(gstZCModTplPrevSet\iFolders), Str(gstZCModTplPrevSet\iFiles), Str(gstZCModTplPrevSet\iParsed)))	; [ZC-Lang5] in the IDE's language
		EndIf

		If iEvent = 0
			Continue
		EndIf

		If EventWindow() <> stW\iWin
			DispatchEvent(iEvent)	; the rest of the IDE (debugger, timers, main window) carries on as normal
			Continue
		EndIf

		Select iEvent

			Case #PB_Event_CloseWindow
				bDone = #True

			Case #PB_Event_Menu

				If EventMenu() = 1	; Esc
					bDone = #True
				EndIf

			Case #PB_Event_Gadget

				Select EventGadget()

					Case iBtnOk
						bOk		= #True
						bDone	= #True

					Case iBtnCancel
						bDone = #True

					Case iBtnPreview
						ZC_ModTplPreviewStart(@stW, iBtnPreview)

					Case stW\iBtnFolderColour, stW\iBtnProcColour	; [ZC-ModTpl] v4 - pick a colour
						
						If EventGadget() = stW\iBtnFolderColour
							iColour = ColorRequester(stW\iFolderColour)
							If iColour <> -1
								stW\iFolderColour = iColour
								ZC_ModTplSwatch(stW\iCnvFolder, iColour)
							EndIf
						Else
							iColour = ColorRequester(stW\iProcColour)
							If iColour <> -1
								stW\iProcColour = iColour
								ZC_ModTplSwatch(stW\iCnvProc, iColour)
							EndIf
						EndIf
						
					Case stW\iBtnFolders
						ZC_ModTplAddFolder(@stW)

					Case stW\iOptDeclare, stW\iOptPattern
						DisableGadget(stW\iStrPattern, Bool(GetGadgetState(stW\iOptPattern) = 0))

					Case stW\iTreePreview

						If EventType() = #PB_EventType_Change And giZCModTplPrevThread = 0	; [ZC-ModTpl] v2 - not while a scan fills the list
							iRow = GetGadgetState(stW\iTreePreview)

							If iRow >= 0 And SelectElement(gllZCModTplPreview(), iRow)

								If gllZCModTplPreview()\bIsDirectory
									SetGadgetText(stW\iTxtStatus, gllZCModTplPreview()\sName)
								Else
									SetGadgetText(stW\iTxtStatus, sZC_Tr("Inserts:") + "  " + gllZCModTplPreview()\sCode)	; [ZC-Lang5] in the IDE's language
								EndIf

							EndIf

						EndIf

				EndSelect

		EndSelect

	Until bDone

	; [ZC-ModTpl] v6 - a preview still scanning is told to stop, so closing doesn't wait for it (was: let it finish)
	If giZCModTplPrevThread > 0
		gstZCModTplPrevSet\bCancel = #True
		WaitThread(giZCModTplPrevThread)
	EndIf
	giZCModTplPrevThread = 0
	ClearList(gllZCModTplPreview())

	If bOk
		ZC_ModTplFromWindow(@stW, @stZCModTpl)
		SavePreferences()		; kept even if the Preferences window is cancelled (as the header options do)
		ZC_ModTpl_Refresh()		; the Templates panel shows the change straight away
		
		If IsGadget(#GADGET_Template_Tree)	; [ZC-ModTpl] v4 - new colours show now, not only after the next scan
			Template_SaveState()
			Template_FillTree()
		EndIf
	EndIf

	DisableWindow(iParentWin, #False)
	FreeDialog(iDlg)
	FreeXML(iXml)
	SetActiveWindow(iParentWin)
EndProcedure

DataSection
	ZCModTplXmlStart:
	IncludeBinary #PB_Compiler_FilePath + "ZC_ModuleTemplates.xml"	; [ZC-ModTpl]
	ZCModTplXmlEnd:
EndDataSection
