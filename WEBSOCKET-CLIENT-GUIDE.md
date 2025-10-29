# WebSocket Client - Advanced Diagnostic Tool

## Overview

`websocket_client.html` is a standalone WebSocket testing and debugging tool with advanced frame visualization and statistics. It can connect to any WebSocket server and is particularly useful for debugging the webcam-streamer.

## Features

### 📹 Frame Display
- Real-time video frame rendering from base64 JPEG data
- Automatic frame parsing from JSON messages
- Supports the webcam-streamer message format

### 📊 Real-Time Statistics
- **Frame Count**: Total frames received
- **FPS**: Calculated frame rate (rolling 10-frame average)
- **Frame Size**: Size of last frame in KB
- **Total Data**: Cumulative data received in MB
- **Latency**: Time difference between frame capture and display
- **Connection Time**: Duration of current connection

### 📋 Message Log
- Color-coded message types:
  - 🟢 Green: Connection success
  - 🔵 Cyan: Regular messages
  - 🟣 Magenta: Frame messages
  - 🟡 Yellow: Warnings
  - 🔴 Red: Errors
- Timestamped entries
- Auto-scroll to latest message
- Automatic log size management (keeps last 500 messages)

### 👁️ View Modes
- **Both**: Display frames and log simultaneously (default)
- **Frames Only**: Focus on video feed and statistics
- **Log Only**: Focus on message debugging

## How to Use

### Method 1: Direct File Opening
Simply double-click `websocket_client.html` to open it in your browser. No server required!

### Method 2: Via HTTP Server
```bash
# Using Python
python -m http.server 8000

# Then open browser to:
# http://localhost:8000/websocket_client.html
```

### Method 3: Via Node.js Server
If your webcam-streamer server is running, you can access it at:
```
http://localhost:8080/websocket_client.html
```

## Usage Instructions

### 1. Connect to WebSocket Server

**Default URL**: `ws://127.0.0.1:8080`

**For webcam-streamer:**
- Local: `ws://localhost:8080`
- Network: `ws://YOUR_IP:8080`

**Steps:**
1. Enter WebSocket URL in the text field
2. Click **Connect**
3. Watch for connection status indicator (🟢 green = connected)

### 2. View Frames

Once connected to a webcam-streamer broadcaster:
- Frames appear in the left panel automatically
- Statistics update in real-time
- FPS calculated from actual frame arrival times
- Latency shows network delay

### 3. Monitor Messages

The right panel shows all WebSocket messages:
- Connection events
- Frame arrivals
- Server messages
- Errors and warnings

### 4. Change View Mode

Click view mode buttons to change layout:
- **Both**: See frames and log together
- **Frames Only**: Maximize frame view
- **Log Only**: Maximize log view

### 5. Clear Data

- **Clear Log**: Remove all log entries
- **Clear Stats**: Reset frame counter and statistics

## Message Format Support

### Webcam Streamer Format (JSON)
```javascript
{
  "type": "frame",
  "data": "data:image/jpeg;base64,/9j/4AAQSkZJRg...",
  "timestamp": 1698765432100
}
```

### Server Welcome Message
```javascript
{
  "type": "connected",
  "message": "Connected to webcam streamer",
  "timestamp": 1698765432100
}
```

### Plain Text Messages
Any non-JSON message is displayed as text in the log.

## Testing Scenarios

### Test 1: Basic WebSocket Connection
```
URL: ws://localhost:8080
Expected: Connection successful, welcome message
```

### Test 2: Frame Reception
```
URL: ws://localhost:8080
Prerequisite: Broadcaster running
Expected: Frames displayed at ~10 FPS
```

### Test 3: Network Connection
```
URL: ws://192.168.1.X:8080
Expected: Remote frames displayed
```

### Test 4: Connection Failure
```
URL: ws://localhost:9999
Expected: Error message in log, red status indicator
```

## Troubleshooting

### No Frames Appearing
**Symptoms**: Connected but no frames shown

**Possible Causes:**
- No broadcaster connected to server
- Wrong message format
- CORS issues (if client on different origin)

**Fix:**
1. Open `http://localhost:8080/broadcaster.html`
2. Allow webcam permissions
3. Check websocket_client.html receives frame messages

### Connection Refused
**Symptoms**: Can't connect to WebSocket

**Possible Causes:**
- Server not running
- Wrong IP/port
- Firewall blocking connection

**Fix:**
1. Verify server is running: `http://localhost:8080`
2. Check firewall rule exists
3. Verify URL format: `ws://` not `http://`

### Frames Frozen
**Symptoms**: FPS drops to 0, frames stop updating

**Possible Causes:**
- Broadcaster disconnected
- Network interruption
- Browser tab backgrounded (throttled)

**Fix:**
1. Check broadcaster still running
2. Bring tab to foreground
3. Reconnect to server

