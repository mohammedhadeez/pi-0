# pi-0.ps1 - Automation Script for PyRevit Button Creation
# Analyzes .py scripts in Dumb_Scripts, categorizes, creates directories, and archives.

# Define paths
$rootPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$dumbScriptsPath = Join-Path $rootPath "Dumb_Scripts"
$archivePath = Join-Path $rootPath "archive"
$extensionPath = Join-Path $rootPath "CustomBIMTools.extension\bundles"

# Categorization database (based on PyRevit standards)
$categorizationDB = @{
    "Selection" = @("select", "filter", "collector", "element", "wall", "floor", "door", "window")
    "Annotation" = @("tag", "text", "dimension", "note")
    "Modeling" = @("create", "model", "geometry", "family")
    "Analysis" = @("schedule", "parameter", "export", "report")
    "Utilities" = @("utility", "tool", "helper", "script")
}

# Function to categorize script
function Get-Category {
    param ($scriptContent)
    foreach ($cat in $categorizationDB.Keys) {
        foreach ($keyword in $categorizationDB[$cat]) {
            if ($scriptContent -match $keyword) {
                return $cat
            }
        }
    }
    return "Utilities"  # Default
}

# Function to get script name from content
function Get-ScriptName {
    param ($scriptContent)
    $match = $scriptContent | Select-String -Pattern 'title:\s*"([^"]*)"' -AllMatches
    if ($match.Matches) {
        return $match.Matches[0].Groups[1].Value
    }
    return "UnnamedTool"
}

# Function to create bundle.yaml
function New-BundleYaml {
    param ($category, $toolName, $path)
    $yamlPath = Join-Path $path "bundle.yaml"
    if (!(Test-Path $yamlPath)) {
        $yamlContent = @"
title: "$toolName"
tooltip: "Tool for $category"
author: "mohammedhadeez"
help_url: ""
image: ""
large_image: ""
context: []
min_revit_ver: 2018
max_revit_ver: 2025
"@
        $yamlContent | Out-File -FilePath $yamlPath -Encoding UTF8
    } else {
        # Edit existing (append or update)
        $content = Get-Content $yamlPath
        # Simple edit: update title if needed
        $content -replace 'title: ".*"', "title: `"$toolName`"" | Set-Content $yamlPath
    }
}

# Function to create panel.yaml for category
function New-PanelYaml {
    param ($category, $path)
    $yamlPath = Join-Path $path "panel.yaml"
    if (!(Test-Path $yamlPath)) {
        $yamlContent = @"
title: "$category Tools"
tooltip: "Tools for $category"
help_url: ""
image: ""
large_image: ""
context: []
min_revit_ver: 2018
max_revit_ver: 2025
"@
        $yamlContent | Out-File -FilePath $yamlPath -Encoding UTF8
    }
}

# Main loop
$scripts = Get-ChildItem -Path $dumbScriptsPath -Filter "*.py"
if ($scripts.Count -eq 0) {
    Write-Host "Dumb_Scripts Folder empty, press any key to exit."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit
}

foreach ($script in $scripts) {
    $content = Get-Content $script.FullName -Raw
    $category = Get-Category -scriptContent $content
    $toolName = Get-ScriptName -scriptContent $content
    $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $archivedName = "${toolName}_${timestamp}.py"

    # Create category bundle if not exists
    $bundlePath = Join-Path $extensionPath "$category.bundle"
    if (!(Test-Path $bundlePath)) {
        New-Item -ItemType Directory -Path $bundlePath
        New-PanelYaml -category $category -path $bundlePath
    }

    # Create pushbutton folder
    $pushbuttonPath = Join-Path $bundlePath "$toolName.pushbutton"
    if (!(Test-Path $pushbuttonPath)) {
        New-Item -ItemType Directory -Path $pushbuttonPath
    }

    # Backup existing script if any
    $existingScript = Join-Path $pushbuttonPath "script.py"
    if (Test-Path $existingScript) {
        $backupName = "${toolName}_backup_$timestamp.py"
        Copy-Item $existingScript (Join-Path $archivePath $backupName)
    }

    # Copy script
    Copy-Item $script.FullName $existingScript

    # Create bundle.yaml
    New-BundleYaml -category $category -toolName $toolName -path $pushbuttonPath

    # Move to archive
    Move-Item $script.FullName (Join-Path $archivePath $archivedName)

    Write-Host "Processed $script.Name -> $category : $toolName"
}

Write-Host "All scripts processed."