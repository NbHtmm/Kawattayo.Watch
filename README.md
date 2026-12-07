# 更新監視・差分収集

Windows x64 と .NET 10 SDK。共有コードは shared サブモジュールでコミットを固定します。

    git submodule update --init
    dotnet build Kawattayo.Watch.csproj -c Release
    dotnet publish Kawattayo.Watch.csproj -c Release -r win-x64 -p:PublishAot=true -p:KawattayoLocalRestore=true -o build/publish

配布時はアプリごとに別のフォルダーへ置いてください。設定・データは実行ファイルの隣に保存します。
