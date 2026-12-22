<#
Sideload test of the Microsoft Store package, meant for a throwaway Windows machine (the CI runner).

  powershell -File packaging/msix/test-msix.ps1 -Msix dist\Dangal_1.1.1.0_x64.msix -OutDir msix-test

The Store package is unsigned and Windows will not install an unsigned package, so this signs
a COPY of it with a self-signed certificate made here and now (subject = the package publisher),
trusts that certificate on this machine only, installs the copy and runs the game from it.
Nothing is kept: no certificate or key leaves the machine, and the real package is not touched.

What it checks, and writes to <OutDir>\result.md:
  - the identity and capabilities in the package's manifest
  - the package installs
  - the installed game plays its built-in CPU-vs-CPU test matches (no window: "--headless -- --smoke")
  - where the game's own files (user://) end up, and that they are still there on the next launch
  - an update to a higher version keeps those files
  - best effort, the machine may have no usable graphics: start it from the Start-menu entry,
    and run the game's screenshot tour with real rendering
Do not run this on a machine you care about: it adds a certificate to the machine's trusted list.
#>
param(
  [Parameter(Mandatory = $true)] [string] $Msix,
  [string] $OutDir = "msix-test"
)
$ErrorActionPreference = "Stop"
$EXPECT_NAME = "QuietByteHQ.Dangal"
$EXPECT_PUBLISHER = "CN=68A22DCF-856A-47F9-BCC7-AE6402326712"
$EXPECT_DISPLAY = "QuietByteHQ"

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$OutDir = (Resolve-Path $OutDir).Path
$Msix = (Resolve-Path $Msix).Path
$tmp = Join-Path ([IO.Path]::GetTempPath()) ("dangal-msix-test-" + [guid]::NewGuid().ToString("N").Substring(0, 8))
New-Item -ItemType Directory -Force -Path $tmp | Out-Null

$rows = New-Object System.Collections.Generic.List[string]
$script:failed = $false
function Note([string] $check, [string] $state, [string] $detail) {
  $clean = ($detail -replace '\|', '/' -replace "\r?\n", ' ')
  $rows.Add("| $check | $state | $clean |")
  Write-Host "CHECK [$state] $check - $clean"
  if ($state -eq "FAIL") { $script:failed = $true }
}
function Find-SdkTool([string] $name) {
  $root = Join-Path ${env:ProgramFiles(x86)} "Windows Kits\10\bin"
  $hit = Get-ChildItem -Path $root -Filter $name -Recurse -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -match '\\bin\\\d+\.\d+\.\d+\.\d+\\x64\\' } |
    Sort-Object { [version]($_.FullName -replace '^.*\\bin\\(\d+\.\d+\.\d+\.\d+)\\.*$', '$1') } -Descending |
    Select-Object -First 1
  if (-not $hit) { throw "$name not found under $root" }
  return $hit.FullName
}
Add-Type -AssemblyName System.IO.Compression.FileSystem
function Read-Manifest([string] $path) {
  $zip = [IO.Compression.ZipFile]::OpenRead($path)
  try {
    $reader = New-Object IO.StreamReader($zip.GetEntry("AppxManifest.xml").Open())
    try { return [xml] $reader.ReadToEnd() } finally { $reader.Dispose() }
  } finally { $zip.Dispose() }
}
function Wait-GameExit([int] $seconds) {
  for ($i = 0; $i -lt $seconds; $i += 2) {
    if (-not (Get-Process -Name "Dangal" -ErrorAction SilentlyContinue)) { return $true }
    Start-Sleep -Seconds 2
  }
  return $false
}
function Stop-Game { Get-Process -Name "Dangal" -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue; Start-Sleep -Seconds 2 }
function Save-Screen([string] $path) {
  Add-Type -AssemblyName System.Windows.Forms, System.Drawing
  $b = [System.Windows.Forms.SystemInformation]::VirtualScreen
  $bmp = New-Object System.Drawing.Bitmap $b.Width, $b.Height
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.CopyFromScreen($b.Left, $b.Top, 0, 0, $bmp.Size)
  $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose(); $bmp.Dispose()
}

