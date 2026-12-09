//%attributes = {"invisible":true}
// サーバー側の保存先フォルダ（ホストのデータベースフォルダ/ErrorLogCollector）を返す。
// サーバー上で実行されるメソッドからだけ呼ぶ。
#DECLARE() -> $root : 4D.Folder

$root:=Folder(fk database folder; *).folder("ErrorLogCollector")
If (Not($root.exists))
	$root.create()
End if
