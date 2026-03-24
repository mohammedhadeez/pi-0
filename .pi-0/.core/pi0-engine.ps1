# ============================================
# pi-0 GitHub Workspace Manager
# Version: 1.0 | Architecture: Vault/System-Cargo
# ============================================

# --- HARDCODED PATH VARIABLES ---
# Modify these for future path migration
$global:PI0_ROOT      = "C:\Users\Hadeez\.pi-0"
$global:PI0_CORE      = "C:\Users\Hadeez\.pi-0\.core"
$global:PI0_WORKSPACE = "C:\Users\Hadeez\.pi-0\clones"
$global:PI0_INDEX    = "C:\Users\Hadeez\.pi-0\.core\index.json"

# --- CORE FUNCTION ---
function pi-0 {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true, Position=0)]
        [string]$Command,
        
        [Parameter(ValueFromRemainingArguments=$true)]
        [string[]]$Arguments
    )

    # Ensure core files exist
    if (-not (Test-Path $global:PI0_ROOT)) {
        Write-Host "[pi-0] ERROR: Root directory missing. Reinitializing..." -ForegroundColor Red
        New-Item -ItemType Directory -Path $global:PI0_ROOT -Force | Out-Null
        New-Item -ItemType Directory -Path $global:PI0_CORE -Force | Out-Null
        New-Item -ItemType Directory -Path $global:PI0_WORKSPACE -Force | Out-Null
    }
    if (-not (Test-Path $global:PI0_INDEX)) {
        @{ version="1.0"; initialized=(Get-Date -Format "yyyy-MM-dd"); repositories=@() } | 
            ConvertTo-Json | Set-Content $global:PI0_INDEX
    }

    # --- COMMAND: git ---
    if ($Command -eq "git") {
        $subCommand = $Arguments[0]
        
        # --- SUBCOMMAND: clone ---
        if ($subCommand -eq "clone") {
            $url = $Arguments[1]
            if (-not $url) {
                Write-Host "[pi-0] ERROR: No repository URL provided." -ForegroundColor Red
                Write-Host "Usage: pi-0 git clone <URL>" -ForegroundColor Yellow
                return
            }

            # Extract repository name from URL
            $repoName = $url -replace '.*\/([^.]+)(\.git)?$', '$1'
            if ([string]::IsNullOrWhiteSpace($repoName)) {
                Write-Host "[pi-0] ERROR: Could not extract repository name from URL." -ForegroundColor Red
                return
            }

            $targetPath = Join-Path $global:PI0_WORKSPACE $repoName

            # Check if already exists
            if (Test-Path $targetPath) {
                Write-Host "[pi-0] Repository '$repoName' already exists at $targetPath" -ForegroundColor Yellow
                $choice = Read-Host "Open existing? [Y/n]"
                if ($choice -eq '' -or $choice -eq 'Y' -or $choice -eq 'y') {
                    Set-Location $targetPath
                    Write-Host "[pi-0] Navigated to $repoName" -ForegroundColor Green
                }
                return
            }

            # Execute clone
            Write-Host "[pi-0] Cloning '$repoName' to workspace..." -ForegroundColor Cyan
            try {
                git clone $url $targetPath 2>&1 | ForEach-Object {
                    if ($_ -match "error|fatal") { throw $_ }
                    Write-Host "  $_" -ForegroundColor Gray
                }
                
                if ($LASTEXITCODE -ne 0) { throw "Git clone failed with exit code $LASTEXITCODE" }

                # Update index
                $index = Get-Content $global:PI0_INDEX | ConvertFrom-Json
                $newEntry = @{
                    ProjectName = $repoName
                    OriginURL   = $url
                    LocalPath   = $targetPath
                    InstallDate = (Get-Date -Format "yyyy-MM-dd HH:mm:ss")
                }
                $index.repositories += $newEntry
                $index | ConvertTo-Json -Depth 10 | Set-Content $global:PI0_INDEX

                # Instant Navigation
                Set-Location $targetPath
                Write-Host "[pi-0] ✓ Successfully cloned and navigated to '$repoName'" -ForegroundColor Green
            }
            catch {
                Write-Host "[pi-0] ✗ CLONE FAILED: $_" -ForegroundColor Red
                # Cleanup partial clone
                if (Test-Path $targetPath) {
                    Remove-Item -Recurse -Force $targetPath -ErrorAction SilentlyContinue
                }
                return
            }
        }
        else {
            Write-Host "[pi-0] Unknown git subcommand: $subCommand" -ForegroundColor Red
            Write-Host "Usage: pi-0 git clone <URL>" -ForegroundColor Yellow
        }
    }

    # --- COMMAND: cd ---
    elseif ($Command -eq "cd") {
        Set-Location $global:PI0_WORKSPACE
        Write-Host "[pi-0] Navigated to workspace root: $global:PI0_WORKSPACE" -ForegroundColor Green
    }

    # --- COMMAND: list ---
    elseif ($Command -eq "list") {
        $index = Get-Content $global:PI0_INDEX | ConvertFrom-Json
        if ($index.repositories.Count -eq 0) {
            Write-Host "[pi-0] No repositories indexed yet." -ForegroundColor Yellow
            return
        }

        $repos = $index.repositories | ForEach-Object {
            [PSCustomObject]@{
                ProjectName = $_.ProjectName
                OriginURL   = $_.OriginURL
                LocalPath   = $_.LocalPath
                InstallDate = $_.InstallDate
            }
        }
        
        # Display in Out-GridView if available (Desktop), otherwise console
        try {
            $repos | Out-GridView -Title "pi-0 Cloned Repositories"
        }
        catch {
            $repos | Format-Table -AutoSize | Out-String | Write-Host
        }
    }

    # --- COMMAND: status ---
    elseif ($Command -eq "status") {
        Write-Host "╔════════════════════════════════════╗" -ForegroundColor Cyan
        Write-Host "║      pi-0 System Status            ║" -ForegroundColor Cyan
        Write-Host "╠════════════════════════════════════╣" -ForegroundColor Cyan
        Write-Host "║ Root:      $global:PI0_ROOT" -ForegroundColor Cyan
        Write-Host "║ Core:      $global:PI0_CORE" -ForegroundColor Cyan
        Write-Host "║ Workspace: $global:PI0_WORKSPACE" -ForegroundColor Cyan
        $index = Get-Content $global:PI0_INDEX | ConvertFrom-Json
        Write-Host "║ Indexed:   $($index.repositories.Count) repositories" -ForegroundColor Cyan
        Write-Host "╚════════════════════════════════════╝" -ForegroundColor Cyan
    }

    # --- COMMAND: help ---
    elseif ($Command -eq "help" -or $Command -eq "--help" -or $Command -eq "-h") {
        Write-Host ""
        Write-Host "╔════════════════════════════════════════════════╗" -ForegroundColor Cyan
        Write-Host "║           pi-0 GitHub Workspace Manager          ║" -ForegroundColor Cyan
        Write-Host "╠════════════════════════════════════════════════╣" -ForegroundColor Cyan
        Write-Host "║  pi-0 git clone <URL>    Clone & auto-navigate ║" -ForegroundColor White
        Write-Host "║  pi-0 cd                 Jump to workspace     ║" -ForegroundColor White
        Write-Host "║  pi-0 list               Show indexed repos    ║" -ForegroundColor White
        Write-Host "║  pi-0 status             Show system status    ║" -ForegroundColor White
        Write-Host "║  pi-0 help               Show this help        ║" -ForegroundColor White
        Write-Host "╚════════════════════════════════════════════════╝" -ForegroundColor Cyan
        Write-Host ""
    }

    # --- FUTURE COMMAND EXTENSION ---
    # elseif ($Command -eq "delete") { ... }
    # elseif ($Command -eq "update") { ... }
    # elseif ($Command -eq "sync") { ... }

    # --- UNKNOWN COMMAND ---
    else {
        Write-Host "[pi-0] Unknown command: $Command" -ForegroundColor Red
        Write-Host "Run 'pi-0 help' for available commands." -ForegroundColor Yellow
    }
}

# Optional: Alias for quick access
Set-Alias -Name pi -Value pi-0 -ErrorAction SilentlyContinue

Write-Host "[pi-0] Engine loaded. Type 'pi-0 help' to begin." -ForegroundColor Green
