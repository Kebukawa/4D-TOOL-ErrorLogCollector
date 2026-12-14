//%attributes = {"shared":true,"lang":"en"}
// ErrorLogCollector を対象データベースから取り外す。
// On Startup に挿入したブロックを取り除く（サーバー上で行う: ELC_Srv_UninstallCode）。
// 次回の起動からは開始処理もエラー処理の設定も行われない。
// 再起動したあと、メソッド ELC_HostErrorHandler とコンポーネントを手で削除する。
#DECLARE()->$report : Text

var $cr : Text
var $result : Object

$cr:=Char:C90(Carriage return:K15:38)
ELC_ErrReset
$result:=ELC_Obj(ELC_Srv_UninstallCode)
Case of 
	: (ELC_ErrHappened)
		$report:="アンインストール中にエラーが発生しました（サーバーに接続できません）。"+$cr+ELC_ErrText
	: (Not:C34(Bool:C1537($result.ok)))
		$report:="アンインストール中にエラーが発生しました。"+$cr+ELC_Str($result.error)
	Else 
		$report:="ログ収集コンポーネントをアンインストールしました。"+$cr
		$report:=$report+"On Startup に挿入したブロックを取り除きました。"+$cr
		$report:=$report+"再起動したあと、メソッド ELC_HostErrorHandler とコンポーネントを削除してください。"+$cr
		$report:=$report+"（再起動するまでは、エラーダイアログとログの回収はこれまでどおり動きます）"
End case 
If (Application type:C494#4D Server:K5:6)
	ELC_ShowText("ログ収集コンポーネントのアンインストール"; $report)
End if 
