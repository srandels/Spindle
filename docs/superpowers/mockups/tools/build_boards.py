import random, math, json, re, html
from PIL import ImageFont
ROOT='root/project/'
OLD='/tmp/claude-0/s/396962070563/scratchpad/claude-0/a/00000000-0000-0000-0000-000000000000/scratchpad/artifact-files/24e35ec9-9875-4038-beaf-4f85a3d4e2cb/project/'
B={ 'session-day':'d1be91eab2718ef9a52326d405db2c52','session-fire':'743dcfdb602dbe4049c283f0395730d0','session-frieze':'6c2d9ddddf611adc7896057c67391a95',
'home-theseus':'a4659a0aa907271d4ff87f2c1255b99b','home-persephone':'997d0932acca39269a97ed5a8a2b18ae','home-arachne':'b031666ba308f15aaaebb90d85117dfe','home-loom':'402dfed828d7d7e1b43c63452cafeabb',
'gallery-theseus-s1':'506d9b4939c389975f75419b3c22f579','gallery-arachne-s9':'e419f8e9915ef4ddc08a75e9b1c93095','gallery-persephone-s4':'a939f1e46d1652b2666f1a449285ae00','gallery-theseus-s7':'b733e51be61d048a04e7624f19f8c914','gallery-persephone-s1':'d9a536f6155073316c16ec7947b812ad','gallery-theseus-s23':'3a4eeb941044c0215262f14ba458c1f9',
'spec-register':'151f571142c858a5f27d132e59975c87','spec-register-s1':'6a8aabe71ed22ab25e8bade59ad58dae','spec-register-s7':'ee0a92b32a048abf27c100ae0af9ff2b','spec-register-s23':'1117c422c0e6a2f6b70b9462186547b2','spec-register-fire':'6a7567de230072b8c6fbe46ce3c87a54','spec-threads':'dd5f1225f08afa8fa8519159ac4c049d','spec-cast':'9171aca24e81523a499cecb214225266'}
def blob(n): return '/_blob/'+B[n]
FONT="font-family: 'IM Fell DW Pica', 'Iowan Old Style', Georgia, serif"
KILN,SLIP,PARCH,CLAY='#120D0A','#EAD9B5','#CDB68C','#C2622D'
FIREINK='#8A7A5C'
def tw(text,size,italic=False):
    f=ImageFont.truetype('/home/user/Spindle/Spindle/Resources/Fonts/IMFellDWPica-%s.ttf'%('Italic' if italic else 'Regular'),size*4)
    return f.getlength(text)/4
def n(v): return ('%.2f'%v).rstrip('0').rstrip('.')

# ---- brushed shapes, after Spindle/Theme/RoughShape.swift (same construction, different random numbers)
def closed(points):
    mid=lambda a,b:((a[0]+b[0])/2,(a[1]+b[1])/2)
    m=mid(points[-1],points[0]); d='M%s %s'%(n(m[0]),n(m[1]))
    for i,p in enumerate(points):
        q=mid(p,points[(i+1)%len(points)]); d+='Q%s %s %s %s'%(n(p[0]),n(p[1]),n(q[0]),n(q[1]))
    return d+'Z'
def rough_rect(x,y,w,h,seed,wobble=1.6,r=4):
    rnd=random.Random(seed); ring=[]
    def edge(a,b,nrm):
        L=math.hypot(b[0]-a[0],b[1]-a[1]); steps=max(1,int(L/8))
        for i in range(steps):
            t=i/steps; ring.append(((a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t),nrm))
    k=r*0.3
    edge((x+r,y),(x+w-r,y),(0,-1)); ring.append(((x+w-k,y+k),(0,0)))
    edge((x+w,y+r),(x+w,y+h-r),(1,0)); ring.append(((x+w-k,y+h-k),(0,0)))
    edge((x+w-r,y+h),(x+r,y+h),(0,1)); ring.append(((x+k,y+h-k),(0,0)))
    edge((x,y+h-r),(x,y+r),(-1,0)); ring.append(((x+k,y+k),(0,0)))
    pts=[]
    for p,nr in ring:
        u=rnd.uniform(-1,1); pts.append((p[0]+nr[0]*u*wobble,p[1]+nr[1]*u*wobble))
    return closed(pts)
