#!/bin/bash
# Serves the street library painting app to devices on your home network.
# Double-click to start; close this window (or press Ctrl+C) to stop.
cd "$(dirname "$0")/../public"
PORT=8080
IP=$(ipconfig getifaddr en0 2>/dev/null || ipconfig getifaddr en1 2>/dev/null)
echo ""
echo "  Street Library Paint is running."
echo ""
echo "  On this Mac:   http://localhost:$PORT"
echo "  On the iPad:   http://$IP:$PORT"
echo ""
echo "  Leave this window open while painting. Close it to stop."
echo ""
python3 -m http.server $PORT --bind 0.0.0.0
