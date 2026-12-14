import json, motifs as m
C=m.C; ROOT='out/project/'  # create this folder before running
SERIF='&quot;IM Fell DW Pica&quot;, &quot;Iowan Old Style&quot;, Georgia, serif'
SANS=SERIF

def btn(href,inner,extra='',aria=''):
    a=f' aria-label="{aria}"' if aria else ''
    return f'<a href="{href}"{a} style="position: relative; height: 48px; padding: 0 18px; display: flex; align-items: center; justify-content: center; gap: 9px; font-size: 17px; white-space: nowrap; {extra}"><span aria-hidden="true" style="position: absolute; inset: 0; border: 1.5px solid {C["cream"]}; border-radius: 4px; filter: url(#rough)"></span>{inner}</a>'

ROUGH='''<svg aria-hidden="true" width="0" height="0" style="position: absolute"><defs><filter id="rough" x="-10%" y="-30%" width="120%" height="160%"><feTurbulence type="fractalNoise" baseFrequency="0.045" numOctaves="2" seed="7"/><feDisplacementMap in="SourceGraphic" scale="5"/></filter><filter id="grain" x="0" y="0" width="100%" height="100%"><feTurbulence type="fractalNoise" baseFrequency="0.9" numOctaves="2" seed="3"/><feColorMatrix values="0 0 0 0 0.92  0 0 0 0 0.85  0 0 0 0 0.71  0.5 0 0 0 -0.2"/></filter></defs></svg>'''

