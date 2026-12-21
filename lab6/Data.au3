#include <Excel.au3>

Func DataRead()
    Local $sPath = "D:\AutoIT\test.xls"
    Local $oExcel = _Excel_Open()
    If @error Then
        Return SetError(1, 0, "")
    EndIf

    Local $oWorkbook = _Excel_BookOpen($oExcel, $sPath)
    If @error Then
        Return SetError(2, 0, "")
    EndIf

    Local $aData = _Excel_RangeRead($oWorkbook, $oWorkbook.ActiveSheet, "A2:B6")
    If @error Then
        _Excel_Close($oWorkbook, False)
        Return SetError(3, 0, "")
    EndIf

    _Excel_Close($oWorkbook, False)
    Return SetError(0, 0, $aData)
EndFunc
