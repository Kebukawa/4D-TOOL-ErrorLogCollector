//%attributes = {"invisible":true,"lang":"en"}
// ELC_OnErrCall で使うプロセス変数を、このプロセスでまだ使っていなければ初期化する。
// ・ELC_trapMethod: ELC_OnErrCall で指定されたメソッド名（"" なら指定なし）
// ・ELC_inTrap: 指定されたメソッドを実行中なら True（そのメソッドの中のエラーで、再び実行しないための目印）
// プロセス変数なので、値はプロセスごとに分かれ、プロセスが終わると消える。

If (Undefined:C82(ELC_trapMethod))
	ELC_trapMethod:=""
End if 
If (Undefined:C82(ELC_inTrap))
	ELC_inTrap:=False:C215
End if 
