//%attributes = {"invisible":true}
// フォルダの中のログファイルを、サーバーが受け取っていない位置から送る。
// 閉じたファイルは、サーバー側の復元結果とハッシュが一致したらローカルから削除する。
// $active: 4Dが書き込み中のファイル名（削除しない）
#DECLARE($sessionId : Text; $folder : 4D.Folder; $active : Collection) -> $result : Object

var $sizes; $map; $put : Object
var $file : 4D.File
var $handle : 4D.FileHandle
var $name; $digest : Text
var $remote; $length; $count; $chunk : Real
var $data; $content : Blob

ELC_ErrReset
$result:=New object("ok"; True; "error"; ""; "sent"; 0; "deleted"; 0)
$chunk:=1048576
If (Storage.ELC#Null)
	If (Num(Storage.ELC.chunkSize)>0)
		$chunk:=Num(Storage.ELC.chunkSize)
	End if
End if

$sizes:=ELC_Srv_Sizes($sessionId)
$sizes:=ELC_Obj($sizes)
If (ELC_ErrHappened)
	$result.ok:=False
	$result.error:="サーバーに接続できません: "+ELC_ErrText
Else
	If (Not(Bool($sizes.ok)))
		$result.ok:=False
		$result.error:=ELC_Str($sizes.error)
	End if
End if

If ($result.ok)
	$map:=$sizes.sizes
	For each ($file; ELC_LogFiles($folder))
		If ($result.ok && Not(Process aborted))
			$name:=$file.fullName
			$remote:=0
			If ($map[$name]#Null)
				$remote:=Num($map[$name])
			End if
			$handle:=$file.open("read")
			$length:=$handle.getSize()
			While ($result.ok && ($remote<$length) && Not(Process aborted))
				$count:=$length-$remote
				If ($count>$chunk)
					$count:=$chunk
				End if
				$handle.offset:=$remote
				$data:=$handle.readBlob($count)
				$digest:=Generate digest($data; SHA256 digest)
				COMPRESS BLOB($data)
				$put:=ELC_Srv_PutChunk($sessionId; $name; $remote; $data; $digest)
				$put:=ELC_Obj($put)
				Case of 
					: (ELC_ErrHappened)
						$result.ok:=False
						$result.error:="送信できません: "+ELC_ErrText
					: (Not(Bool($put.ok)))
						$result.ok:=False
						$result.error:=$name+": "+ELC_Str($put.error)
					Else 
						$remote:=Num($put.size)
						$result.sent:=$result.sent+$count
				End case 
			End while
			$handle:=Null
			
			// 閉じたファイルを送り終えたら、サーバー側と一致することを確かめて削除する
			If ($result.ok && ($remote>=$length) && ($active.indexOf($name)<0))
				$content:=$file.getContent()
				If (Generate digest($content; SHA256 digest)=ELC_Srv_FileDigest($sessionId; $name))
					$file.delete()
					$result.deleted:=$result.deleted+1
				End if
			End if
		End if
	End for each
End if