def rough_circle(cx,cy,radius,seed,wobble=1.6):
    rnd=random.Random(seed); count=max(8,int(2*math.pi*radius/8)); out=radius/math.cos(math.pi/count); pts=[]
    for i in range(count):
        a=2*math.pi*i/count; u=rnd.uniform(-1,1)
        pts.append((cx+math.cos(a)*(out+u*wobble),cy+math.sin(a)*(out+u*wobble)))
    return closed(pts)
def rough_line(x,y,w,seed,wobble=1.2,upto=1.0):
    rnd=random.Random(seed); steps=max(2,int(w/8))
    pts=[(x+w*i/steps,y+rnd.uniform(-1,1)*wobble) for i in range(steps+1)]
    d='M%s %s'%(n(x),n(pts[0][1]))
    for i in range(1,len(pts)):
        a,b=pts[i-1],pts[i]
        if (a[0]-x)/w>upto: break
        d+='Q%s %s %s %s'%(n(a[0]),n(a[1]),n((a[0]+b[0])/2),n((a[1]+b[1])/2))
    return d
# ---- icons, from Spindle/Theme/Icons.swift (unit square)
ICON={
 'close':'M.16 .14Q.47 .53 .86 .84M.85 .15Q.53 .47 .14 .86',
 'pause':'M.33 .14Q.35 .5 .32 .86M.67 .15Q.65 .5 .68 .85',
 'moon':'M.66 .1Q-.12 .46 .7 .9Q.36 .5 .66 .1',
 'back':'M.62 .14Q.44 .3 .24 .5Q.42 .72 .63 .86',
 'flame':'M.5 .08Q.86 .34 .78 .62Q.76 .9 .5 .92Q.22 .9 .22 .6Q.24 .36 .5 .08M.5 .52Q.64 .68 .5 .8',
 'backThirty':'M.68 .2282A.36 .36 0 1 1 .1882 .36M.19 .36L.17 .12M.19 .36L.42 .31',
}
def icon(name,size,color=SLIP,style=''):
    lw=(3 if name=='close' else 2.4)/size
    return '<svg aria-hidden="true" viewBox="0 0 1 1" width="%s" height="%s" style="display: block; overflow: visible; %s"><path d="%s" fill="none" stroke="%s" stroke-width="%s" stroke-linecap="round" stroke-linejoin="round"/></svg>'%(n(size),n(size),style,ICON[name],color,n(lw)[:6] if False else ('%.4f'%lw))

GRAIN_DEFS='<svg aria-hidden="true" width="0" height="0" style="position: absolute"><defs><filter id="grain" x="0" y="0" width="100%" height="100%"><feTurbulence type="fractalNoise" baseFrequency="0.9" numOctaves="2" seed="3"/><feColorMatrix values="0 0 0 0 0.92  0 0 0 0 0.85  0 0 0 0 0.71  0.5 0 0 0 -0.2"/></filter></defs></svg>'
def grain(w,h): return '<svg aria-hidden="true" width="%d" height="%d" style="position: absolute; left: 0; top: 0; pointer-events: none; opacity: 0.16"><rect width="100%%" height="100%%" filter="url(#grain)"/></svg>'%(w,h)

