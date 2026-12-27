#!/usr/bin/env python3
"""Build dist/ for Cloudflare Workers static assets: copy text files, decode text-stored images."""
import base64, pathlib, shutil
root = pathlib.Path(__file__).resolve().parent
dist = root / "dist"
if dist.exists():
    shutil.rmtree(dist)
(dist / "assets").mkdir(parents=True)
for name in ("index.html", "_headers", "robots.txt", "sitemap.xml", "version.txt"):
    shutil.copy(root / name, dist / name)
for f in sorted((root / "assets").iterdir()):
    if f.is_file():
        shutil.copy(f, dist / "assets" / f.name)
for f in sorted((root / "assets-b64").glob("*.b64")):
    (dist / "assets" / f.name[:-4]).write_bytes(base64.b64decode(f.read_text(encoding="utf-8")))
print(f"Built {dist}: {len(list((dist/'assets').iterdir()))} assets")
