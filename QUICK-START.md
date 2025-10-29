# Webcam Streamer - Quick Start

## Windows Setup (3 Steps)

### 1. Open PowerShell as Administrator
- Press `Win + X`
- Select "Windows PowerShell (Admin)" or "Terminal (Admin)"

### 2. Navigate and Run Setup
```powershell
cd path\to\webcam-streamer
.\setup.ps1
```

### 3. Start Server
```powershell
.\start.ps1
```

**Done!** Browser opens automatically.

## First Time? Run This:

```powershell
# If you get execution policy error:
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Then run setup:
.\setup.ps1
```

## Daily Use

```powershell
# Just run this (no admin needed):
.\start.ps1
```

## Connection URLs

After starting, use these URLs:

**Broadcasting (same computer):**
```
http://localhost:8080/broadcaster.html
```

**Viewing (other devices):**
```
http://YOUR_IP_ADDRESS:8080/viewer.html
```

**Debugging/Diagnostics:**
```
http://localhost:8080/websocket_client.html
or just double-click websocket_client.html (works without server)
```

Your IP address is displayed when the server starts.

## What's websocket_client.html?

An advanced diagnostic tool that shows:
- Real-time frame display
- FPS, latency, bandwidth statistics
- Full message log with timestamps
- Connection status monitoring
- View mode switching (frames/log/both)

Perfect for troubleshooting connection issues!

## Common Issues

### "Port 8080 is already in use"

The script shows which process is using it.

**Fix:**
```powershell
Stop-Process -Id <PID> -Force
```

### "Firewall rule not found"

**Fix:**
```powershell
.\setup.ps1
```
(Run as Administrator)

### "Dependencies not installed"

**Fix:**
```powershell
npm install
```

### "Remote viewers can't connect"

**Checklist:**
- [ ] Ran `setup.ps1` as Administrator
- [ ] Both devices on same WiFi/network
- [ ] Using correct IP (not 127.0.0.1)
- [ ] Firewall rule enabled

## Files Included

- **setup.ps1** - One-time setup (run as admin)
- **start.ps1** - Start server with diagnostics
- **SETUP-GUIDE.md** - Detailed troubleshooting
- **server.js** - Node.js server code
- **public/broadcaster.html** - Webcam page
- **public/viewer.html** - Viewing page

## Stop Server

Press `Ctrl + C` in PowerShell window

## Need More Help?

See **SETUP-GUIDE.md** for detailed troubleshooting and explanations.