def page(title,w,h,body):
    return f'''<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>{title}</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
<link href="https://fonts.googleapis.com/css2?family=IM+Fell+DW+Pica:ital@0;1&display=swap" rel="stylesheet">
<style>
body{{margin:0;background:#120D0A}}
a{{color:#EAD9B5;text-decoration:none}}a:hover{{color:#fff}}
a:focus-visible,button:focus-visible{{outline:2px solid #D9A441;outline-offset:3px}}
button{{font:inherit;color:inherit;background:none;border:0;padding:0;cursor:pointer}}
</style>
</helmet>
{body}
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{{"$preview":{{"width":{w},"height":{h}}}}}'>
class Component extends DCLogic {{
renderVals() {{ return {{}}; }}
}}
</script>
</body>
</html>
'''
# ---- the growing edge, after Spindle/Frieze/ClothView.swift: shuttle, bare warp, loom weights
def edge_hanging(W,H,edge,fire=False,reach=148,across=240,far=None):
    ts=W/across; far=H if far is None else far
    ink=FIREINK if fire else SLIP
    s=f'<svg aria-hidden="true" width="{n(W)}" height="{n(H)}" viewBox="0 0 {n(W)} {n(H)}" style="position: absolute; left: 0; top: 0; pointer-events: none">'
    warp0=edge+ts; wl=far-max(ts*9,18); knot=max(warp0,wl); d=''
    for at in range(0,across,2):
        c=(at+.5)*ts; g=((at//12)*12+6)*ts
        d+=f'M{n(c)} {n(warp0)}L{n(g+(c-g)*.25)} {n(knot)}'
    s+=f'<path d="{d}" fill="none" stroke="{SLIP}" stroke-opacity="{.16 if fire else .3}" stroke-width="{n(max(ts*.35,.5))}"/>'
    d=''
    for grp in range(across//12):
        x=(grp*12+6)*ts; w=ts*3.2; h=max(ts*6,12)
        d+=f'M{n(x-w*.6)} {n(wl)}L{n(x+w*.6)} {n(wl)}L{n(x+w)} {n(wl+h)}L{n(x-w)} {n(wl+h)}Z'
    s+=f'<path d="{d}" fill="{CLAY}" fill-opacity="{.35 if fire else .7}"/>'
    lead=reach*ts
    s+=f'<ellipse cx="{n(lead)}" cy="{n(edge-ts*.6+ts*1.1)}" rx="{n(ts*5)}" ry="{n(ts*1.1)}" fill="{ink}" fill-opacity="0.9"/></svg>'
    return s
def edge_frieze(W,H,edge,reach=110,across=178):
    ts=H/across
    s=f'<svg aria-hidden="true" width="{W}" height="{H}" viewBox="0 0 {W} {H}" style="position: absolute; left: 0; top: 0; pointer-events: none">'
    d=''.join(f'M{n(edge+ts)} {n((at+.5)*ts)}H{W}' for at in range(0,across,2))
    s+=f'<path d="{d}" fill="none" stroke="{SLIP}" stroke-opacity=".3" stroke-width="{n(max(ts*.35,.5))}"/>'
    lead=reach*ts
    s+=f'<ellipse cx="{n(edge-ts*.6+ts*1.1)}" cy="{n(lead)}" rx="{n(ts*1.1)}" ry="{n(ts*5)}" fill="{SLIP}" fill-opacity="0.9"/></svg>'
    return s

W,H=390,844; TS=W/240; EDGE=H*.9; NP=467
IMG_TOP=EDGE-NP*TS; IMG_H=(NP+1)*TS
def cloth(fire):
    alt=('Tapestry being woven by firelight' if fire else 'Tapestry being woven')+': a king enthroned with Ariadne and Theseus, Ariadne handing Theseus the ball of thread under the moon, and the two at the labyrinth, half woven'
    return (f'<img src="{blob("session-fire" if fire else "session-day")}" alt="{alt}" style="position: absolute; left: 0; top: {n(IMG_TOP)}px; width: {W}px; height: {n(IMG_H)}px; display: block">'
            + edge_hanging(W,H,EDGE,fire))
def session(title,fire):
    return page(title,W,H,f'<a href="Controls.dc.html" aria-label="Show controls" style="display: block; position: relative; width: {W}px; height: {H}px; overflow: hidden; background: {KILN}">{cloth(fire)}</a>')
open(ROOT+'Main.dc.html','w').write(session('Story session by firelight',True))
open(ROOT+'Daylight.dc.html','w').write(session('Story session by daylight',False))

# ---- frieze
FW,FH=844,390; FTS=FH/178; FEDGE=FW*.9; FN=347
body=(f'<a href="Controls.dc.html" aria-label="Show controls" style="display: block; position: relative; width: {FW}px; height: {FH}px; overflow: hidden; background: {KILN}">'
 f'<img src="{blob("session-frieze")}" alt="Tapestry being woven as a frieze: a ship with a dolphin, then a king enthroned with Ariadne and Theseus, half woven" style="position: absolute; top: 0; left: {n(FEDGE-FN*FTS)}px; width: {n((FN+1)*FTS)}px; height: {FH}px; display: block">'
 + edge_frieze(FW,FH,FEDGE)+'</a>')
open(ROOT+'Frieze.dc.html','w').write(page('Story session as a frieze',FW,FH,body))

# ---- controls (ControlsOverlay.swift). Safe area 59 above, 34 below; padding 22 across, 14 up and down.
T,Bt=59+14,H-34-14; L,R=22,W-22
def box(x,y,w,h,inner,tag='button',attrs=''):
    return f'<{tag} {attrs} style="position: absolute; left: {n(x)}px; top: {n(y)}px; width: {n(w)}px; height: {n(h)}px; display: flex; align-items: center; justify-content: center">{inner}</{tag}>'
labels_y=Bt-8-20; thread_y=labels_y-10-16
mid_top=T+56; group=40+26+76; g0=mid_top+(thread_y-mid_top-group)/2
PROG=4/11; tx0,tw_=L,R-L
c=f'<div style="position: relative; width: {W}px; height: {H}px; overflow: hidden; background: {KILN}; {FONT}; color: {SLIP}">'
c+=cloth(False)
c+=f'<a href="Daylight.dc.html" aria-label="Hide controls" style="position: absolute; inset: 0; background: rgba(0,0,0,0.65)"></a>'
c+=box(L,T,56,56,icon('close',26),'a','href="Home.dc.html" aria-label="Close story"')
c+=box(R-56-8-56,T,56,56,icon('flame',26),'a','href="Main.dc.html" aria-label="By firelight"')
c+=box(R-56,T,56,56,icon('moon',22),'button','type="button" aria-label="Sleep timer off"')
c+=f'<h1 style="position: absolute; left: {L}px; width: {R-L}px; top: {n(g0)}px; margin: 0; font-weight: 400; font-size: 32px; line-height: 40px; text-align: center; white-space: nowrap">Theseus and the thread</h1>'
by=g0+40+26; cx=W/2
c+=box(cx-38-28-56,by+10,56,56,icon('backThirty',30),'button','type="button" aria-label="Back thirty seconds"')
c+=box(cx-38,by,76,76,f'<svg aria-hidden="true" width="76" height="76" viewBox="0 0 76 76" style="position: absolute; left: 0; top: 0; overflow: visible"><path d="{rough_circle(38,38,38,7)}" fill="{SLIP}"/></svg><span style="position: relative; display: block">{icon("pause",28,KILN)}</span>','button','type="button" aria-label="Pause"')
bead=tx0+(tw_-14)*PROG+7
c+=(f'<svg role="img" aria-label="Story progress, 36 percent" width="{W}" height="16" viewBox="0 0 {W} 16" style="position: absolute; left: 0; top: {n(thread_y)}px; overflow: visible">'
    f'<path d="{rough_line(tx0,8,tw_,3)}" fill="none" stroke="{SLIP}" stroke-opacity=".3" stroke-width="2"/>'
    f'<path d="{rough_line(tx0,8,tw_,3,upto=PROG)}" fill="none" stroke="{SLIP}" stroke-width="2"/>'
    f'<path d="{rough_circle(bead,8,7,9,.8)}" fill="{SLIP}"/></svg>')
c+=f'<div style="position: absolute; left: {L}px; width: {R-L}px; top: {n(labels_y)}px; display: flex; justify-content: space-between; font-style: italic; font-size: 16px; line-height: 20px; color: rgba(234,217,181,0.85)"><span>four minutes told</span><span>seven minutes left</span></div>'
c+='</div>'
open(ROOT+'Controls.dc.html','w').write(page('Story session, after a tap',W,H,c))

# ---- home (HomeView.swift)
def painted(label,seed,href=None,moon=False,aria=''):
    w=round(tw(label,17)+44+(30 if moon else 0)+2); h=48
    inner=(f'<svg aria-hidden="true" width="{w}" height="{h}" viewBox="0 0 {w} {h}" style="position: absolute; left: 0; top: 0; overflow: visible"><path d="{rough_rect(1,1,w-2,h-2,seed)}" fill="none" stroke="{SLIP}" stroke-width="1.5"/></svg>'
           + (icon('moon',20,SLIP,'position: relative; flex: none') if moon else '') + f'<span style="position: relative; white-space: nowrap">{label}</span>')
    st=f'position: relative; flex: none; width: {w}px; height: {h}px; display: flex; align-items: center; justify-content: center; gap: 10px; font-size: 17px; line-height: 22px; color: {SLIP}'
    return f'<a href="{href}" style="{st}">{inner}</a>' if href else f'<button type="button" {aria} style="{st}">{inner}</button>'
rows=[('theseus','Theseus and the thread','eleven minutes','After Plutarch, Ovid and Bulfinch','The first three scenes of Theseus as a hanging cloth'),
      ('persephone','Persephone and the seasons','eleven minutes','After the Homeric Hymn to Demeter, Ovid and Bulfinch','The first three scenes of Persephone as a hanging cloth'),
      ('arachne','Arachne and Athena','ten minutes','After Ovid and Bulfinch','The first three scenes of Arachne as a hanging cloth'),
      ('loom','The endless loom','Music, no story','','Three registers from the endless loom')]
TH=78*456/240
HH=1004
h=f'<div style="position: relative; width: {W}px; height: {HH}px; overflow: hidden; background: {KILN}; {FONT}; color: {SLIP}">{GRAIN_DEFS}{grain(W,HH)}'
h+=f'<div style="position: relative; box-sizing: border-box; width: {W}px; padding: {59+28}px 26px 0; display: flex; flex-direction: column; gap: 22px">'
h+='<h1 style="margin: 0; font-weight: 400; font-size: 32px; line-height: 40px">Tonight’s myth</h1>'
for i,(k,t,cap,src,alt) in enumerate(rows):
    h+=(f'<a href="Daylight.dc.html" style="display: flex; align-items: flex-start; gap: 18px; color: {SLIP}">'
        f'<span style="position: relative; flex: none; display: block; width: 78px; height: {n(TH)}px"><img src="{blob("home-"+k)}" alt="{alt}" style="display: block; width: 78px; height: {n(TH)}px">'
        f'<svg aria-hidden="true" width="78" height="{n(TH)}" viewBox="0 0 78 {n(TH)}" style="position: absolute; left: 0; top: 0; overflow: visible"><path d="{rough_rect(0,0,78,TH,len(k)+5,1.2,1)}" fill="none" stroke="{SLIP}" stroke-opacity=".35" stroke-width="1"/></svg></span>'
        f'<span style="display: flex; flex-direction: column; gap: 6px; padding-top: 4px; min-width: 0">'
        f'<span style="font-size: 22px; line-height: 28px">{t}</span>'
        f'<span style="font-size: 16px; line-height: 20px; font-style: italic; color: {PARCH}">{cap}</span>'
        + (f'<span style="font-size: 14px; line-height: 18px; color: rgba(205,182,140,0.6)">{src}</span>' if src else '') + '</span></a>')
h+=f'<p style="margin: 0 0 16px; font-size: 16px; line-height: 20px; font-style: italic; color: rgba(205,182,140,0.75)">Read by a synthetic voice. The words are the same each night; the cloth never is.</p></div>'
h+=f'<div style="position: absolute; left: 0; right: 0; bottom: 34px; box-sizing: border-box; padding: 14px 26px; display: flex; justify-content: center; gap: 16px">{painted("Sleep timer off",21,moon=True)}{painted("Gallery",34,href="Gallery.dc.html")}</div>'
h+='</div>'
open(ROOT+'Home.dc.html','w').write(page('Home',W,HH,h))

# ---- gallery (GalleryView.swift): cells 160 wide, five to eight; the whole cloth fitted inside
cells=[('gallery-theseus-s1','Theseus and the thread','Last night',2584),('gallery-arachne-s9','Arachne and Athena','Saturday',2280),
       ('gallery-persephone-s4','Persephone and the seasons','9 December',2584),('gallery-theseus-s7','Theseus and the thread','2 December',2584)
       ]
GH=912
g=f'<div style="position: relative; width: {W}px; height: {GH}px; overflow: hidden; background: {KILN}; {FONT}; color: {SLIP}">{GRAIN_DEFS}{grain(W,GH)}'
g+=f'<div style="position: relative; box-sizing: border-box; width: {W}px; padding: {59+14}px 26px 30px; display: flex; flex-direction: column; gap: 18px">'
g+=f'<div style="display: flex; align-items: center; gap: 6px; margin-left: -14px"><a href="Home.dc.html" aria-label="Back to myths" style="flex: none; width: 56px; height: 56px; display: flex; align-items: center; justify-content: center">{icon("back",26)}</a><h1 style="margin: 0; font-weight: 400; font-size: 32px; line-height: 40px">Gallery</h1></div>'
g+=f'<p style="margin: 0; font-size: 16px; line-height: 20px; font-style: italic; color: rgba(205,182,140,0.8)">Every tapestry the loom has finished. No two are woven the same.</p>'
g+='<div style="display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 18px">'
for k,t,d,picks in cells:
    cw=256*240/picks
    g+=(f'<div style="display: flex; flex-direction: column; gap: 8px; min-width: 0"><button type="button" aria-label="{t}, {d}" style="display: flex; justify-content: center; width: 160px; height: 256px">'
        f'<img src="{blob(k)}" alt="" style="display: block; width: {n(cw)}px; height: 256px"></button>'
        f'<span style="font-size: 17px; line-height: 22px">{t}</span><span style="font-size: 16px; line-height: 20px; font-style: italic; color: rgba(205,182,140,0.8)">{d}</span></div>')
g+='</div></div></div>'
open(ROOT+'Gallery.dc.html','w').write(page('Gallery',W,GH,g))

# ---- spec: keep the head of the old board, rewrite palette notes, type sizes and everything from the anatomy down
s=open(OLD+'Spec.dc.html').read()
cut=s.index('<div style="display: grid; grid-template-columns: 560px 300px minmax(0, 1fr); gap: 56px">')
head=s[:cut]
def sub(a,b):
    global head
    assert head.count(a)==1,a; head=head.replace(a,b)
sub('Silhouettes, borders, stripes.','Figures, set pieces, borders and selvedges.')
sub('The thread, highlights, and all text.','The one continuous thread, women’s skin, incised detail, and all text.')
sub('One accent motif in every few, and thin stripes.','Garment bands, beards, border stripes, and the one kept mistake.')
sub('App background and unwoven warp.','App background, behind the bare warp.')
sub('30 to 34 pt for screen titles, 22 pt for myth names, 17 pt for controls.','32 pt for screen titles, 22 pt for myth names, 17 pt for controls.')
sub('The growing edge rests about nine-tenths of the way across the screen.','The growing edge rests nine-tenths of the way down the screen, or across it for a frieze.')
sub('Dragging slides the frieze. On release it drifts back to the edge over three seconds.','Dragging slides the cloth back. On release it drifts to the growing edge again. Touch never changes what is woven and never pauses the story.')
sub('The visual rules for the first style. Everything on the tapestry is a grid of thread crossings; nothing is drawn freehand or pasted on.','The visual rules for the first style. Every picture of cloth on this board is output from the app’s weaving engine; the lettering, swatches and labels around them are drawn by hand.')
# firelight swatches after the six daylight ones
sw=lambda hexv,name,note: f'<div style="display: flex; flex-direction: column; gap: 8px"><div style="height: 44px; background: {hexv}; border-radius: 3px; border: 1px solid rgba(234,217,181,0.18); box-sizing: border-box"></div><div style="font-size: 15px">{name} <span style="color: #CDB68C; font-variant-numeric: tabular-nums">{hexv}</span></div></div>'
fire=('<div style="font-size: 16px; line-height: 1.45; color: #CDB68C">By firelight, from seven in the evening to seven in the morning, the same threads are shown red-figure and much darker.</div>'
      '<div style="display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 12px">'+sw('#140E0B','Ground','')+sw('#8A4520','Figures','')+sw('#6E5F45','Slip','')+sw('#5A2018','Red','')+'</div>')
a='</div>\n</div>\n<div style="display: flex; flex-direction: column; gap: 20px">\n<h2 style="margin: 0; font-family: &quot;IM Fell DW Pica&quot;, &quot;Iowan Old Style&quot;, Georgia, serif; font-weight: 500; font-size: 24px">Type</h2>'
assert head.count(a)==1; head=head.replace(a,'</div>\n'+fire+a[len('</div>'):])
H2='<h2 style="margin: 0; '+FONT+'; font-weight: 500; font-size: 24px">%s</h2>'
P_='<div style="font-size: 16px; line-height: 1.45; color: #CDB68C">%s</div>'
ROW=lambda k,v: f'<div style="display: flex; gap: 16px; font-size: 16px; line-height: 1.45; padding: 9px 0; border-top: 1px solid rgba(234,217,181,0.14)"><span style="flex: 0 0 132px">{k}</span><span style="color: #CDB68C">{v}</span></div>'
COL='<div style="display: flex; flex-direction: column; gap: 20px">'
ROW2=lambda k,v: f'<div style="display: flex; flex-direction: column; gap: 2px; font-size: 16px; line-height: 1.45; padding: 9px 0; border-top: 1px solid rgba(234,217,181,0.14)"><span>{k}</span><span style="color: #CDB68C">{v}</span></div>'
def bracket(top,hh,text): return f'<div style="position: absolute; left: 492px; top: {top}px; height: {hh}px; width: 168px; display: flex; align-items: center; gap: 10px; font-size: 15px; line-height: 1.3; color: #CDB68C"><span aria-hidden="true" style="flex: none; width: 12px; height: {hh-2}px; border: 1px solid #CDB68C; border-left: none; box-sizing: border-box"></span><span>{text}</span></div>'
def dot(x,y,num): return f'<span aria-hidden="true" style="position: absolute; left: {x-11}px; top: {y-11}px; width: 22px; height: 22px; border-radius: 50%; background: #120D0A; color: #EAD9B5; font-size: 14px; line-height: 22px; text-align: center">{num}</span>'
def key(num,text): return f'<div style="display: flex; gap: 10px; font-size: 16px; line-height: 1.45"><span aria-hidden="true" style="flex: none; width: 22px; height: 22px; border-radius: 50%; border: 1px solid #CDB68C; box-sizing: border-box; font-size: 14px; line-height: 20px; text-align: center">{num}</span><span style="color: #CDB68C">{text}</span></div>'
anat=(COL+H2%'A register, top to bottom'
 +'<div style="position: relative; width: 660px; height: 304px">'
 +f'<img src="{blob("spec-register")}" alt="One register of the Theseus cloth: a meander border above a panel in which Theseus grapples with the Minotaur beside the labyrinth" style="display: block; width: 480px; height: 304px">'
 +'<span aria-hidden="true" style="position: absolute; left: 210px; top: 262px; width: 26px; height: 26px; border: 1.5px solid #EAD9B5; border-radius: 50%; box-sizing: border-box"></span>'
 +dot(262,130,1)+dot(194,275,2)+'<span aria-hidden="true" style="position: absolute; left: 4px; top: 150px; width: 18px; height: 1px; background: #EAD9B5"></span>'+dot(32,150,3)
 +bracket(0,48,'Border, 24 picks: stripes, a meander, stripes')+bracket(48,256,'Panel, 128 picks: one scene, 224 threads wide')
 +'</div>'
 +key(1,'The one continuous slip thread. It comes down through the border from the scene above, passes through the hand of anyone who holds it, and leaves at the foot for the next scene.')
 +key(2,'The one kept mistake: a single thread in added red, alone on the ground. One in each tapestry, placed by the seed.')
 +key(3,'Selvedge, 8 threads down each side: 3 glaze, 1 clay, 1 red, 3 clay.')
 +P_%'A hanging cloth is 240 threads across. Each scene takes 152 picks, and a story of seventeen scenes hangs 2,584 picks long. On a phone one thread is about 1.6 pt.'
 +'</div>')
zoom=(COL+H2%'Thread by thread'
 +f'<img src="{blob("spec-threads")}" alt="Fifty-six threads square of the same register, enlarged: the Minotaur’s legs in glaze, incised slip lines, and one red thread on the clay ground" style="display: block; width: 300px; height: 300px; image-rendering: pixelated">'
 +P_%'Figures are drawn as shapes and turned into threads when woven. This is 56 threads square around the kept mistake.'
 +'</div>')
EV_H=200; EV_E=110
edgev=(COL+H2%'The growing edge'
 +f'<div style="position: relative; width: 390px; height: {EV_H}px; overflow: hidden; background: #120D0A; border: 1px solid rgba(234,217,181,0.14)">'
 +f'<img src="{blob("session-day")}" alt="The foot of a cloth on the loom" style="position: absolute; left: 0; top: {n(EV_E-NP*TS)}px; width: 390px; height: {n(IMG_H)}px; display: block">'
 +edge_hanging(390,EV_H,EV_E)
 +'</div>'
 +ROW('Shuttle pass','Each pick arrives as a pass across the cloth, from the left on even picks and the right on odd ones. The edge is straight.')
 +ROW('Bare warp','Below the edge every other warp thread shows in faint slip, gathered in twelves.')
 +ROW('Loom weights','Twenty clay weights hang at the foot of the screen, one to each bundle. A frieze has warp but no weights.')
 +P_%'The woven cloth here is engine output; the shuttle, warp and weights are redrawn from the app’s drawing code.'
 +'</div>')
def seedpic(k,label,alt): return f'<div style="display: flex; flex-direction: column; gap: 8px"><img src="{blob(k)}" alt="{alt}" style="display: block; width: 300px; height: 190px"><span style="font-size: 15px; color: #CDB68C">{label}</span></div>'
seeds=(COL+H2%'No two woven the same'
 +'<div style="display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 32px">'
 +seedpic('spec-register-s1','Seed 1','Theseus and the Minotaur grapple to the left of the labyrinth')
 +seedpic('spec-register-s7','Seed 7','The labyrinth stands to the left and the two grapple to the right')
 +seedpic('spec-register-s23','Seed 23','A third staging of the same scene')
 +seedpic('spec-register-fire','Seed 1, by firelight','The first staging in dim red-figure on a black ground')
 +'</div>'
 +P_%'The ninth scene of Theseus and the thread, woven from three seeds. The script fixes who is in the scene; the seed decides where they stand, how large, the gesture, the ornaments and the path of the thread.'
 +'</div>')
cast=(COL+H2%'Creatures and set pieces'
 +f'<img src="{blob("spec-cast")}" alt="The engine’s sheet of creatures and set pieces: bull, horse, chariot, owl, spider, dolphin, bird, snake, three-headed dog, deer, fish, ship, labyrinth, loom, tapestry, trees, column, temple, throne, gate, rock, mountain, cave, jar, altar, tripod, waves, wheat, flowers, reeds, sun, moon, stars and clouds" style="display: block; width: 620px; height: 818px">'
 +P_%'The engine’s own sheet of everything that is not a person. People are posed from eight stances (stand, stride, reach, grapple, kneel, sit, carry, fall) and may hold any of the small objects.'
 +'</div>')
frz=(COL+H2%'As a frieze'
 +f'<div style="width: 620px; height: 317px; overflow: hidden"><img src="{blob("session-frieze")}" alt="A stretch of the Theseus cloth woven sideways as a frieze, with the meander above and rays below" style="display: block; width: 621.6px; height: 318px"></div>'
 +P_%'Started in landscape, the same story is woven sideways as one long register: 178 threads across, 236 picks a scene, the meander above and the rays below. A cloth keeps the layout it started with.'
 +'</div>')
tail=('<div style="display: grid; grid-template-columns: 660px 300px minmax(0, 1fr); gap: 56px">'+anat+zoom
      +COL+H2%'Reading a register'+'<div>'+ROW2('Figures','Men in glaze, women’s skin in slip, faceless and in profile, standing on one ground line.')+ROW2('Added red','Garment bands, beards and crowns.')+ROW2('Incision','Single slip threads for folds, belts and eyes.')+ROW2('Ornaments','Small stars, dots and lozenges fill the open ground.')+'</div></div>'
      +'</div>\n'+seeds+'\n'
      +'<div style="display: grid; grid-template-columns: 620px minmax(0, 1fr); gap: 56px">'+cast+'<div style="display: flex; flex-direction: column; gap: 52px">'+edgev+frz+'</div></div>\n'
      +'</div></div>\n')
end=s[s.index('</x-dc>'):]
SH=3700
spec=(head+tail+end).replace('height: 1810px','height: %dpx'%SH).replace('height="1810"','height="%d"'%SH).replace('"height":1810','"height":%d'%SH)
assert 'button{' not in spec
open(ROOT+'Spec.dc.html','w').write(spec)

# ---- index: keep every key of the one read, replace the boards
idx=json.load(open(OLD+'canvas.json'))
x=0; boards={}; order=[]
def add(f,w,h,title,x,y,inter=True):
    boards[f]={'x':x,'y':y,'w':w,'h':h,'title':title}
    if inter: boards[f]['is_interactive']=True
    order.append(f)
add('Main.dc.html',W,H,'Story session, by firelight',0,0)
add('Daylight.dc.html',W,H,'Story session, by daylight',470,0)
add('Controls.dc.html',W,H,'Story session, after a tap',940,0)
add('Home.dc.html',W,HH,'Home (whole scroll; a phone shows 844)',1410,0)
add('Gallery.dc.html',W,GH,'Gallery (whole scroll; a phone shows 844)',1880,0)
add('Frieze.dc.html',FW,FH,'Story session as a frieze',2350,0)
add('Spec.dc.html',1440,SH,'Visual spec',2350,510,False)
idx['boards']=boards; idx['order']=order
json.dump(idx,open(ROOT+'canvas.json','w'))
print('ok', {k:round(tw(k,17)) for k in ['Sleep timer off','Gallery']}, tw('Persephone and the seasons',22), tw('Theseus and the thread',32), tw('Every tapestry the loom has finished. No two are woven the same.',16,True))
