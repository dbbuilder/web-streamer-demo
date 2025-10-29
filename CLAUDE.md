# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

A WebSocket-based webcam streaming server that broadcasts webcam feed from one browser (broadcaster) to multiple viewers over a local network. The project consists of a Node.js server and two HTML client pages.

## Quick Start Commands

### Automated Setup (Windows - Recommended)

```powershell
# One-time setup (run as Administrator)
.\setup.ps1

# Start server with diagnostics
.\start.ps1
```

### Manual Setup (All Platforms)

```bash
# Install dependencies
npm install

# Start server (requires Administrator/sudo on Windows for firewall configuration)
npm start

# Development mode (same as start)
npm dev
```

**Important**: First run requires Administrator privileges on Windows to configure the firewall rule "WebcamStreamer" for port 8080.

## PowerShell Automation Scripts (Windows)

### setup.ps1 - Complete Setup Script

**Purpose**: One-time setup with comprehensive validation and configuration

**Requirements**: Must run as Administrator

**What it does:**
1. Verifies Node.js installation (>= 14.0.0)
2. Checks port 8080 availability (shows conflicting processes)
3. Installs npm dependencies (ws, express, ip)
4. Configures Windows Firewall rule "WebcamStreamer"
5. Verifies all required files exist (server.js, HTML files)
6. Displays network configuration and connection URLs

**Usage:**
```powershell
# Open PowerShell as Administrator
.\setup.ps1
```

**When to run:**
- First time installation
- After moving project
- When firewall rules are deleted
- After dependency corruption

### start.ps1 - Server Startup with Diagnostics

**Purpose**: Start server with pre-flight checks and error analysis

**Requirements**: Regular user (no admin needed after setup)

**Pre-flight checks:**
1. Node.js installation and version
2. Required files present
3. Dependencies installed (node_modules)
4. Port 8080 availability
5. Firewall rule exists
6. Network connectivity

**Error diagnostics:**
- `EADDRINUSE`: Shows process using port, suggests kill command
- `MODULE_NOT_FOUND`: Suggests `npm install`
- `EACCES/EPERM`: Suggests running as Administrator
- Logs to `server.log` and `server.error.log`

**Usage:**
```powershell
.\start.ps1
```

**Features:**
- Automatic browser opening to connection page
- Real-time server monitoring
- Clean shutdown on Ctrl+C
- Detailed connection URLs (local + network)

**Note**: See SETUP-GUIDE.md for comprehensive setup instructions and troubleshooting.

## Architecture Overview

### Three-Component System

1. **server.js** - Node.js WebSocket + HTTP server
   - Manages WebSocket connections and message routing
   - Serves static files from `public/` directory
   - Handles Windows firewall configuration via `netsh` commands
   - Provides `/api/status` endpoint for client count and uptime
   - Automatically opens browser to connection info page on startup

2. **public/broadcaster.html** - Webcam capture client
   - Uses `getUserMedia()` to access system webcam
   - Captures frames at 10 fps (100ms interval)
   - Converts frames to base64 JPEG via Canvas API
   - Sends frames to server via WebSocket with type 'frame'

3. **public/viewer.html** - Stream viewing client
   - Receives frames via WebSocket
   - Displays frames on canvas element
   - Shows connection statistics (FPS, latency, data rate)
   - Auto-reconnects on disconnection

4. **websocket_client.html** - Advanced diagnostic client (standalone)
   - Generic WebSocket testing and debugging tool
   - Frame display with real-time statistics
   - Message log with colored output
   - View mode toggle (frames/log/both)
   - FPS, latency, and bandwidth monitoring
   - Can connect to any WebSocket server
   - Doesn't require server to be running to open

### Data Flow

```
Webcam → getUserMedia() → Canvas → toDataURL('image/jpeg') → WebSocket {type: 'frame'} → Server → Broadcast to all viewers → Display on Canvas
```

### WebSocket Message Protocol

**From Broadcaster:**
```javascript
{
  type: 'frame',
  data: 'data:image/jpeg;base64,...',
  timestamp: Date.now()
}
```

**From Server (on connection):**
```javascript
{
  type: 'connected',
  message: 'Connected to webcam streamer',
  timestamp: Date.now()
}
```

## Key Configuration Points

### Frame Rate Configuration
- **Server**: `CAPTURE_INTERVAL = 100` (ms) in server.js:10
- **Broadcaster**: `setInterval(captureAndSendFrame, 100)` in broadcaster.html
- Both must match for consistent streaming

### Port Configuration
- **Default**: `PORT = 8080` in server.js:9
- Change both the server port and firewall rule if modifying

### JPEG Quality
- **Broadcaster**: `canvas.toDataURL('image/jpeg', 0.7)` in broadcaster.html
- Range: 0.0 (lowest) to 1.0 (highest quality)
- Lower quality = less bandwidth, more compression artifacts

## Firewall Management

The server automatically manages Windows Firewall rules:

**Check if rule exists:**
```cmd
netsh advfirewall firewall show rule name="WebcamStreamer"
```

**Manually add rule:**
```cmd
netsh advfirewall firewall add rule name="WebcamStreamer" dir=in action=allow protocol=TCP localport=8080
```

**Remove rule:**
```cmd
netsh advfirewall firewall delete rule name="WebcamStreamer"
```

## Network Architecture

- **Local access**: `ws://localhost:8080`
- **Network access**: `ws://{local_ip}:8080` (detected via `ip` package)
- Server automatically detects local IP and displays both URLs
- Broadcaster must run on same machine as server
- Viewers connect from any machine on local network

## Client Connection Management

- All WebSocket clients stored in `clients` Set (server.js:23)
- Server broadcasts frames to all clients except sender
- Connections tracked by IP address in logs
- Graceful cleanup on `SIGINT` (Ctrl+C)
- Error handling for client disconnects and WebSocket errors

## Development Notes

### Adding New Message Types
When adding new WebSocket message types beyond 'frame':
1. Define message structure in both broadcaster/viewer
2. Add handler in server.js `ws.on('message')` callback (line 106)
3. Update client message parsing logic
4. Document message format in this file

### Modifying Stream Quality
Trade-offs between quality, latency, and bandwidth:
- **Higher FPS**: Decrease CAPTURE_INTERVAL (increases CPU, bandwidth)
- **Higher quality**: Increase toDataURL quality parameter (increases bandwidth)
- **Lower latency**: Reduce frame buffering, use smaller quality/resolution

### Platform Compatibility
- Firewall configuration is Windows-specific (netsh commands)
- Browser opening command varies by platform (server.js:285-286)
- WebSocket and MediaDevices APIs are cross-browser compatible

## Dependencies

- **ws** (^8.14.2): WebSocket server implementation
- **express** (^4.18.2): HTTP server and static file serving
- **ip** (^1.1.8): Network interface detection for local IP

## Troubleshooting

### Server won't start
- Check if port 8080 is already in use
- Ensure Administrator/sudo privileges for firewall configuration
- Check Node.js version (requires 14.x+)

### Webcam not accessible in broadcaster
- Close other apps using webcam
- Check browser permissions (address bar lock icon)
- Refresh page to re-trigger permission prompt

### Viewers can't connect remotely
- Verify firewall rule exists
- Confirm both machines on same local network
- Check IP address is not 127.0.0.1 or localhost
- Test connectivity: `telnet {server_ip} 8080`
