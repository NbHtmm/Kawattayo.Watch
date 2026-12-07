# かわったよ

ファイルの更新監視と差分収集。

[取扱説明書](docs/user/README.md) · [開発仕様](docs/developer/architecture.md)

## ソースを取得する

```powershell
git clone --recurse-submodules https://github.com/NbHtmm/Kawattayo.Watch.git
cd Kawattayo.Watch
```

すでに通常の `git clone` で取得した場合は、アプリのフォルダーで `git submodule update --init --recursive` を実行してください。アプリと共通ライブラリの ToolCore の両方にアクセス権が必要です。

## ビルドと試験

Windows x64、.NET 10 SDK、PowerShell 7 が必要です。Native AOTの配布には、Visual Studio Build Tools の C++ ビルドツールと Windows SDK も必要です。

```powershell
dotnet test tests/Unit/Kawattayo.Watch.Tests.csproj -c Release -p:KawattayoLocalRestore=true
pwsh -File tests/Integration/Run-Tests.ps1
pwsh -File tool/build.ps1 -OutputDirectory build/publish
```

出力先には未作成のフォルダーを指定してください。他アプリのリポジトリは不要です。共通コードは `shared` の固定コミットを使用します。
