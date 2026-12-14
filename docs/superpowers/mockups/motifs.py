from PIL import Image, ImageDraw
import random

def img(w,h): 
    im=Image.new('L',(w,h),0); return im, ImageDraw.Draw(im)

def from_ascii(rows, s):
    h=len(rows); w=max(len(r) for r in rows)
    im=Image.new('L',(w*s,h*s),0); px=im.load()
    for y,r in enumerate(rows):
        for x,ch in enumerate(r):
            if ch=='#':
                for dy in range(s):
                    for dx in range(s): px[x*s+dx,y*s+dy]=255
    return im

def ship():
    im,d=img(72,58)
    d.polygon([(4,38),(68,38),(60,48),(12,48)],fill=255)
    d.polygon([(4,38),(1,22),(5,20),(10,38)],fill=255)       # stern post
    d.polygon([(68,38),(71,28),(67,27),(62,38)],fill=255)    # prow
    d.rectangle([35,3,36,38],fill=255)
    d.polygon([(14,7),(58,7),(54,30),(18,30)],fill=255)
    for y in (12,18,24): d.line([(14,y),(58,y)],fill=0,width=1)
    d.rectangle([35,7,36,30],fill=0)
    d.ellipse([60,40,64,44],fill=0)
    for x in range(16,60,6): d.line([(x,48),(x-4,57)],fill=255,width=1)
    return im

def bull():
    im,d=img(68,50)
    d.ellipse([16,14,62,36],fill=255)
    d.polygon([(14,12),(28,15),(26,32),(10,26)],fill=255)
    d.ellipse([2,12,20,28],fill=255)
    d.line([(8,13),(4,6),(9,1)],fill=255,width=2)
    d.line([(15,12),(19,5),(15,0)],fill=255,width=2)
    for x in (20,28,48,55): d.rectangle([x,32,x+3,49],fill=255)
    d.line([(61,22),(66,30),(65,40)],fill=255,width=2)
    d.ellipse([6,17,8,19],fill=0)
    return im

LAB=["###############","#.............#","#.###########.#","#.#.........#.#","#.#.#######.#.#","#.#.#.....#.#.#","#.#.#.###.#.#.#","#.#.#.#.#.#.#.#","#.#.#.#...#.#.#","#.#.#.#####.#.#","#.#.#.......#.#","#.#.#########.#","#.#...........#","#.#############","#.............."]
STAR=["....#....","....#....",".#..#..#.","..#.#.#..","...###...","#########","...###...","..#.#.#..",".#..#..#.","....#....","....#...."]
CROWN=["#...#...#...#","#...#...#...#","##.###.###.##","#############","#.#.#.#.#.#.#","#############"]
SWORD=["..#..","..#..","..#..","..#..","..#..","..#..","..#..","..#..","..#..","..#..","#####","..#..","..#..",".###."]

def ball():
    im,d=img(40,36)
    d.ellipse([2,2,33,33],fill=255)
    for off in (-10,-3,4,11):
        d.arc([2+off,-8,33+off,44],200,340,fill=0,width=1)
    d.line([(4,18),(31,18)],fill=0,width=1)
    d.line([(30,31),(39,35)],fill=255,width=2)
    return im

def pomegranate():
    im,d=img(34,44)
    d.ellipse([2,10,31,41],fill=255)
    d.polygon([(11,12),(9,2),(14,7),(17,1),(20,7),(25,2),(23,12)],fill=255)
    for (x,y) in ((12,22),(20,22),(16,28),(10,30),(22,30),(16,35)): d.ellipse([x,y,x+2,y+2],fill=0)
    return im

def wheat():
    im,d=img(26,56)
    d.line([(13,55),(13,6)],fill=255,width=2)
    for y in range(6,34,6):
        d.polygon([(13,y+6),(4,y),(8,y-4)],fill=255)
        d.polygon([(13,y+6),(22,y),(18,y-4)],fill=255)
    d.polygon([(13,8),(10,0),(16,0)],fill=255)
    return im

def torch():
    im,d=img(26,56)
    d.polygon([(10,22),(16,22),(14,55),(12,55)],fill=255)
    d.rectangle([7,20,19,23],fill=255)
    d.polygon([(13,0),(20,10),(18,19),(8,19),(5,11),(10,12)],fill=255)
    d.polygon([(13,9),(15,14),(13,17),(11,14)],fill=0)
    return im

