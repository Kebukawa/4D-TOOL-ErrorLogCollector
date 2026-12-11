//%attributes = {"invisible":true,"lang":"en"}
// フォルダの中のログファイルを、サーバーが受け取っていない位置から送る。
// 閉じたファイルは、サーバー側の復元結果とハッシュが一致したらローカルから削除する。
// $active: 4Dが書き込み中のファイル名（削除しない）
#DECLARE($sessionId : Text; $folder : 4D:C1709.Folder; $active : Collection)->$result : Object

var $sizes; $map; $put : Object
var $file : 4D:C1709.File
var $handle : 4D:C1709.FileHandle
var $name; $digest : Text
var $remote; $length; $count; $chunk : Real
var $data; $content : Blob

ELC_ErrReset
$result:=New object:C1471("ok"; True:C214; "error"; ""; "sent"; 0; "deleted"; 0)
$chunk:=1048576
If (Storage:C1525.ELC#Null:C1517)
	If (Num:C11(Storage:C1525.ELC.chunkSize)>0)
		$chunk:=Num:C11(Storage:C1525.ELC.chunkSize)
	End if 
End if 

$sizes:=ELC_Srv_Sizes($sessionId)
$sizes:=ELC_Obj($sizes)
If (ELC_ErrHappened)
	$result.ok:=False:C215
	$result.error:="サーバーに接続できません: "+ELC_ErrText
Else 
	If (Not:C34(Bool:C1537($sizes.ok)))
		$result.ok:=False:C215
		$result.error:=ELC_Str($sizes.error)
	End if 
End if 

If ($result.ok)
	$map:=$sizes.sizes
	For each ($file; ELC_LogFiles($folder))
		If ($result.ok && Not:C34(Process aborted:C672))
			$name:=$file.fullName
			$remote:=0
			If ($map[$name]#Null:C1517)
				$remote:=Num:C11($map[$name])
			End if 
			$handle:=$file.open("read")
			$length:=$handle.getSize()
			While ($result.ok && ($remote<$length) && Not:C34(Process aborted:C672))
				$count:=$length-$remote
				If ($count>$chunk)
					$count:=$chunk
				End if 
				$handle.offset:=$remote
				$data:=$handle.readBlob($count)
				$digest:=Generate digest:C1147($data; SHA256 digest:K66:4)
				COMPRESS BLOB:C534($data)
				$put:=ELC_Srv_PutChunk($sessionId; $name; $remote; $data; $digest)
				$put:=ELC_Obj($put)
				Case of 
					: (ELC_ErrHappened)
						$result.ok:=False:C215
						$result.error:="送信できません: "+ELC_ErrText
					: (Not:C34(Bool:C1537($put.ok)))
						$result.ok:=False:C215
						$result.error:=$name+": "+ELC_Str($put.error)
					Else 
						$remote:=Num:C11($put.size)
						$result.sent:=$result.sent+$count
				End case 
			End while 
			$handle:=Null:C1517
			
			// 閉じたファイルを送り終えたら、サーバー側と一致することを確かめて削除する
			If ($result.ok && ($remote>=$length) && ($active.indexOf($name)<0))
				$content:=$file.getContent()
				If (Generate digest:C1147($content; SHA256 digest:K66:4)=ELC_Srv_FileDigest($sessionId; $name))
					$file.delete()
					$result.deleted:=$result.deleted+1
				End if 
			End if 
		End if 
	End for each 
End if 