### High Latency
**Symptoms**: Latency > 500ms

**Possible Causes:**
- Network congestion
- Slow connection
- Server overloaded

**Fix:**
1. Check network quality
2. Reduce frame quality in broadcaster
3. Close other bandwidth-heavy applications

## Keyboard Shortcuts

While browser window focused:
- `F5` or `Ctrl+R`: Refresh page (disconnects)
- `F12`: Open browser DevTools for advanced debugging

## Browser Compatibility

Tested and working on:
- ✅ Chrome/Edge (Chromium) 90+
- ✅ Firefox 88+
- ✅ Safari 14+
- ✅ Opera 76+

## Advanced Usage

### Custom WebSocket Servers

This client works with ANY WebSocket server:

**Example 1: Echo Server**
```
ws://echo.websocket.org
```

**Example 2: Custom Server**
```javascript
// Send JSON messages in this format:
{
  "type": "frame",
  "data": "data:image/jpeg;base64,...",
  "timestamp": Date.now()
}
```

### Integration with Other Projects

You can use this client to debug:
- Video streaming servers
- Real-time data feeds
- WebSocket APIs
- IoT device streams
- Security camera feeds

Just ensure messages include:
- `type: "frame"` for images
- `data:` with base64 encoded image (JPEG, PNG, etc.)
- `timestamp:` for latency calculation

## Performance Notes

### Frame Rate
- Designed for 10-30 FPS
- Higher FPS may cause browser performance issues
- FPS calculated as rolling average of last 10 frames

### Memory Usage
- Log entries limited to 500 messages
- Old frames automatically garbage collected
- Typical memory: ~50-100 MB

### Network Bandwidth
At 10 FPS with 0.7 JPEG quality:
- ~50-100 KB per frame
- ~500 KB - 1 MB per second
- ~30-60 MB per minute

## Security Considerations

### Local Network Only
- Designed for local network use
- No authentication built-in
- Don't expose to internet without security

### HTTPS/WSS
For secure connections:
- Use `wss://` instead of `ws://`
- Requires valid SSL certificate on server
- Self-signed certificates will show browser warning

## Comparison: viewer.html vs websocket_client.html

| Feature | viewer.html | websocket_client.html |
|---------|-------------|----------------------|
| Purpose | Simple viewer | Diagnostic tool |
| Statistics | Basic | Advanced |
| Message Log | No | Yes |
| View Modes | Fixed | Switchable |
| Auto-Connect | No | No |
| Standalone | No | Yes |
| Generic WS | No | Yes |

**Use viewer.html when:**
- Just want to view stream
- Integrated with server
- Simple use case

**Use websocket_client.html when:**
- Debugging connections
- Monitoring performance
- Testing different servers
- Need detailed statistics
- Troubleshooting issues

## Development

### Modify Frame Display
Edit line ~45-55 for `#frameDisplay` styles:
```css
#frameDisplay {
  width: 100%;
  max-width: 640px;  /* Change max width */
  /* ... */
}
```

### Change Color Scheme
Edit CSS variables at top of `<style>` section:
```css
body {
  background: #111;  /* Background color */
  color: #0f0;       /* Text color */
}
```

### Add New Message Types
Edit the `socket.onmessage` handler:
```javascript
if (data.type === "your_type") {
  // Handle new message type
}
```

## Tips & Tricks

### Tip 1: Side-by-Side Testing
Open multiple tabs/windows to compare:
- Tab 1: Broadcaster
- Tab 2: websocket_client.html
- Tab 3: viewer.html

### Tip 2: Network Testing
Test connection quality:
1. Note FPS and latency when local
2. Connect from another device
3. Compare statistics

### Tip 3: Frame Quality Testing
Adjust broadcaster JPEG quality:
1. Monitor frame size in websocket_client.html
2. Check FPS impact
3. Balance quality vs. bandwidth

### Tip 4: Log Export
To save log for debugging:
1. Open DevTools (F12)
2. Console tab
3. Right-click → Save as...

### Tip 5: Performance Baseline
Establish baseline performance:
- Local FPS: Should be ~10 FPS
- Local latency: Should be <50ms
- Network FPS: Should be ~8-10 FPS
- Network latency: Should be <200ms

## Support

For issues specific to webcam_client.html, check:
1. Browser console (F12) for JavaScript errors
2. Network tab for WebSocket connection details
3. SETUP-GUIDE.md for general troubleshooting

## Future Enhancements

Potential features for future versions:
- [ ] Send messages to server (two-way communication)
- [ ] Record frames to video file
- [ ] Screenshot capture
- [ ] Multiple connection support
- [ ] Custom message filters
- [ ] Export statistics to CSV
- [ ] Frame comparison tool
- [ ] Bandwidth throttling simulation