# Small JPEG of several pictures side by side (or of one picture, shrunk).
function Save-Sheet([string[]] $files, [string] $path, [int] $cols, [int] $w, [int] $h) {
  Add-Type -AssemblyName System.Drawing
  $lines = [int] [math]::Ceiling($files.Count / $cols)
  $bmp = New-Object System.Drawing.Bitmap ($cols * $w), ($lines * $h)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.Clear([System.Drawing.Color]::Black)
  for ($i = 0; $i -lt $files.Count; $i++) {
    $img = [System.Drawing.Image]::FromFile($files[$i])
    $g.DrawImage($img, ($i % $cols) * $w, [int] [math]::Floor($i / $cols) * $h, $w, $h)
    $img.Dispose()
  }
  $codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq "image/jpeg" }
  $quality = New-Object System.Drawing.Imaging.EncoderParameters 1
  $quality.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality), ([long] 68)
  $bmp.Save($path, $codec, $quality)
  $g.Dispose(); $bmp.Dispose()
}
# Pictures are also printed into the job log as text (base64 of a JPEG between SHEET_BEGIN_x and
# SHEET_END_x), like the screenshot tour in release.yml: artifact downloads may be blocked for reviewers.
function Print-Picture([string] $label, [string] $path) {
  $text = [Convert]::ToBase64String([IO.File]::ReadAllBytes($path))
  Write-Host "SHEET_BEGIN_$label"
  for ($i = 0; $i -lt $text.Length; $i += 2000) { Write-Host $text.Substring($i, [math]::Min(2000, $text.Length - $i)) }
  Write-Host "SHEET_END_$label"
}

Write-Host ("Machine: " + (Get-CimInstance Win32_OperatingSystem).Caption + " " + [Environment]::OSVersion.Version)

# ---- 1. what the package says about itself ---------------------------------------------------
$man = Read-Manifest $Msix
$id = $man.Package.Identity
$caps = @($man.Package.Capabilities.ChildNodes | Where-Object { $_.NodeType -eq "Element" } | ForEach-Object { $_.GetAttribute("Name") })
$app = $man.Package.Applications.Application
$facts = "Name=$($id.Name); Publisher=$($id.Publisher); PublisherDisplayName=$($man.Package.Properties.PublisherDisplayName); Version=$($id.Version); DisplayName=$($man.Package.Properties.DisplayName); Executable=$($app.Executable); EntryPoint=$($app.EntryPoint); Capabilities=$($caps -join ',')"
$ok = ($id.Name -eq $EXPECT_NAME) -and ($id.Publisher -eq $EXPECT_PUBLISHER) -and
  ($man.Package.Properties.PublisherDisplayName -eq $EXPECT_DISPLAY) -and ($id.Version -match '^\d+\.\d+\.\d+\.0$') -and
  ($man.Package.Properties.DisplayName -eq "Dangal") -and ($app.Executable -eq "Dangal.exe") -and
  ($app.EntryPoint -eq "Windows.FullTrustApplication") -and (($caps -join ',') -eq "runFullTrust")
Note "Manifest identity and capabilities" $(if ($ok) { "PASS" } else { "FAIL" }) $facts

# ---- 2. throwaway certificate, signed copy, install ------------------------------------------
$pkg = $null
try {
  $signtool = Find-SdkTool "signtool.exe"
  $cert = New-SelfSignedCertificate -Type Custom -Subject $id.Publisher -KeyUsage DigitalSignature `
    -FriendlyName "Dangal CI sideload test (throwaway)" -CertStoreLocation "Cert:\CurrentUser\My" `
    -TextExtension @("2.5.29.37={text}1.3.6.1.5.5.7.3.3", "2.5.29.19={text}") -NotAfter (Get-Date).AddDays(2)
  $cer = Join-Path $tmp "test.cer"
  Export-Certificate -Cert $cert -FilePath $cer | Out-Null
  Import-Certificate -FilePath $cer -CertStoreLocation "Cert:\LocalMachine\TrustedPeople" | Out-Null
  $signed = Join-Path $tmp "signed-copy.msix"
  Copy-Item $Msix $signed
  & $signtool sign /fd SHA256 /sha1 $cert.Thumbprint $signed
  if ($LASTEXITCODE -ne 0) { throw "signtool failed ($LASTEXITCODE)" }
  Add-AppxPackage -Path $signed
  $pkg = Get-AppxPackage -Name $id.Name
  if (-not $pkg) { throw "Add-AppxPackage returned but the package is not listed" }
  Note "Install (signed copy, throwaway test certificate)" "PASS" "$($pkg.PackageFullName) in $($pkg.InstallLocation)"
} catch {
  Note "Install (signed copy, throwaway test certificate)" "FAIL" $_.Exception.Message
}

