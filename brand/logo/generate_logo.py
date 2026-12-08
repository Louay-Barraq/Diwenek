import sys
S,out=sys.argv[1],sys.argv[2]
d=open(f'{S}/dal_Amiri-Bold.txt').read(); b=(78.8,-403.5,385.5,21.5)
INK='#13235B'; PAPER='#F7F2E7'; GOLD='#D4A64A'
def glyph(box,cx,cy):
    x0,y0,x1,y1=b; w=x1-x0; h=y1-y0; s=box/max(w,h)
    return f'<path d="{d}" transform="translate({cx-(x0+w/2)*s:.2f},{cy-(y0+h/2)*s:.2f}) scale({s:.4f})"/>'
def mark(size, bg=True, fg=PAPER, accent=GOLD, safe=1.0):
    # Coordinates on a 108 grid (Android adaptive icon), content scaled by `safe`.
    k=size/108; c=54
    g=[]
    if bg: g.append(f'<rect width="108" height="108" fill="{INK}"/>')
    gs=40*safe
    g.append(f'<g fill="{fg}">{glyph(gs, c, c-5*safe)}</g>')
    bw=13*safe; gap=5*safe; bh=3.4*safe; y=c+20*safe
    g.append(f'<rect x="{c-gap/2-bw:.2f}" y="{y:.2f}" width="{bw:.2f}" height="{bh:.2f}" rx="{bh/2:.2f}" fill="{accent}"/>')
    g.append(f'<rect x="{c+gap/2:.2f}" y="{y:.2f}" width="{bw:.2f}" height="{bh:.2f}" rx="{bh/2:.2f}" fill="{accent}"/>')
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{size}" height="{size}" viewBox="0 0 108 108">'+''.join(g)+'</svg>'
import os
os.makedirs(out,exist_ok=True)
open(f'{out}/diwenek-icon.svg','w').write(mark(1024,safe=1.45))                 # full-bleed icon (store/iOS)
open(f'{out}/diwenek-adaptive-foreground.svg','w').write(mark(1024,bg=False,safe=1.15))  # inside 66/108 safe zone
open(f'{out}/diwenek-monochrome.svg','w').write(mark(1024,bg=False,fg='#000',accent='#000',safe=1.15))
open(f'{out}/diwenek-glyph-ink.svg','w').write(mark(1024,bg=False,fg=INK,accent=GOLD,safe=1.25))
open(f'{out}/diwenek-splash.svg','w').write(mark(1024,bg=False,fg=PAPER,accent=GOLD,safe=1.6))
