; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  [ZC-NCLicence] Zeb & Claude Non-Commercial Licence 1.0 - see ZC-NC-LICENCE.txt (was GPL v3).
;  Free for non-commercial use with credit to Zeb & Claude; commercial use only with Zeb's written permission.
;  Not made or supported by Fantaisie Software. Contains no PureBasic IDE source code.
; --------------------------------------------------------------------------------------------
;  [ZC-IconMaker] New file - added by Zeb & Claude, 2026-11-15
;  Last updated : 28/11/2026 00:21 UK   (version 5 - [ZC-IconDPI] the preview fills its whole box on a scaled screen; [ZC-IconClear] make a colour transparent: white or one picked by
;                 clicking the big icon / Colour..., the background only (flood fill from the edges) or everywhere,
;                 a tolerance slider and a soft edge);
;                 15/11/2026 22:00 UK   (version 4 - [ZC-IconNew] a New button (empties everything, sizes back to "16"),
;                 and a dropped / opened image starts afresh: the last one, its icons and its message cleared first)
;                 21:45 (version 3 - [ZC-IconMulti] one .ico holds every size ticked: 16 20 24 32 40 48 64
;                 256, all 32-bit, 256 stored as PNG; presets "Toolbar (16 only)" / "App icon (all)")
;                 21:25 (version 2 - the chequer square size a constant: "Step" needs one); 18:30 (version 1)
;
;  ZC Icon Maker - drop an image, get an icon.
;  Each ticked size is made from the original (fitted into a transparent square, 32-bit) and all of
;  them are saved in one .ico - like other icon makers. For E-PBIde's toolbar tick 16 only: its
;  LoadImage() takes one image from an .ico, so a one-size file can't give it the wrong one.
;  An app icon (Compiler Options > Use Icon) wants them all.
;
;  Window: ZC_IconMaker.xml (IncludeBinary + CatchXML), dark theme: DarkModeEnable().
; --------------------------------------------------------------------------------------------

EnableExplicit

UsePNGImageDecoder()
UseJPEGImageDecoder()
UseTGAImageDecoder()
UseTIFFImageDecoder()
UseGIFImageDecoder()
UsePNGImageEncoder()

#ZC_IconMaker_Version$	= "5"			; [ZC-VerTitle] + 1 each change, shown in the title ([ZC-IconClear] was 4)
#ZC_WorkMax				= 1024			; [ZC-IconClear] the biggest picture the colour removal works on (icons are 256 at most)
#ZC_SoftEdge			= 32			; [ZC-IconClear] how far past the tolerance pixels fade instead of staying solid
#ZC_TimerTol			= 1				; [ZC-IconClear] the tolerance slider waits for a pause before redoing it all
#ZC_Cell				= 8				; the preview's chequer squares (Step needs a constant)
#ZC_Sizes				= 8				; [ZC-IconMulti] how many sizes there are to tick
#ZC_SizeList$			= "16,20,24,32,40,48,64,256"

Runtime Enumeration Gadgets
	#WinMain
	#TxtHelp
	#CnvDrop
	#TxtSize
	#Chk16								; [ZC-IconMulti] the size tick boxes - in #ZC_SizeList$ order
	#Chk20
	#Chk24
	#Chk32
	#Chk40
	#Chk48
	#Chk64
	#Chk256
	#BtnToolbar
	#BtnAppIcon
	#ChkFit
	#ChkPng
	#ChkClear							; [ZC-IconClear] the make-transparent row
	#CnvSwatch
	#BtnColour
	#OptEdge
	#OptAll
	#TxtTol
	#TrkTol
	#TxtTolVal
	#BtnNew								; [ZC-IconNew]
	#BtnOpen
	#BtnSave
	#TxtState
EndEnumeration

#ZC_Pattern$ = "Images (*.png;*.bmp;*.jpg;*.jpeg;*.gif;*.tga;*.tif;*.tiff;*.ico)|*.png;*.bmp;*.jpg;*.jpeg;*.gif;*.tga;*.tif;*.tiff;*.ico|All files (*.*)|*.*"

