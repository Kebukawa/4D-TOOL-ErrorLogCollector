//%attributes = {"invisible":true,"executedOnServer":true,"lang":"en"}
// [サーバー上で実行] ログファイルの一部（圧縮済み）を受け取り、指定の位置に書き足して元のファイルを復元する。
// 既に受け取っている部分が届いた場合は何もしない（重複は無害）。間が空く位置は受け付けない。
#DECLARE($sessionId : Text; $name : Text; $offset : Real; $data : Blob; $digest : Text)->$result : Object

var $folder : 4D:C1709.Folder
var $file : 4D:C1709.File
var $handle : 4D:C1709.FileHandle
var $size : Real
var $compressed; $expandedSize : Integer

ELC_ErrReset
$result:=New object:C1471("ok"; False:C215; "error"; ""; "size"; 0)

Case of 
	: (Not:C34(ELC_IsSessionId($sessionId)))
		$result.error:="セッションIDが正しくありません"
	: (Not:C34(ELC_IsLogName($name)))
		$result.error:="ファイル名が正しくありません: "+$name
	Else 
		$folder:=ELC_S_SessionFolder($sessionId).folder("files")
		If (Not:C34($folder.exists))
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
				$result.ok:=True:C214
			: ($offset>$size)
				$result.error:="受信済みのサイズと位置が合いません"
			Else 
				BLOB PROPERTIES:C536($data; $compressed; $expandedSize)
				If ($compressed#Is not compressed:K22:11)
					EXPAND BLOB:C535($data)
				End if 
				If (Generate digest:C1147($data; SHA256 digest:K66:4)#$digest)
					$result.error:="データのハッシュが一致しません"
				Else 
					If (Not:C34($file.exists))
						$file.create()
					End if 
					$handle:=$file.open("append")
					$handle.writeBlob($data)
					$handle:=Null:C1517
					$size:=$file.size
					$result.ok:=Not:C34(ELC_ErrHappened)
					If (Not:C34($result.ok))
						$result.error:=ELC_ErrText
					End if 
				End if 
		End case 
		$result.size:=$size
End case 
