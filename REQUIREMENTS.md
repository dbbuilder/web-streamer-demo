# Webcam Streamer - Requirements

## Functional Requirements

### Core Features
1. **WebSocket Server**
   - Must create a WebSocket server on configurable port (default: 8080)
   - Must handle multiple concurrent client connections
   - Must broadcast video frames from broadcaster to all viewers
   - Must support real-time streaming with minimal latency

2. **Webcam Capture**
   - Must capture video from system webcam using browser APIs
   - Must convert video frames to base64-encoded JPEG images
   - Must send frames at configurable rate (default: 10 fps)
   - Must handle webcam permission requests gracefully

3. **Windows Firewall Integration**
   - Must automatically check for existing firewall rules
   - Must create firewall rule to allow incoming connections on specified port
   - Must handle insufficient permissions gracefully
   - Must provide clear error messages if firewall configuration fails

4. **Network Discovery**
   - Must detect and display local IP address
   - Must display both localhost and network URLs
   - Must automatically open connection info page in default browser
   - Must provide copy-paste ready URLs for remote access

5. **Web Interface**
   - Must provide connection info page showing all access URLs
   - Must provide broadcaster page for webcam streaming
   - Must provide viewer page for receiving stream
   - Must display connection status and statistics

### Technical Requirements

1. **Error Handling**
   - Must handle WebSocket connection failures
   - Must handle webcam access denied scenarios
   - Must handle network errors gracefully
   - Must log all errors with timestamps
   - Must attempt automatic reconnection on disconnection

2. **Logging**
   - Must log all server events with ISO timestamps
   - Must log client connections and disconnections
   - Must log frame transmission statistics
   - Must differentiate between info, warning, and error logs

3. **Performance**
   - Must stream at 10 fps minimum
   - Must keep latency under 500ms on local network
   - Must handle at least 5 concurrent viewers
   - Must compress images to reduce bandwidth

4. **Security**
   - Must only open required firewall port
   - Must validate all WebSocket messages
   - Must handle malformed data gracefully
   - Must close connections cleanly on shutdown

## Non-Functional Requirements

1. **Usability**
   - Must be simple to start (single command)
   - Must require no manual configuration
   - Must provide clear instructions on connection page
   - Must work on Windows systems

2. **Reliability**
   - Must handle unexpected disconnections
   - Must clean up resources on shutdown
   - Must recover from transient errors
   - Must maintain stable connections

3. **Maintainability**
   - Must include comprehensive inline comments
   - Must follow consistent coding style
   - Must have clear separation of concerns
   - Must include documentation

## Dependencies

1. **Node.js Packages**
   - ws: WebSocket server implementation
   - express: HTTP server and static file serving
   - ip: Network interface detection

2. **Browser APIs**
   - WebSocket API: Client-side WebSocket connections
   - MediaDevices API: Webcam access
   - Canvas API: Frame capture and encoding

3. **System Requirements**
   - Node.js 14.x or higher
   - Windows 10 or higher
   - Modern web browser (Chrome, Edge, Firefox)
   - Administrator privileges (for firewall configuration)

## Success Criteria

1. Server starts successfully on specified port
2. Firewall rule is created automatically
3. Connection page opens in browser automatically
4. Broadcaster can access webcam and stream successfully
5. Viewers can connect from remote machines
6. Stream maintains 10 fps with acceptable latency
7. System handles errors gracefully without crashes
8. All resources are cleaned up on shutdown
