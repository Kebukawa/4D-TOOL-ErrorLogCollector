//%attributes = {}
// テスト用: 文法の誤った式を EXECUTE FORMULA で実行する（シンタックスエラー）
EXECUTE FORMULA("1+2+\"A\"+3")s
ALERT("エラーのあと、処理が続きました（「続行」が選ばれました）。")
