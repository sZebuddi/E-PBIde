; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-ShellMenu] New file - added by Zeb & Claude, 2026-11-23
;  Last updated : 30/11/2026 07:49 UK   (version 3 [ZC-MenuFont] the shell menu keeps Windows' drawing (DarkMode::MenuFontPause));  24/11/2026 00:06 UK   (version 2 [ZC-ShellMenu2] the paths reach Windows now (it was given the list element's address));  23/11/2026 23:59 UK   (version 1)
;
;  [ZC-ShellMenu] The Windows shell's own right-click menu in the Explorer panel (Windows only):
;    - right-click the Explorer or the search results: our items first (Copy Path, Insert Path at Cursor),
;      then everything Windows Explorer shows for the selection - Open with, Send to, 7-Zip, Notepad++,
;      Cut / Copy / Delete, Properties ... (the full "Show more options" menu on Windows 11)
;    - Shift + right-click: the extra items too (as in Windows Explorer, e.g. "Copy as path")
;    - several selected entries: all of them, when they are in the same folder (as Explorer does it)
;    - Rename is left out: it only works inside Windows Explorer's own view
;    - after anything that may change the folder (Delete, Paste, Send to, 7-Zip ...), the Explorer is read again
;      (and the search results, when they are shown)
;    - the submenus Windows fills as they open (Send to, Open with, 7-Zip) get their messages through
;      IContextMenu2 / 3: the main window is subclassed only while the menu is open
;    - if anything fails, ZC_ExpMenu_Show() shows our own small menu as before
;
;  How: SHParseDisplayName() -> SHBindToParent() -> IShellFolder\GetUIObjectOf(IContextMenu) ->
;       QueryContextMenu() into a popup menu -> TrackPopupMenu(#TPM_RETURNCMD) -> InvokeCommand()
;
;  Built in when #ZC_ShellMenu = 1 (ZC_Features.pb; the Build Setup app's "Windows right-click menu" tick box).
;  Included by PureBasic.pb after ZC_ExpSearch.pb (uses its menu procedures). Called from ZC_ExpMenu_Show().
; --------------------------------------------------------------------------------------------

CompilerIf #CompileWindows

; the shell's COM interfaces, declared here (our own names: no clash with any PureBasic has built in)
Interface ZC_IShellFolder Extends IUnknown
	ParseDisplayName.l(hWnd.i, *pbc, *pszDisplayName, *pchEaten, *ppidl, *pdwAttributes)
	EnumObjects.l(hWnd.i, lFlags.l, *ppenumIDList)
	BindToObject.l(*pidl, *pbc, *riid, *ppv)
	BindToStorage.l(*pidl, *pbc, *riid, *ppv)
	CompareIDs.l(iParam.i, *pidl1, *pidl2)
	CreateViewObject.l(hWndOwner.i, *riid, *ppv)
	GetAttributesOf.l(lCount.l, *apidl, *rgfInOut)
	GetUIObjectOf.l(hWndOwner.i, lCount.l, *apidl, *riid, *rgfReserved, *ppv)
	GetDisplayNameOf.l(*pidl, lFlags.l, *pName)
	SetNameOf.l(hWnd.i, *pidl, *pszName, lFlags.l, *ppidlOut)
EndInterface

Interface ZC_IContextMenu Extends IUnknown
	QueryContextMenu.l(hMenu.i, lIndexMenu.l, lCmdFirst.l, lCmdLast.l, lFlags.l)
	InvokeCommand.l(*pici)
	GetCommandString.l(iCmd.i, lType.l, *pReserved, *pszName, lMax.l)
EndInterface

Interface ZC_IContextMenu2 Extends ZC_IContextMenu
	HandleMenuMsg.l(lMsg.l, iWParam.i, iLParam.i)
EndInterface

Interface ZC_IContextMenu3 Extends ZC_IContextMenu2
	HandleMenuMsg2.l(lMsg.l, iWParam.i, iLParam.i, *plResult)
EndInterface

Structure ZC_CMINVOKECOMMANDINFO	; CMINVOKECOMMANDINFO (its fields fall on their natural places on x64 and x86)
	lSize.l
	lMask.l
	hWnd.i
	iVerb.i				; the command, as MAKEINTRESOURCE (a number)
	iParameters.i
	iDirectory.i
	lShow.l
	lHotKey.l
	hIcon.i
EndStructure

Prototype.l ZC_ProtoSHParseDisplayName(*pszName, *pbc, *ppidl, lAttrIn.l, *plAttrOut)
Prototype.l ZC_ProtoSHBindToParent(*pidl, *riid, *ppv, *ppidlLast)

#ZC_ShellOurCopy	= 1			; our own items in the menu (TrackPopupMenu returns the number, no event is sent)
#ZC_ShellOurInsert	= 2
#ZC_ShellFirst		= 100		; the shell's items are numbered from here ...
#ZC_ShellLast		= $7FFF		; ... to here

#ZC_CMF_NORMAL			= $0000
#ZC_CMF_EXPLORE			= $0004
#ZC_CMF_EXTENDEDVERBS	= $0100	; Shift held: the extra items
#ZC_GCS_VERBW			= $0004	; GetCommandString(): the item's verb, as Unicode
#ZC_COINIT_APARTMENT	= $0002	; CoInitializeEx_(): COINIT_APARTMENTTHREADED

Global giZCShellCM2.ZC_IContextMenu2	; set only while the menu is open, for the subclass below
Global giZCShellCM3.ZC_IContextMenu3
Global giZCShellOldProc.i				; the main window's procedure, while it is subclassed

; while the menu is open: the messages the shell's own submenus need (Send to, Open with ...)
Procedure.i iZC_ShellMenu_WndProc(hWnd.i, iMsg.i, iWParam.i, iLParam.i)
	Protected iResult.i

	Select iMsg
		Case #WM_INITMENUPOPUP, #WM_DRAWITEM, #WM_MEASUREITEM, #WM_MENUCHAR

			If giZCShellCM3

				If giZCShellCM3\HandleMenuMsg2(iMsg, iWParam, iLParam, @iResult) = #S_OK
					ProcedureReturn iResult
				EndIf

			ElseIf giZCShellCM2 And iMsg <> #WM_MENUCHAR

				If giZCShellCM2\HandleMenuMsg(iMsg, iWParam, iLParam) = #S_OK
					ProcedureReturn 0
				EndIf

			EndIf

	EndSelect

	ProcedureReturn CallWindowProc_(giZCShellOldProc, hWnd, iMsg, iWParam, iLParam)
EndProcedure

; the verb of a shell item ("delete", "open" ...), "" when the handler doesn't say
Procedure.s sZC_ShellMenu_Verb(*Menu.ZC_IContextMenu, iCmd.i)
	Protected *Buffer, sVerb.s

	*Buffer = AllocateMemory(512)

	If *Buffer

		If *Menu\GetCommandString(iCmd, #ZC_GCS_VERBW, 0, *Buffer, 255) = #S_OK
			sVerb = LCase(PeekS(*Buffer, 255, #PB_Unicode))
		EndIf

		FreeMemory(*Buffer)	; cleanup
	EndIf

	ProcedureReturn sVerb
EndProcedure

; after a shell command: read the Explorer again (and the search), unless the command can't have changed the folder
Procedure ZC_ShellMenu_Refresh(sVerb.s)

	Select sVerb
		Case "open", "opennew", "edit", "print", "properties", "copy", "cut", "copyaspath", "find", "runas", "explore"
			ProcedureReturn	; nothing in the folder changed
	EndSelect

	ZC_Explorer_GoTo(sZC_ExpSearch_Root(), "")

	If gbZCExpShown And gsZCExpSearch <> ""
		ZC_ExpSearch_Changed(#True)	; the results list again
	EndIf

EndProcedure

; ZC_ExpMenu_Show(): the shell's menu for these paths (all in the same folder as the first), our items on top.
; #True: it was shown (and whatever was picked is done); #False: it could not be made - show our own menu instead.
Procedure.b bZC_ShellMenu_Show(List sPaths.s())
	Protected iShell.i, iInit.i, iCount.i, iCmd.i, iFlags.i, hMenu.i, hMain.i, bShown.b, sFolder.s, sVerb.s
	Protected sPath.s	; [ZC-ShellMenu2] the path being turned into an item ID (its own string variable)
	Protected ZCParseName.ZC_ProtoSHParseDisplayName, ZCBindToParent.ZC_ProtoSHBindToParent
	Protected *pidl, *pidlChild, *Array, *Folder.ZC_IShellFolder, *Menu.ZC_IContextMenu
	Protected ptCursor.POINT, Invoke.ZC_CMINVOKECOMMANDINFO
	Protected NewList iPidls.i()	; the absolute item IDs (freed at the end; the child IDs point into them)

	If ListSize(sPaths()) = 0
		ProcedureReturn #False
	EndIf

	iShell = OpenLibrary(#PB_Any, "shell32.dll")

	If iShell = 0
		ProcedureReturn #False
	EndIf

	ZCParseName		= GetFunction(iShell, "SHParseDisplayName")
	ZCBindToParent	= GetFunction(iShell, "SHBindToParent")

	If ZCParseName = 0 Or ZCBindToParent = 0
		CloseLibrary(iShell)
		ProcedureReturn #False
	EndIf

	iInit = CoInitializeEx_(0, #ZC_COINIT_APARTMENT)	; already done (S_FALSE) is fine; RPC_E_CHANGED_MODE: COM is there, don't undo it
	hMain = WindowID(#WINDOW_Main)

	; the item IDs: the first path's folder decides, others from other folders are left out (one menu = one folder)
	FirstElement(sPaths())
	sFolder = GetPathPart(RTrim(sPaths(), #Separator))

	*Array = AllocateMemory(ListSize(sPaths()) * SizeOf(Integer))

	If *Array

		ForEach sPaths()

			If LCase(GetPathPart(RTrim(sPaths(), #Separator))) = LCase(sFolder)
				*pidl = 0

				sPath = RTrim(sPaths(), #Separator)	; [ZC-ShellMenu2] changed: @sPaths() is the list ELEMENT's address, not the string's -

				If Right(sPath, 1) = ":"				; Windows could read none of the paths, so no menu came up
					sPath + #Separator				; a drive keeps its \ (C:\)
				EndIf

				If ZCParseName(@sPath, 0, @*pidl, 0, 0) = #S_OK And *pidl	; [ZC-ShellMenu2] was ZCParseName(@sPaths(), ...)
					AddElement(iPidls())
					iPidls() = *pidl

					If *Folder = 0	; the folder, from the first item
						ZCBindToParent(*pidl, ?ZC_IID_IShellFolder, @*Folder, @*pidlChild)
					Else
						ZCBindToParent(*pidl, ?ZC_IID_IShellFolder, 0, @*pidlChild)
					EndIf

					If *pidlChild
						PokeI(*Array + iCount * SizeOf(Integer), *pidlChild)
						iCount + 1
					EndIf

				EndIf

			EndIf

		Next sPaths()

		If *Folder And iCount > 0 And *Folder\GetUIObjectOf(hMain, iCount, *Array, ?ZC_IID_IContextMenu, 0, @*Menu) = #S_OK And *Menu
			hMenu = CreatePopupMenu_()

			If hMenu
				; our items on top
				AppendMenu_(hMenu, #MF_STRING,	#ZC_ShellOurCopy,	Language("MenuItem", "ZCExpCopyPath"))

				If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo	; no editor to insert into
					AppendMenu_(hMenu, #MF_STRING | #MF_GRAYED,	#ZC_ShellOurInsert,	Language("MenuItem", "ZCExpInsertPath"))
				Else
					AppendMenu_(hMenu, #MF_STRING,				#ZC_ShellOurInsert,	Language("MenuItem", "ZCExpInsertPath"))
				EndIf

				AppendMenu_(hMenu, #MF_SEPARATOR, 0, 0)

				iFlags = #ZC_CMF_NORMAL | #ZC_CMF_EXPLORE	; no CMF_CANRENAME: Rename only works in Explorer's own view

				If GetAsyncKeyState_(#VK_SHIFT) & $8000
					iFlags | #ZC_CMF_EXTENDEDVERBS
				EndIf

				If *Menu\QueryContextMenu(hMenu, 3, #ZC_ShellFirst, #ZC_ShellLast, iFlags) >= 0	; SUCCEEDED()
					*Menu\QueryInterface(?ZC_IID_IContextMenu3, @giZCShellCM3)

					If giZCShellCM3 = 0
						*Menu\QueryInterface(?ZC_IID_IContextMenu2, @giZCShellCM2)
					EndIf

					; the main window gets the submenus' messages while the menu is open
					giZCShellOldProc = SetWindowLongPtr_(hMain, #GWLP_WNDPROC, @iZC_ShellMenu_WndProc())

					GetCursorPos_(@ptCursor)
					SetForegroundWindow_(hMain)	; or the menu doesn't close when clicking elsewhere
					DarkMode::MenuFontPause(#True)	; [ZC-MenuFont] the shell draws its own items: leave this menu to Windows
					iCmd = TrackPopupMenu_(hMenu, #TPM_RETURNCMD | #TPM_RIGHTBUTTON, ptCursor\x, ptCursor\y, 0, hMain, 0)
					DarkMode::MenuFontPause(#False)	; [ZC-MenuFont]

					SetWindowLongPtr_(hMain, #GWLP_WNDPROC, giZCShellOldProc)	; back as it was
					giZCShellOldProc = 0
					bShown = #True

					Select iCmd
						Case #ZC_ShellOurCopy
							ZC_ExpMenu_Copy()

						Case #ZC_ShellOurInsert
							ZC_ExpMenu_Insert()

						Case #ZC_ShellFirst To #ZC_ShellLast
							sVerb					= sZC_ShellMenu_Verb(*Menu, iCmd - #ZC_ShellFirst)
							Invoke\lSize			= SizeOf(ZC_CMINVOKECOMMANDINFO)
							Invoke\hWnd				= hMain
							Invoke\iVerb			= iCmd - #ZC_ShellFirst	; MAKEINTRESOURCE
							Invoke\lShow			= #SW_SHOWNORMAL
							*Menu\InvokeCommand(@Invoke)
							ZC_ShellMenu_Refresh(sVerb)
					EndSelect

					If giZCShellCM3	; cleanup
						giZCShellCM3\Release()
						giZCShellCM3 = 0
					EndIf

					If giZCShellCM2
						giZCShellCM2\Release()
						giZCShellCM2 = 0
					EndIf

				EndIf

				DestroyMenu_(hMenu)	; cleanup
			EndIf

			*Menu\Release()	; cleanup
		EndIf

		FreeMemory(*Array)	; cleanup
	EndIf

	If *Folder
		*Folder\Release()	; cleanup
	EndIf

	ForEach iPidls()
		CoTaskMemFree_(iPidls())	; cleanup: each absolute item ID
	Next iPidls()

	FreeList(iPidls())	; cleanup

	If iInit = #S_OK Or iInit = #S_FALSE	; our CoInitializeEx_() counted: undo it
		CoUninitialize_()
	EndIf

	CloseLibrary(iShell)	; cleanup

	ProcedureReturn bShown
EndProcedure

DataSection	; the interface IDs
	ZC_IID_IShellFolder:	; {000214E6-0000-0000-C000-000000000046}
	Data.l $000214E6
	Data.w $0000, $0000
	Data.b $C0, $00, $00, $00, $00, $00, $00, $46

	ZC_IID_IContextMenu:	; {000214E4-0000-0000-C000-000000000046}
	Data.l $000214E4
	Data.w $0000, $0000
	Data.b $C0, $00, $00, $00, $00, $00, $00, $46

	ZC_IID_IContextMenu2:	; {000214F4-0000-0000-C000-000000000046}
	Data.l $000214F4
	Data.w $0000, $0000
	Data.b $C0, $00, $00, $00, $00, $00, $00, $46

	ZC_IID_IContextMenu3:	; {BCFCE0A0-EC17-11D0-8D10-00A0C90F2719}
	Data.l $BCFCE0A0
	Data.w $EC17, $11D0
	Data.b $8D, $10, $00, $A0, $C9, $0F, $27, $19
EndDataSection

CompilerEndIf	; #CompileWindows
