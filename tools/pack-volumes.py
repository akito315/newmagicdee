"""Run /tmp/vol and /tmp/vol flow before packing the two sets of 30-frame views."""
from pathlib import Path
from PIL import Image
for name,target,size in [('cloud','volume',(1056,880)),('flow','flow',(1920,480))]:
    for i in range(1,16):
        image=Image.frombytes('RGBA',size,Path(f'/tmp/{name}-{i:02d}.rgba').read_bytes())
        image.save(f'assets/{target}-{i}.webp',quality=91,method=4)
