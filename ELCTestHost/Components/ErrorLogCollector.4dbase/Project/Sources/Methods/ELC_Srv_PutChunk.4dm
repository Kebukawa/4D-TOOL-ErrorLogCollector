//%attributes = {"invisible":true,"executedOnServer":true}
// [サーバー上で実行] ログファイルの一部（圧縮済み）を受け取り、指定の位置に書き足して元のファイルを復元する。
// 既に受け取っている部分が届いた場合は何もしない（重複は無害）。間が空く位置は受け付けない。
#DECLARE($sessionId : Text; $name : Text; $offset : Real; $data : Blob; $digest : Text) -> $result : Object

var $folder : 4D.Folder
var $file : 4D.File
var $handle : 4D.FileHandle
var $size : Real
var $compressed; $expandedSize : Integer

ELC_ErrReset
$result:=New object("ok"; False; "error"; ""; "size"; 0)

Case of 
	: (Not(ELC_IsSessionId($sessionId)))
		$result.error:="セッションIDが正しくありません"
	: (Not(ELC_IsLogName($name)))
		$result.error:="ファイル名が正しくありません: "+$name
	Else 
		$folder:=ELC_S_SessionFolder($sessionId).folder("files")
		If (Not($folder.exists))
			$folder.create()
		End if
		$file:=$folder.file($name)
		$size:=0
		If ($file.exists)
			$size:=$file.size
		End if
		
		Case of 
			: ($offset<$size)
				// 受信済みの部分。書き込まずに現在のサイズを返す
				$result.ok:=True
			: ($offset>$size)
				$result.error:="受信済みのサイズと位置が合いません"
			Else 
				BLOB PROPERTIES($data; $compressed; $expandedSize)
				If ($compressed#Is not compressed)
					EXPAND BLOB($data)
				End if
				If (Generate digest($data; SHA256 digest)#$digest)
					$result.error:="データのハッシュが一致しません"
				Else 
					If (Not($file.exists))
						$file.create()
					End if
					$handle:=$file.open("append")
					$handle.writeBlob($data)
					$handle:=Null
					$size:=$file.size
					$result.ok:=Not(ELC_ErrHappened)
					If (Not($result.ok))
						$result.error:=ELC_ErrText
					End if
				End if
		End case 
		$result.size:=$size
End case 
