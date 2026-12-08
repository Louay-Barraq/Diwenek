import sys, uharfbuzz as hb
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.boundsPen import BoundsPen
def shape_path(fontfile, text):
    blob=hb.Blob.from_file_path(fontfile); face=hb.Face(blob); font=hb.Font(face)
    buf=hb.Buffer(); buf.add_str(text); buf.guess_segment_properties(); hb.shape(font,buf,{})
    tt=TTFont(fontfile); gs=tt.getGlyphSet(); order=tt.getGlyphOrder()
    pen=SVGPathPen(gs); bp=BoundsPen(gs)
    x=0
    for info,pos in zip(buf.glyph_infos,buf.glyph_positions):
        name=order[info.codepoint]
        t=(1,0,0,-1,x+pos.x_offset,-pos.y_offset)  # flip y
        gs[name].draw(TransformPen(pen,t)); gs[name].draw(TransformPen(bp,t))
        x+=pos.x_advance
    return pen.getCommands(), bp.bounds, tt['head'].unitsPerEm
font, text = sys.argv[1], sys.argv[2]
d,b,upm=shape_path(font,text)
print(b); open(sys.argv[3],'w').write(d)
