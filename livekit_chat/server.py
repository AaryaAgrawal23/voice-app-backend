from http.server import BaseHTTPRequestHandler, HTTPServer
from livekit import api

API_KEY = "APIQzVMukGtbXeh"
API_SECRET = "aTN1eKWNPx1EifDm6kMgBrzjRWRULVhS9SVbgWs6tEg"

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        token = (
            api.AccessToken(API_KEY, API_SECRET)
            .with_identity("user")
            .with_grants(
                api.VideoGrants(
                    room_join=True,
                    room="chat-room"
                )
            )
        )

        jwt = token.to_jwt()

        self.send_response(200)
        self.send_header('Content-type', 'text/plain')
        self.end_headers()
        self.wfile.write(jwt.encode())

server = HTTPServer(('0.0.0.0', 8000), Handler)
print("Server running on http://localhost:8000")
server.serve_forever()