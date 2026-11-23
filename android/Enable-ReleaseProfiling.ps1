param(
    [Parameter(Mandatory = $true)]
    [string] $AndroidStudioProject
)

$appDirectory = Join-Path $AndroidStudioProject 'app'
$buildFile = Join-Path $appDirectory 'build.gradle'
if (-not (Test-Path -LiteralPath $buildFile)) {
    throw "No app/build.gradle found under $AndroidStudioProject"
}

$content = Get-Content -LiteralPath $buildFile -Raw
$releaseStart = "        release {"
if (-not $content.Contains($releaseStart)) {
    throw 'The generated release build type was not found.'
}

$oldHook = "apply from: 'ProfileBuild.gradle'"
$content = $content.Replace($oldHook, '').TrimEnd()

if (-not $content.Contains('profileable = true')) {
    $needle = "            debuggable false"
    $replacement = "            debuggable false`r`n            profileable = true`r`n            ndk { debugSymbolLevel = 'none' }"
    if (-not $content.Contains($needle)) {
        throw 'The generated release debuggable setting was not found.'
    }
    $content = $content.Replace($needle, $replacement)
}

[System.IO.File]::WriteAllText($buildFile, $content + "`r`n")
$oldFragment = Join-Path $appDirectory 'ProfileBuild.gradle'
if (Test-Path -LiteralPath $oldFragment) {
    Remove-Item -LiteralPath $oldFragment
}

Write-Host "Release profiling enabled in $buildFile"
