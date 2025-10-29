# Webcam Streamer

A simple WebSocket-based webcam streaming server that allows you to broadcast your webcam feed over your local network.

## Features

- 📹 Real-time webcam streaming over WebSocket
- 🌐 Automatic network discovery with connection URLs
- 🔥 Automatic Windows Firewall configuration
- 👥 Support for multiple simultaneous viewers
- 📊 Real-time statistics (FPS, latency, data transfer)
- 🔌 Auto-reconnection on network interruptions
- 📝 Comprehensive logging with timestamps

## Quick Start

### Installation

```bash
# Clone or download the project
cd webcam-streamer

# Install dependencies
npm install

# Start the server (requires Administrator privileges for firewall)
npm start
```

### Usage

1. **Start the Server**: Run `npm start` (as Administrator on first run) or use `.\start.ps1`
2. **On the Broadcasting Machine**: Click "Open Broadcaster" on the connection page
3. **On Viewing Machines**: Navigate to the network URL shown (e.g., `http://192.168.1.100:8080/viewer.html`)
4. **For Debugging**: Open `websocket_client.html` for advanced diagnostics and statistics

The server will automatically:
- Configure Windows Firewall
- Detect your local IP address
- Open your browser to the connection page

## Architecture

### Components

1. **server.js**: Main WebSocket and HTTP server
   - Manages WebSocket connections
   - Serves static files
   - Handles firewall configuration
   - Provides status API

2. **broadcaster.html**: Webcam capture and streaming page
   - Accesses system webcam
   - Captures frames at 10 fps
   - Encodes frames as JPEG
   - Sends frames via WebSocket

3. **viewer.html**: Stream viewing page
   - Receives frames via WebSocket
   - Displays live video feed
   - Shows connection statistics
   - Auto-reconnects on disconnect

### Data Flow

```
Webcam → Browser (getUserMedia) → Canvas → Base64 JPEG → WebSocket → Server → WebSocket → Viewer Browser → Display
```

## Configuration

### Port Configuration
Edit `server.js`:
```javascript
const PORT = 8080; // Change to your desired port
```

### Frame Rate Configuration
Edit `server.js`:
```javascript
const CAPTURE_INTERVAL = 100; // milliseconds (100ms = 10fps)
```

Edit `broadcaster.html`:
```javascript
captureInterval = setInterval(captureAndSendFrame, 100); // Change interval
```

### Image Quality
Edit `broadcaster.html`:
```javascript
const imageData = canvas.toDataURL('image/jpeg', 0.7); // 0.0 to 1.0 quality
```

## Requirements

- **Node.js**: Version 14.x or higher
- **Operating System**: Windows 10 or higher
- **Browser**: Chrome, Edge, or Firefox (recent versions)
- **Permissions**: Administrator rights (for firewall configuration on first run)
- **Network**: Local network with accessible ports

## Firewall Configuration

The server automatically creates a Windows Firewall rule named "WebcamStreamer" to allow incoming connections. If you encounter issues:

1. Run Command Prompt as Administrator
2. Execute:
```cmd
netsh advfirewall firewall add rule name="WebcamStreamer" dir=in action=allow protocol=TCP localport=8080
```

To remove the rule later:
```cmd
netsh advfirewall firewall delete rule name="WebcamStreamer"
```

## Troubleshooting

### "Permission Denied" when starting server
- Run Command Prompt or PowerShell as Administrator
- Navigate to project directory
- Run `npm start`

### Webcam not accessible
- Ensure no other application is using the webcam
- Check browser permissions (click lock icon in address bar)
- Try refreshing the broadcaster page

### Viewers cannot connect from remote machines
- Verify firewall rule exists: `netsh advfirewall firewall show rule name="WebcamStreamer"`
- Check that both machines are on the same network
- Verify the IP address is correct (not 127.0.0.1)
