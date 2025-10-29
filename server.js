const WebSocket = require('ws');
const express = require('express');
const http = require('http');
const ip = require('ip');
const { exec } = require('child_process');
const path = require('path');

// Configuration
const PORT = 8080;
const CAPTURE_INTERVAL = 100; // milliseconds between frames (10 fps)

// Create Express app and HTTP server
const app = express();
const server = http.createServer(app);

// Serve static files from public directory
app.use(express.static('public'));

// Create WebSocket server
const wss = new WebSocket.Server({ server });

// Store connected clients
const clients = new Set();

// Logging function
function log(message) {
    const timestamp = new Date().toISOString();
    console.log(`[${timestamp}] ${message}`);
}

// Error handling function
function logError(message, error) {
    const timestamp = new Date().toISOString();
    console.error(`[${timestamp}] ERROR: ${message}`, error);
}

// Open Windows Firewall port
function openFirewallPort() {
    return new Promise((resolve, reject) => {
        const ruleName = 'WebcamStreamer';
        const command = `netsh advfirewall firewall show rule name="${ruleName}"`;
        
        log('Checking Windows Firewall rules...');
        
        // Check if rule already exists
        exec(command, (error, stdout, stderr) => {
            if (error) {
                // Rule doesn't exist, create it
                log(`Firewall rule not found. Creating rule for port ${PORT}...`);
                const addCommand = `netsh advfirewall firewall add rule name="${ruleName}" dir=in action=allow protocol=TCP localport=${PORT}`;
                
                exec(addCommand, (addError, addStdout, addStderr) => {
                    if (addError) {
                        logError('Failed to add firewall rule. You may need to run as Administrator.', addError);
                        reject(addError);
                        return;
                    }
                    log(`Firewall rule created successfully for port ${PORT}`);
                    resolve();
                });
            } else {
                log('Firewall rule already exists');
                resolve();
            }
        });
    });
}

// Get local IP address
function getLocalIpAddress() {
    try {
        const localIp = ip.address();
        log(`Local IP Address: ${localIp}`);
        return localIp;
    } catch (error) {
        logError('Failed to get local IP address', error);
        return 'localhost';
    }
}

// Capture webcam frame using HTML5 getUserMedia
// Note: This requires a browser context, so we'll send instructions to the client
function startWebcamCapture() {
    log('Webcam capture will be handled by the browser client');
}

// Handle WebSocket connections
wss.on('connection', (ws, req) => {
    const clientIp = req.socket.remoteAddress;
    log(`New client connected from ${clientIp}`);
    
    clients.add(ws);
    
    // Send welcome message
    try {
        ws.send(JSON.stringify({
            type: 'connected',
            message: 'Connected to webcam streamer',
            timestamp: Date.now()
        }));
    } catch (error) {
        logError('Failed to send welcome message', error);
    }
    
    // Handle incoming messages from client
    ws.on('message', (message) => {
        try {
            const data = JSON.parse(message);
            
            // If client sends webcam frame, broadcast to all other clients
            if (data.type === 'frame') {
                log(`Received frame from client, broadcasting to ${clients.size - 1} other clients`);
                
                // Broadcast frame to all clients except sender
                clients.forEach((client) => {
                    if (client !== ws && client.readyState === WebSocket.OPEN) {
                        try {
                            client.send(JSON.stringify({
                                type: 'frame',
                                data: data.data,
                                timestamp: data.timestamp
                            }));
                        } catch (error) {
                            logError('Failed to broadcast frame to client', error);
                        }
                    }
                });
            }
        } catch (error) {
            logError('Failed to parse client message', error);
        }
    });
    
    // Handle client disconnect
    ws.on('close', () => {
        log(`Client disconnected from ${clientIp}`);
        clients.delete(ws);
    });
    
    // Handle errors
    ws.on('error', (error) => {
        logError(`WebSocket error for client ${clientIp}`, error);
        clients.delete(ws);
    });
});

