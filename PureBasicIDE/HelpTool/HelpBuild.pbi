; ----------------------------------------------------------------------------
;---------- Build ---------
; ----------------------------------------------------------------------------
; Tools to build the help from the DocMaker sources (--init, --initzip) and to check the help sources.
; Included inside Module pbhelp (EnableExplicit is active).


; Folder path with "/" separators and a trailing "/".
Procedure.s sFolderPath(sPath.s)
	sPath = ReplaceString(sPath, "\", "/")
	
	If Right(sPath, 1) <> "/"
		sPath + "/"
	EndIf
	
	ProcedureReturn sPath
EndProcedure


; Converts the html contents page (reference.html) to the DocMaker format of the help (@Section, @Link, @<table...>).
Procedure.s sReferenceHtmlToDoc(sHtml.s)
	Protected iPosition, iNextLine, iIndex
	Protected sLine.s, sChar.s, sResult.s, sTag.s, sAttributes.s, sText.s, sLink.s
	
	sHtml = ReplaceString(sHtml, #CR$, "")
	sHtml = ReplaceString(sHtml, #TAB$, "")
	
	Repeat
		iPosition = iNextLine + 1
		iNextLine = FindString(sHtml, #LF$, iPosition)
		
		If iNextLine = 0
			Break
		EndIf
		
		sLine = Trim(Mid(sHtml, iPosition, iNextLine - iPosition))
		sChar = Mid(sLine, 1, 1)
		
		If sChar = "<"
			iIndex = 1
			
			Repeat
				iIndex + 1
				sChar = Mid(sLine, iIndex, 1)
			Until FindString(" >", sChar) Or sChar = ""
			
			sTag = LCase(Mid(sLine, 2, iIndex - 2))
			sAttributes = Mid(sLine, iIndex, FindString(sLine, ">") - iIndex)
			sText = StringBetween(sLine, ">", "<")
			
			Select sTag
				Case "table", "tr", "td", "/table", "/tr", "/td"
					sResult + "@<" + sTag + sAttributes + ">" + #LF$
				Case "b"
					sResult + "@Section " + sText + #LF$
				Case "a"
					
					If FindString(sLine, "href")
						
						If FindString(sLine, "/index")
							sLink = "lib_" + StringBetween(sLine, "/", "/")
						Else
							sLink = StringBetween(sLine, #DQUOTE$, ".")
						EndIf
						
						sResult + "@Link " + sLink + " " + #DQUOTE$ + sText + #DQUOTE$ + #LF$
					EndIf
					
			EndSelect
			
		EndIf
		
	ForEver
	
	ProcedureReturn ReplaceString(sResult, "<table", "<table style='all: unset;'")
EndProcedure


; Converts a source file of the documentation (DocMaker) to the format of the help (no @FormatIf / @LineBreak,
; one paragraph per line). Source and destination can be the same file. Returns #True if done.
Procedure DocFileConvert(sSource.s, sDestination.s)
	Protected iFile, iFormat, iPre, iIsText, iWasText, iOk, iPosition
	Protected sLine.s, sResult.s, sFirstChar.s, sChar.s, sTag.s
	
	iFile = ReadFile(#PB_Any, sSource)
	
	If iFile = 0
		ProcedureReturn #False
	EndIf
	
	iFormat = ReadStringFormat(iFile)
	
	If iFormat = #PB_Ascii
		iFormat = #PB_UTF8 ; sources without BOM: UTF-8
	EndIf
	
	iOk = 1
	
	Repeat
		sLine = ReadString(iFile, iFormat)
		sFirstChar = Left(sLine, 1)
		
		If iPre = 0 And LCase(Left(LTrim(sLine), 13)) = "@examplefile " ; often indented: kept on its own line (read up to the end of the line)
			sLine = LTrim(sLine)
			sFirstChar = "@"
		EndIf
		
		If Trim(sLine) = "@LineBreak"
			sFirstChar = " "
		EndIf
		
		If sFirstChar = "@"
			iPosition = 1
			sTag = ""
			sChar = ""
			
			Repeat
				iPosition + 1
				sTag + sChar
				sChar = Mid(sLine, iPosition, 1)
			Until (FindString(ParserDelimiters$, sChar) And sTag + sChar <> "</") Or sChar = ""
			
			sTag = LCase(sTag)
			
			Select sTag
				Case "code", "fixedfont", "function", "syntax"
					iPre = 1
				Case "endcode", "endfixedfont", "description"
					iPre = 0
				Case "formatif"
					sLine = "@HTML"
					iPre = 1
				Case "formatelse"
					iOk = 0
				Case "formatendif"
					sLine = "@EndHTML"
					iOk = 1
					iPre = 0
			EndSelect
			
		EndIf
		
		iWasText = iIsText
		iIsText = Bool(FindString("@;", sFirstChar) = 0)
		
		If iPre = 0
			sLine = Trim(sLine)
		EndIf
		
		If LCase(Trim(sLine)) = "@indent"
			sLine + #LF$
		EndIf
		
		If LCase(Trim(sLine)) = "@endindent"
			sLine = #LF$ + sLine
		EndIf
		
		If iPre Or iIsText = 0 Or iWasText = 0
			sLine = #LF$ + sLine
		Else
			sLine = " " + Trim(sLine)
		EndIf
		
		sLine = ReplaceString(sLine, "@LineBreak", #LF$)
		
		If iOk
			sResult + sLine
		EndIf
		
	Until Eof(iFile)
	
	CloseFile(iFile)
	sResult = ReplaceString(sResult, " " + #LF$, #LF$)
	
	If iOk = 0
		Debug "!!! @FormatEndIf missing: " + sSource
	EndIf
	
	ProcedureReturn FileWriteText(sDestination, sResult)
EndProcedure


; Builds the help folder from the sources of the documentation (--init). Returns the errors ("" if none).
Procedure.s sBuildHelpFolder(sSource.s, sDestination.s)
	Protected iIndex
	Protected sErrors.s, sPath.s, sFile.s, sText.s, sLanguageName.s
	NewList liFiles.s()
	
	sSource = sFolderPath(sSource)
	sDestination = sFolderPath(sDestination)
	
	If FileSize(sSource) <> -2
		ProcedureReturn "Help source not found: " + sSource + #LF$
	EndIf
	
	If DirectoryCreateTree(sDestination) = 0
		ProcedureReturn "Can't create: " + sDestination + #LF$
	EndIf
	
	For iIndex = 1 To CountString(#LanguageList$, ",") + 1
		sLanguageName = StringField(#LanguageList$, iIndex, ",")
		
		If FileSize(sSource + sLanguageName) <> -2
			Continue
		EndIf
		
		LanguageSet(sLanguageName)
		
		; --- files converted to the format of the help (no @FormatIf / @LineBreak), ascii.txt -> asciitable.txt
		DirectoryListFiles(liFiles(), sSource + sLanguageName, "txt")
		
		ForEach liFiles()
			sFile = liFiles()
			
			If LCase(sFile) = "reference/ascii.txt"
				sFile = GetPathPart(sFile) + "asciitable.txt"
			EndIf
			
			DirectoryCreateTree(GetPathPart(sDestination + sLanguageName + "/" + sFile))
			
			If DocFileConvert(sSource + sLanguageName + "/" + liFiles(), sDestination + sLanguageName + "/" + sFile) = #False
				sErrors + "Can't convert: " + sSource + sLanguageName + "/" + liFiles() + #LF$
			EndIf
			
		Next
		
		; --- reference.html converted to the format of the help, with the "User library" section
		sPath = sSource + sLanguageName + "/Reference/reference.html"
		
		If FileSize(sPath) > 0
			sText = "@Title " + Language(#TextGroup$, "Home") + #LF$ + sReferenceHtmlToDoc(FileReadText(sPath, #False))
			sText = InsertString(sText, "@Section User library" + #LF$ + "$userlib" + #LF$, FindString(sText, "@Section", FindString(sText, "lib_texture")))
			sText = ReplaceString(sText, "@Link ascii", "@Link asciitable")
			
			If FileWriteText(sDestination + sLanguageName + "/Reference/reference.txt", sText) = #False
				sErrors + "Can't write: " + sDestination + sLanguageName + "/Reference/reference.txt" + #LF$
			EndIf
			
		Else
			sErrors + "Not found: " + sPath + #LF$
		EndIf
		
		; --- images
		sPath = sSource + sLanguageName + "/Reference/Images"
		
		If FileSize(sPath) = -2 And CopyDirectory(sPath, sDestination + sLanguageName + "/Reference/Images", "", #PB_FileSystem_Recursive | #PB_FileSystem_Force) = 0
			sErrors + "Can't copy: " + sPath + #LF$
		EndIf
		
	Next
	
	If FileSize(sSource + "HelpPictures") = -2 And CopyDirectory(sSource + "HelpPictures", sDestination + "HelpPictures", "", #PB_FileSystem_Recursive | #PB_FileSystem_Force) = 0
		sErrors + "Can't copy: " + sSource + "HelpPictures" + #LF$
	EndIf
	
	If CopyFile(sSource + "OSSpecificFunctions.txt", sDestination + "OSSpecificFunctions.txt") = 0
		sErrors + "Can't copy: " + sSource + "OSSpecificFunctions.txt" + #LF$
	EndIf
	
	ProcedureReturn sErrors
EndProcedure


; Same as BuildHelpFolder() but into the .zip archive Destination$ (--initzip). Returns the errors ("" if none).
Procedure.s sBuildHelpZip(sSource.s, sDestination.s)
	Protected iPack
	Protected sTemp.s, sErrors.s
	NewList liFiles.s()
	
	; the help is built in a temporary folder, then compressed (relative paths with "/", at the root of the archive)
	sTemp = GetTemporaryDirectory() + "PBHelp_" + Str(ElapsedMilliseconds()) + "/"
	sErrors = sBuildHelpFolder(sSource, sTemp)
	
	If FileSize(sTemp) = -2
		UseZipPacker()
		DirectoryCreateTree(GetPathPart(sDestination))
		iPack = CreatePack(#PB_Any, sDestination, #PB_PackerPlugin_Zip)
		
		If iPack
			DirectoryListFiles(liFiles(), sTemp, "")
			
			ForEach liFiles()
				
				If AddPackFile(iPack, sTemp + liFiles(), liFiles()) = 0
					sErrors + "Can't add to the archive: " + liFiles() + #LF$
				EndIf
				
			Next
			
			ClosePack(iPack)
		Else
			sErrors + "Can't create: " + sDestination + #LF$
		EndIf
		
		DeleteDirectory(sTemp, "", #PB_FileSystem_Recursive | #PB_FileSystem_Force)
	EndIf
	
	ProcedureReturn sErrors
EndProcedure


; One-shot conversion IN PLACE of the documentation sources (dev tool, replaces listfilemef()). Returns the errors.
Procedure.s sConvertSources(sFolder.s)
	Protected iIndex
	Protected sErrors.s, sPath.s, sText.s, sLanguageName.s
	NewList liFiles.s()
	
	If MessageRequester("HelpTool", "This converts the help sources IN PLACE." + #LF$ + "Run it only once. Continue?", #PB_MessageRequester_YesNo | #PB_MessageRequester_Warning) <> #PB_MessageRequester_Yes
		ProcedureReturn ""
	EndIf
	
	sFolder = sFolderPath(sFolder)
	
	For iIndex = 1 To 3
		sLanguageName = StringField(#LanguageList$, iIndex, ",")
		LanguageSet(sLanguageName)
		
		; --- files converted to the new format (no @FormatIf / @LineBreak)
		DirectoryListFiles(liFiles(), sFolder + sLanguageName, "txt")
		
		ForEach liFiles()
			
			If DocFileConvert(sFolder + sLanguageName + "/" + liFiles(), sFolder + sLanguageName + "/" + liFiles()) = #False
				sErrors + "Can't convert: " + sFolder + sLanguageName + "/" + liFiles() + #LF$
			EndIf
			
		Next
		
		; --- reference.html -> reference.txt, with the "User library" section; ascii.txt -> asciitable.txt
		sPath = sFolder + sLanguageName + "/Reference/reference.html"
		sText = "@Title " + Language(#TextGroup$, "Home") + #LF$ + sReferenceHtmlToDoc(FileReadText(sPath))
		sText = InsertString(sText, "@Section User library" + #LF$ + "$userlib" + #LF$, FindString(sText, "@Section", FindString(sText, "lib_texture")))
		sText = ReplaceString(sText, "@Link ascii", "@Link asciitable")
		sPath = ReplaceString(sPath, ".html", ".txt")
		
		If FileWriteText(sPath, sText) = #False
			sErrors + "Can't write: " + sPath + #LF$
		EndIf
		
		If RenameFile(sFolder + sLanguageName + "/Reference/ascii.txt", sFolder + sLanguageName + "/Reference/asciitable.txt") = 0
			sErrors + "Can't rename: " + sFolder + sLanguageName + "/Reference/ascii.txt" + #LF$
		EndIf
		
	Next
	
	ProcedureReturn sErrors
EndProcedure


; Parses every page of the help source (folder or .zip) for the 3 languages (OS Windows) and returns the parse errors
; as a report (replaces CheckFile()).
Procedure.s sCheckSources(sSource.s)
	Protected iIndex
	Protected sReport.s, sLanguageName.s
	
	SourceOpen(sSource)
	Settings\OsName$ = "Windows"
	
	For iIndex = 1 To 3
		sLanguageName = StringField(#LanguageList$, iIndex, ",")
		sReport + #LF$ + "================" + #LF$ + sLanguageName + #LF$ + "================" + #LF$
		LanguageSet(sLanguageName)
		PagesLoad()
		
		ForEach Pages()
			PageToHtml(Pages()\Name$)
			
			If ParserErrors$ <> ""
				sReport + "-------" + Pages()\File$ + "---" + Pages()\Name$ + #LF$ + ParserErrors$
			EndIf
			
		Next
		
		sReport + #LF$ + "==============================" + Str(ListSize(Pages()))
	Next
	
	SourceClose()
	ProcedureReturn sReport
EndProcedure

; IDE Options = PureBasic 6.50 beta 4 (Windows - x64)
; CursorPosition = 71
; FirstLine = 30
; Folding = --
; EnableXP
; DPIAware