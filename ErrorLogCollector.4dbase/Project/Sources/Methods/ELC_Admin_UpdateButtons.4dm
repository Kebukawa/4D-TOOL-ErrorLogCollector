//%attributes = {"invisible":true,"lang":"en"}
// [管理画面] 一覧で行が選ばれていないと使えないボタンを、グレーアウトする
var $hasClient; $hasCollected; $hasSelection : Boolean

$hasClient:=(Form:C1466.curClient#Null:C1517)
$hasCollected:=(Form:C1466.curCollected#Null:C1517)
$hasSelection:=$hasCollected
If (Form:C1466.selCollected#Null:C1517)
	$hasSelection:=$hasSelection | (Form:C1466.selCollected.length>0)
End if 

// クライアントの一覧
OBJECT SET ENABLED:C1123(*; "bAddTarget"; $hasClient)
OBJECT SET ENABLED:C1123(*; "bRemoveNow"; $hasClient)
OBJECT SET ENABLED:C1123(*; "bRemoveNext"; $hasClient)
OBJECT SET ENABLED:C1123(*; "bForget"; $hasClient)

// 回収したエラーの一覧
OBJECT SET ENABLED:C1123(*; "bShowError"; $hasCollected)
OBJECT SET ENABLED:C1123(*; "bDownload"; $hasCollected)
OBJECT SET ENABLED:C1123(*; "bDelete"; $hasSelection)