def flower():
    im,d=img(34,52)
    d.line([(17,51),(17,22)],fill=255,width=2)
    for (cx,cy) in ((17,6),(8,12),(26,12),(11,21),(23,21)): d.ellipse([cx-6,cy-6,cx+6,cy+6],fill=255)
    d.ellipse([14,11,20,17],fill=0)
    d.polygon([(17,40),(6,32),(10,42)],fill=255); d.polygon([(17,44),(28,36),(24,46)],fill=255)
    return im

def spider():
    im,d=img(52,44)
    d.ellipse([18,18,34,38],fill=255); d.ellipse([21,8,31,18],fill=255)
    for s in (-1,1):
        cx=26
        for (a,b,c) in (((6,14),(14,2),(22,0)),((8,20),(18,10),(24,12)),((8,26),(18,26),(24,36)),((7,32),(15,38),(21,43))):
            d.line([(cx+s*a[0]-0,a[1]),(cx+s*b[0],b[1]),(cx+s*c[0],c[1])],fill=255,width=1)
    d.line([(26,0),(26,8)],fill=255,width=1)
    return im

def owl():
    im,d=img(34,50)
    d.ellipse([3,14,30,46],fill=255); d.ellipse([2,2,31,26],fill=255)
    d.polygon([(4,8),(3,0),(11,4)],fill=255); d.polygon([(29,8),(30,0),(22,4)],fill=255)
    for cx in (10,23):
        d.ellipse([cx-5,8,cx+5,18],fill=0); d.ellipse([cx-2,11,cx+2,15],fill=255)
    d.polygon([(16,17),(18,17),(17,21)],fill=0)
    for y in (30,35,40):
        for x in (10,16,22): d.line([(x-2,y),(x,y+2),(x+2,y)],fill=0)
    d.rectangle([10,46,12,49],fill=255); d.rectangle([21,46,23,49],fill=255)
    return im

def loom():
    im,d=img(50,56)
    d.rectangle([2,2,4,55],fill=255); d.rectangle([45,2,47,55],fill=255); d.rectangle([0,2,49,5],fill=255)
    d.rectangle([5,6,44,22],fill=255)
    for y in (10,14,18): d.line([(5,y),(44,y)],fill=0)
    for x in range(8,44,5):
        d.line([(x,22),(x,44)],fill=255); d.ellipse([x-2,44,x+2,49],fill=255)
    return im

def sword():
    im,d=img(22,58)
    d.polygon([(11,0),(14,8),(14,40),(8,40),(8,8)],fill=255)
    d.line([(11,6),(11,38)],fill=0,width=1)
    d.polygon([(0,40),(22,40),(19,44),(3,44)],fill=255)
    d.rectangle([9,44,13,52],fill=255)
    d.ellipse([7,51,15,57],fill=255)
    return im

MOTIFS={'ship':ship(),'bull':bull(),'labyrinth':from_ascii(LAB,4),'star':from_ascii(STAR,3),'crown':from_ascii(CROWN,3),
 'sword':sword(),'thread':ball(),'pomegranate':pomegranate(),'wheat':wheat(),'torch':torch(),'flower':flower(),
 'spider':spider(),'owl':owl(),'loom':loom()}

def path(im):
    w,h=im.size; px=im.load(); out=[]
    for y in range(h):
        x=0
        while x<w:
            if px[x,y]>127:
                x0=x
                while x<w and px[x,y]>127: x+=1
                out.append(f"M{x0} {y}h{x-x0}v1h-{x-x0}z")
            else: x+=1
    return ''.join(out)

PATHS={k:(path(v),v.size) for k,v in MOTIFS.items()}

C=dict(clay='#C2622D',black='#1B1410',cream='#EAD9B5',red='#7B2A22',ochre='#D9A441',night='#120D0A')
MEANDER=["#######.","#.....#.","#.###.#.","#.#.#.#.","#.#...#.","#.#####.","#......."]