// Serve connection info page
app.get('/', (req, res) => {
    const localIp = getLocalIpAddress();
    res.send(`
        <!DOCTYPE html>
        <html>
        <head>
            <title>Webcam Streamer - Connection Info</title>
            <style>
                body {
                    font-family: Arial, sans-serif;
                    max-width: 800px;
                    margin: 50px auto;
                    padding: 20px;
                    background-color: #f5f5f5;
                }
                .info-box {
                    background-color: white;
                    padding: 30px;
                    border-radius: 10px;
                    box-shadow: 0 2px 10px rgba(0,0,0,0.1);
                }
                h1 {
                    color: #333;
                    margin-bottom: 20px;
                }
                .connection-info {
                    background-color: #e8f4f8;
                    padding: 15px;
                    border-radius: 5px;
                    margin: 20px 0;
                    font-family: monospace;
                    font-size: 18px;
                }
                .buttons {
                    margin-top: 30px;
                }
                button {
                    background-color: #4CAF50;
                    color: white;
                    padding: 15px 30px;
                    border: none;
                    border-radius: 5px;
                    font-size: 16px;
                    cursor: pointer;
                    margin-right: 10px;
                }
                button:hover {
                    background-color: #45a049;
                }
                .instructions {
                    margin-top: 30px;
                    padding: 20px;
                    background-color: #fff3cd;
                    border-radius: 5px;
                }
                .status {
                    margin-top: 20px;
                    padding: 10px;
                    border-radius: 5px;
                }
                .status.connected {
                    background-color: #d4edda;
                    color: #155724;
                }
            </style>
        </head>
        <body>
            <div class="info-box">
                <h1>📹 Webcam Streamer Server</h1>
                <p>Server is running and ready to stream!</p>
                
                <div class="connection-info">
                    <strong>Local Connection:</strong> ws://localhost:${PORT}<br>
                    <strong>Network Connection:</strong> ws://${localIp}:${PORT}
                </div>
                
                <div class="buttons">
                    <button onclick="window.location.href='/broadcaster.html'">Open Broadcaster (This Machine)</button>
                    <button onclick="window.location.href='/viewer.html'">Open Viewer</button>
                </div>
                
                <div class="instructions">
                    <h3>Instructions:</h3>
                    <ol>
                        <li><strong>On this machine:</strong> Click "Open Broadcaster" to start streaming from your webcam</li>
                        <li><strong>On other machines:</strong> Open a browser and navigate to:
                            <br><code>http://${localIp}:${PORT}/viewer.html</code></li>
                        <li>Viewers will see the live stream from the broadcaster</li>
                    </ol>
                </div>
                
                <div class="status connected">
                    ✓ Server Active | Connected Clients: <span id="clientCount">0</span>
                </div>
            </div>
            
            <script>
                // Update client count periodically
                setInterval(() => {
                    fetch('/api/status')
                        .then(r => r.json())
                        .then(data => {
                            document.getElementById('clientCount').textContent = data.clients;
                        })
                        .catch(err => console.error('Failed to get status:', err));
                }, 2000);
            </script>
        </body>
        </html>
    `);
});

// API endpoint to get server status
app.get('/api/status', (req, res) => {
    res.json({
        clients: clients.size,
        uptime: process.uptime(),
        port: PORT
    });
});

// Start server
async function startServer() {
    try {
        // Open firewall port
        await openFirewallPort();
        
        // Start HTTP and WebSocket server
        server.listen(PORT, () => {
            const localIp = getLocalIpAddress();
            log(`Server started successfully`);
            log(`Local URL: http://localhost:${PORT}`);
            log(`Network URL: http://${localIp}:${PORT}`);
            log(`WebSocket URL: ws://${localIp}:${PORT}`);
            
            // Open browser to show connection info
            const url = `http://localhost:${PORT}`;
            const startCommand = process.platform === 'win32' ? 'start' : 
                                process.platform === 'darwin' ? 'open' : 'xdg-open';
            
            exec(`${startCommand} ${url}`, (error) => {
                if (error) {
                    logError('Failed to open browser automatically', error);
                    log(`Please manually open: ${url}`);
                }
            });
        });
        
        // Start webcam capture
        startWebcamCapture();
        
    } catch (error) {
        logError('Failed to start server', error);
        process.exit(1);
    }
}

// Handle graceful shutdown
process.on('SIGINT', () => {
    log('Shutting down server...');
    
    // Close all client connections
    clients.forEach((client) => {
        try {
            client.close();
        } catch (error) {
            logError('Error closing client connection', error);
        }
    });
    
    // Close server
    server.close(() => {
        log('Server shut down successfully');
        process.exit(0);
    });
});

// Handle uncaught errors
process.on('uncaughtException', (error) => {
    logError('Uncaught exception', error);
    process.exit(1);
});

process.on('unhandledRejection', (reason, promise) => {
    logError('Unhandled rejection at:', promise);
    logError('Reason:', reason);
});

// Start the server
startServer();
