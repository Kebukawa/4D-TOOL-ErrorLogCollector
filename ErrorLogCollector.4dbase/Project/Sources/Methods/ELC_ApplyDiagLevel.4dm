//%attributes = {"invisible":true}
// 設定の文字（error / warn / info / debug / trace）で診断ログのレベルを設定する
#DECLARE($level : Text)

Case of 
	: ($level="error")
		SET DATABASE PARAMETER(Diagnostic log level; Log error)
	: ($level="warn")
		SET DATABASE PARAMETER(Diagnostic log level; Log warn)
	: ($level="debug")
		SET DATABASE PARAMETER(Diagnostic log level; Log debug)
	: ($level="trace")
		SET DATABASE PARAMETER(Diagnostic log level; Log trace)
	Else 
		SET DATABASE PARAMETER(Diagnostic log level; Log info)
End case 
