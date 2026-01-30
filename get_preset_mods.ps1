# Parse Arma 3 Preset HTML and find mods in !Workshop folder
# This script reads the preset HTML file and returns paths to mods in the !Workshop folder

# TODO: Improve matching logic to handle more edge cases
# TODO: Change preset file to an input parameter
param(
    [string]$PresetFile = "servermods\Arma 3 Preset AntistasiUltimate.html",
    [string]$WorkshopPath = "..\!Workshop"
)

# Check if preset file exists
if (-not (Test-Path $PresetFile)) {
    Write-Host "Error: Preset file not found at $PresetFile" -ForegroundColor Red
    return @()
}

# Check if Workshop path exists
if (-not (Test-Path $WorkshopPath)) {
    Write-Host "Error: Workshop path not found at $WorkshopPath" -ForegroundColor Red
    return @()
}

# Read the HTML file
$htmlContent = Get-Content $PresetFile -Raw

# Extract all mod display names from the HTML (only from mod-list section, not dlc-list)
# Look for mods within <div class="mod-list">
$modListSection = [regex]::Match($htmlContent, '<div class="mod-list">(.*?)</div>', [System.Text.RegularExpressions.RegexOptions]::Singleline).Groups[1].Value

$modNames = @()
$regex = '<td data-type="DisplayName">([^<]+)</td>'
$regexMatches = [regex]::Matches($modListSection, $regex)

foreach ($match in $regexMatches) {
    $modName = $match.Groups[1].Value

    # Decode HTML entities (e.g., &amp; -> &, &#58; -> :, etc.)
    $modName = [System.Net.WebUtility]::HtmlDecode($modName)

    $modNames += $modName
}

Write-Host "Found $($modNames.Count) mods in preset" -ForegroundColor Cyan

# Get all folders in the Workshop directory
$workshopFolders = Get-ChildItem -Path $WorkshopPath -Directory | Sort-Object Name

# Find matching mods
$foundMods = @()
$notFound = @()

foreach ($modName in $modNames) {
    $found = $false

    # Windows doesn't allow colons in folder names, so Steam replaces them with dashes
    # Create an alternative version of the mod name with colons replaced by dashes
    $modNameAlt = $modName -replace ':', '-'

    # Try exact match first (case-insensitive), accounting for @ prefix
    foreach ($folder in $workshopFolders) {
        if ($folder.Name -eq $modName -or $folder.Name -eq "@$modName" -or
            $folder.Name -eq $modNameAlt -or $folder.Name -eq "@$modNameAlt") {
            $foundMods += $folder.FullName
            $found = $true
            break
        }
    }
    
    # If not found, try partial match (mod name could be shortened in folder name)
    if (-not $found) {
        foreach ($folder in $workshopFolders) {
            # Try to match key words from the mod name
            $folderNameLower = $folder.Name.ToLower()
            $modNameLower = $modName.ToLower()
            $modNameAltLower = $modNameAlt.ToLower()

            # Check if folder name contains the mod name (with or without @ prefix)
            if ($folderNameLower -like "*$modNameLower*" -or $folderNameLower -like "*$modNameAltLower*") {
                $foundMods += $folder.FullName
                $found = $true
                break
            }
            
            # Also check word-by-word matching
            $words = $modNameLower -split ' ' | Where-Object { $_.Length -gt 2 }
            if ($words.Count -gt 1) {
                $matchCount = 0
                foreach ($word in $words) {
                    if ($folderNameLower -like "*$word*") {
                        $matchCount++
                    }
                }
                
                # If most words match, consider it found
                if ($matchCount -eq $words.Count) {
                    $foundMods += $folder.FullName
                    $found = $true
                    break
                }
            }
        }
    }
    
    if (-not $found) {
        $notFound += $modName
    }
}

# Display results
Write-Host ""
Write-Host "Located Mods:" -ForegroundColor Green
foreach ($mod in $foundMods) {
    $modName = Split-Path -Leaf $mod
    Write-Host "  + $modName" -ForegroundColor Green
}

if ($notFound.Count -gt 0) {
    Write-Host ""
    Write-Host "Not Found (install these manually):" -ForegroundColor Yellow
    foreach ($mod in $notFound) {
        Write-Host "  - $mod" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "Total: $($foundMods.Count)/$($modNames.Count) mods found" -ForegroundColor Cyan

# Return the array of found mod paths
return $foundMods
