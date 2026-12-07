# データの取り込み

更新監視と差分収集の設定・状態を取り込みます。監視先や外部ツールの場所が変わった場合は指定し直してください。

1. 元のアプリを通知領域からも終了し、データをバックアップします。
2. PowerShell 7 で `Copy-LegacyData.ps1` を実行し、元の EXE がある場所と、まだ存在しない保存先を指定します。元のファイルは変更しません。

   ```powershell
   .\Copy-LegacyData.ps1 -LegacyDirectory 'C:\SourceApp' -Destination 'C:\ImportedApp'
   ```

3. 出力先にこのアプリの配布ファイルを置いて起動します。データや設定を上書きしないでください。
