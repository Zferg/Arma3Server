# Arma 3 Dedicated Server Launcher
# This script starts an Arma 3 dedicated server on Windows

# TODO: Add option to add or remove CDLC instead of having them all hardcoded by default
param(
    [string]$ConfigName = "main.cfg",
    [string]$ProfileName = "main",
    [int]$MaxMemory = 8192,
    [int]$MaxVRAM = 4096,
    [int]$LimitFPS = 100,
    [string]$World = "",
    [int]$Port = 2302,
    [int]$HeadlessClients = 0,
    [string]$ModPreset = ""
)

# Get the parent directory (Arma 3 installation root)
$arma3Root = Split-Path -Parent (Get-Location)
$serverRoot = Get-Location
$serverBinary = "$arma3Root\arma3server_x64.exe"
$configFile = "$serverRoot\configs\$ConfigName"
$serverKeysDir = "$serverRoot\keys"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Arma 3 Dedicated Server Launcher" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Validation
if (-not (Test-Path $serverBinary)) {
    Write-Host "ERROR: Server binary not found at: $serverBinary" -ForegroundColor Red
    Write-Host "Make sure you're running this from the Arma3Server folder and the parent directory contains arma3server_x64.exe" -ForegroundColor Yellow
    exit 1
}

if (-not (Test-Path $configFile)) {
    Write-Host "ERROR: Configuration file not found at: $configFile" -ForegroundColor Red
    exit 1
}

Write-Host "Server Root: $serverRoot" -ForegroundColor Green
Write-Host "Arma 3 Root: $arma3Root" -ForegroundColor Green
Write-Host "Config File: $configFile" -ForegroundColor Green
Write-Host ""

# Prepare keys directory
if (Test-Path $serverKeysDir) {
    Remove-Item $serverKeysDir -Recurse -Force -ErrorAction SilentlyContinue
}
New-Item -ItemType Directory -Path $serverKeysDir -Force | Out-Null

Write-Host "Copying keys from mods..." -ForegroundColor Yellow

# Copy keys from local mods
if (Test-Path "$serverRoot\mods") {
    $modFolders = Get-ChildItem "$serverRoot\mods" -Directory
    foreach ($modFolder in $modFolders) {
        $keyFiles = Get-ChildItem -Path $modFolder.FullName -Filter "*.bikey" -Recurse
        if ($keyFiles) {
            foreach ($keyFile in $keyFiles) {
                Copy-Item -Path $keyFile.FullName -Destination $serverKeysDir -Force
                Write-Host "  + Copied $($keyFile.Name)" -ForegroundColor Gray
            }
        }
    }
}

# Copy keys from servermods
if (Test-Path "$serverRoot\servermods") {
    $servermodFolders = Get-ChildItem "$serverRoot\servermods" -Directory
    foreach ($modFolder in $servermodFolders) {
        $keyFiles = Get-ChildItem -Path $modFolder.FullName -Filter "*.bikey" -Recurse
        if ($keyFiles) {
            foreach ($keyFile in $keyFiles) {
                Copy-Item -Path $keyFile.FullName -Destination $serverKeysDir -Force
                Write-Host "  + Copied $($keyFile.Name)" -ForegroundColor Gray
            }
        }
    }
}

Write-Host ""

# Build mod parameters
$allMods = @()

# Get local mods from mods folder
if (Test-Path "$serverRoot\mods") {
    $modFolders = Get-ChildItem "$serverRoot\mods" -Directory | Sort-Object Name
    foreach ($modFolder in $modFolders) {
        $allMods += $modFolder.FullName
    }
}

# Try to load mods from preset file first (from !Workshop folder)
$presetFile = "$serverRoot\servermods\Arma 3 Preset AntistasiUltimate.html"
if (Test-Path $presetFile) {
    Write-Host "Loading mods from preset file..." -ForegroundColor Yellow
    & "$serverRoot\get_preset_mods.ps1" -PresetFile $presetFile -WorkshopPath "$arma3Root\!Workshop" | ForEach-Object {
        $allMods += $_
    }
}
# Fallback: Get local server mods if preset not available
elseif (Test-Path "$serverRoot\servermods") {
    $servermodFolders = Get-ChildItem "$serverRoot\servermods" -Directory | Sort-Object Name
    foreach ($modFolder in $servermodFolders) {
        $allMods += $modFolder.FullName
    }
}

if ($allMods.Count -gt 0) {
    Write-Host ""
    Write-Host "Loaded mods ($($allMods.Count) total):" -ForegroundColor Yellow
    foreach ($mod in $allMods) {
        $modName = Split-Path -Leaf $mod
        Write-Host "  + $modName" -ForegroundColor Gray
    }
    Write-Host ""
}

# Build the launch arguments
$launchArgs = @(
    "-server",
    "-config=$configFile",
    "-port=$Port",
    "-profiles=$serverRoot\profiles",
    "-name=$ProfileName",
    "-world=$World",
    "-limitFPS=$LimitFPS",
    "-maxMem=$MaxMemory",
    "-maxVRAM=$MaxVRAM",
    "-noBattleEye"
)

# GM = Global Mobilization, VN = Prairie Fire, CSLA = Iron Curtain, WS = Western Sahara, SPE = Spearhead, RF = Reaction Forces, EF = Expeditionary Forces
if ($allMods.Count -gt 0) {
    $launchArgs += "-mod=gm;vn;spe;csla;ws;rf;ef;$($allMods -join ';')"
}

# Add headless clients if configured
if ($HeadlessClients -gt 0) {
    $launchArgs += "-headlessClients=$HeadlessClients"
}

Write-Host "========== SERVER CONFIGURATION ==========" -ForegroundColor Cyan
Write-Host "Config File: $ConfigName" -ForegroundColor White
Write-Host "Profile: $ProfileName" -ForegroundColor White
Write-Host "Port: $Port" -ForegroundColor White
Write-Host "Max Memory (RAM): $MaxMemory MB" -ForegroundColor White
Write-Host "Max VRAM: $MaxVRAM MB" -ForegroundColor White
Write-Host "World: $World" -ForegroundColor White
Write-Host "FPS Limit: $LimitFPS" -ForegroundColor White
Write-Host "Headless Clients: $HeadlessClients" -ForegroundColor White
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Starting server..." -ForegroundColor Green
Write-Host ""

# Create profiles directory if it doesn't exist
if (-not (Test-Path "$serverRoot\profiles")) {
    New-Item -ItemType Directory -Path "$serverRoot\profiles" -Force | Out-Null
}

# Launch the server
try {
    & $serverBinary $launchArgs
}
catch {
    Write-Host "Server stopped or error occurred: $_" -ForegroundColor Red
}
finally {
    Write-Host ""
    Write-Host "Server shutdown." -ForegroundColor Yellow
}
