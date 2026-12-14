//%attributes = {"invisible":true,"lang":"en"}
// サーバー側の保存先フォルダ（ホストのデータベースフォルダ/ErrorLogCollector）を返す。
// サーバー上で実行されるメソッドからだけ呼ぶ。
#DECLARE()->$root : 4D:C1709.Folder

$root:=Folder:C1567(fk database folder:K87:14; *).folder("ErrorLogCollector")
If (Not:C34($root.exists))
	$root.create()
End if 
