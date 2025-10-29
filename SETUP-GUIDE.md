# Webcam Streamer - Setup Guide

Quick setup and start guide for Windows users.

## Prerequisites

- **Windows 10 or 11**
- **Node.js 14.x or higher** - Download from [nodejs.org](https://nodejs.org/)
- **Administrator privileges** (for firewall configuration)

## Quick Start (First Time Setup)

### Step 1: Run Setup Script

Open PowerShell **as Administrator**:

1. Press `Win + X`
2. Select "Windows PowerShell (Admin)" or "Terminal (Admin)"
3. Navigate to the project directory:
   ```powershell
   cd path\to\webcam-streamer
   ```
4. Run the setup script:
   ```powershell
   .\setup.ps1
   ```

The setup script will:
- Verify Node.js installation
- Install all npm dependencies
- Configure Windows Firewall to allow port 8080
- Check that all required files exist
- Display your network configuration

**If you get an execution policy error:**
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Step 2: Start the Server

After successful setup, start the server:

```powershell
.\start.ps1
```

The start script will:
- Run comprehensive pre-flight checks
- Start the Node.js server
- Display connection URLs
- Open your browser automatically
- Monitor the server for errors

## What the Scripts Do

### setup.ps1 (Run as Administrator)

**Purpose**: Complete one-time setup and configuration

**Checks and Actions:**
1. Verifies Node.js installation (version 14.0.0+)
2. Checks if port 8080 is available
3. Installs npm dependencies (ws, express, ip)
4. Creates Windows Firewall rule "WebcamStreamer"
5. Verifies all required files exist
6. Displays network configuration

**When to run:**
- First time setup
- After moving project to new location
- When firewall rules are deleted
- When dependencies are corrupted

### start.ps1 (Regular user)

**Purpose**: Start the server with diagnostics

**Pre-Flight Checks:**
1. Node.js installation and version
2. Required files (server.js, package.json, HTML files)
3. Dependencies installed (node_modules)
4. Port 8080 availability
5. Firewall rule exists
6. Network connectivity

**Diagnostics:**
- If server fails to start, displays detailed error messages
- Suggests specific fixes for common problems
- Monitors server output for crashes
- Logs to server.log and server.error.log

**Error Analysis:**
- `EADDRINUSE`: Port already in use - shows which process
- `MODULE_NOT_FOUND`: Missing dependencies - suggests npm install
- `EACCES/EPERM`: Permission denied - suggests running as admin

## Connection URLs

After starting, you'll see:

**Local (same machine):**
```
http://localhost:8080
```

**Network (other devices):**
```
http://192.168.1.XXX:8080
```

**Usage:**
1. **On broadcasting machine**: Open `http://localhost:8080/broadcaster.html`
2. **On viewing machines**: Open `http://YOUR_IP:8080/viewer.html`

## Common Issues and Fixes

### "PowerShell script not running"

**Error:** `execution of scripts is disabled on this system`

**Fix:**
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### "Node.js is not installed"

**Fix:**
1. Download from [nodejs.org](https://nodejs.org/)
2. Install (check "Add to PATH")
3. Restart PowerShell
4. Verify: `node --version`

### "Port 8080 is already in use"

The script will show which process is using the port.

**Fix Option 1 - Kill the process:**
```powershell
Stop-Process -Id <PID> -Force
```

**Fix Option 2 - Change the port:**
1. Edit `server.js` - change `const PORT = 8080` to another port
2. Re-run setup.ps1 to update firewall rule

### "Firewall rule not found"

**Fix:**
Run setup.ps1 as Administrator

### "Remote viewers cannot connect"

**Checks:**
1. Firewall rule exists: Run `setup.ps1` as Administrator
2. Both machines on same network
3. Using correct IP address (not 127.0.0.1)
4. Windows Firewall isn't blocking at network level
5. Router isn't blocking the connection

**Manual firewall rule:**
```powershell
New-NetFirewallRule -DisplayName "WebcamStreamer" -Direction Inbound -Action Allow -Protocol TCP -LocalPort 8080
```

### "Dependencies not installed"

**Fix:**
```powershell
npm install
```

Or run `setup.ps1` again.

### "Server starts but crashes immediately"

**Check logs:**
```powershell
Get-Content server.error.log
```

Common causes:
- Missing dependencies: Run `npm install`
- Port conflict: Kill process or change port
- Permissions: Run as Administrator

### "Browser doesn't open automatically"

This is just a convenience feature. Manually open:
```
http://localhost:8080
```

## Manual Installation (Without Scripts)

If you prefer not to use the PowerShell scripts:

```powershell
# Install dependencies
npm install

# Configure firewall (as Administrator)
netsh advfirewall firewall add rule name="WebcamStreamer" dir=in action=allow protocol=TCP localport=8080

# Start server
npm start
```

## Stopping the Server

Press `Ctrl + C` in the PowerShell window running the server.

The start.ps1 script will cleanly shut down the server.

## Uninstalling

To remove the firewall rule:

```powershell
Remove-NetFirewallRule -DisplayName "WebcamStreamer"
```

Or use the Windows GUI:
1. Windows Security → Firewall & network protection
2. Advanced settings → Inbound Rules
3. Find "WebcamStreamer" → Delete

## Additional Help

**Check if server is running:**
```powershell
Get-NetTCPConnection -LocalPort 8080
```

**View active firewall rules:**
```powershell
Get-NetFirewallRule -DisplayName "WebcamStreamer" | Format-List
```

**Check Node.js version:**
```powershell
node --version
npm --version
```

**Re-install dependencies:**
```powershell
Remove-Item -Recurse -Force node_modules
npm install
```

## Development Mode

For development, you can start without the diagnostics:

```powershell
npm start
```

Or run Node.js directly:

```powershell
node server.js
```

Both are equivalent and will start the server on port 8080.

## Troubleshooting Checklist

If nothing works, go through this checklist:

- [ ] Node.js installed (run `node --version`)
- [ ] In correct directory (check `ls` shows package.json and server.js)
- [ ] Dependencies installed (check node_modules exists)
- [ ] Port 8080 available (check `Get-NetTCPConnection -LocalPort 8080`)
- [ ] Firewall rule exists (check `Get-NetFirewallRule -DisplayName "WebcamStreamer"`)
- [ ] Network adapter has valid IP (check `ipconfig`)
- [ ] Running PowerShell as Administrator for setup
- [ ] Execution policy allows scripts (check `Get-ExecutionPolicy`)

If all checks pass and server still doesn't work, check server.error.log for specific error messages.
