from PIL import Image
import numpy as np, os
P='ppm/'; A='assets/'
DAY=[(0xC2,0x62,0x2D),(0x1B,0x14,0x10),(0xEA,0xD9,0xB5),(0x7B,0x2A,0x22)]
FIRE=[(0x14,0x0E,0x0B),(0x8A,0x45,0x20),(0x6E,0x5F,0x45),(0x5A,0x20,0x18)]
def load(name): return Image.open(P+name+'.ppm').convert('RGB')
def indexed(im, pal, alpha=None):
    a=np.array(im); out=np.zeros(a.shape[:2],np.uint8)+255
    for i,c in enumerate(pal): out[(a==np.array(c,np.uint8)).all(2)]=i
    assert (out[alpha is None or ~alpha] if alpha is not None else out).max()<4, 'unexpected colour'
    p=Image.fromarray(np.where(alpha,4,out).astype(np.uint8) if alpha is not None else out,'P')
    flat=[v for c in pal for v in c]+[0,0,0]
    p.putpalette(flat+[0]*(768-len(flat)))
    return p
def save(p,name,transparent=False):
    kw={'optimize':True,'bits':4}
    if transparent: kw['transparency']=4
    p.save(A+name,**kw); print(name,p.size,os.path.getsize(A+name))

# Session, hanging: picks 559..<1026 woven, pick 1026 part-woven by the shuttle (148 of 240 threads, from the left).
E=1026; N=467; REACH=148; S=2
for name,pal,out in [('theseus-h-s1',DAY,'session-day.png'),('theseus-h-s1-fire',FIRE,'session-fire.png')]:
    im=load(name).crop((0,(E-N)*S,240*S,(E+1)*S))
    alpha=np.zeros((im.height,im.width),bool); alpha[N*S:,REACH*S:]=True
    save(indexed(im,pal,alpha),out,True)
# Frieze: picks 753..<1100 woven, pick 1100 part-woven (110 of 178, from the top).
E=1100; N=347; REACH=110
im=load('theseus-f-s1').crop(((E-N)*S,0,(E+1)*S,178*S))
alpha=np.zeros((im.height,im.width),bool); alpha[REACH*S:,N*S:]=True
save(indexed(im,DAY,alpha),'session-frieze.png',True)
# Home thumbnails: first three registers at the app's preview seed 0x7ED (2029), scale 1.
for n in ['theseus','persephone','arachne']:
    save(indexed(load(n+'-h-s2029').crop((0,0,240,456)),DAY),f'home-{n}.png')
save(indexed(load('loom-s2029'),DAY),'home-loom.png')
# Gallery: whole cloths, scale 1.
def half(im): return im.resize((im.width//2,im.height//2),Image.NEAREST)
for n,o in [('theseus-h-s1','gallery-theseus-s1.png'),('arachne-h-s9','gallery-arachne-s9.png'),('persephone-h-s4','gallery-persephone-s4.png'),
            ('theseus-h-s7','gallery-theseus-s7.png'),('persephone-h-s1','gallery-persephone-s1.png'),('theseus-h-s23','gallery-theseus-s23.png')]:
    save(indexed(half(load(n)),DAY),o)
# Spec: register 9 of Theseus seed 1 (picks 1216..<1368), scale 2; the same register at seeds 7 and 23, scale 1 (and seed 1).
save(indexed(load('theseus-h-s1').crop((0,1216*S,480,1368*S)),DAY),'spec-register.png')
for s in (1,7,23):
    save(indexed(half(load(f'theseus-h-s{s}').crop((0,1216*S,480,1368*S))),DAY),f'spec-register-s{s}.png')
save(indexed(half(load('theseus-h-s1-fire').crop((0,1216*S,480,1368*S))),FIRE),'spec-register-fire.png')
# Spec: thread by thread: 56 x 56 threads around the kept mistake (thread 111, pick 1353), 6 px a thread.
x0,y0=111-34,1353-44
z=half(load('theseus-h-s1')).crop((x0,y0,x0+56,y0+56)).resize((336,336),Image.NEAREST)
save(indexed(z,DAY),'spec-threads.png')
# Spec: the cast sheet, scale 1.
save(indexed(half(load('cast')),DAY),'spec-cast.png')
