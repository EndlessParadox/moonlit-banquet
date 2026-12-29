"""Validate the archived PNGs, each animated frame, timestamps and loop metadata."""
from pathlib import Path
from PIL import Image
from zlib import crc32
from concurrent.futures import ThreadPoolExecutor

def review(path):
    turn=path.parent.name=="转台"
    n,w,h,ms=(144,1792,768,7010) if turn else (360,640,800,12000)
    with Image.open(path) as img:
        assert img.format=="WEBP" and img.size==(w,h)
        assert img.n_frames==n and img.is_animated and img.info["loop"]==0
        ids=set()
        length=0
        for j in range(n):
            img.seek(j)
            img.load()
            assert img.info["timestamp"]==length
            length+=img.info["duration"]
            if not turn: assert abs(length-(j+1)*1000/30)<0.6
            if j%12==0: ids.add(crc32(img.tobytes()))
        assert len(ids)==n//12 and length==ms, (path,len(ids),length)
        return f"{path.name}   {n} frames   {length} ms   continuous loop"

turns=sorted(Path("archive/转台").glob("*.webp"))
clips=sorted(Path("archive/动作演示").glob("*.webp"))
assert len(turns)==6 and len(clips)==30
with ThreadPoolExecutor(max_workers=4) as pool:
    for msg in pool.map(review,clips+turns): print(msg,flush=True)
screens=list(Path("archive").rglob("*.png"))
for img in screens:
    with Image.open(img) as pic: pic.verify()
print(len(screens),"PNGs and",len(clips)+len(turns),"WebP streams verified")
