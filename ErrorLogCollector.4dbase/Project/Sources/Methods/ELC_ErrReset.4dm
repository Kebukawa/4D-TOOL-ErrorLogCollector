//%attributes = {"invisible":true}
// コンポーネント内のエラー状態をリセットし、このプロセスにコンポーネント用のエラー処理を設定する。
// コンポーネントの処理の入口（ワーカー、サーバー側メソッド、管理画面）で最初に呼ぶ。

var ELC_errFlag : Boolean
var ELC_lastErr : Object
var ELC_errList : Collection
var ELC_inErrLog : Boolean

ELC_errFlag:=False
ELC_lastErr:=Null
ELC_errList:=New collection
ELC_inErrLog:=False
ON ERR CALL("ELC_ComponentErr"; ek local)
