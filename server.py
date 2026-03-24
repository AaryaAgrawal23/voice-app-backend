

from http.server import BaseHTTPRequestHandler, HTTPServer
from livekit import api

API_KEY="APIQzVMukGtbXeh"
API_SECRET ="aTN1eKWNPx1EifDm6kMgBrzjRWRULVhS9SVbgWs6tEg"

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        # 🔥 Generate token
        token = (
            api.AccessToken(
                api_key=API_KEY,
                api_secret=API_SECRET
            )
            .with_identity("user1")
            .with_grants(
                api.VideoGrants(
                    room_join=True,
                    room="playground-1"
                )
            )
              .with_metadata('{"agentName":"voice-bot-aarya"}')
        )

        jwt = token.to_jwt()

        # 🔥 Send token
        self.send_response(200)
        self.send_header('Content-type', 'text/plain')
        self.end_headers()
        self.wfile.write(jwt.encode())

# 🔥 Start server
server = HTTPServer(('0.0.0.0', 8000), Handler)
print("Server running on http://localhost:8000")
server.serve_forever()