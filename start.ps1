<#
.SYNOPSIS
    Start script for Webcam Streamer with diagnostics

.DESCRIPTION
    This script starts the Webcam Streamer server with comprehensive pre-flight checks
    and detailed error diagnostics if issues occur.

.NOTES
    Run setup.ps1 first if this is your first time using the application
#>

$ErrorActionPreference = "Continue"

# Configuration
$PORT = 8080
$FIREWALL_RULE_NAME = "WebcamStreamer"
$REQUIRED_NODE_VERSION = "14.0.0"

# Color output functions
function Write-Success {
    param([string]$Message)
    Write-Host "[SUCCESS] $Message" -ForegroundColor Green
}

function Write-Info {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor Cyan
}

function Write-Warning {
    param([string]$Message)
    Write-Host "[WARNING] $Message" -ForegroundColor Yellow
}

function Write-Error-Message {
    param([string]$Message)
    Write-Host "[ERROR] $Message" -ForegroundColor Red
}

function Write-Step {
    param([string]$Message)
    Write-Host "`n=== $Message ===" -ForegroundColor Magenta
}

function Write-Fix {
    param([string]$Message)
    Write-Host "[FIX] $Message" -ForegroundColor Yellow
}

# Compare version numbers
function Compare-Version {
    param(
        [string]$Version1,
        [string]$Version2
    )
    try {
        $v1 = [version]$Version1
        $v2 = [version]$Version2
        return $v1 -ge $v2
    } catch {
        return $false
    }
}

# Pre-flight checks
function Test-Prerequisites {
    Write-Step "Running Pre-Flight Checks"

    $allPassed = $true
    $criticalIssues = @()
    $warnings = @()

    # Check 1: Node.js installation
    Write-Info "Checking Node.js installation..."
    try {
        $nodeVersion = node --version 2>$null
        if ($LASTEXITCODE -eq 0) {
            $versionNumber = $nodeVersion.TrimStart('v')
            Write-Success "Node.js $nodeVersion detected"

            if (-not (Compare-Version -Version1 $versionNumber -Version2 $REQUIRED_NODE_VERSION)) {
                $warnings += "Node.js version $nodeVersion is old. Recommended: >= $REQUIRED_NODE_VERSION"
            }
        } else {
            throw "Node.js not found"
        }
    } catch {
        $allPassed = $false
        $criticalIssues += @{
            Issue = "Node.js is not installed or not in PATH"
            Fix = "Download and install Node.js from https://nodejs.org/ then restart PowerShell"
        }
    }

    # Check 2: Required files exist
    Write-Info "Checking required files..."
    $requiredFiles = @(
        @{ Path = "package.json"; Name = "Package configuration" },
        @{ Path = "server.js"; Name = "Server script" },
        @{ Path = "public/broadcaster.html"; Name = "Broadcaster page" },
        @{ Path = "public/viewer.html"; Name = "Viewer page" }
    )

    foreach ($file in $requiredFiles) {
        if (Test-Path $file.Path) {
            Write-Success "$($file.Name) found"
        } else {
            $allPassed = $false
            $criticalIssues += @{
                Issue = "$($file.Name) not found at: $($file.Path)"
                Fix = "Ensure you are in the correct directory or re-download the project"
            }
        }
    }

    # Check 3: Dependencies installed
    Write-Info "Checking dependencies..."
    if (Test-Path "node_modules") {
        $criticalDeps = @("ws", "express", "ip")
        $missingDeps = @()

        foreach ($dep in $criticalDeps) {
            if (Test-Path "node_modules/$dep") {
                Write-Success "Dependency '$dep' found"
            } else {
                $missingDeps += $dep
            }
        }

        if ($missingDeps.Count -gt 0) {
            $allPassed = $false
            $criticalIssues += @{
                Issue = "Missing dependencies: $($missingDeps -join ', ')"
                Fix = "Run: npm install"
            }
        }
    } else {
        $allPassed = $false
        $criticalIssues += @{
            Issue = "node_modules directory not found"
            Fix = "Run: npm install (or run setup.ps1)"
        }
    }

    # Check 4: Port availability
    Write-Info "Checking if port $PORT is available..."
    try {
        $tcpConnections = Get-NetTCPConnection -LocalPort $PORT -ErrorAction SilentlyContinue

        if ($tcpConnections) {
            $allPassed = $false

            $processes = @()
            foreach ($conn in $tcpConnections) {
                $process = Get-Process -Id $conn.OwningProcess -ErrorAction SilentlyContinue
                if ($process) {
                    $processes += "$($process.ProcessName) (PID: $($process.Id))"
                }
            }

            $criticalIssues += @{
                Issue = "Port $PORT is already in use by: $($processes -join ', ')"
                Fix = "Stop the conflicting process or change PORT in server.js. To stop: Stop-Process -Id <PID> -Force"
            }
        } else {
            Write-Success "Port $PORT is available"
        }
    } catch {
        Write-Success "Port $PORT appears available"
    }

    # Check 5: Firewall rule
    Write-Info "Checking firewall configuration..."
    $firewallRule = Get-NetFirewallRule -DisplayName $FIREWALL_RULE_NAME -ErrorAction SilentlyContinue

    if ($firewallRule) {
        Write-Success "Firewall rule '$FIREWALL_RULE_NAME' exists"

        # Check if enabled
        if ($firewallRule.Enabled -eq $false) {
            $warnings += "Firewall rule exists but is disabled. Remote connections may not work."
        }
    } else {
        $warnings += "Firewall rule '$FIREWALL_RULE_NAME' not found. Remote connections may be blocked."
        Write-Warning "Run setup.ps1 as Administrator to configure firewall"
    }

    # Check 6: Network connectivity
    Write-Info "Checking network configuration..."
    $adapters = Get-NetAdapter | Where-Object { $_.Status -eq "Up" }

    if ($adapters.Count -eq 0) {
        $warnings += "No active network adapters found. Server will only be accessible locally."
    } else {
        $ipFound = $false
        foreach ($adapter in $adapters) {
            $ipConfig = Get-NetIPAddress -InterfaceIndex $adapter.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue

            if ($ipConfig -and $ipConfig.IPAddress -notlike "127.*" -and $ipConfig.IPAddress -notlike "169.*") {
                $ipFound = $true
                Write-Success "Network adapter '$($adapter.Name)' has IP: $($ipConfig.IPAddress)"
            }
        }

        if (-not $ipFound) {
            $warnings += "No valid network IP address found. Server will only be accessible locally."
        }
    }

    # Return results
    return @{
        Passed = $allPassed
        CriticalIssues = $criticalIssues
        Warnings = $warnings
    }
}