def page(title,w,h,body,helmet='',grain=True):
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
body{{margin:0;background:{C['night']}}}
a{{color:{C['cream']};text-decoration:none}}a:hover{{color:#fff}}
a:focus-visible,button:focus-visible{{outline:2px solid {C['ochre']};outline-offset:3px}}
{helmet}
</style>
</helmet>
{ROUGH}
{('<svg aria-hidden="true" width="'+str(w)+'" height="'+str(h)+'" style="position: absolute; left: 0; top: 0; pointer-events: none; opacity: 0.16"><rect width="100%" height="100%" filter="url(#grain)"/></svg>') if grain else ''}
<div style="position: relative">{body}</div>
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{{"$preview":{{"width":{w},"height":{h}}}}}'>
class Component extends DCLogic {{
renderVals() {{ return {{}}; }}
}}
</script>
</body>
</html>
'''

THESEUS=[('ship',6),('star',84,'black',46),('labyrinth',114),('sword',180,'red'),('bull',208)]
TH_THREAD=[(0,34),(80,34),(80,99),(117,99)]
live=m.tapestry(844,390,THESEUS,'s',edge=800,thread=TH_THREAD,seed=4,label="Tapestry being woven: a ship, a star, a labyrinth, a sword and a bull",extra_attrs='style="display:block;width:844px;height:390px"')

# 1 Story session
open(ROOT+'Main.dc.html','w').write(page('Story session',844,390,
f'''<a href="Controls.dc.html" aria-label="Show controls" style="display: block; width: 844px; height: 390px; overflow: hidden">{live}</a>'''))

# 2 Controls
ic_x='<svg aria-hidden="true" width="22" height="22" viewBox="0 0 22 22" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" style="filter: url(#rough)"><path d="M5 4.5c4 3.5 8 8 12.500 13M17 5c-3.500 3-8 8-12 12.500"/></svg>'
ic_pause='<svg aria-hidden="true" width="28" height="28" viewBox="0 0 28 28" fill="currentColor" style="filter: url(#rough)"><path d="M7 4.500c1.800-.4 3.600-.3 5 0 .3 6 .2 13-.2 19-1.500.4-3.200.3-4.600 0C6.800 17 6.700 11 7 4.500zM16.200 4.400c1.600-.3 3.300-.2 4.800.2.300 6.200.2 12.800-.1 18.900-1.600.4-3.200.3-4.800-.1-.3-6.300-.3-12.700.1-19z"/></svg>'
ic_moon='<svg aria-hidden="true" width="18" height="18" viewBox="0 0 18 18" fill="currentColor"><path d="M15.600 10.800C14 14.600 10 16.500 6.300 15 2.700 13.500 1 9.300 2.600 5.700 3.500 3.700 5.200 2.300 7.200 1.800 5.800 4.700 6.300 8.300 8.800 10.400c1.900 1.600 4.600 1.800 6.800.4z"/></svg>'
open(ROOT+'Controls.dc.html','w').write(page('Story session with controls',844,390,
f'''<div style="position: relative; width: 844px; height: 390px; overflow: hidden; font-family: {SANS}; color: {C['cream']}">
<div style="position: absolute; inset: 0; opacity: 0.32">{live.replace('id="s','id="k').replace('#s','#k')}</div>
<a href="Home.dc.html" aria-label="Close story" style="position: absolute; left: 28px; top: 24px; width: 48px; height: 48px; display: flex; align-items: center; justify-content: center">{ic_x}</a>
<div style="position: absolute; right: 28px; top: 24px">{btn('Main.dc.html', ic_moon+'<span style="position: relative">Sleep in 30 minutes</span>')}</div>
<div style="position: absolute; left: 0; right: 0; top: 104px; display: flex; flex-direction: column; align-items: center; gap: 22px">
<h1 style="margin: 0; font-family: {SERIF}; font-weight: 500; font-size: 30px; letter-spacing: 0.01em">Theseus and the thread</h1>
<a href="Main.dc.html" aria-label="Pause story" style="position: relative; width: 76px; height: 76px; color: {C['night']}; display: flex; align-items: center; justify-content: center"><span aria-hidden="true" style="position: absolute; inset: 0; border-radius: 50%; background: {C['cream']}; filter: url(#rough)"></span><span style="position: relative; display: flex">{ic_pause}</span></a>
</div>
<div style="position: absolute; left: 120px; right: 120px; bottom: 44px; display: flex; flex-direction: column; gap: 10px">
<div role="img" aria-label="Seven of eleven minutes told" style="position: relative; height: 14px"><div style="position: absolute; left: 0; right: 0; top: 6px; height: 2px; background: rgba(234,217,181,0.3); filter: url(#rough)"></div><div style="position: absolute; left: 0; top: 5px; height: 3px; width: 64%; background: {C['cream']}; filter: url(#rough)"></div><div style="position: absolute; left: 64%; top: 0; width: 14px; height: 14px; margin-left: -7px; border-radius: 50%; background: {C['cream']}; filter: url(#rough)"></div></div>
<div style="display: flex; justify-content: space-between; font-size: 16px; font-style: italic; color: #CDB68C"><span>7 minutes told</span><span>4 minutes left</span></div>
</div>
</div>'''))

# strips
def strip(motifs,uid,W=1810,thread=None,seed=1,label=''):
    return m.tapestry(W,390,motifs,uid,texture=False,thread=thread,seed=seed,label=label,extra_attrs='style="display:block;width:100%;height:auto"')
S_TH=strip([('ship',8),('labyrinth',112),('sword',184,'red'),('bull',214),('thread',300),('star',352,'black',44),('crown',392,'black',6),('ship',442)],'h1',thread=[(0,34),(96,34),(96,99),(115,99)],seed=4,label='Finished tapestry of Theseus')
S_PE=strip([('flower',10),('flower',52),('wheat',96),('torch',140,'red'),('pomegranate',180),('star',232,'black',50),('torch',276,'red'),('wheat',316),('wheat',350),('flower',390),('flower',428),('pomegranate',476)],'h2',seed=9,label='Finished tapestry of Persephone')
S_AR=strip([('loom',10),('thread',76),('owl',130),('loom',180),('star',246,'black',50),('spider',276),('thread',346),('spider',396,'black',30),('owl',466)],'h3',thread=[(60,60),(76,60),(76,90),(128,90),(128,30),(244,30),(244,70),(276,70),(302,70),(302,56)],seed=13,label='Finished tapestry of Arachne')
S_LOOM=strip([('star',40,'black',30),('star',150,'red',44),('star',260,'black',24),('star',370,'red',40),('star',470,'black',28)],'h4',thread=[(0,50),(60,50),(60,80),(130,80),(130,40),(240,40),(240,76),(350,76),(350,46),(460,46),(460,78),(520,78)],seed=21,label='Abstract weaving')

def row(href,svg,title,sub):
    return f'''<a href="{href}" style="display: flex; flex-direction: column; gap: 10px">
<div>{svg}</div>
<div style="display: flex; justify-content: space-between; align-items: baseline; gap: 12px"><span style="font-size: 22px">{title}</span><span style="font-size: 16px; font-style: italic; color: #CDB68C; white-space: nowrap">{sub}</span></div>
</a>'''

# 3 Home
open(ROOT+'Home.dc.html','w').write(page('Home',390,844,
f'''<div style="width: 390px; height: 844px; box-sizing: border-box; padding: 68px 24px 30px; display: flex; flex-direction: column; gap: 26px; font-family: {SANS}; color: {C['cream']}">
<h1 style="margin: 0; font-family: {SERIF}; font-weight: 500; font-size: 30px; line-height: 1.15">Which myth shall the loom weave tonight?</h1>
<div style="display: flex; flex-direction: column; gap: 20px">
{row('Main.dc.html',S_TH,'Theseus and the thread','11 minutes')}
{row('Main.dc.html',S_PE,'Persephone and the seasons','10 minutes')}
{row('Main.dc.html',S_AR,'Arachne and Athena','9 minutes')}
{row('Main.dc.html',S_LOOM,'The endless loom','Music, no story')}
</div>
<div style="margin-top: auto; display: flex; gap: 14px">
{btn('Home.dc.html', ic_moon+'<span style="position: relative">Sleep timer</span>', 'flex: 1')}
{btn('Gallery.dc.html', '<span style="position: relative">Gallery</span>', 'flex: 1')}
</div>
</div>'''))

# 4 Gallery
ic_back='<svg aria-hidden="true" width="22" height="22" viewBox="0 0 22 22" fill="none" stroke="currentColor" stroke-width="2.400" stroke-linecap="round" stroke-linejoin="round" style="filter: url(#rough)"><path d="M13.500 4.500C11 6.800 8.600 9 6.500 11.200c2.300 2 4.600 4.200 6.800 6.500"/></svg>'
def g(svg,title,date):
    return row('Gallery.dc.html',svg,title,date)
G2=strip([('ship',20),('star',112,'black',40),('bull',160),('labyrinth',260),('sword',336,'red'),('crown',372,'black',4),('thread',430),('ship',470,'black',0)],'g2',thread=[(0,30),(246,30),(246,99),(263,99)],seed=31,label='Finished tapestry of Theseus, woven differently')
G3=strip([('wheat',12),('flower',50),('pomegranate',100),('torch',150,'red'),('star',190,'black',48),('flower',240),('wheat',290),('pomegranate',330),('torch',380,'red'),('flower',420),('wheat',470)],'g3',seed=44,label='Finished tapestry of Persephone, woven differently')
open(ROOT+'Gallery.dc.html','w').write(page('Gallery',390,844,
f'''<div style="width: 390px; height: 844px; box-sizing: border-box; padding: 64px 24px 34px; display: flex; flex-direction: column; gap: 26px; font-family: {SANS}; color: {C['cream']}">
<div style="display: flex; align-items: center; gap: 8px; margin-left: -12px">
<a href="Home.dc.html" aria-label="Back to myths" style="width: 44px; height: 44px; display: flex; align-items: center; justify-content: center">{ic_back}</a>
<h1 style="margin: 0; font-family: {SERIF}; font-weight: 500; font-size: 34px">Gallery</h1>
</div>
<p style="margin: 0; font-size: 17px; font-style: italic; line-height: 1.45; color: #CDB68C">Every tapestry the loom has finished. No two are woven the same.</p>
<div style="display: flex; flex-direction: column; gap: 26px">
{g(S_AR.replace('"h3','"q3').replace('#h3','#q3'),'Arachne and Athena','Last night')}
{g(G2,'Theseus and the thread','Saturday')}
{g(G3,'Persephone and the seasons','Thursday')}
{g(S_TH.replace('"h1','"q1').replace('#h1','#q1'),'Theseus and the thread','9 December')}
</div>
</div>'''))

# 5 Spec sheet
def sw(name,hexv,role,ink):
    return f'''<div style="display: flex; flex-direction: column; gap: 8px"><div style="height: 84px; background: {hexv}; border-radius: 3px; border: 1px solid rgba(234,217,181,0.18); box-sizing: border-box"></div><div style="font-size: 17px">{name} <span style="color: #CDB68C; font-variant-numeric: tabular-nums">{hexv}</span></div><div style="font-size: 15px; line-height: 1.4; color: #CDB68C">{role}</div></div>'''
def tile(name):
    p,(w,h)=m.PATHS[name]; s=52/max(w,h)
    return f'''<div style="display: flex; flex-direction: column; gap: 6px; align-items: center"><div style="width: 100%; aspect-ratio: 1; background: {C['clay']}; border-radius: 3px; display: flex; align-items: center; justify-content: center"><svg aria-hidden="true" width="{w*s:.0f}" height="{h*s:.0f}" viewBox="0 0 {w} {h}"><path d="{p}" fill="{C['black']}"/></svg></div><span style="font-size: 15px; color: #CDB68C">{name.capitalize()}</span></div>'''
def h2(t): return f'<h2 style="margin: 0; font-family: {SERIF}; font-weight: 500; font-size: 24px">{t}</h2>'
def spec(k,v): return f'<div style="display: flex; gap: 16px; font-size: 16px; line-height: 1.45; padding: 9px 0; border-top: 1px solid rgba(234,217,181,0.14)"><span style="flex: 0 0 132px">{k}</span><span style="color: #CDB68C">{v}</span></div>'
crop=m.tapestry(330,390,[('labyrinth',20)],'z',seed=3,label='Section of the frieze',extra_attrs='style="display:block;width:330px;height:390px"')
def lab(y,h,t): return f'<div style="position: absolute; left: 346px; top: {y}px; height: {h}px; display: flex; align-items: center; gap: 10px; font-size: 15px; color: #CDB68C; white-space: nowrap"><span aria-hidden="true" style="width: 14px; height: {max(h-2,1)}px; border: 1px solid #CDB68C; border-left: none; box-sizing: border-box"></span>{t}</div>'
zp,(zw,zh)=m.PATHS['star']
zoom=f'''<svg role="img" aria-label="A star motif enlarged so that each thread crossing is visible" width="270" height="330" viewBox="0 0 27 33"><rect width="27" height="33" fill="{C['clay']}"/><path d="{zp}" fill="{C['black']}"/><path d="{''.join(f'M{x} 0v33' for x in range(1,27))}{''.join(f'M0 {y}h27' for y in range(1,33))}" stroke="{C['night']}" stroke-width=".08" opacity=".7"/></svg>'''
open(ROOT+'Spec.dc.html','w').write(page('Visual spec',1440,1810,
f'''<div style="width: 1440px; height: 1810px; box-sizing: border-box; padding: 64px 72px; display: flex; flex-direction: column; gap: 52px; font-family: {SANS}; color: {C['cream']}">
<div style="display: flex; flex-direction: column; gap: 10px">
<h1 style="margin: 0; font-family: {SERIF}; font-weight: 500; font-size: 44px">Greek black-figure, woven</h1>
<p style="margin: 0; font-size: 16px; line-height: 1.5; color: #CDB68C; max-width: 720px">The visual rules for the first style. Everything on the tapestry is a grid of thread crossings; nothing is drawn freehand or pasted on.</p>
</div>
<div style="display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 56px">
<div style="display: flex; flex-direction: column; gap: 20px">
{h2('Palette')}
<div style="display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 20px">
{sw('Clay',C['clay'],'The woven ground. Never used in the app chrome.','')}
{sw('Glaze',C['black'],'Silhouettes, borders, stripes.','')}
{sw('Slip',C['cream'],'The thread, highlights, and all text.','')}
{sw('Added red',C['red'],'One accent motif in every few, and thin stripes.','')}
{sw('Kiln',C['night'],'App background and unwoven warp.','')}
{sw('Parchment','#CDB68C','Secondary text on Kiln.','')}
</div>
</div>
<div style="display: flex; flex-direction: column; gap: 20px">
{h2('Type')}
<div style="font-family: {SERIF}; font-size: 34px; line-height: 1.15">Theseus and the thread</div>
<div style="font-size: 16px; line-height: 1.45; color: #CDB68C">Every word in the app is set in IM Fell DW Pica, a revival of worn seventeenth-century metal type whose letters are slightly uneven. 30 to 34 pt for screen titles, 22 pt for myth names, 17 pt for controls.</div>
<div style="font-size: 18px; font-style: italic; margin-top: 8px; color: #CDB68C">Music, no story</div>
<div style="font-size: 16px; line-height: 1.45; color: #CDB68C">Captions use its italic at 16 pt. All sizes follow the reader’s Dynamic Type setting.</div>
<div style="font-size: 16px; line-height: 1.45; color: #CDB68C">There is no text on the tapestry itself.</div>
</div>
<div style="display: flex; flex-direction: column; gap: 4px">
{h2('Touch and motion')}
<div style="height: 14px"></div>
{spec('Weaving','Advances with each spoken word. Eased between words so the edge never jumps.')}
{spec('Scrolling','The growing edge rests about nine-tenths of the way across the screen.')}
{spec('Ripple','Threads within about 60 pt of a finger shift by up to 2 pt and settle in under a second.')}
{spec('Glow','A touched motif lightens slightly, then fades over two seconds.')}
{spec('Looking back','Dragging slides the frieze. On release it drifts back to the edge over three seconds.')}
{spec('Haptics','A soft tick as a finger crosses each motif edge, at most eight a second.')}
{spec('Dimming','After a story ends, brightness falls slowly until the sleep timer fades it out.')}
{spec('Reduce Motion','No ripple. The weave arrives in whole columns, without easing.')}
</div>
</div>
<div style="display: flex; flex-direction: column; gap: 20px">
{h2('Made by hand')}
<div style="display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 0 56px">
<div>{spec('Uneven weave','No row is perfectly straight. Every thread sits a fraction off its place, differently in each tapestry.')}{spec('Dye lots','Faint streaks run along the ground where one batch of thread gave way to the next.')}</div>
<div>{spec('Painted controls','Buttons, icons and the progress thread are brushed in slip with a slightly unsteady hand. No stock system shapes.')}{spec('Fired ground','The background has the grain of fired clay, never a flat colour.')}</div>
<div>{spec('A weaver’s rhythm','The weave advances in small pulls with a breath between them, not at machine speed.')}{spec('Cloth, not panels','Screens unroll and roll away like cloth. Nothing slides in as a card or sheet.')}</div>
</div>
</div>
<div style="display: grid; grid-template-columns: 560px 300px minmax(0, 1fr); gap: 56px">
<div style="display: flex; flex-direction: column; gap: 20px">
{h2('The frieze, top to bottom')}
<div style="position: relative; height: 390px">
<div style="width: 330px; height: 390px; overflow: hidden; border-radius: 3px">{crop}</div>
{lab(0,9,'Rim, 3 threads')}
{lab(12,42,'Meander border, 14 threads')}
{lab(57,9,'Stripes: 2 glaze, 1 red')}
{lab(70,236,'Field, 80 threads')}
{lab(309,9,'Stripes: 1 red, 2 glaze')}
{lab(324,36,'Ray border, 12 threads')}
{lab(372,18,'Foot, 6 threads')}
</div>
<div style="font-size: 16px; line-height: 1.45; color: #CDB68C; max-width: 520px">The frieze is 130 threads tall and as long as the story. On a phone held sideways one thread is 3 pt. Motifs stand on the lower stripe, as figures stand on the ground line of a vase.</div>
</div>
<div style="display: flex; flex-direction: column; gap: 20px">
{h2('Thread by thread')}
{zoom}
<div style="font-size: 16px; line-height: 1.45; color: #CDB68C">Each motif is a chart of crossings, like cross-stitch. This star is 27 by 33.</div>
</div>
<div style="display: flex; flex-direction: column; gap: 20px">
{h2('Motifs for the first three myths')}
<div style="display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 16px 12px">
{''.join(tile(n) for n in ['ship','labyrinth','bull','sword','thread','crown','star','pomegranate','torch','wheat','flower','loom','spider','owl'])}
</div>
<div style="font-size: 16px; line-height: 1.45; color: #CDB68C">A first set of fourteen, drawn for these mockups. They are a starting point and each will be redrawn with more care.</div>
</div>
</div>
</div>'''))

idx={"v":3,"createdOnFiles":{"v":1,"at":"2026-12-14T06:30:00Z"},"title":"Spindle: tapestry mockups","launch":{"view":"canvas"},"pages":[],
"boards":{
"Main.dc.html":{"x":0,"y":0,"w":844,"h":390,"title":"Story session","is_interactive":True},
"Controls.dc.html":{"x":924,"y":0,"w":844,"h":390,"title":"Story session, after a tap","is_interactive":True},
"Home.dc.html":{"x":0,"y":510,"w":390,"h":844,"title":"Home","is_interactive":True},
"Gallery.dc.html":{"x":470,"y":510,"w":390,"h":844,"title":"Gallery","is_interactive":True},
"Spec.dc.html":{"x":1848,"y":0,"w":1440,"h":1810,"title":"Visual spec"}},
"order":["Main.dc.html","Controls.dc.html","Home.dc.html","Gallery.dc.html","Spec.dc.html"],"notes":{},"designSystems":[]}
json.dump(idx,open(ROOT+'canvas.json','w'))
