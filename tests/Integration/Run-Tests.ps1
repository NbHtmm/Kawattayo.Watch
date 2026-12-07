# Run the checkpoint CLI scenarios against an isolated build and temporary data per case.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).ProviderPath
$results = Join-Path $repo ('build/cli-integration-' + [guid]::NewGuid().ToString('N'))
$cli = Join-Path $results 'cli'
$project = Join-Path $PSScriptRoot 'Kawattayo.Sct.csproj'
$settings = Join-Path $PSScriptRoot 'strict.runsettings'

& dotnet publish (Join-Path $repo 'cli/Kawattayo.Cli.csproj') -c Release -r win-x64 -p:KawattayoLocalRestore=true -o $cli
if ($LASTEXITCODE -ne 0) { throw 'CLI publish failed.' }
& dotnet restore $project --locked-mode
if ($LASTEXITCODE -ne 0) { throw 'Integration test restore failed.' }

$cases = @(Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'Features') -Filter '*.feature' |
    Select-String -Pattern '^\s*@(SCT-CLI-\d+)\s*$' | ForEach-Object { $_.Matches[0].Groups[1].Value } |
    Sort-Object -Unique)
if ($cases.Count -eq 0) { throw 'No CLI scenarios were discovered.' }
$previousWork = $env:KAWATTAYO_SCT_WORK
$previousCli = $env:KAWATTAYO_SCT_CLI
$previousFormatter = $env:REQNROLL_FORMATTERS_MESSAGE
try {

    foreach ($case in $cases) {
        $directory = Join-Path $results $case
        [void][IO.Directory]::CreateDirectory($directory)
        $install = Join-Path $directory 'app'
        Copy-Item -LiteralPath $cli -Destination $install -Recurse
        $env:KAWATTAYO_SCT_CLI = Join-Path $install 'Kawattayo-cli.exe'
        $env:KAWATTAYO_SCT_WORK = $directory
        $env:REQNROLL_FORMATTERS_MESSAGE = 'outputFilePath=' + (Join-Path $directory 'cucumber.ndjson')
        & dotnet test $project -c Release --no-restore -p:ReqnrollGenerationTaskFactory=AssemblyTaskFactory --filter "Category=$case" --settings $settings --results-directory $directory --logger 'trx;LogFileName=results.trx'
        if ($LASTEXITCODE -ne 0) { throw "CLI scenario failed: $case. Results: $directory" }
    }
}
finally {
    $env:KAWATTAYO_SCT_WORK = $previousWork
    $env:KAWATTAYO_SCT_CLI = $previousCli
    $env:REQNROLL_FORMATTERS_MESSAGE = $previousFormatter
}
Write-Host "PASS: $($cases.Count) checkpoint CLI scenarios. Results: $results"