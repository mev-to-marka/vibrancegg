param(
    [switch] $BuildDependencies,
    [string] $Dependencies = (Join-Path $env:LOCALAPPDATA 'VibranceGG\BuildDependencies')
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

function Receive-VerifiedFile {
    param([string] $Url, [string] $Sha256, [string] $Target)
    if ((Test-Path -LiteralPath $Target) -and
        ((Get-FileHash -LiteralPath $Target -Algorithm SHA256).Hash -eq $Sha256)) { return }
    $staged = $Target + '.' + [Guid]::NewGuid().ToString('N') + '.tmp'
    try {
        Invoke-WebRequest -UseBasicParsing -Uri $Url -OutFile $staged
        if ((Get-FileHash -LiteralPath $staged -Algorithm SHA256).Hash -ne $Sha256) {
            throw "Unexpected SHA-256 for $Url."
        }
        Move-Item -LiteralPath $staged -Destination $Target -Force
    } finally {
        if (Test-Path -LiteralPath $staged) { Remove-Item -LiteralPath $staged }
    }
}

$runtime = Join-Path $PSScriptRoot 'fx\runtime'
$starter = Join-Path $PSScriptRoot 'fx\starter'
$cache = Join-Path $env:LOCALAPPDATA 'VibranceGG\Downloads'
New-Item -ItemType Directory -Path $runtime,$starter,$cache -Force | Out-Null
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$installer = Join-Path $cache 'ReShade_Setup_6.8.0.exe'
Receive-VerifiedFile 'https://reshade.me/downloads/ReShade_Setup_6.8.0.exe' '207AEA16205FBF952BC8FE1879966672454CF04002E7AD34237C7990A5B3C0B4' $installer
$payload = [IO.File]::ReadAllBytes($installer)
# The checksum pins this installer and the start of its appended ZIP.
$zipOffset = 152576
$stream = [IO.MemoryStream]::new($payload, $zipOffset, $payload.Length - $zipOffset, $false)
$archive = [IO.Compression.ZipArchive]::new($stream, [IO.Compression.ZipArchiveMode]::Read)
$dll = Join-Path $runtime 'ReShade64.dll'
$stagedDll = $dll + '.' + [Guid]::NewGuid().ToString('N') + '.tmp'
try {
    $entry = $archive.GetEntry('ReShade64.dll')
    if (!$entry) { throw 'The ReShade x64 runtime is missing from the installer.' }
    [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $stagedDll)
    if ((Get-FileHash -LiteralPath $stagedDll -Algorithm SHA256).Hash -ne
        'B2945C29E7095491A901746B400E58DB9B1592AB092BACF2A888CE37F02D08DA') {
        throw 'The extracted ReShade DLL did not match its expected SHA-256.'
    }
    Move-Item -LiteralPath $stagedDll -Destination $dll -Force
} finally {
    $archive.Dispose()
    $stream.Dispose()
    if (Test-Path -LiteralPath $stagedDll) { Remove-Item -LiteralPath $stagedDll }
}

$shaderRoot = 'https://raw.githubusercontent.com/crosire/reshade-shaders/fd0022170615ce0d8162d219bff07232fa6dd84f/Shaders'
Receive-VerifiedFile "$shaderRoot/ReShade.fxh" '6DABFBBAF968C3871905D2EA17F96572FF7B1CEC01310B5D0E5252B66B30174F' (Join-Path $starter 'ReShade.fxh')
Receive-VerifiedFile "$shaderRoot/ReShadeUI.fxh" '78ADF672DF47460297EB9FE6DD238D2AAFA24510B52B84FEB1A745DFF70EB901' (Join-Path $starter 'ReShadeUI.fxh')

if ($BuildDependencies) {
    New-Item -ItemType Directory -Path $Dependencies -Force | Out-Null
    $headers = Join-Path $cache 'reshade-v6.8.0-source.zip'
    Receive-VerifiedFile 'https://codeload.github.com/crosire/reshade/zip/refs/tags/v6.8.0' '936D3E9CC0506F16E635266299F43A6B9DB49023AF1573FAE572195506E5B764' $headers
    $headersArchive = [IO.Compression.ZipFile]::OpenRead($headers)
    $include = Join-Path $Dependencies 'reshade-6.8.0\include'
    try {
        New-Item -ItemType Directory -Path $include -Force | Out-Null
        foreach ($item in $headersArchive.Entries) {
            if ($item.FullName -match '^reshade-6\.8\.0/include/([a-zA-Z0-9_.-]+\.hpp)$') {
                $destination = Join-Path $include $Matches[1]
                [IO.Compression.ZipFileExtensions]::ExtractToFile($item, $destination, $true)
            }
        }
    } finally { $headersArchive.Dispose() }
    if (!(Test-Path -LiteralPath (Join-Path $include 'reshade.hpp'))) { throw 'ReShade API headers are missing.' }
    Receive-VerifiedFile 'https://raw.githubusercontent.com/nlohmann/json/v3.12.0/single_include/nlohmann/json.hpp' 'AAF127C04CB31C406E5B04A63F1AE89369FCCDE6D8FA7CDDA1ED4F32DFC5DE63' (Join-Path $Dependencies 'json.hpp')
    Write-Host "C++ build dependencies are available in $Dependencies."
}
Write-Host 'ReShade FX 6.8.0 runtime is ready. Launch Vibrance and open or reload the FX Preview tab.'