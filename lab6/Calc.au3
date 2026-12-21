#include "Data.au3"

Opt("WinTitleMatchMode", 2)

Func LogWrite($text)
    Local $hFile = FileOpen("D:\AutoIT\log.txt", 1 + 8)
    If $hFile = -1 Then Return
    FileWriteLine($hFile, @HOUR & ":" & @MIN & ":" & @SEC & "." & @MSEC & " " & $text)
    FileClose($hFile)
EndFunc

Func GetControlClasses($hWnd, ByRef $sEditClass, ByRef $sButtonClass)
    Local $aClasses = StringSplit(WinGetClassList($hWnd), @LF, 2)
    $sEditClass = ""
    $sButtonClass = ""

    For $sClass In $aClasses
        If $sEditClass = "" And StringInStr($sClass, "WindowsForms10.EDIT") = 1 Then
            $sEditClass = $sClass
        EndIf
        If $sButtonClass = "" And StringInStr($sClass, "WindowsForms10.BUTTON") = 1 Then
            $sButtonClass = $sClass
        EndIf
    Next

    If $sEditClass = "" Or $sButtonClass = "" Then Return False
    Return True
EndFunc

Func IsNumericString($sValue)
    If StringIsInt($sValue) Or StringIsFloat($sValue) Then Return True
    Return False
EndFunc

Local $aData = DataRead()
If @error Then
    MsgBox(16, "AutoIT", "DataRead failed. Error: " & @error)
    Exit
EndIf

Local $iTotal = UBound($aData, 1)
Local $iFailed = 0
FileDelete("D:\AutoIT\log.txt")
LogWrite("AutoIT test started. Total=" & $iTotal)

Local $sAppPath = "D:\AutoIT\programm8\programm8.exe"
If Not FileExists($sAppPath) Then
    MsgBox(16, "AutoIT", "Application not found: " & $sAppPath)
    Exit
EndIf

Local $sWindow = "[CLASS:WindowsForms10.Window.8.app.0.141b42a_r7_ad1]"
Local $aExistingApps = ProcessList("programm8.exe")
If IsArray($aExistingApps) Then
    For $j = 1 To $aExistingApps[0][0]
        ProcessClose($aExistingApps[$j][1])
    Next
EndIf
Sleep(500)

Local $iPid, $hWnd, $sEditClass, $sButtonClass, $bClassesFound
Local $sEdit1, $sEdit2, $sButton1, $sButton2
Local $aEditPos1, $aEditPos2, $aButtonPos1, $aButtonPos2
Local $sInput, $sOutput, $sButton, $sResultText, $iEqualPos
Local $sExpected, $sActual, $bPassed

For $i = 0 To $iTotal - 1
    $iPid = Run($sAppPath, "D:\AutoIT\programm8", @SW_SHOW)
    If $iPid = 0 Then
        LogWrite("Test " & ($i + 1) & " FAIL: application did not start")
        $iFailed = $iFailed + 1
        ContinueLoop
    EndIf

    $hWnd = WinWait($sWindow, "", 5)
    If @error Then
        LogWrite("Test " & ($i + 1) & " FAIL: window not found")
        ProcessClose($iPid)
        $iFailed = $iFailed + 1
        ContinueLoop
    EndIf

    WinSetState($hWnd, "", @SW_SHOW)
    WinActivate($hWnd)
    If Not WinWaitActive($hWnd, "", 5) Then
        LogWrite("Test " & ($i + 1) & " FAIL: window did not become active")
        ProcessClose($iPid)
        $iFailed = $iFailed + 1
        ContinueLoop
    EndIf
    Sleep(1000)

    $bClassesFound = GetControlClasses($hWnd, $sEditClass, $sButtonClass)
    If Not $bClassesFound Then
        LogWrite("Test " & ($i + 1) & " FAIL: controls not found")
        ProcessClose($iPid)
        $iFailed = $iFailed + 1
        ContinueLoop
    EndIf

    $sEdit1 = "[CLASS:" & $sEditClass & "; INSTANCE:1]"
    $sEdit2 = "[CLASS:" & $sEditClass & "; INSTANCE:2]"
    $sButton1 = "[CLASS:" & $sButtonClass & "; INSTANCE:1]"
    $sButton2 = "[CLASS:" & $sButtonClass & "; INSTANCE:2]"

    $aEditPos1 = ControlGetPos($hWnd, "", $sEdit1)
    $aEditPos2 = ControlGetPos($hWnd, "", $sEdit2)
    $aButtonPos1 = ControlGetPos($hWnd, "", $sButton1)
    $aButtonPos2 = ControlGetPos($hWnd, "", $sButton2)

    If Not IsArray($aEditPos1) Or Not IsArray($aEditPos2) Or Not IsArray($aButtonPos1) Or Not IsArray($aButtonPos2) Then
        LogWrite("Test " & ($i + 1) & " FAIL: control positions not found")
        ProcessClose($iPid)
        $iFailed = $iFailed + 1
        ContinueLoop
    EndIf

    If $aEditPos1[1] < $aEditPos2[1] Then
        $sInput = $sEdit1
        $sOutput = $sEdit2
    Else
        $sInput = $sEdit2
        $sOutput = $sEdit1
    EndIf

    If $aButtonPos1[0] < $aButtonPos2[0] Then
        $sButton = $sButton1
    Else
        $sButton = $sButton2
    EndIf

    ControlSetText($hWnd, "", $sInput, String($aData[$i][0]))
    Sleep(200)
    ControlClick($hWnd, "", $sButton)
    Sleep(500)

    $sResultText = ControlGetText($hWnd, "", $sOutput)
    $iEqualPos = StringInStr($sResultText, "=")
    $sExpected = StringStripWS(StringReplace(String($aData[$i][1]), ",", "."), 8)
    $sActual = ""
    $bPassed = False

    If $iEqualPos > 0 Then
        $sActual = StringStripWS(StringMid($sResultText, $iEqualPos + 1), 8)
    Else
        $sActual = StringStripWS($sResultText, 8)
    EndIf
    $sActual = StringReplace($sActual, ",", ".")

    If IsNumericString($sActual) And IsNumericString($sExpected) Then
        $bPassed = Abs(Number($sActual) - Number($sExpected)) < 0.0001
    EndIf

    If $bPassed Then
        LogWrite("Test " & ($i + 1) & " PASS. Expected=" & $sExpected & " Actual=" & $sActual)
    Else
        LogWrite("Test " & ($i + 1) & " FAIL. Expected=" & $sExpected & " Actual=" & $sResultText)
        $iFailed = $iFailed + 1
    EndIf

    ProcessClose($iPid)
    Sleep(200)
Next

LogWrite("Testing finished. Total=" & $iTotal & " Failed=" & $iFailed)
MsgBox(64, "AutoIT", "Testing finished." & @LF & "Total: " & $iTotal & @LF & "Failed: " & $iFailed)