Global iSource.i						; the image as loaded
Global Dim aIcon.i(#ZC_Sizes - 1)		; [ZC-IconMulti] the icon made for each size (0 = not ticked)
Global sSourcePath.s					; where it came from (for the save name)
Global sLastDir.s						; [ZC-IconNew] the folder of the last image (kept by New, for Open image...)
Global giWork.i							; [ZC-IconClear] iSource with the colour removed (0 = not wanted)
Global giKeyColour.i = $FFFFFF			; [ZC-IconClear] the colour to remove (white to start)
Global giPickLeft.i, giPickTop.i, giPickSize.i, giPickScale.i	; [ZC-IconClear] where the big icon is drawn, for the colour pick

; [ZC-IconMulti] the pixel size of tick box iIdx (0 = 16 ... 7 = 256)
Procedure.i iSizeOf(iIdx.i)
	ProcedureReturn Val(StringField(#ZC_SizeList$, iIdx + 1, ","))
EndProcedure

; how many sizes have an icon made
Procedure.i iIconCount()
	Protected iIdx.i, iCount.i

	For iIdx = 0 To #ZC_Sizes - 1

		If aIcon(iIdx)
			iCount + 1
		EndIf

	Next

	ProcedureReturn iCount
EndProcedure

; --------------------------------------------------------------------------------------------
; Making the icons
; --------------------------------------------------------------------------------------------

; iSrc fitted into a transparent iSize x iSize, 32-bit (0 if it couldn't be made)
Procedure.i iMakeOne(iSize.i, iSrc.i)							; [ZC-IconClear] iSrc: iSource, or giWork with the colour removed
	Protected iCopy.i, iW.i, iH.i, fScale.f, iIcon.i

	iCopy = CopyImage(iSrc, #PB_Any)

	If iCopy = 0
		ProcedureReturn 0
	EndIf

	iW = iSize
	iH = iSize

	If GetGadgetState(#ChkFit)							; the whole picture, the rest left transparent
		fScale = iSize / (ImageWidth(iCopy) * 1.0)		; * 1.0: a float division, not a whole-number one

		If iSize / (ImageHeight(iCopy) * 1.0) < fScale
			fScale = iSize / (ImageHeight(iCopy) * 1.0)
		EndIf

		iW = Int(ImageWidth(iCopy) * fScale + 0.5)
		iH = Int(ImageHeight(iCopy) * fScale + 0.5)

		If iW < 1 : iW = 1 : EndIf
		If iH < 1 : iH = 1 : EndIf
	EndIf

	ResizeImage(iCopy, iW, iH, #PB_Image_Smooth)
	iIcon = CreateImage(#PB_Any, iSize, iSize, 32, #PB_Image_Transparent)

	If iIcon And StartDrawing(ImageOutput(iIcon))
		DrawingMode(#PB_2DDrawing_AlphaBlend)

		If ImageDepth(iCopy) = 32
			DrawAlphaImage(ImageID(iCopy), (iSize - iW) / 2, (iSize - iH) / 2)
		Else
			DrawImage(ImageID(iCopy), (iSize - iW) / 2, (iSize - iH) / 2)
		EndIf

		StopDrawing()
	EndIf

	FreeImage(iCopy)
	ProcedureReturn iIcon
EndProcedure

; [ZC-IconMulti] one icon for each size ticked, each made from the original (sharper than shrinking a big one)
Procedure MakeIcons()
	Protected iIdx.i

	For iIdx = 0 To #ZC_Sizes - 1

		If aIcon(iIdx)
			FreeImage(aIcon(iIdx))
			aIcon(iIdx) = 0
		EndIf

		If iSource And GetGadgetState(#Chk16 + iIdx)

			If giWork											; [ZC-IconClear] the cleared copy when there is one
				aIcon(iIdx) = iMakeOne(iSizeOf(iIdx), giWork)
			Else
				aIcon(iIdx) = iMakeOne(iSizeOf(iIdx), iSource)
			EndIf

		EndIf

	Next

	DisableGadget(#BtnSave, Bool(iIconCount() = 0))
EndProcedure

; --------------------------------------------------------------------------------------------
; Writing the .ico: ICONDIR, one ICONDIRENTRY per size, then each image - sizes up to 64 as a
; 32-bit BMP (BGRA + AND mask, bottom-up: every Windows reads it), 256 as PNG (Vista and later)
; --------------------------------------------------------------------------------------------

; one size as icon BMP data in a new memory block (its size: MemorySize()); 0 = failed
Procedure.i iIcoBmp(iImage.i)
	Protected iSize.i		= ImageWidth(iImage)
	Protected iRowMask.i	= ((iSize + 31) / 32) * 4			; each mask row padded to 4 bytes
	Protected iPixels.i		= iSize * iSize * 4
	Protected iData.i		= 40 + iPixels + iRowMask * iSize	; BITMAPINFOHEADER + colours + mask
	Protected *pBuf, *pPix, *pMask, iX.i, iY.i, iRow.i, iColour.i, iByte.i

	*pBuf = AllocateMemory(iData)								; zero-filled: the mask starts all "opaque"

	If *pBuf = 0
		ProcedureReturn 0
	EndIf

	; BITMAPINFOHEADER (the height counts the colours and the mask: x 2)
	PokeL(*pBuf + 0,	40)
	PokeL(*pBuf + 4,	iSize)
	PokeL(*pBuf + 8,	iSize * 2)
	PokeW(*pBuf + 12,	1)
	PokeW(*pBuf + 14,	32)
	PokeL(*pBuf + 16,	0)										; BI_RGB
	PokeL(*pBuf + 20,	iPixels + iRowMask * iSize)

	*pPix	= *pBuf + 40
	*pMask	= *pPix + iPixels

	If StartDrawing(ImageOutput(iImage)) = 0
		FreeMemory(*pBuf)
		ProcedureReturn 0
	EndIf

	DrawingMode(#PB_2DDrawing_AllChannels)

	For iRow = 0 To iSize - 1
		iY = iSize - 1 - iRow									; bottom row first

		For iX = 0 To iSize - 1
			iColour = Point(iX, iY)
			PokeA(*pPix + 0, Blue(iColour))
			PokeA(*pPix + 1, Green(iColour))
			PokeA(*pPix + 2, Red(iColour))
			PokeA(*pPix + 3, Alpha(iColour))
			*pPix + 4

			If Alpha(iColour) = 0								; fully clear: its mask bit set (old readers)
				iByte = *pMask + iRow * iRowMask + iX / 8
				PokeA(iByte, PeekA(iByte) | (1 << (7 - iX % 8)))
			EndIf

		Next

	Next

	StopDrawing()
	ProcedureReturn *pBuf
EndProcedure

; [ZC-IconMulti] every made size into one .ico
Procedure.b bSaveIco(sFile.s)
	Protected iCount.i = iIconCount(), iIdx.i, iEntry.i, iOffset.i, iSize.i, iFile.i, bOK.b = #True
	Protected Dim aData.i(#ZC_Sizes - 1)					; each size's image data (memory blocks)
	Protected *pHead

	If iCount = 0
		ProcedureReturn #False
	EndIf

	; each size's data first: the directory needs their lengths
	For iIdx = 0 To #ZC_Sizes - 1

		If aIcon(iIdx)

			If iSizeOf(iIdx) >= 256
				aData(iIdx) = EncodeImage(aIcon(iIdx), #PB_ImagePlugin_PNG, 0, 32)	; PNG inside
			Else
				aData(iIdx) = iIcoBmp(aIcon(iIdx))
			EndIf

			If aData(iIdx) = 0
				bOK = #False
			EndIf

		EndIf

	Next

	*pHead = AllocateMemory(6 + 16 * iCount)

	If *pHead = 0
		bOK = #False
	EndIf

	If bOK
		; ICONDIR
		PokeW(*pHead + 0,	0)									; reserved
		PokeW(*pHead + 2,	1)									; 1 = icon
		PokeW(*pHead + 4,	iCount)

		iOffset	= 6 + 16 * iCount
		iEntry	= 6

		For iIdx = 0 To #ZC_Sizes - 1

			If aIcon(iIdx)
				iSize = iSizeOf(iIdx)

				If iSize >= 256
					iSize = 0											; 256 is written as 0
				EndIf

				; ICONDIRENTRY
				PokeA(*pHead + iEntry + 0,	iSize)
				PokeA(*pHead + iEntry + 1,	iSize)
				PokeA(*pHead + iEntry + 2,	0)							; no palette
				PokeA(*pHead + iEntry + 3,	0)
				PokeW(*pHead + iEntry + 4,	1)							; planes
				PokeW(*pHead + iEntry + 6,	32)							; bits per pixel
				PokeL(*pHead + iEntry + 8,	MemorySize(aData(iIdx)))	; its bytes
				PokeL(*pHead + iEntry + 12,	iOffset)					; where they start
				iOffset	+ MemorySize(aData(iIdx))
				iEntry	+ 16
			EndIf

		Next

		iFile = CreateFile(#PB_Any, sFile)

		If iFile
			WriteData(iFile, *pHead, MemorySize(*pHead))

			For iIdx = 0 To #ZC_Sizes - 1

				If aData(iIdx)
					WriteData(iFile, aData(iIdx), MemorySize(aData(iIdx)))
				EndIf

			Next

			bOK = Bool(Lof(iFile) = iOffset)
			CloseFile(iFile)
		Else
			bOK = #False
		EndIf

	EndIf

	; cleanup
	For iIdx = 0 To #ZC_Sizes - 1

		If aData(iIdx)
			FreeMemory(aData(iIdx))
		EndIf

	Next

	If *pHead
		FreeMemory(*pHead)
	EndIf

	FreeArray(aData())
	ProcedureReturn bOK
EndProcedure

; --------------------------------------------------------------------------------------------
; The preview: the smallest size big (each pixel a block), then every size at its real size
; --------------------------------------------------------------------------------------------

Procedure DrawPreview()
	Protected iW.i, iH.i										; [ZC-IconDPI] set from the drawing output below
	Protected iBig.i, iBigSize.i, iX.i, iY.i, iLeft.i, iTop.i, iSize.i, iIdx.i, iFirst.i = -1

	If StartDrawing(CanvasOutput(#CnvDrop)) = 0
		ProcedureReturn
	EndIf

	iW = OutputWidth()											; [ZC-IconDPI] real pixels - GadgetWidth() is the unscaled size, so on a
	iH = OutputHeight()											; scaled screen (125 %) only part of the box was drawn (white strips)
	Box(0, 0, iW, iH, RGB(32, 32, 32))

	For iIdx = 0 To #ZC_Sizes - 1

		If aIcon(iIdx) And iFirst < 0
			iFirst = iIdx
		EndIf

	Next

	giPickSize = 0												; [ZC-IconClear] nothing to click until the big icon is drawn

	If iFirst < 0
		DrawingMode(#PB_2DDrawing_Transparent)

		If iSource
			DrawText(20, (iH - TextHeight("X")) / 2, "Tick at least one size", RGB(170, 170, 170))
		Else
			DrawText((iW - TextWidth("Drop an image here")) / 2, (iH - TextHeight("X")) / 2, "Drop an image here", RGB(170, 170, 170))
		EndIf

		StopDrawing()
		ProcedureReturn
	EndIf

	; the smallest size, big, on a chequered background so its transparency shows
	iSize		= ImageWidth(aIcon(iFirst))
	iBigSize	= 128 / iSize * iSize								; whole pixels: each icon pixel the same size

	If iBigSize < iSize
		iBigSize = iSize
	EndIf

	iLeft	= 16
	iTop	= 16

	giPickLeft	= iLeft											; [ZC-IconClear] for PickColour()
	giPickTop	= iTop
	giPickSize	= iSize
	giPickScale	= iBigSize / iSize

	For iY = 0 To iBigSize - 1 Step #ZC_Cell

		For iX = 0 To iBigSize - 1 Step #ZC_Cell

			If ((iX / #ZC_Cell) + (iY / #ZC_Cell)) % 2
				Box(iLeft + iX, iTop + iY, #ZC_Cell, #ZC_Cell, RGB(90, 90, 90))
			Else
				Box(iLeft + iX, iTop + iY, #ZC_Cell, #ZC_Cell, RGB(60, 60, 60))
			EndIf

		Next

	Next

	iBig = CopyImage(aIcon(iFirst), #PB_Any)

	If iBig
		ResizeImage(iBig, iBigSize, iBigSize, #PB_Image_Raw)		; blocks, not blur
		DrawingMode(#PB_2DDrawing_AlphaBlend)
		DrawAlphaImage(ImageID(iBig), iLeft, iTop)
		FreeImage(iBig)
	EndIf

	DrawingMode(#PB_2DDrawing_Transparent)
	DrawText(iLeft, iTop + iBigSize + 6, Str(iSize) + " x " + Str(iSize) + " (x " + Str(iBigSize / iSize) + ")", RGB(200, 200, 200))

	; every size at its real size, on dark (top) and light (under it) - 256 drawn at half size to fit
	iX = iLeft + 128 + 30

	For iIdx = 0 To #ZC_Sizes - 1

		If aIcon(iIdx)
			iSize = ImageWidth(aIcon(iIdx))

			If iSize > 64
				iSize = iSize / 2
			EndIf

			DrawingMode(#PB_2DDrawing_Default)
			Box(iX - 3, iTop - 3, iSize + 6, iSize + 6, RGB(45, 45, 48))
			Box(iX - 3, iTop + 140 - 3, iSize + 6, iSize + 6, RGB(240, 240, 240))
			DrawingMode(#PB_2DDrawing_AlphaBlend)

			If iSize = ImageWidth(aIcon(iIdx))
				DrawAlphaImage(ImageID(aIcon(iIdx)), iX, iTop)
				DrawAlphaImage(ImageID(aIcon(iIdx)), iX, iTop + 140)
			Else													; 256: a half-size copy, to fit
				iBig = CopyImage(aIcon(iIdx), #PB_Any)

				If iBig
					ResizeImage(iBig, iSize, iSize, #PB_Image_Smooth)
					DrawAlphaImage(ImageID(iBig), iX, iTop)
					DrawAlphaImage(ImageID(iBig), iX, iTop + 140)
					FreeImage(iBig)
				EndIf

			EndIf

			DrawingMode(#PB_2DDrawing_Transparent)
			DrawText(iX, iTop + 140 + iSize + 6, Str(ImageWidth(aIcon(iIdx))), RGB(200, 200, 200))
			iX + iSize + 14

			If iX > iW - 20
				Break
			EndIf

		EndIf

	Next

	StopDrawing()
EndProcedure

; --------------------------------------------------------------------------------------------
; [ZC-IconClear] added 28/11/2026 - make a colour transparent (white or a picked one) before the icons are made
; --------------------------------------------------------------------------------------------

; push pixel iIdx onto the flood-fill stack if it matches and isn't taken yet (used in ProcessSource only)
Macro ZC_Seed(iIdx)
	If arr_Gone(iIdx) = 0 And arr_Dist(iIdx) <= iTol
		arr_Gone(iIdx)		= 1
		arr_Stack(iTop)		= iIdx
		iTop + 1
	EndIf
EndMacro

; giWork = iSource as 32-bit with the colour giKeyColour made transparent (0 = not wanted: the icons use iSource).
; Background only: removed where it joins the edges (a flood fill), so the same colour inside stays.
; Pixels just outside the tolerance become part see-through - a soft edge, no white fringe.
Procedure ProcessSource()
	Protected iW.i, iH.i, fScale.f, iSrc.i, *pBuf, iPitch.i, bBGR.b, bAll.b, bNear.b
	Protected iX.i, iY.i, iIdx.i, iTop.i, iTol.i, iDist.i, iD.i, lPix.l, iA.i, *pPix
	Protected iKeyR.i, iKeyG.i, iKeyB.i, iR.i, iG.i, iB.i

	If giWork
		FreeImage(giWork)
		giWork = 0
	EndIf

	If iSource = 0 Or GetGadgetState(#ChkClear) = 0
		ProcedureReturn
	EndIf

	iW = ImageWidth(iSource)
	iH = ImageHeight(iSource)

	If iW > #ZC_WorkMax Or iH > #ZC_WorkMax					; the icons are 256 at most - work on a copy no bigger than this (fast)
		fScale = #ZC_WorkMax / (iW * 1.0)

		If #ZC_WorkMax / (iH * 1.0) < fScale
			fScale = #ZC_WorkMax / (iH * 1.0)
		EndIf

		iW = Int(iW * fScale + 0.5)
		iH = Int(iH * fScale + 0.5)

		If iW < 1 : iW = 1 : EndIf
		If iH < 1 : iH = 1 : EndIf
	EndIf

	iSrc = CopyImage(iSource, #PB_Any)

	If iSrc = 0
		ProcedureReturn
	EndIf

	If iW <> ImageWidth(iSrc) Or iH <> ImageHeight(iSrc)
		ResizeImage(iSrc, iW, iH, #PB_Image_Smooth)
	EndIf

	giWork = CreateImage(#PB_Any, iW, iH, 32, #PB_Image_Transparent)

	If giWork = 0 Or StartDrawing(ImageOutput(giWork)) = 0

		If giWork
			FreeImage(giWork)
			giWork = 0
		EndIf

		FreeImage(iSrc)
		ProcedureReturn
	EndIf

	DrawingMode(#PB_2DDrawing_AlphaBlend)						; the picture onto 32-bit, as iMakeOne() does

	If ImageDepth(iSrc) = 32
		DrawAlphaImage(ImageID(iSrc), 0, 0)
	Else
		DrawImage(ImageID(iSrc), 0, 0)
	EndIf

	FreeImage(iSrc)

	*pBuf	= DrawingBuffer()									; straight to the pixels: far faster than Point() / Plot()
	iPitch	= DrawingBufferPitch()
	bBGR	= Bool(DrawingBufferPixelFormat() & #PB_PixelFormat_32Bits_BGR)
	bAll	= GetGadgetState(#OptAll)
	iTol	= GetGadgetState(#TrkTol)
	iKeyR	= Red(giKeyColour)
	iKeyG	= Green(giKeyColour)
	iKeyB	= Blue(giKeyColour)

	Protected Dim arr_Dist.a(iW * iH - 1)						; how far each pixel is from the colour (0 = the colour)
	Protected Dim arr_Gone.a(iW * iH - 1)						; 1 = made transparent
	Protected Dim arr_Stack.l(iW * iH - 1)						; the flood fill's to-do list (each pixel goes on once at most)

	; how far each pixel is from the colour: the biggest of the red / green / blue differences
	For iY = 0 To iH - 1

		For iX = 0 To iW - 1
			lPix	= PeekL(*pBuf + iY * iPitch + iX * 4)
			iA		= (lPix >> 24) & $FF
			iG		= (lPix >> 8) & $FF

			If bBGR
				iR = (lPix >> 16) & $FF
				iB = lPix & $FF
			Else
				iR = lPix & $FF
				iB = (lPix >> 16) & $FF
			EndIf

			iDist = iR - iKeyR : If iDist < 0 : iDist = -iDist : EndIf
			iD = iG - iKeyG : If iD < 0 : iD = -iD : EndIf
			If iD > iDist : iDist = iD : EndIf
			iD = iB - iKeyB : If iD < 0 : iD = -iD : EndIf
			If iD > iDist : iDist = iD : EndIf

			If iA < 16													; already see-through: counts as background
				iDist = 0
			EndIf

			arr_Dist(iY * iW + iX) = iDist
		Next

	Next

	If bAll															; everywhere: every matching pixel

		For iIdx = 0 To iW * iH - 1
			arr_Gone(iIdx) = Bool(arr_Dist(iIdx) <= iTol)
		Next

	Else															; background only: flood in from the four edges

		For iX = 0 To iW - 1
			ZC_Seed(iX)
			ZC_Seed((iH - 1) * iW + iX)
		Next

		For iY = 0 To iH - 1
			ZC_Seed(iY * iW)
			ZC_Seed(iY * iW + iW - 1)
		Next

		While iTop > 0
			iTop - 1
			iIdx	= arr_Stack(iTop)
			iX		= iIdx % iW
			iY		= iIdx / iW

			If iX > 0		: ZC_Seed(iIdx - 1)		: EndIf
			If iX < iW - 1	: ZC_Seed(iIdx + 1)		: EndIf
			If iY > 0		: ZC_Seed(iIdx - iW)	: EndIf
			If iY < iH - 1	: ZC_Seed(iIdx + iW)	: EndIf
		Wend

	EndIf

	; gone -> alpha 0; close to the colour (and next to a gone pixel, for background only) -> part see-through
	For iY = 0 To iH - 1

		For iX = 0 To iW - 1
			iIdx	= iY * iW + iX
			*pPix	= *pBuf + iY * iPitch + iX * 4
			lPix	= PeekL(*pPix)
			iA		= (lPix >> 24) & $FF

			If arr_Gone(iIdx)
				PokeL(*pPix, lPix & $00FFFFFF)

			ElseIf arr_Dist(iIdx) <= iTol + #ZC_SoftEdge
				bNear = bAll

				If bNear = #False

					If iX > 0 And arr_Gone(iIdx - 1)			: bNear = #True : EndIf
					If iX < iW - 1 And arr_Gone(iIdx + 1)		: bNear = #True : EndIf
					If iY > 0 And arr_Gone(iIdx - iW)			: bNear = #True : EndIf
					If iY < iH - 1 And arr_Gone(iIdx + iW)		: bNear = #True : EndIf

				EndIf

				If bNear
					iA = iA * (arr_Dist(iIdx) - iTol) / #ZC_SoftEdge
					PokeL(*pPix, (lPix & $00FFFFFF) | (iA << 24))
				EndIf

			EndIf

		Next

	Next

	StopDrawing()
	FreeArray(arr_Dist())
	FreeArray(arr_Gone())
	FreeArray(arr_Stack())
EndProcedure

; the colour to remove, shown in the little square
Procedure DrawSwatch()

	If StartDrawing(CanvasOutput(#CnvSwatch))
		Box(0, 0, OutputWidth(), OutputHeight(), RGB(120, 120, 120))
		Box(1, 1, OutputWidth() - 2, OutputHeight() - 2, giKeyColour)
		StopDrawing()
	EndIf

EndProcedure

; the colour changed / the tick / the mode / the tolerance: make it all again
Procedure Rework()
	ProcessSource()
	MakeIcons()
	DrawPreview()
EndProcedure

; a click on the big icon: that pixel's colour (from the original, not the already-cleared one) becomes the colour to remove
Procedure PickColour(iX.i, iY.i)
	Protected iTmp.i, lPix.l

	If iSource = 0 Or giPickSize = 0 Or giPickScale = 0
		ProcedureReturn
	EndIf

	If iX < giPickLeft Or iY < giPickTop Or iX >= giPickLeft + giPickSize * giPickScale Or iY >= giPickTop + giPickSize * giPickScale
		ProcedureReturn
	EndIf

	iTmp = iMakeOne(giPickSize, iSource)

	If iTmp = 0
		ProcedureReturn
	EndIf

	If StartDrawing(ImageOutput(iTmp))
		DrawingMode(#PB_2DDrawing_AllChannels)
		lPix = Point((iX - giPickLeft) / giPickScale, (iY - giPickTop) / giPickScale)
		StopDrawing()
	EndIf

	FreeImage(iTmp)

	If Alpha(lPix) < 128
		SetGadgetText(#TxtState, "That spot is see-through already - click a coloured part of the big icon.")
		ProcedureReturn
	EndIf

	giKeyColour = RGB(Red(lPix), Green(lPix), Blue(lPix))
	DrawSwatch()
	SetGadgetState(#ChkClear, #True)
	Rework()
	SetGadgetText(#TxtState, "Removing colour R " + Str(Red(giKeyColour)) + "  G " + Str(Green(giKeyColour)) + "  B " + Str(Blue(giKeyColour)))
EndProcedure

; --------------------------------------------------------------------------------------------
; Opening and saving
; --------------------------------------------------------------------------------------------

; [ZC-IconNew] back to an empty window: the image and its icons freed, the preview and message cleared;
; bOptions: the size ticks and the boxes back to how it starts (16, keep proportions, no .png)
Procedure ClearAll(bOptions.b)
	Protected iIdx.i

	For iIdx = 0 To #ZC_Sizes - 1

		If aIcon(iIdx)
			FreeImage(aIcon(iIdx))
			aIcon(iIdx) = 0
		EndIf

	Next

	If iSource
		FreeImage(iSource)
		iSource = 0
	EndIf

	If giWork													; [ZC-IconClear]
		FreeImage(giWork)
		giWork = 0
	EndIf

	sSourcePath = ""
	SetGadgetText(#TxtState, " ")
	DisableGadget(#BtnSave, #True)

	If bOptions

		For iIdx = 0 To #ZC_Sizes - 1
			SetGadgetState(#Chk16 + iIdx, Bool(iIdx = 0))
		Next

		SetGadgetState(#ChkFit, #True)
		SetGadgetState(#ChkPng, #False)
		SetGadgetState(#ChkClear, #False)						; [ZC-IconClear] off, white, background only, 24
		SetGadgetState(#OptEdge, #True)
		SetGadgetState(#TrkTol, 24)
		SetGadgetText(#TxtTolVal, "24")
		giKeyColour = $FFFFFF
		DrawSwatch()
	EndIf

	DrawPreview()
EndProcedure

Procedure LoadSource(sFile.s)
	Protected iNew.i

	If sFile = ""
		ProcedureReturn
	EndIf

	iNew = LoadImage(#PB_Any, sFile)

	If iNew = 0
		SetGadgetText(#TxtState, "Couldn't read that as an image: " + GetFilePart(sFile))
		ProcedureReturn
	EndIf

	ClearAll(#False)											; [ZC-IconNew] a new image starts afresh (the size ticks stay)
	iSource		= iNew
	sSourcePath	= sFile
	sLastDir	= GetPathPart(sFile)							; [ZC-IconNew]
	ProcessSource()												; [ZC-IconClear] the colour removed first, if ticked
	MakeIcons()
	DrawPreview()
	SetGadgetText(#TxtState, GetFilePart(sFile) + "  (" + Str(ImageWidth(iSource)) + " x " + Str(ImageHeight(iSource)) + ", " + Str(ImageDepth(iSource)) + "-bit)")
EndProcedure

Procedure SaveIcon()
	Protected sName.s, sFile.s, sPng.s, sState.s, sSizes.s, iIdx.i, iPngs.i

	If iIconCount() = 0
		ProcedureReturn
	EndIf

	For iIdx = 0 To #ZC_Sizes - 1

		If aIcon(iIdx)

			If sSizes <> ""
				sSizes + ", "
			EndIf

			sSizes + Str(iSizeOf(iIdx))
		EndIf

	Next

	sName = GetPathPart(sSourcePath) + GetFilePart(sSourcePath, #PB_FileSystem_NoExtension) + ".ico"

	If iIconCount() = 1												; one size: its size in the name (toolbar_16.ico)
		sName = GetPathPart(sSourcePath) + GetFilePart(sSourcePath, #PB_FileSystem_NoExtension) + "_" + sSizes + ".ico"
	EndIf

	sFile = SaveFileRequester("Save the icon", sName, "Icon (*.ico)|*.ico", 0)

	If sFile = ""
		ProcedureReturn
	EndIf

	If LCase(GetExtensionPart(sFile)) <> "ico"
		sFile + ".ico"
	EndIf

	If FileSize(sFile) >= 0
		If MessageRequester("Save the icon", GetFilePart(sFile) + " is already there - replace it?", #PB_MessageRequester_YesNo | #PB_MessageRequester_Warning) <> #PB_MessageRequester_Yes
			ProcedureReturn
		EndIf
	EndIf

	If bSaveIco(sFile) = #False
		SetGadgetText(#TxtState, "Couldn't write " + sFile)
		ProcedureReturn
	EndIf

	sState = "Saved " + GetFilePart(sFile) + " (" + sSizes + ")"

	If GetGadgetState(#ChkPng)										; name_16.png, name_32.png ...

		For iIdx = 0 To #ZC_Sizes - 1

			If aIcon(iIdx)
				sPng = GetPathPart(sFile) + GetFilePart(sFile, #PB_FileSystem_NoExtension) + "_" + Str(iSizeOf(iIdx)) + ".png"

				If SaveImage(aIcon(iIdx), sPng, #PB_ImagePlugin_PNG, 0, 32)
					iPngs + 1
				EndIf

			EndIf

		Next

		sState + " + " + Str(iPngs) + " .png"
	EndIf

	SetGadgetText(#TxtState, sState + "  -  " + GetPathPart(sFile))
EndProcedure

; [ZC-IconMulti] tick the sizes in sList ("16" / "16,20,24,32,40,48,64,256")
Procedure TickSizes(sList.s)
	Protected iIdx.i

	For iIdx = 0 To #ZC_Sizes - 1
		SetGadgetState(#Chk16 + iIdx, Bool(FindString("," + sList + ",", "," + Str(iSizeOf(iIdx)) + ",")))
	Next

	MakeIcons()
	DrawPreview()
EndProcedure

; --------------------------------------------------------------------------------------------
; Main
; --------------------------------------------------------------------------------------------

Define iXml.i, iDlg.i, iEvent.i, sFile.s, iIdx.i, iColour.i	; [ZC-IconClear] iColour

DarkModeEnable()

iXml = CatchXML(#PB_Any, ?ZC_IconMaker_Xml, ?ZC_IconMaker_XmlEnd - ?ZC_IconMaker_Xml)

If iXml = 0 Or XMLStatus(iXml) <> #PB_XML_Success
	MessageRequester("ZC Icon Maker", "The window description couldn't be read.", #PB_MessageRequester_Error)
	End
EndIf

iDlg = CreateDialog(#PB_Any)

If iDlg = 0
	MessageRequester("ZC Icon Maker", "The window couldn't be made.", #PB_MessageRequester_Error)
	FreeXML(iXml)
	End
EndIf

If OpenXMLDialog(iDlg, iXml, "main") = 0
	MessageRequester("ZC Icon Maker", "The window couldn't be opened: " + DialogError(iDlg), #PB_MessageRequester_Error)
	FreeDialog(iDlg)
	FreeXML(iXml)
	End
EndIf

SetWindowTitle(#WinMain, "ZC Icon Maker  v" + #ZC_IconMaker_Version$)	; [ZC-VerTitle]

SetGadgetState(#ChkFit, #True)
SetGadgetState(#OptEdge, #True)									; [ZC-IconClear] background only, tolerance 24, white
SetGadgetState(#TrkTol, 24)
SetGadgetAttribute(#CnvDrop, #PB_Canvas_Cursor, #PB_Cursor_Cross)	; [ZC-IconClear] click the big icon to pick a colour
DrawSwatch()
TickSizes("16")													; the toolbar size to start with
DisableGadget(#BtnSave, #True)

EnableGadgetDrop(#CnvDrop, #PB_Drop_Files, #PB_Drag_Copy)
EnableWindowDrop(#WinMain, #PB_Drop_Files, #PB_Drag_Copy)
DrawPreview()

Repeat
	iEvent = WaitWindowEvent()

	Select iEvent

		Case #PB_Event_GadgetDrop, #PB_Event_WindowDrop
			LoadSource(StringField(EventDropFiles(), 1, Chr(10)))

		Case #PB_Event_Gadget

			Select EventGadget()

				Case #BtnNew											; [ZC-IconNew]
					ClearAll(#True)

				Case #BtnOpen
					sFile = OpenFileRequester("Open an image", sLastDir, #ZC_Pattern$, 0)	; [ZC-IconNew] the last folder
					LoadSource(sFile)

				Case #BtnSave
					SaveIcon()

				Case #BtnToolbar
					TickSizes("16")

				Case #BtnAppIcon
					TickSizes(#ZC_SizeList$)

				Case #Chk16 To #Chk256, #ChkFit
					MakeIcons()
					DrawPreview()

				Case #ChkClear, #OptEdge, #OptAll						; [ZC-IconClear]
					Rework()

				Case #BtnColour											; [ZC-IconClear]
					iColour = ColorRequester(giKeyColour)

					If iColour <> -1
						giKeyColour = iColour
						DrawSwatch()
						SetGadgetState(#ChkClear, #True)
						Rework()
					EndIf

				Case #TrkTol											; [ZC-IconClear] redo once the slider rests
					SetGadgetText(#TxtTolVal, Str(GetGadgetState(#TrkTol)))
					RemoveWindowTimer(#WinMain, #ZC_TimerTol)
					AddWindowTimer(#WinMain, #ZC_TimerTol, 150)

				Case #CnvDrop											; [ZC-IconClear] a click on the big icon picks its colour

					If EventType() = #PB_EventType_LeftClick
						PickColour(GetGadgetAttribute(#CnvDrop, #PB_Canvas_MouseX), GetGadgetAttribute(#CnvDrop, #PB_Canvas_MouseY))
					EndIf


			EndSelect

		Case #PB_Event_Timer										; [ZC-IconClear] the tolerance slider has rested

			If EventTimer() = #ZC_TimerTol
				RemoveWindowTimer(#WinMain, #ZC_TimerTol)
				Rework()
			EndIf

	EndSelect

Until iEvent = #PB_Event_CloseWindow

; cleanup
For iIdx = 0 To #ZC_Sizes - 1

	If aIcon(iIdx)
		FreeImage(aIcon(iIdx))
	EndIf

Next

FreeArray(aIcon())

If iSource
	FreeImage(iSource)
EndIf

If giWork														; [ZC-IconClear]
	FreeImage(giWork)
EndIf

FreeDialog(iDlg)
FreeXML(iXml)
End

DataSection
	ZC_IconMaker_Xml:
	IncludeBinary "ZC_IconMaker.xml"
	ZC_IconMaker_XmlEnd:
EndDataSection

; IDE Options = PureBasic 6.50 beta 6 (Windows - x64)
; FirstLine = 339
; Folding = --
; Optimizer
; EnableXP
; DPIAware
; DllProtection
; SharedUCRT
; Executable = C:\Users\Test\AppData\Roaming\PureBasic\PB_Tools\IconMaker\IconMaker.exe
; Compiler = PureBasic 6.50 beta 6 - C Backend (Windows - x64)