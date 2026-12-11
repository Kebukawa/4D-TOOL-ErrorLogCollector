//%attributes = {"invisible":true,"lang":"en"}
// セッションID（Generate UUID の32桁）として正しいかを返す
#DECLARE($id : Text)->$valid : Boolean

$valid:=Match regex:C1019("^[A-Fa-f0-9]{32}$"; $id)
