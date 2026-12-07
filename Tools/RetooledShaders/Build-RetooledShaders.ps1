[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string] $UnityEditor,

    [Parameter(Mandatory = $true)]
    [string] $OutputDirectory
)

$ErrorActionPreference = 'Stop'
$repository = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$editor = (Resolve-Path -LiteralPath $UnityEditor).Path
if ((Get-Item -LiteralPath $editor).VersionInfo.ProductVersion -notlike '6000.7.0b11*9a8d8be46479*') {
    throw 'Use the Unity 6000.7.0b11 (9a8d8be46479) editor used by KSP Retooled.'
}

$output = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputDirectory)
$project = Join-Path $output 'UnityProject'
if (Test-Path -LiteralPath $project) {
    throw "Choose a fresh output directory to avoid reusing generated Unity assets: $project"
}
$assets = Join-Path $project 'Assets'
$editorAssets = Join-Path $assets 'Editor'
$packages = Join-Path $project 'Packages'
$settings = Join-Path $project 'ProjectSettings'
New-Item -ItemType Directory -Path $editorAssets, $packages, $settings -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BuildBundles.cs') -Destination $editorAssets
Set-Content -LiteralPath (Join-Path $settings 'ProjectVersion.txt') -Encoding Ascii -Value @(
    'm_EditorVersion: 6000.7.0b11'
    'm_EditorVersionWithRevision: 6000.7.0b11 (9a8d8be46479)'
)
$sourceAssets = Join-Path $repository 'FreeIva_Unity/Assets'
foreach ($folder in 'ForBundle', 'XML') {
    Copy-Item -LiteralPath (Join-Path $sourceAssets $folder) -Destination $assets -Recurse
}
Set-Content -LiteralPath (Join-Path $packages 'manifest.json') -Encoding Ascii -Value (
    '{"dependencies":{"com.unity.modules.assetbundle":"1.0.0","com.unity.modules.particlesystem":"1.0.0"}}'
)
$log = Join-Path $output 'unity-build.log'
$arguments = "-batchmode -nographics -quit -projectPath `"$project`" -executeMethod BuildBundles.Run -logFile `"$log`""
$build = Start-Process -FilePath $editor -ArgumentList $arguments -WorkingDirectory $project -WindowStyle Hidden -Wait -PassThru
if ($build.ExitCode -ne 0 -or !(Select-String -Quiet -LiteralPath $log -SimpleMatch 'RETOOLED_BUNDLES_BUILT')) {
    throw "Unity did not complete the build. See $log"
}
$destination = Join-Path $output 'GameData/FreeIva'
New-Item -ItemType Directory -Path $destination -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $output 'Bundles/freeiva.assetbundle') -Destination (
    Join-Path $destination 'FreeIva.assetbundle'
) -Force
Write-Output "Retooled bundles are ready under $(Join-Path $output 'GameData')."
