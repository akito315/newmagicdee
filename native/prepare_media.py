"""Prepare the licensed in-game audio and the original classic loop for Godot."""
import subprocess
from pathlib import Path

root = Path(__file__).resolve().parent
assets, dist = root.parent / "assets", root / "dist"
dist.mkdir(exist_ok=True)
def convert(source, *args):
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", assets/source, "-an" if source.endswith(".mp4") else "-vn", *args], check=True)

# Decode each bank once at its native rate. Timestamps refer to gapless PCM.
for name, hz in [("score", 24000), ("voices-en", 16000), ("voices-ja", 16000)]:
    convert(name+".mp3", "-ar", str(hz), "-ac", "1", "-f", "s16le", dist/(name+".pcm"))
convert("invasion-loop.mp4", "-c:v", "libtheora", "-q:v", "8", "-pix_fmt", "yuv420p", dist/"invasion.ogv")
