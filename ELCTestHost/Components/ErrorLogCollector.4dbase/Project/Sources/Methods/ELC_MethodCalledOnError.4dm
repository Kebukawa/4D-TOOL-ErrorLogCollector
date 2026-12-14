//%attributes = {"shared":true,"lang":"en"}
// このプロセスで ELC_OnErrCall により指定されているメソッド名を返す（指定がなければ ""）。
// 4D の Method called on error に当たる。指定を退避して、あとで ELC_OnErrCall で戻すときに使う。
#DECLARE()->$method : Text

ELC_TrapVars
$method:=ELC_trapMethod
