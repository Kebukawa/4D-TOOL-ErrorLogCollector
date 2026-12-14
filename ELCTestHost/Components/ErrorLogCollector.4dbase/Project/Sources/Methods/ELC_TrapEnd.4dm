//%attributes = {"invisible":true,"shared":true,"lang":"en"}
// 対象データベースのエラー処理メソッド ELC_HostErrorHandler から呼ばれる。
// ELC_OnErrCall で指定されたメソッドの実行が終わったので、実行中の目印を消す。
// （そのメソッドの中のエラーで「中断」が選ばれたときは、ここまで戻らないため、ELC_OnHostError が目印を消す）

ELC_TrapVars
ELC_inTrap:=False:C215
