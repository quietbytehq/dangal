<#
Builds the Microsoft Store package (.msix) of Dangal from the ordinary Windows export.

  pwsh packaging/msix/build-msix.ps1 -ExportDir build/windows -OutDir dist

Needs the Windows SDK (makeappx.exe and makepri.exe); GitHub's Windows runners have it.
The package is left UNSIGNED on purpose: the Microsoft Store signs it during certification,
so no certificate or secret is involved. It cannot be installed by double-clicking as it is.

-Version is only for tests (an "update" package); normally it comes from project.godot.
#>
param(
  [Parameter(Mandatory = $true)] [string] $ExportDir,
  [Parameter(Mandatory = $true)] [string] $OutDir,
  [string] $Version = ""
)
$ErrorActionPreference = "Stop"
$here = $PSScriptRoot
$repo = (Resolve-Path (Join-Path $here "..\..")).Path

# 1.1.1 in project.godot becomes 1.1.1.0: the Store wants four parts and keeps the last for itself
if (-not $Version) {
  $m = Select-String -Path (Join-Path $repo "project.godot") -Pattern '^config/version="(\d+\.\d+\.\d+)"'
  if (-not $m) { throw "config/version (a.b.c) not found in project.godot" }
  $Version = $m.Matches[0].Groups[1].Value + ".0"
}
if ($Version -notmatch '^\d+\.\d+\.\d+\.0$') { throw "Store package version must look like 1.2.3.0, got '$Version'" }

function Find-SdkTool([string] $name) {
  $root = Join-Path ${env:ProgramFiles(x86)} "Windows Kits\10\bin"
  $hit = Get-ChildItem -Path $root -Filter $name -Recurse -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -match '\\bin\\\d+\.\d+\.\d+\.\d+\\x64\\' } |
    Sort-Object { [version]($_.FullName -replace '^.*\\bin\\(\d+\.\d+\.\d+\.\d+)\\.*$', '$1') } -Descending |
    Select-Object -First 1
  if (-not $hit) { throw "$name not found under $root (is the Windows SDK installed?)" }
  return $hit.FullName
}
$makepri = Find-SdkTool "makepri.exe"
$makeappx = Find-SdkTool "makeappx.exe"
Write-Host "makeappx: $makeappx"

$exe = Join-Path $ExportDir "Dangal.exe"
if (-not (Test-Path $exe)) { throw "No Dangal.exe in '$ExportDir' (export the 'Windows Desktop' preset first)" }

# --- the folder that becomes the package ---------------------------------------------------
$work = Join-Path ([IO.Path]::GetTempPath()) ("dangal-msix-" + [guid]::NewGuid().ToString("N"))
$layout = Join-Path $work "layout"
New-Item -ItemType Directory -Force -Path (Join-Path $layout "Assets") | Out-Null

Copy-Item $exe $layout
# anything else the export put beside the exe (a separate .pck, DLLs); never the console wrapper
$skip = @("Dangal.exe", "Dangal.console.exe", "LICENSE", "NOTICE", "README.md")
Get-ChildItem $ExportDir -File | Where-Object { $skip -notcontains $_.Name } | Copy-Item -Destination $layout
Copy-Item (Join-Path $repo "LICENSE") (Join-Path $layout "LICENSE.txt")
Copy-Item (Join-Path $repo "NOTICE") (Join-Path $layout "NOTICE.txt")
Copy-Item (Join-Path $here "Assets\*.png") (Join-Path $layout "Assets")

$manifest = [IO.File]::ReadAllText((Join-Path $here "AppxManifest.xml"))
if ($manifest -notmatch '@VERSION@') { throw "AppxManifest.xml has no @VERSION@ placeholder" }
$manifestOut = Join-Path $layout "AppxManifest.xml"
[IO.File]::WriteAllText($manifestOut, $manifest.Replace("@VERSION@", $Version), (New-Object Text.UTF8Encoding($false)))

# --- resources.pri: lets Windows pick the sharper .scale-200 / .targetsize-N tile pictures ---
$priConfig = Join-Path $work "priconfig.xml"
& $makepri createconfig /cf $priConfig /dq en-US /pv 10.0.0 /o
if ($LASTEXITCODE -ne 0) { throw "makepri createconfig failed ($LASTEXITCODE)" }
# one resources.pri for everything (the default splits by scale, which is for app bundles)
[xml] $cfg = Get-Content $priConfig
$split = $cfg.resources.SelectSingleNode("packaging")
if ($split) { [void] $cfg.resources.RemoveChild($split) }
$cfg.Save($priConfig)
& $makepri new /pr $layout /cf $priConfig /mn $manifestOut /of (Join-Path $layout "resources.pri") /o
if ($LASTEXITCODE -ne 0) { throw "makepri new failed ($LASTEXITCODE)" }

# --- pack -------------------------------------------------------------------------------------
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$out = Join-Path (Resolve-Path $OutDir).Path "Dangal_${Version}_x64.msix"
& $makeappx pack /d $layout /p $out /o
if ($LASTEXITCODE -ne 0) { throw "makeappx pack failed ($LASTEXITCODE)" }

# --- check what was made ----------------------------------------------------------------------
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [IO.Compression.ZipFile]::OpenRead($out)
try {
  $names = $zip.Entries | ForEach-Object { $_.FullName }
  Write-Host "--- package contents ---"
  $zip.Entries | Sort-Object FullName | ForEach-Object { "{0,12:N0}  {1}" -f $_.Length, $_.FullName } | Write-Host
} finally { $zip.Dispose() }
if ($names -contains "AppxSignature.p7x") { throw "The package is signed; it must be left unsigned for the Store" }
foreach ($need in @("AppxManifest.xml", "Dangal.exe", "resources.pri", "Assets/StoreLogo.png")) {
  if ($names -notcontains $need) { throw "$need is missing from the package" }
}
$size = (Get-Item $out).Length
$hash = (Get-FileHash $out -Algorithm SHA256).Hash.ToLower()
Write-Host ("Built {0}  ({1:N0} bytes, {2:N1} MB, unsigned)" -f $out, $size, ($size / 1MB))
Write-Host "sha256 $hash"
if ($env:GITHUB_OUTPUT) {
  "msix=$out" | Add-Content $env:GITHUB_OUTPUT
  "version=$Version" | Add-Content $env:GITHUB_OUTPUT
}
if ($env:GITHUB_STEP_SUMMARY) {
  @(
    "### Microsoft Store package",
    "",
    "| | |",
    "|---|---|",
    "| File | ``$(Split-Path $out -Leaf)`` |",
    "| Package version | $Version |",
    ("| Size | {0:N0} bytes ({1:N1} MB) |" -f $size, ($size / 1MB)),
    "| SHA-256 | ``$hash`` |",
    "| Signed | no (the Store signs it) |",
    ""
  ) | Add-Content $env:GITHUB_STEP_SUMMARY
}
Remove-Item -Recurse -Force $work
