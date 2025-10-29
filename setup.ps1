#Requires -RunAsAdministrator

<#
.SYNOPSIS
    Complete setup script for Webcam Streamer

.DESCRIPTION
    This script performs all necessary setup steps:
    - Verifies Node.js installation
    - Installs npm dependencies
    - Configures Windows Firewall
    - Tests the installation

.NOTES
    Must be run as Administrator for firewall configuration
#>

$ErrorActionPreference = "Stop"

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

function Write-Error {
    param([string]$Message)
    Write-Host "[ERROR] $Message" -ForegroundColor Red
}

function Write-Step {
    param([string]$Message)
    Write-Host "`n=== $Message ===" -ForegroundColor Magenta
}

# Check if running as Administrator
function Test-Administrator {
    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

# Compare version numbers
function Compare-Version {
    param(
        [string]$Version1,
        [string]$Version2
    )
    $v1 = [version]$Version1
    $v2 = [version]$Version2
    return $v1 -ge $v2
}

# Check Node.js installation
function Test-NodeJs {
    Write-Step "Checking Node.js Installation"

    try {
        $nodeVersion = node --version 2>$null
        if ($LASTEXITCODE -eq 0) {
            $versionNumber = $nodeVersion.TrimStart('v')
            Write-Info "Node.js version: $nodeVersion"

            if (Compare-Version -Version1 $versionNumber -Version2 $REQUIRED_NODE_VERSION) {
                Write-Success "Node.js version meets requirements (>= $REQUIRED_NODE_VERSION)"
                return $true
            } else {
                Write-Error "Node.js version $nodeVersion is too old. Required: >= $REQUIRED_NODE_VERSION"
                Write-Info "Download latest Node.js from: https://nodejs.org/"
                return $false
            }
        }
    } catch {
        Write-Error "Node.js is not installed or not in PATH"
        Write-Info "Download Node.js from: https://nodejs.org/"
        Write-Info "After installation, restart PowerShell and run this script again"
        return $false
    }

    return $false
}

# Check if port is available
function Test-PortAvailable {
    param([int]$Port)

    Write-Step "Checking Port Availability"

    try {
        $tcpConnections = Get-NetTCPConnection -LocalPort $Port -ErrorAction SilentlyContinue

        if ($tcpConnections) {
            Write-Error "Port $Port is already in use by another process"

            foreach ($conn in $tcpConnections) {
                $process = Get-Process -Id $conn.OwningProcess -ErrorAction SilentlyContinue
                if ($process) {
                    Write-Warning "Process using port: $($process.ProcessName) (PID: $($process.Id))"
                    Write-Info "To kill this process, run: Stop-Process -Id $($process.Id) -Force"
                }
            }

            return $false
        } else {
            Write-Success "Port $Port is available"
            return $true
        }
    } catch {
        Write-Success "Port $Port appears to be available"
        return $true
    }
}

# Install npm dependencies
function Install-Dependencies {
    Write-Step "Installing NPM Dependencies"

    if (-not (Test-Path "package.json")) {
        Write-Error "package.json not found. Are you in the correct directory?"
        return $false
    }

    Write-Info "Running npm install..."
    try {
        npm install

        if ($LASTEXITCODE -eq 0) {
            Write-Success "Dependencies installed successfully"
            return $true
        } else {
            Write-Error "npm install failed with exit code $LASTEXITCODE"
            return $false
        }
    } catch {
        Write-Error "Failed to run npm install: $_"
        return $false
    }
}

# Configure Windows Firewall
function Set-FirewallRule {
    Write-Step "Configuring Windows Firewall"

    # Check if rule already exists
    $existingRule = Get-NetFirewallRule -DisplayName $FIREWALL_RULE_NAME -ErrorAction SilentlyContinue

    if ($existingRule) {
        Write-Info "Firewall rule '$FIREWALL_RULE_NAME' already exists"
        Write-Info "Removing old rule and creating new one..."
        Remove-NetFirewallRule -DisplayName $FIREWALL_RULE_NAME -ErrorAction SilentlyContinue
    }

    try {
        New-NetFirewallRule `
            -DisplayName $FIREWALL_RULE_NAME `
            -Direction Inbound `
            -Action Allow `
            -Protocol TCP `
            -LocalPort $PORT `
            -Profile Any `
            -Description "Allow incoming connections for Webcam Streamer application" `
            | Out-Null

        Write-Success "Firewall rule created successfully for port $PORT"
        return $true
    } catch {
        Write-Error "Failed to create firewall rule: $_"
        Write-Info "You may need to run this script as Administrator"
        return $false
    }
}

# Verify installation
function Test-Installation {
    Write-Step "Verifying Installation"

    $allChecks = $true

    # Check package.json
    if (Test-Path "package.json") {
        Write-Success "package.json found"
    } else {
        Write-Error "package.json not found"
        $allChecks = $false
    }

    # Check server.js
    if (Test-Path "server.js") {
        Write-Success "server.js found"
    } else {
        Write-Error "server.js not found"
        $allChecks = $false
    }

    # Check public directory
    if (Test-Path "public") {
        Write-Success "public directory found"

        if (Test-Path "public/broadcaster.html") {
            Write-Success "broadcaster.html found"
        } else {
            Write-Error "broadcaster.html not found in public directory"
            $allChecks = $false
        }

        if (Test-Path "public/viewer.html") {
            Write-Success "viewer.html found"
        } else {
            Write-Error "viewer.html not found in public directory"
            $allChecks = $false
        }
    } else {
        Write-Error "public directory not found"
        $allChecks = $false
    }

    # Check node_modules
    if (Test-Path "node_modules") {
        Write-Success "node_modules directory found"

        # Check critical dependencies
        $criticalDeps = @("ws", "express", "ip")
        foreach ($dep in $criticalDeps) {
            if (Test-Path "node_modules/$dep") {
                Write-Success "Dependency '$dep' installed"
            } else {
                Write-Error "Dependency '$dep' not found"
                $allChecks = $false
            }
        }
    } else {
        Write-Error "node_modules not found. Dependencies may not be installed."
        $allChecks = $false
    }

    # Check firewall rule
    $firewallRule = Get-NetFirewallRule -DisplayName $FIREWALL_RULE_NAME -ErrorAction SilentlyContinue
    if ($firewallRule) {
        Write-Success "Firewall rule configured"
    } else {
        Write-Error "Firewall rule not found"
        $allChecks = $false
    }

    return $allChecks
}

# Get local IP addresses
function Get-LocalIpAddresses {
    Write-Step "Network Configuration"

    $adapters = Get-NetAdapter | Where-Object { $_.Status -eq "Up" }

    Write-Info "Active network adapters:"
    foreach ($adapter in $adapters) {
        $ipConfig = Get-NetIPAddress -InterfaceIndex $adapter.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue

        if ($ipConfig) {
            Write-Info "  $($adapter.Name): $($ipConfig.IPAddress)"
        }
    }

    Write-Info "`nAfter starting the server, access it at:"
    Write-Info "  Local: http://localhost:$PORT"

    $primaryIp = (Get-NetIPAddress -AddressFamily IPv4 |
                  Where-Object { $_.IPAddress -notlike "127.*" -and $_.IPAddress -notlike "169.*" } |
                  Select-Object -First 1).IPAddress

    if ($primaryIp) {
        Write-Info "  Network: http://${primaryIp}:$PORT"
    }
}

# Main setup process
function Start-Setup {
    Write-Host "`n"
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "  Webcam Streamer - Setup Script" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "`n"

    # Check Administrator privileges
    if (-not (Test-Administrator)) {
        Write-Error "This script must be run as Administrator for firewall configuration"
        Write-Info "Right-click PowerShell and select 'Run as Administrator'"
        exit 1
    }

    Write-Success "Running with Administrator privileges"

    # Run all setup steps
    $steps = @(
        @{ Name = "Node.js Check"; Function = { Test-NodeJs } },
        @{ Name = "Port Availability"; Function = { Test-PortAvailable -Port $PORT } },
        @{ Name = "Install Dependencies"; Function = { Install-Dependencies } },
        @{ Name = "Configure Firewall"; Function = { Set-FirewallRule } },
        @{ Name = "Verify Installation"; Function = { Test-Installation } }
    )

    $failedSteps = @()

    foreach ($step in $steps) {
        $result = & $step.Function
        if (-not $result) {
            $failedSteps += $step.Name
        }
    }

    # Display network configuration
    Get-LocalIpAddresses

    # Final summary
    Write-Host "`n"
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "  Setup Summary" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan

    if ($failedSteps.Count -eq 0) {
        Write-Host "`n"
        Write-Success "Setup completed successfully!"
        Write-Host "`n"
        Write-Info "To start the server, run: .\start.ps1"
        Write-Info "Or use: npm start"
        Write-Host "`n"
        exit 0
    } else {
        Write-Host "`n"
        Write-Error "Setup completed with errors in the following steps:"
        foreach ($step in $failedSteps) {
            Write-Host "  - $step" -ForegroundColor Red
        }
        Write-Host "`n"
        Write-Info "Please fix the errors above and run setup again"
        exit 1
    }
}

# Run setup
Start-Setup
