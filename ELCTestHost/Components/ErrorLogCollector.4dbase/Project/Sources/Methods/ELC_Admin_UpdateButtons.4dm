//%attributes = {"invisible":true}
// [管理画面] 一覧で行が選ばれていないと使えないボタンを、グレーアウトする
var $hasClient; $hasCollected; $hasSelection : Boolean

$hasClient:=(Form.curClient#Null)
$hasCollected:=(Form.curCollected#Null)
$hasSelection:=$hasCollected
If (Form.selCollected#Null)
	$hasSelection:=$hasSelection | (Form.selCollected.length>0)
End if

// クライアントの一覧
OBJECT SET ENABLED(*; "bAddTarget"; $hasClient)
OBJECT SET ENABLED(*; "bRemoveNow"; $hasClient)
OBJECT SET ENABLED(*; "bRemoveNext"; $hasClient)
OBJECT SET ENABLED(*; "bForget"; $hasClient)

// 回収したエラーの一覧
OBJECT SET ENABLED(*; "bShowError"; $hasCollected)
OBJECT SET ENABLED(*; "bDownload"; $hasCollected)
OBJECT SET ENABLED(*; "bDelete"; $hasSelection)
