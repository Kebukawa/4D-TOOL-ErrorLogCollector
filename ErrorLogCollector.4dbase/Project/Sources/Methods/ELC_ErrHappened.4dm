//%attributes = {"invisible":true,"lang":"en"}
// ELC_ErrReset のあとにコンポーネント内でエラーが起きたかを返す
#DECLARE()->$happened : Boolean

$happened:=ELC_errFlag