def tapestry(W,H,motifs,uid,edge=None,thread=None,texture=True,seed=1,label="Woven frieze",extra_attrs="",wob=2.6):
    """Full frieze drawn H px tall at cell 3 on a 130-row grid; W px long."""
    c=3; R=130; rnd=random.Random(seed)
    cols=W//c+2
    s=[f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {R*c}" role="img" aria-label="{label}" {extra_attrs}>']
    mp=path(from_ascii(MEANDER,2))
    s.append(f'<defs><pattern id="{uid}m" width="{16*c}" height="{14*c}" patternUnits="userSpaceOnUse"><path d="{mp}" transform="scale({c})" fill="{C["black"]}"/></pattern>')
    rays=''.join(f'<rect x="{(3-(i+1)/2)*c}" y="{i*2*c}" width="{(i+1)*c}" height="{2*c}"/>' for i in range(6))
    s.append(f'<pattern id="{uid}r" width="{6*c}" height="{12*c}" patternUnits="userSpaceOnUse"><g fill="{C["black"]}">{rays}</g></pattern>')
    s.append(f'<pattern id="{uid}t" width="6" height="6" patternUnits="userSpaceOnUse"><path d="M0 0h3v.6h-3zM3 3h3v.6h-3z" fill="#000" opacity=".22"/><path d="M0 3v3h.6v-3zM3 0v3h.6v-3z" fill="#fff" opacity=".10"/></pattern>')
    s.append(f'<pattern id="{uid}w" width="3" height="6" patternUnits="userSpaceOnUse"><rect width="1" height="6" fill="{C["cream"]}" opacity=".3"/></pattern>')
    s.append(f'<filter id="{uid}f" x="-2%" y="-4%" width="104%" height="108%"><feTurbulence type="fractalNoise" baseFrequency="0.035 0.06" numOctaves="2" seed="{seed}"/><feDisplacementMap in="SourceGraphic" scale="{wob}" xChannelSelector="R" yChannelSelector="G"/></filter>')
    if edge is not None:
        rects=''.join(f'<rect x="0" y="{r*c}" width="{edge-rnd.randint(0,16)*c}" height="{2*c}"/>' for r in range(0,R,2))
        s.append(f'<clipPath id="{uid}c">{rects}</clipPath>')
    s.append('</defs>')
    if edge is not None:
        s.append(f'<rect width="{W}" height="{R*c}" fill="{C["night"]}"/><rect width="{W}" height="{R*c}" fill="url(#{uid}w)"/>')
        s.append(f'<g clip-path="url(#{uid}c)">')
    s.append(f'<g filter="url(#{uid}f)">')
    if edge is None: s.append(f'<g filter="url(#{uid}f)">')
    def band(r0,n,fill): s.append(f'<rect x="-12" y="{r0*c}" width="{W+24}" height="{n*c}" fill="{fill}"/>')
    band(0,R,C['clay'])
    r=22
    while r<R-28:
        n=rnd.randint(1,5); x0=rnd.randint(-10,W//2); 
        s.append(f'<rect x="{x0}" y="{r*c}" width="{rnd.randint(W//3,W)}" height="{n*c}" fill="{rnd.choice(["#000","#000","#FFD9A0"])}" opacity="{rnd.uniform(.03,.09):.3f}"/>')
        r+=n+rnd.randint(0,4)
    band(0,3,C['black']); s.append(f'<rect x="0" y="{4*c}" width="{W}" height="{14*c}" fill="url(#{uid}m)"/>')
    band(19,2,C['black']); band(21,1,C['red'])
    band(R-27,1,C['red']); band(R-26,2,C['black'])
    s.append(f'<rect x="0" y="{(R-22)*c}" width="{W}" height="{12*c}" fill="url(#{uid}r)"/>')
    band(R-8,1,C['cream']); band(R-6,6,C['black'])
    # field filler rosettes
    for i in range(W//70):
        x=rnd.randint(2,cols-4); y=rnd.randint(26,60)
        s.append(f'<path d="M{x*c} {(y+1)*c}h{3*c}v{c}h-{3*c}zM{(x+1)*c} {y*c}h{c}v{3*c}h-{c}z" fill="{C["black"]}" opacity=".8"/>')
    if thread:
        d='M'+' L'.join(f'{x*c} {y*c+1.5}' for x,y in thread)
        s.append(f'<path d="{d}" fill="none" stroke="{C["cream"]}" stroke-width="{c}" stroke-linejoin="miter"/>')
    base=R-28
    for name,col,*rest in motifs:
        p,(mw,mh)=PATHS[name]; color=C[rest[0]] if rest else C['black']; lift=rest[1] if len(rest)>1 else 0
        s.append(f'<path d="{p}" transform="translate({col*c} {(base-mh-lift)*c}) scale({c})" fill="{color}"/>')
    if texture: s.append(f'<rect width="{W}" height="{R*c}" fill="url(#{uid}t)"/>')
    if edge is not None: s.append('</g>')
    s.append('</g>')
    s.append('</svg>')
    return ''.join(s)