if ($pkg) {
  $family = $pkg.PackageFamilyName
  $exe = Join-Path $pkg.InstallLocation "Dangal.exe"
  $dataPackaged = Join-Path $env:LOCALAPPDATA "Packages\$family\LocalCache\Roaming\Godot\app_userdata\Dangal"
  $dataPlain = Join-Path $env:APPDATA "Godot\app_userdata\Dangal"
  function Data-Dir { foreach ($d in @($dataPackaged, $dataPlain)) { if (Test-Path $d) { return $d } }; return $null }
  function Log-With([string] $needle) {
    $d = Data-Dir
    if (-not $d -or -not (Test-Path (Join-Path $d "logs"))) { return $null }
    $hit = Get-ChildItem (Join-Path $d "logs") -Filter "*.log" | Select-String -SimpleMatch $needle -List | Select-Object -First 1
    if ($hit) { return $hit.Path } else { return $null }
  }
  function Run-InPackage([string] $arguments) {
    Invoke-CommandInDesktopPackage -PackageFamilyName $family -AppId "Dangal" -Command $exe -Args $arguments
  }

  # ---- 3. play the built-in test matches, inside the package ---------------------------------
  $smokeOk = $false
  try {
    Run-InPackage "--headless --audio-driver Dummy -- --smoke"
    Start-Sleep -Seconds 5
    $exited = Wait-GameExit 300
    if (-not $exited) { Stop-Game }
    $log = Log-With "SMOKE PASSED"
    if ($log) {
      $smokeOk = $true
      $stages = @(Select-String -Path $log -SimpleMatch "SMOKE stage").Count
      Note "Test matches from the installed package (no window)" "PASS" "CPU vs CPU on $stages stages plus the boss fight, then 'SMOKE PASSED'; log $log"
    } else {
      Note "Test matches from the installed package (no window)" "FAIL" "no 'SMOKE PASSED' in the game log (game exited by itself: $exited; data folder: $(Data-Dir))"
    }
  } catch {
    Note "Test matches from the installed package (no window)" "FAIL" $_.Exception.Message
  }

  # ---- 4. where the game's files went ----------------------------------------------------------
  $data = Data-Dir
  if ($data) {
    $where = if ($data -eq $dataPackaged) { "the package's own private folder (virtualized AppData)" } else { "the ordinary AppData folder (NOT virtualized on this Windows)" }
    # anything in the install folder that did not come out of the package was written there by the game
    $zip = [IO.Compression.ZipFile]::OpenRead($signed)
    $shipped = @($zip.Entries | ForEach-Object { [uri]::UnescapeDataString($_.FullName).Replace('/', '\') })
    $zip.Dispose()
    $beside = @(Get-ChildItem $pkg.InstallLocation -Recurse -File | ForEach-Object { $_.FullName.Substring($pkg.InstallLocation.Length + 1) } |
      Where-Object { ($shipped -notcontains $_) -and ($_ -notmatch '^AppxMetadata\\') })
    $state = if ($data -eq $dataPackaged) { "PASS" } else { "WARN" }
    Note "Save/settings location (user://)" $state "$data = $where; files: $((Get-ChildItem $data -Recurse -File | ForEach-Object { $_.FullName.Substring($data.Length + 1) }) -join ', '); other location exists: $(Test-Path $(if ($data -eq $dataPackaged) { $dataPlain } else { $dataPackaged })); files in the install folder that are not from the package: $($beside.Count) $($beside -join ', ')"
    # a settings file like the game's own, to follow through the next launch and the update
    $settings = Join-Path $data "settings.cfg"
    if (-not (Test-Path $settings)) { [IO.File]::WriteAllText($settings, "[options]`n`ncpu_level=2`nmusic=3`nsound=4`nfullscreen=0`n") }
    $settingsBefore = Get-Content $settings -Raw
    $logsBefore = @(Get-ChildItem (Join-Path $data "logs") -Filter "*.log").Count
  } else {
    Note "Save/settings location (user://)" "FAIL" "the game left no files in $dataPackaged or $dataPlain"
  }

  # ---- 5. second launch: the files are still there ---------------------------------------------
  if ($data) {
    try {
      Run-InPackage "--headless --audio-driver Dummy -- --smoke"
      Start-Sleep -Seconds 5
      if (-not (Wait-GameExit 300)) { Stop-Game }
      $logsAfter = @(Get-ChildItem (Join-Path $data "logs") -Filter "*.log").Count
      $kept = (Test-Path $settings) -and ((Get-Content $settings -Raw) -eq $settingsBefore)
      $state = if ($kept -and $logsAfter -gt $logsBefore) { "PASS" } else { "FAIL" }
      Note "Files persist across launches" $state "settings.cfg unchanged: $kept; game logs before/after second launch: $logsBefore/$logsAfter"
    } catch {
      Note "Files persist across launches" "FAIL" $_.Exception.Message
    }
  }

  # ---- 6. best effort: real window from the Start-menu entry, and the screenshot tour ----------
  try {
    Start-Process "shell:AppsFolder\$family!Dangal"
    Start-Sleep -Seconds 40
    $proc = Get-Process -Name "Dangal" -ErrorAction SilentlyContinue | Select-Object -First 1
    $shot = "see desktop-after-start.png"
    try {
      $desk = Join-Path $OutDir "desktop-after-start.png"
      Save-Screen $desk
      $size = [System.Windows.Forms.SystemInformation]::VirtualScreen
      $small = Join-Path $OutDir "desktop-after-start.jpg"
      Save-Sheet @($desk) $small 1 ([math]::Min(1024, $size.Width)) ([int] ([math]::Min(1024, $size.Width) * $size.Height / $size.Width))
      Print-Picture "desktop" $small
    } catch { $shot = "no desktop picture ($($_.Exception.Message))" }
    if ($proc) {
      Note "Start from the Start-menu entry (real window)" "PASS" "still running after 40 s; window title '$($proc.MainWindowTitle)'; $shot"
    } else {
      Note "Start from the Start-menu entry (real window)" "WARN" "not running after 40 s (this machine may have no usable graphics); see the game log"
    }
  } catch {
    Note "Start from the Start-menu entry (real window)" "WARN" $_.Exception.Message
  }
  Stop-Game
  try {
    $shots = Join-Path $OutDir "shots"
    New-Item -ItemType Directory -Force -Path $shots | Out-Null
    Run-InPackage "--audio-driver Dummy --resolution 1280x720 -- --shots $shots"
    Start-Sleep -Seconds 5
    $done = Wait-GameExit 420
    if (-not $done) { Stop-Game }
    $n = @(Get-ChildItem $shots -Filter "*.png" -ErrorAction SilentlyContinue).Count
    if ($n -gt 0) {
      # keep eight pictures spread over the tour (all of them would be about 140 MB), and one sheet of them
      $all = @(Get-ChildItem $shots -Filter "*.png" | Sort-Object Name)
      $keep = @(0..7 | ForEach-Object { $all[[int] [math]::Floor($_ * ($all.Count - 1) / 7)].FullName } | Select-Object -Unique)
      $all | Where-Object { $keep -notcontains $_.FullName } | Remove-Item -Force
      $sheet = Join-Path $OutDir "tour-sheet.jpg"
      Save-Sheet $keep $sheet 4 426 240
      Print-Picture "tour" $sheet
      Note "Screenshot tour with real rendering" "PASS" "$n pictures drawn by the installed game (tour finished by itself: $done); 8 kept in shots/, see tour-sheet.jpg"
    } else {
      Note "Screenshot tour with real rendering" "WARN" "no pictures (tour finished by itself: $done); this machine may have no usable graphics"
    }
  } catch {
    Note "Screenshot tour with real rendering" "WARN" $_.Exception.Message
  }
  Stop-Game

  # ---- 7. update to a higher version keeps the files -------------------------------------------
  if ($data) {
    try {
      $makeappx = Find-SdkTool "makeappx.exe"
      $un = Join-Path $tmp "unpacked"
      & $makeappx unpack /p $Msix /d $un /o | Out-Null
      if ($LASTEXITCODE -ne 0) { throw "makeappx unpack failed ($LASTEXITCODE)" }
      foreach ($f in @("AppxBlockMap.xml", "[Content_Types].xml", "AppxSignature.p7x")) {
        $p = Join-Path $un $f
        if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Force }
      }
      $v = [version] $id.Version
      $next = "{0}.{1}.{2}.0" -f $v.Major, $v.Minor, ($v.Build + 1)
      $mf = Join-Path $un "AppxManifest.xml"
      $text = [IO.File]::ReadAllText($mf)
      [IO.File]::WriteAllText($mf, $text.Replace("Version=`"$($id.Version)`"", "Version=`"$next`""), (New-Object Text.UTF8Encoding($false)))
      $update = Join-Path $tmp "update-copy.msix"
      & $makeappx pack /d $un /p $update /o | Out-Null
      if ($LASTEXITCODE -ne 0) { throw "makeappx pack (update) failed ($LASTEXITCODE)" }
      & $signtool sign /fd SHA256 /sha1 $cert.Thumbprint $update
      if ($LASTEXITCODE -ne 0) { throw "signtool (update) failed ($LASTEXITCODE)" }
      Add-AppxPackage -Path $update
      $pkg2 = Get-AppxPackage -Name $id.Name
      $kept = (Test-Path $settings) -and ((Get-Content $settings -Raw) -eq $settingsBefore)
      $logsNow = @(Get-ChildItem (Join-Path $data "logs") -Filter "*.log" -ErrorAction SilentlyContinue).Count
      $state = if (($pkg2.Version -eq $next) -and $kept -and ($logsNow -ge $logsAfter)) { "PASS" } else { "FAIL" }
      Note "Files persist across an update" $state "updated $($id.Version) -> $($pkg2.Version) (a test-only version made here); settings.cfg unchanged: $kept; game logs kept: $logsNow"
    } catch {
      Note "Files persist across an update" "FAIL" $_.Exception.Message
    }
  }

  # ---- keep the game logs, then remove everything ----------------------------------------------
  $data = Data-Dir
  if ($data -and (Test-Path (Join-Path $data "logs"))) {
    Write-Host "--- what the game logged about itself ---"
    Get-ChildItem (Join-Path $data "logs") -Filter "*.log" | Select-String -Pattern "Godot Engine|OpenGL|ANGLE|Direct3D|Vulkan|ERROR|WARNING" |
      ForEach-Object { $_.Line.Trim() } | Group-Object | ForEach-Object { "{0,3}x  {1}" -f $_.Count, $_.Name } | Select-Object -First 25 | Write-Host
  }
  if ($data -and (Test-Path (Join-Path $data "logs"))) { Copy-Item (Join-Path $data "logs") (Join-Path $OutDir "game-logs") -Recurse -Force }
  try {
    Get-AppxPackage -Name $id.Name | Remove-AppxPackage
    Start-Sleep -Seconds 3
    Note "Uninstall" "INFO" "package removed; its private data folder still exists: $(Test-Path $dataPackaged) (Windows removes a Store app's own data when it is uninstalled)"
  } catch {
    Note "Uninstall" "WARN" $_.Exception.Message
  }
}

# ---- report --------------------------------------------------------------------------------------
$report = @("### Sideload test of $(Split-Path $Msix -Leaf)", "", "| Check | Result | Detail |", "|---|---|---|") + $rows
$report | Set-Content (Join-Path $OutDir "result.md") -Encoding UTF8
if ($env:GITHUB_STEP_SUMMARY) { $report + "" | Add-Content $env:GITHUB_STEP_SUMMARY }
Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
if ($script:failed) { Write-Host "At least one check FAILED"; exit 1 }
Write-Host "All required checks passed"
