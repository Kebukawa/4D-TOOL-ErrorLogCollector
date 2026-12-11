//%attributes = {"invisible":true,"shared":true,"lang":"en"}
// 対象データベースのエラー処理メソッド ELC_HostErrorHandler から呼ばれる。
// ELC_OnErrCall で指定されたメソッドがあり、そのメソッドを実行中でなければ、名前を返して実行中の目印を立てる。
// それ以外は "" を返し、目印には触れない（指定されたメソッドの中のエラーで、外側の目印を消さないため）。
// 名前が返ったときだけ、呼び出し側はメソッドを実行したあとに ELC_TrapEnd を呼ぶ。
#DECLARE()->$method : Text

ELC_TrapVars
$method:=""
If ((ELC_trapMethod#"") & Not:C34(ELC_inTrap))
	$method:=ELC_trapMethod
	ELC_inTrap:=True:C214
End if 
