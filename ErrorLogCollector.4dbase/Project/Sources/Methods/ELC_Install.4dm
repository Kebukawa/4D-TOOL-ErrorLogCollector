//%attributes = {"shared":true,"lang":"en"}
// ErrorLogCollector を対象データベースに組み込む。コンポーネントを入れたあと、1回だけ実行する。
// ・対象データベースにエラー処理メソッド ELC_HostErrorHandler を作る
// ・対象データベースの On Startup の先頭に、開始処理とエラー処理の設定を挿入する（何度実行しても重複しない）
// ・対象データベースのコードで ON ERR CALL を使っている箇所を一覧にする（そこではエラーを拾えないため）
// コードの書き換えはサーバー上で行う（ELC_Srv_InstallCode）。対象データベースはインタープリターで開いていること。
#DECLARE()->$report : Text

var $cr : Text
var $result : Object

$cr:=Char:C90(Carriage return:K15:38)
ELC_ErrReset
$result:=ELC_Obj(ELC_Srv_InstallCode)
Case of 
	: (ELC_ErrHappened)
		$report:="インストール中にエラーが発生しました（サーバーに接続できません）。"+$cr+ELC_ErrText
	: (Not:C34(Bool:C1537($result.ok)))
		$report:="インストール中にエラーが発生しました。"+$cr+ELC_Str($result.error)
	Else 
		$report:="ログ収集コンポーネント "+ELC_Version+" をインストールしました。"+$cr+$cr
		$report:=$report+"・メソッド ELC_HostErrorHandler を作成しました。"+$cr
		$report:=$report+"・On Startup の先頭に開始処理を挿入しました。"+$cr
		$report:=$report+"・クライアントを接続し直すと、そのクライアントでログの記録と回収が始まります。"+$cr
		$report:=$report+"　（4D Server の再起動は不要です。ただし、コンポーネントを置いたあと 4D Server を一度も再起動していない場合は、再起動してください）"+$cr+$cr
		If (Bool:C1537($result.oldHandler))
			$report:=$report+"旧版（SyntaxErrorCollector）のメソッド SEC_HostErrorHandler が残っています。"
			$report:=$report+"On Startup の旧版のブロックは取り除きました。メソッドは手で削除してください。"+$cr+$cr
		End if 
		If ($result.found.length=0)
			$report:=$report+"ON ERR CALL を使っている箇所は見つかりませんでした。"
		Else 
			$report:=$report+"次の箇所で ON ERR CALL が使われています。そこでローカルのエラー処理が有効な間は、"
			$report:=$report+"エラーはこのコンポーネントに届きません（"+String:C10($result.found.length)+" 箇所）。"+$cr
			$report:=$report+$result.found.join($cr)+$cr+$cr
			$report:=$report+"区間を限ってエラー処理メソッドを動かしたいときは、ON ERR CALL の代わりに ELC_OnErrCall を使うと、"
			$report:=$report+"エラーの回収を続けたまま、指定したメソッドを実行できます（ELC_OnErrCall(\"\") で取り消し）。"
		End if 
End case 

If (Application type:C494#4D Server:K5:6)
	ELC_ShowText("ログ収集コンポーネントのインストール"; $report)
End if 