# Display issues and fixes
function Show-Issues {
    param(
        [array]$CriticalIssues,
        [array]$Warnings
    )

    if ($CriticalIssues.Count -gt 0) {
        Write-Host "`n"
        Write-Host "========================================" -ForegroundColor Red
        Write-Host "  CRITICAL ISSUES DETECTED" -ForegroundColor Red
        Write-Host "========================================" -ForegroundColor Red
        Write-Host "`n"

        foreach ($issue in $CriticalIssues) {
            Write-Error-Message $issue.Issue
            Write-Fix $issue.Fix
            Write-Host ""
        }

        Write-Host "Please fix the above issues and try again.`n" -ForegroundColor Red
        return $false
    }

    if ($Warnings.Count -gt 0) {
        Write-Host "`n"
        Write-Host "========================================" -ForegroundColor Yellow
        Write-Host "  WARNINGS" -ForegroundColor Yellow
        Write-Host "========================================" -ForegroundColor Yellow
        Write-Host "`n"

        foreach ($warning in $Warnings) {
            Write-Warning $warning
        }

        Write-Host "`nServer will start, but some features may not work properly.`n" -ForegroundColor Yellow
    }

    return $true
}

# Get and display connection URLs
function Show-ConnectionInfo {
    Write-Host "`n"
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "  SERVER CONNECTION INFO" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "`n"

    Write-Info "Local URL (this machine):"
    Write-Host "  http://localhost:$PORT" -ForegroundColor White
    Write-Host "`n"

    $primaryIp = (Get-NetIPAddress -AddressFamily IPv4 |
                  Where-Object { $_.IPAddress -notlike "127.*" -and $_.IPAddress -notlike "169.*" } |
                  Select-Object -First 1).IPAddress

    if ($primaryIp) {
        Write-Info "Network URL (other devices on your network):"
        Write-Host "  http://${primaryIp}:$PORT" -ForegroundColor White
        Write-Host "`n"
        Write-Info "Broadcaster URL:"
        Write-Host "  http://${primaryIp}:$PORT/broadcaster.html" -ForegroundColor White
        Write-Host "`n"
        Write-Info "Viewer URL:"
        Write-Host "  http://${primaryIp}:$PORT/viewer.html" -ForegroundColor White
    } else {
        Write-Warning "Could not determine network IP address"
        Write-Info "Server will only be accessible locally"
    }

    Write-Host "`n"
    Write-Info "Press Ctrl+C to stop the server"
    Write-Host "`n"
}

