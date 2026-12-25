# Finishing pass on the chosen PixelLab outputs: exact sizes, outline unify, states, stray cleanup.
import sys, os; sys.path.insert(0, sys.argv[1]+'/tools')
from png import *
from collections import Counter
R=sys.argv[1]; OUT=R+'/final'; os.makedirs(OUT, exist_ok=True)
hx=lambda s:(int(s[1:3],16),int(s[3:5],16),int(s[5:7],16),255)
T=(0,0,0,0)

# ---- panel: PixelLab edit_image result, outer ring unified to one tinted outline
p=read_png(R+'/dl/edit1/1.png')
OL=hx('#171318')
for y in range(48):
    for x in range(48):
        if x in (0,47) or y in (0,47): p[y][x]=OL
# edge strips: drop one-off ticks that would stamp every 24 px when tiled; keep near-invisible grain
lum=lambda c: 0.3*c[0]+0.59*c[1]+0.11*c[2]
def flatten(cells):
    mode=Counter(p[y][x] for y,x in cells).most_common(1)[0][0]
    for y,x in cells:
        if abs(lum(p[y][x])-lum(mode))>5: p[y][x]=mode
for d in range(1,8):
    flatten([(d,x) for x in range(12,36)]); flatten([(47-d,x) for x in range(12,36)])
    flatten([(y,d) for y in range(12,36)]); flatten([(y,47-d) for y in range(12,36)])
write_png(OUT+'/panel_frame_9slice_v2.png', p)

# ---- button: widen 84 -> 96 by repeating a clean middle column, face to leather
b=read_png(R+'/dl/button2/1.png')
xs=[x for y in range(24) for x in range(96) if b[y][x][3]]
x0,x1=min(xs),max(xs)
b=[row[x0:x1+1] for row in b]                    # 84 wide
w=len(b[0]); mid=w//2
# choose the middle column whose pixels equal each row's mode over the plain span
span=range(24, w-24)
mode=[Counter(b[y][x] for x in span).most_common(1)[0][0] for y in range(24)]
col=min(span, key=lambda x: (sum(b[y][x]!=mode[y] for y in range(24)), abs(x-mid)))
b=[row[:col]+[row[col]]*(96-w)+row[col:] for row in b]
FACE_IRON=hx('#1f1d24'); LEATHER=hx('#2a1f1a')
for y in range(6,19):
    for x in range(96):
        if b[y][x]==FACE_IRON: b[y][x]=LEATHER
assert len(b[0])==96
LD=hx('#1e1614')
for _ in range(2):
    for y in range(7,18):
        for x in range(1,95):
            if b[y][x]==LD and all(b[y+dy][x+dx] in (LEATHER,LD) for dx,dy in ((1,0),(-1,0),(0,1),(0,-1))) and sum(b[y+dy][x+dx]==LEATHER for dx,dy in ((1,0),(-1,0),(0,1),(0,-1)))>=3:
                b[y][x]=LEATHER
normal=b
# hover: every colour one step up its ramp (outline stays)
iron=['#1f1d24','#2b2930','#3a3840','#4c4a52','#625e66','#7a757c','#958f96']
bron=['#3d2c1c','#5a4329','#7a5d38','#9a7a4a','#b59660','#d0b27a']
leat=['#1e1614','#2a1f1a','#36281f','#44332a','#523e31']
up={}
for ramp in (iron,bron,leat):
    for a,c in zip(ramp,ramp[1:]): up[hx(a)]=hx(c)
hover=[[up.get(px,px) for px in row] for row in normal]
# pressed: same outline; interior shifted 1 px down and one step darker
down={v:k for k,v in up.items()}
for ramp in (iron,bron,leat): down[hx(ramp[0])]=hx('#16121a') if ramp is not leat else hx('#171113')
OUTL=hx('#16121a')
def interior(y,x): return normal[y][x][3] and normal[y][x]!=OUTL
pressed=[list(r) for r in normal]
for y in range(24):
    for x in range(96):
        if not interior(y,x): continue
        src = normal[y-1][x] if y>0 and interior(y-1,x) else hx('#171113')
        pressed[y][x]=down.get(src,src)
# ---- icons: centre with 1 px margin; stun snapped to the gold ramp
def shift(im,dx,dy):
    o=[[T]*16 for _ in range(16)]
    for y in range(16):
        for x in range(16):
            if im[y][x][3]: o[y+dy][x+dx]=im[y][x]
    return o
bleed=shift(read_png(R+'/dl/bleed/0.png'),0,-1)
slow=shift(read_png(R+'/dl/slow/6.png'),0,1)
gold=[hx(c) for c in ['#241a0a','#3e2e12','#5c4619','#7e6226','#9e7e38','#bea054','#d4bc78']]
st=read_png(R+'/dl/stunE/1.png')
near=lambda p:min(gold,key=lambda g:sum((a-c)**2 for a,c in zip(p[:3],g[:3])))
stun=[[near(p) if p[3] else T for p in row] for row in st]
for name,img in [('button_normal_v2',normal),('button_hover_v2',hover),('button_pressed_v2',pressed),
                 ('icon_bleed_v2',bleed),('icon_slowed_v2',slow),('icon_stunned_v2',stun)]:
    write_png(f'{OUT}/{name}.png', img)
print('ok middle col', col)
