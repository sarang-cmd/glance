<#
Checks this machine for what Glance development needs. Read only: it changes nothing.
Run:  tools\run.cmd check-env
#>
$ErrorActionPreference = "Continue"
$rows = New-Object System.Collections.Generic.List[object]

function Add-Check {
    param([string]$Name, [bool]$Ok, [string]$Detail, [bool]$Required = $true)
    $status = if ($Ok) { "OK" } elseif ($Required) { "MISSING" } else { "optional" }
    $rows.Add([pscustomobject]@{ Check = $Name; Status = $status; Detail = $Detail }) | Out-Null
}

# Windows version
$ver = [System.Environment]::OSVersion.Version
Add-Check "Windows 11 (build 22621 or newer)" ($ver.Build -ge 22621) ("build " + $ver.Build)

# Developer Mode
$devMode = $null
try {
    $devMode = (Get-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock" -ErrorAction Stop).AllowDevelopmentWithoutDevLicense
} catch { $devMode = $null }
Add-Check "Developer Mode on" ($devMode -eq 1) "Settings > System > For developers"

# git and gh
$git = Get-Command git -ErrorAction SilentlyContinue
Add-Check "git installed" ($null -ne $git) "https://git-scm.com"
$gh = Get-Command gh -ErrorAction SilentlyContinue
Add-Check "GitHub CLI installed" ($null -ne $gh) "https://cli.github.com"
if ($null -ne $gh) {
    & gh auth status *> $null
    Add-Check "GitHub CLI signed in" ($LASTEXITCODE -eq 0) "run: gh auth login"
}

# .NET SDK 8 or newer
$sdkLines = @()
if (Get-Command dotnet -ErrorAction SilentlyContinue) { $sdkLines = @(& dotnet --list-sdks) }
$majors = @()
foreach ($line in $sdkLines) {
    $first = ($line -split '\.')[0]
    $n = 0
    if ([int]::TryParse($first, [ref]$n)) { $majors += $n }
}
$sdkOk = (@($majors | Where-Object { $_ -ge 8 }).Count -gt 0)
Add-Check ".NET SDK 8 or newer" $sdkOk (($sdkLines -join "; "))

# Visual Studio and workloads
$vswhere = Join-Path ${env:ProgramFiles(x86)} "Microsoft Visual Studio\Installer\vswhere.exe"
if (Test-Path $vswhere) {
    $vsPath = (& $vswhere -latest -products * -property installationPath) | Select-Object -First 1
    Add-Check "Visual Studio installed" (-not [string]::IsNullOrWhiteSpace($vsPath)) ([string]$vsPath)
    $desk = (& $vswhere -latest -products * -requires Microsoft.VisualStudio.Workload.ManagedDesktop -property installationPath) | Select-Object -First 1
    Add-Check ".NET desktop development workload" (-not [string]::IsNullOrWhiteSpace($desk)) "Visual Studio Installer > Workloads"
    $winui = (& $vswhere -latest -products * -requires Microsoft.VisualStudio.ComponentGroup.WindowsAppSDK.Cs -property installationPath) | Select-Object -First 1
    Add-Check "Windows App SDK C# templates" (-not [string]::IsNullOrWhiteSpace($winui)) "Install the Windows application development workload if templates are missing" $false
} else {
    Add-Check "Visual Studio installed" $false "vswhere not found; install Visual Studio with the .NET desktop workload"
}

# Windows SDK
$kits = Join-Path ${env:ProgramFiles(x86)} "Windows Kits\10\Include"
$sdkVersions = @()
if (Test-Path $kits) { $sdkVersions = @(Get-ChildItem $kits -Directory | Where-Object { $_.Name -like "10.*" } | ForEach-Object { $_.Name }) }
Add-Check "Windows 10/11 SDK" ($sdkVersions.Count -gt 0) ($sdkVersions -join ", ")

# Battery (optional: only needed for Battery+ testing)
$bat = $null
try { $bat = Get-CimInstance -ClassName Win32_Battery -ErrorAction Stop } catch { $bat = $null }
Add-Check "Battery present (laptop)" ($null -ne $bat) "Needed to test Battery+" $false
foreach ($cls in "BatteryStaticData", "BatteryFullChargedCapacity", "BatteryCycleCount") {
    $x = $null
    try { $x = Get-CimInstance -Namespace "root\wmi" -ClassName $cls -ErrorAction Stop } catch { $x = $null }
    Add-Check ("WMI battery class " + $cls) ($null -ne $x) "Not every laptop reports this; that is fine" $false
}

# Widgets host
$widgets = Get-AppxPackage -Name "MicrosoftWindows.Client.WebExperience" -ErrorAction SilentlyContinue
Add-Check "Windows Widgets host present" ($null -ne $widgets) "Part of Windows 11" $false

# Local configuration
$hasClient = (-not [string]::IsNullOrWhiteSpace($env:GLANCE_GOOGLE_CLIENT_ID)) -or (Test-Path "src\Glance.App\appsettings.user.json")
Add-Check "Google client ID configured" $hasClient "See docs/agent/SETUP.md (needed from phase P07)" $false

Write-Host ""
($rows | Format-Table -AutoSize -Wrap | Out-String) | Write-Host

$missing = @($rows | Where-Object { $_.Status -eq "MISSING" })
if ($missing.Count -gt 0) {
    Write-Host ("Missing required items: " + $missing.Count) -ForegroundColor Red
    exit 1
}
Write-Host "All required items are present." -ForegroundColor Green
exit 0