# Monitor server output for errors
function Start-ServerWithMonitoring {
    Write-Step "Starting Server"

    Show-ConnectionInfo

    try {
        # Start Node.js server
        $nodeProcess = Start-Process -FilePath "node" -ArgumentList "server.js" -NoNewWindow -PassThru -RedirectStandardOutput "server.log" -RedirectStandardError "server.error.log"

        Write-Info "Server process started (PID: $($nodeProcess.Id))"
        Write-Info "Logs: server.log, Errors: server.error.log"

        # Wait a moment for server to start
        Start-Sleep -Seconds 2

        # Check if process is still running
        if ($nodeProcess.HasExited) {
            Write-Host "`n"
            Write-Error-Message "Server process exited unexpectedly"

            # Read error log
            if (Test-Path "server.error.log") {
                $errorContent = Get-Content "server.error.log" -Raw
                if ($errorContent) {
                    Write-Host "`n"
                    Write-Error-Message "Error output:"
                    Write-Host $errorContent -ForegroundColor Red
                    Write-Host "`n"

                    # Analyze common errors
                    if ($errorContent -like "*EADDRINUSE*") {
                        Write-Fix "Port $PORT is in use. Kill the process using it or change the port in server.js"
                    }
                    elseif ($errorContent -like "*MODULE_NOT_FOUND*") {
                        Write-Fix "Run: npm install"
                    }
                    elseif ($errorContent -like "*EACCES*" -or $errorContent -like "*EPERM*") {
                        Write-Fix "Permission denied. Try running as Administrator"
                    }
                }
            }

            return $false
        }

        Write-Success "Server appears to be running successfully!"

        # Try to open browser
        Start-Sleep -Seconds 1
        try {
            Start-Process "http://localhost:$PORT"
            Write-Success "Browser opened to server page"
        } catch {
            Write-Warning "Could not open browser automatically. Please open manually."
        }

        # Wait for process to exit (user presses Ctrl+C)
        Write-Host "`nMonitoring server... Press Ctrl+C to stop`n" -ForegroundColor Cyan

        # Set up Ctrl+C handler
        [Console]::TreatControlCAsInput = $false
        $null = Register-ObjectEvent -InputObject ([Console]) -EventName CancelKeyPress -Action {
            Write-Host "`nShutting down server..." -ForegroundColor Yellow
            $nodeProcess | Stop-Process -Force
            exit 0
        }

        # Monitor the process
        $nodeProcess.WaitForExit()

        return $true

    } catch {
        Write-Error-Message "Failed to start server: $_"
        return $false
    }
}

# Main start process
function Start-Application {
    Write-Host "`n"
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "  Webcam Streamer - Start Script" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "`n"

    # Run pre-flight checks
    $checkResults = Test-Prerequisites

    # Show any issues
    $canStart = Show-Issues -CriticalIssues $checkResults.CriticalIssues -Warnings $checkResults.Warnings

    if (-not $canStart) {
        Write-Host "========================================" -ForegroundColor Red
        Write-Host "`n"
        Write-Info "Quick fix: Run setup.ps1 as Administrator to configure everything"
        Write-Host "`n"
        exit 1
    }

    # Start the server
    $serverStarted = Start-ServerWithMonitoring

    if (-not $serverStarted) {
        Write-Host "`n"
        Write-Host "========================================" -ForegroundColor Red
        Write-Host "  SERVER FAILED TO START" -ForegroundColor Red
        Write-Host "========================================" -ForegroundColor Red
        Write-Host "`n"
        Write-Info "Check server.error.log for detailed error information"
        Write-Info "Try running setup.ps1 again to reconfigure"
        Write-Host "`n"
        exit 1
    }
}

# Run the application
Start-Application
