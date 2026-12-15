# 開発とリリース

ログ収集コンポーネント（ErrorLogCollector）を開発・リリースする人向けのドキュメントです。使い方は [README.md](README.md)、インストールの手順は [INSTALL.md](INSTALL.md)、テストの手順は [TESTING.md](TESTING.md) を参照してください。

## 開発のルール

- **コンポーネントの編集は 4D 20.x で行います。** 21.x で開いて保存すると、20.x で開けなくなるおそれがあります。21.x では動作の確認だけにします。
- **4D 21.x の対象データベースから、コンポーネントのコードを編集しないでください。** 20 R9 以降は、ソースのコンポーネントをホストから編集できますが、配布元とずれる原因になります。
- コードは 4D 20.x で動く書き方にします（20 R 以降の機能は使いません）。
- コマンドは番号付き（トークン付き）で保存する方針です（20 R7 以降で名前が変わったコマンドに備えるため）。4D の環境設定「Include tokens in project source files」（プロジェクトのソースファイルにトークンを含める）で切り替わり、`.4DProject` の `"tokenizedText"` に反映されます。
  - トークンがないと、名前の変わったコマンドを 4D 21.x が解決できず、「プロジェクトメソッドが見つかりません」(-10508) になります。0.3.0 までは `tokenizedText` が `false` のままで、4D 21.2 では `Get process activity`（サーバー側のクライアントの特定と管理画面の一覧）、`PROCESS PROPERTIES`（プロセス名）、`GET MEMORY STATISTICS`（メモリ統計）が動いていませんでした。
  - トークンの番号は手で書きません。4D 20.x で開いて保存し直すと、4D が付けます。
  - トークンのないコマンドは `Scripts/check-tokens.sh`（Windows は `.bat`）で洗い出せます。調べるのは `Scripts/renamed-commands.txt` に書いたコマンド（20 R7 以降で名前が変わったもの）です。`-v` を付けると、トークンが 1 つもないメソッドの一覧も出します。終了コードは、問題がなければ 0、見つかれば 1 です。
  - すべてのメソッドを番号付きにする手順（4D で確かめてから確定します）:
    1. 4D 20.x でコンポーネントを開き、環境設定の「プロジェクトのソースファイルにトークンを含める」をオンにする。`.4DProject` の `"tokenizedText"` が `true` になったことを確かめる。
    2. メソッドエディターのウィンドウをすべて閉じてから、開発用メソッド `__ResaveAllMethods` を実行する。すべてのメソッド（フォームメソッド・オブジェクトメソッドを含む）を `METHOD GET CODE` / `METHOD SET CODE` で保存し直し、結果をアラートとクリップボードに出す。設定がオフのときは何もしない。`__ResaveAllMethods` 自身とエラー処理の `__ResaveAllMethods_Err` は対象外なので、この 2 つは手で開いて保存し直す。
    3. `Scripts/check-tokens.sh` で、トークンのないコマンドが残っていないことを確かめる。
- コードを直したら、4D 20.x と 21.x の両方で構文チェックを行います。
- 変更を行ったら、[`CHANGELOG.md`](CHANGELOG.md) の現在のバージョン（0.3.3）の節に記録します。
- **コンポーネントのソースを直したら、`Scripts/copy-to-testhost.sh`（Windows は `.bat`）で `ELCTestHost/Components` をそろえ、ソースとコピーを一緒にコミットします。** テスト用の対象データベースは `Components` のコピーを読み込むので、そろえないと古いコードで動きます。

## リリースの手順

1. `ELC_Version` が返すバージョン番号を更新し、[`CHANGELOG.md`](CHANGELOG.md) に変更点を書きます。`Scripts/copy-to-testhost` で `ELCTestHost/Components` もそろえます。
2. `Scripts/make-release-zip.sh`（Windows は `.bat`）で `build/4D-TOOL-ErrorLogCollector.zip` を作ります。
3. GitHub でバージョン番号と同じタグ（例 `0.2.0`。`v` は付けない）のリリースを作り、ZIP を添付します。
