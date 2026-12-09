//%attributes = {}
// テスト用: 存在しないメソッドを EXECUTE FORMULA で呼ぶ
EXECUTE FORMULA("TEST_NoSuchMethod")
ALERT("エラーのあと、処理が続きました（「続行」が選ばれました）。")
