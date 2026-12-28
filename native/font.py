"""Make the Traditional Chinese UI subset, keeping the OFL in the archive."""
from fontTools import subset
from pathlib import Path
import sys
src=Path(__file__).resolve().parent
out=src/'dist'
font=Path(sys.argv[1]) if len(sys.argv)>1 else Path('/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc')
def emit(font,filename,name):
    opts=subset.Options()
    opts.font_number=3
    tt=subset.load_font(str(font),opts)
    glyphs=''.join(f.read_text(encoding="utf-8") for f in src.glob('*.gd'))
    ss=subset.Subsetter(options=opts)
    ss.populate(text=glyphs+''.join(chr(i) for i in range(32,127)))
    ss.subset(tt)
    for n in tt['name'].names:
        if n.nameID in (1,3,4,6,16):
            n.string=(name if n.nameID!=6 else name+'-Bold').encode(n.getEncoding())
    tt.save(out/filename)
emit(font,'noto.otf','CastleUI')
emit(Path(sys.argv[2]) if len(sys.argv)>2 else font.with_name('NotoSerifCJK-Bold.ttc'),'vespers.otf','CastleVespers')
