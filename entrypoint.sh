#!/bin/sh

# Static server with SPA fallback: unknown paths serve index.html so client-side routes load directly.
python - <<'EOF'
import http.server
import os

ROOT = "/app"


class SPAHandler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=ROOT, **kwargs)

    def send_head(self):
        # missing files with an extension (e.g. /assets/x.js) still 404
        last_segment = self.path.split("?")[0].rsplit("/", 1)[-1]
        if "." not in last_segment and not os.path.exists(self.translate_path(self.path)):
            self.path = "/index.html"
        return super().send_head()


http.server.ThreadingHTTPServer(("", 8000), SPAHandler).serve_forever()
EOF
