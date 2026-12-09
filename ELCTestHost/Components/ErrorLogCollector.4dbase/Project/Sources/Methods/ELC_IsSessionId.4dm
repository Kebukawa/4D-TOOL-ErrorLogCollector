//%attributes = {"invisible":true}
// セッションID（Generate UUID の32桁）として正しいかを返す
#DECLARE($id : Text) -> $valid : Boolean

$valid:=Match regex("^[A-Fa-f0-9]{32}$"; $id)
