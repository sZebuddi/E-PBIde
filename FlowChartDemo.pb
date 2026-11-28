; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-FlowDemo] FlowChartDemo.pb - a small test for the Flow Chart trace (Zeb & Claude)
;  Last updated : 03/11/2026 21:10 UK
;
;  Shows off: a For loop, If / Else, Select / Case / Default, Repeat / Until, statement blocks
;  (the "k/N" circle) and calls between procedures. Every chart is short, so each one fits the
;  Flow Chart window at 100% and stays still while the trace runs over it.
;
;  Use: open it, Tools > Flow Chart, then Debugger > Trace (or Shift+Down to step).
; --------------------------------------------------------------------------------------------

EnableExplicit

; adds iValue, iValue - 1 ... 1 together - the Repeat loop goes round iValue times
Procedure.i iCount(iValue.i)
	Protected iN.i = iValue, iSum.i

	Repeat
		iSum	+ iN
		iN		- 1
	Until iN = 0

	ProcedureReturn iSum
EndProcedure

; a score for 3, 6 and anything else
Procedure.i iGrade(iValue.i)
	Protected iResult.i

	Select iValue
		Case 3
			iResult = 10
		Case 6
			iResult = 20
		Default
			iResult = 5
	EndSelect

	ProcedureReturn iResult
EndProcedure

; multiples of 3 go to iGrade(), the rest to iCount()
Procedure.i iScore(iValue.i)

	If iValue % 3 = 0
		ProcedureReturn iGrade(iValue)
	Else
		ProcedureReturn iCount(iValue)
	EndIf

EndProcedure

; main code
Define iLoop.i, iTotal.i

For iLoop = 1 To 6
	iTotal + iScore(iLoop)
	Debug "Step " + Str(iLoop) + "   total " + Str(iTotal)
Next

Debug "Done - total " + Str(iTotal)
