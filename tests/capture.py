"""Isolated AppSocket receiver used by the Compose integration tests."""

import socketserver
from pathlib import Path
from shutil import copyfileobj
from tempfile import NamedTemporaryFile


class Capture(socketserver.StreamRequestHandler):
    def handle(self):
        self.request.settimeout(30)
        with NamedTemporaryFile(dir="/tmp", prefix="capture-", delete=False) as output:
            path = Path(output.name)
            try:
                copyfileobj(self.rfile, output)
            except BaseException:
                path.unlink()
                raise
        if path.stat().st_size:
            path.rename(path.with_suffix(".hc"))
        else:
            path.unlink()


if __name__ == "__main__":
    with socketserver.TCPServer(("", 9100), Capture) as server:
        server.serve_forever()
