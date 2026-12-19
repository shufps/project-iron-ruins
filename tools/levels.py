"""Maps in 16px units. Rails run from left to right, shafts from bottom to top."""
from pathlib import Path
out=Path('build')
# Metatiles
LADDER,SPIKE,POOL,GATE,KEY,HEART,AMMO,LIFE,BEAM,PRESS,EXIT,FLAG=range(32,44)
ROCK,DEEP,BLOCK,CRACK,BELT,BRIDGE,PIPE,METAL=range(48,56)
# Column skyline, deep wall ribs, luminous cabling and distant windows.
def backdrop(x,y,w):
    if w==0:
        if y%15<3:
            return [4,5,6,7,5,4,7,6][(x+y*3)%8] if y%15==0 else ([8,9,10,11,0,9,0,8][x%8] if y%15==1 else [0,0,11,0,0,0,0,9][x%8])
        if y%15==7:return 16+x%4
        if (x+y//9*3)%9 in (3,4):return 12+x%2
        if y%15>8:return 20+(x+y)%4
        if x%11==8:return 14
        if (x*7+y*5)%13==0:return 15
        return [0,1,0,2,3][(x*3+y*4)%5]
    if y%8==0:return 4+x%4
    if x%8 in (1,2):return 12+x%2 if y%8>1 else 8+x%2
    if w==3:return 16+(y%3)*4+x%4
    if x%8 in (4,5,6) and 2<=y%8<=5:return 16+(y%8-2)*3+x%8-4
    return [0,1,2,3,14,15][(x+2*y)%6]

def room(w,vertical=False):
    global m,actors,v
    v=vertical
    m=[[backdrop(x,y,w) for x in range(32)] for y in range(32)]
    actors=[]
def setm(x,y,t):m[y][x]=t
def line(x,y,n,t=BLOCK):
    for i in range(n):setm(x+i,y,t)
def ground(a,b,h=12):
    line(a,h,b-a,ROCK)
    for y in range(h+1,30 if v else 15):
        for x in range(a,b):setm(x,y,DEEP if x%5 else PIPE)
def ladder(x,start,end):
    for y in range(start,end):setm(x,y,LADDER)
def enemy(kind,x,y,span=0):
    actors.append([kind,x*16+8,y*16-8,span])
def save():
    assert len(actors)<=8
    for row in m:data.extend(row)
    b=bytearray()
    for k,x,y,s in actors:b.extend([k,x%256,x//256,y%256,y//256,s*16])
    gate=[(x,y) for y,row in enumerate(m) for x,t in enumerate(row) if t==GATE]
    assert len(gate)==sum(row.count(KEY) for row in m)
    b=b.ljust(48,b'\0')+bytes(gate[0] if gate else (0,0))
    entities.extend(b.ljust(64,b'\0'))

def jungle():
    room(0)
    ground(0,10)
    ground(14,22)
    ground(24,32)
    line(10,12,4,BRIDGE)
    line(5,9,4)
    line(10,7,3)
    setm(11,6,AMMO)
    line(15,9,4)
    line(19,9,2,CRACK)
    line(15,10,4,METAL)
    setm(15,11,CRACK)
    setm(18,11,56)
    line(20,11,1,CRACK)
    setm(25,11,SPIKE)
    line(25,9,4)
    setm(26,8,HEART)
    setm(30,11,EXIT)
    enemy(1,7,12,2)
    enemy(3,14,6,3)
    enemy(2,18,9)
    enemy(1,27,12,2)
    save()

# Each horizontal room specifies its own terrain, secondary route, interactive
# features and patrol routes. Coordinates refer to the top of a ledge.
def hall(land,ledges,items,foes):
    room(w)
    for a,b,*h in land:ground(a,b,*h)
    for x,y,n,*t in ledges:line(x,y,n,*t)
    locked=False
    for x,y,t in items:
        setm(x,y,t)
        if t==KEY:locked=True
    setm(30,11,GATE if locked else EXIT)
    for f in foes:enemy(*f)
    save()

def shaft(path,bonus,foes):
    # Ladders link overlapping outer edges of staggered galleries.
    room(w,True)
    ground(0,16,29)
    old=29
    for x,y,a,b in path:
        line(a,y,b-a)
        ladder(x,y,old)
        old=y
    for x,y,t in bonus:setm(x,y,t)
    for f in foes:enemy(*f)
    save()
def arena():
    room(w)
    for y in range(12):line(0,y,16,0)
    ground(0,16)
    for y in range(5):
        for x in range(6):setm(9+x,6+y,1+x+y*6)
    for x in (0,15):
        for y in range(6):setm(x,y,PIPE)
    line(0,2,16,METAL)
    for x in (1,7,10,13):
        for y in range(3,12 if x<9 else 6):setm(x,y,31)
    line(4+w%2,9,4)
    if w in (1,3):line(6,6,3)
    if w==2:line(7,12,4,BELT)
    if w==4:setm(8,11,BEAM)
    setm(1,11,AMMO)
    save()

def canopy():
    jungle()
    shaft([(5,24,3,13),(11,19,6,14),(7,14,2,10),(3,9,1,11),(9,4,7,15)],
          [(3,23,AMMO),(12,18,HEART),(13,3,EXIT)],[(1,8,24,3),(3,3,17,5),(2,8,9)])
    hall([(0,8),(10,19),(22,32)],[(4,9,3),(8,7,4),(12,10,3),(16,8,4),(19,12,3,BRIDGE),(25,9,3)],
         [(9,6,KEY),(15,11,SPIKE),(18,7,HEART),(26,8,AMMO)],[(2,6,9),(1,12,12,3),(3,18,6,5),(4,24,12,4)])
    hall([(0,12),(14,20),(26,32)],[(5,10,5),(8,9,2,CRACK),(11,7,4),(14,10,4),(18,8,3),(3,7,3)],
         [(7,11,56),(5,6,AMMO),(16,9,HEART)],[(1,3,7,2),(4,15,12,3),(6,20,12,5),(3,21,7,4),(2,28,12)])
    shaft([(12,24,3,15),(4,20,1,9),(7,15,6,15),(13,10,3,15),(4,5,1,12)],
          [(1,19,LIFE),(10,14,SPIKE),(10,4,EXIT),(7,9,AMMO)],[(2,6,24),(3,1,15,5),(1,7,10,3),(2,9,5)])
    hall([(0,6),(9,12,11),(14,23),(25,32)],[(6,12,3,BRIDGE),(15,9,4),(19,7,4),(23,9,3),(26,10,3,CRACK)],
         [(11,10,AMMO),(17,8,KEY),(20,6,LIFE),(21,11,SPIKE)],[(3,6,7,3),(2,16,12),(4,18,12,4),(3,23,6,4),(2,27,12)])

def temple():
    hall([(0,6),(6,15,13),(15,21,11),(23,32)],[(6,12,9,POOL),(5,9,3),(11,10,2),(16,8,3),(22,9,4)],
         [(9,12,AMMO),(17,7,HEART),(20,10,SPIKE),(26,11,SPIKE)],[(3,8,8,4),(1,16,11,3),(2,25,9),(4,26,12,3)])
    shaft([(9,25,3,12),(5,20,2,10),(8,14,6,15),(12,9,2,14),(3,4,1,10)],
          [(1,28,POOL),(2,28,POOL),(6,24,SPIKE),(10,13,KEY),(7,3,GATE)],[(5,7,22,4),(1,9,14,3),(2,6,9)])
    hall([(0,10),(16,22),(22,28,13),(28,32)],[(10,13,6,SPIKE),(22,12,6,POOL),(2,9,3),(7,7,5),(16,9,5),(18,10,3,CRACK)],
         [(9,6,HEART),(19,11,LIFE),(24,12,AMMO)],[(6,10,12,5),(2,9,12),(3,12,6,5),(4,25,13,2),(2,29,12)])
    hall([(0,5),(5,12,13),(12,20),(22,32)],[(5,12,7,POOL),(8,10,3),(12,8,3),(17,9,2),(20,7,5),(24,10,3,CRACK)],
         [(8,12,KEY),(14,7,LIFE),(18,11,SPIKE),(26,11,AMMO)],[(2,9,10),(5,12,6,4),(1,14,12,3),(4,25,12,3)])
    shaft([(3,23,1,10),(8,18,6,15),(13,13,4,15),(5,8,2,10),(8,4,6,14)],
          [(6,22,HEART),(11,17,SPIKE),(2,7,KEY),(12,3,GATE)],[(2,9,23),(3,2,18,4),(4,8,13,3),(5,5,6,4)])
    hall([(0,9),(11,14,10),(16,24),(26,32)],[(4,9,4),(13,7,4),(18,9,4),(24,12,2,BRIDGE),(26,9,4)],
         [(5,11,SPIKE),(6,11,SPIKE),(15,6,AMMO),(21,8,HEART),(23,11,SPIKE)],[(5,5,8,3),(2,12,10),(4,19,12,3),(5,23,6,4),(2,29,9)])

def factory():
    hall([(0,12),(14,21),(23,32)],[(4,12,7,BELT),(6,9,3),(10,7,3),(15,9,4),(23,12,6,BELT)],
         [(7,11,PRESS),(11,6,AMMO),(16,8,KEY),(25,11,PRESS),(28,11,PRESS)],[(4,6,12,4),(2,12,7),(3,14,6,5),(4,23,12,4)])
    shaft([(6,24,4,15),(13,19,3,15),(4,15,2,11),(9,10,6,15),(12,5,1,14)],
          [(10,23,PRESS),(7,18,PRESS),(2,14,AMMO),(10,9,HEART),(2,4,EXIT)],[(4,7,24,5),(2,8,19),(5,3,12,5),(1,7,5,3)])
    hall([(0,7),(9,17),(17,26,13),(26,32)],[(4,10,3),(10,10,5,METAL),(16,8,4),(17,12,9,BEAM),(21,10,3),(26,9,3)],
         [(12,11,56),(18,7,AMMO),(24,12,SPIKE),(27,8,KEY)],[(2,6,10),(3,10,6,7),(4,19,13,4),(2,27,12)])
    hall([(0,9),(15,21),(24,32)],[(2,12,6,BELT),(10,13,5,SPIKE),(15,9,3),(17,12,4,BELT),(21,10,2),(26,8,4)],
         [(6,11,PRESS),(16,8,HEART),(19,11,PRESS),(27,7,AMMO)],[(6,9,12,5),(2,8,12),(5,11,7,4),(4,15,12,4),(2,25,12)])
    shaft([(10,25,1,14),(3,20,2,12),(10,14,7,14),(8,10,1,10),(2,4,1,15)],
          [(1,24,KEY),(6,19,PRESS),(12,13,HEART),(4,9,BEAM),(13,3,GATE)],[(5,5,23,4),(2,11,20),(4,3,10,4),(2,9,4)])
    hall([(0,8),(10,18),(20,32)],[(4,9,3),(8,8,4),(12,10,3),(15,7,3),(18,12,2,BRIDGE),(21,12,8,BELT),(23,9,3)],
         [(5,11,PRESS),(10,7,KEY),(16,6,LIFE),(24,11,PRESS),(27,11,PRESS)],[(2,6,9),(4,12,12,4),(5,13,5,6),(4,21,12,4),(2,25,9)])

def nest():
    hall([(0,11),(13,23),(25,32)],[(5,9,3),(9,7,3),(13,8,4),(18,10,4,CRACK),(24,9,3)],
         [(7,11,SPIKE),(10,6,LIFE),(16,7,AMMO),(19,11,KEY),(26,8,HEART)],[(4,5,12,4),(5,8,6,5),(3,15,6,5),(4,15,12,3),(5,24,7,4)])
    shaft([(4,25,1,10),(8,19,6,15),(13,15,3,15),(5,9,3,12),(10,4,5,13)],
          [(1,24,HEART),(11,18,AMMO),(9,14,SPIKE),(4,8,KEY),(6,3,GATE)],[(5,5,22,4),(3,5,17,5),(4,6,15,5),(5,6,8,6)])
    hall([(0,6),(8,16),(18,25),(27,32)],[(5,10,2),(9,9,4),(14,7,4),(19,10,4),(23,8,4),(26,12,1,BRIDGE)],
         [(11,8,AMMO),(15,6,KEY),(21,11,56),(25,7,HEART)],[(5,5,7,4),(4,9,12,5),(5,15,5,5),(2,20,10),(5,26,6,4)])
    hall([(0,10),(10,16,13),(16,24),(26,32)],[(5,10,4),(10,12,6,POOL),(11,9,3),(15,7,5),(20,9,4),(24,12,2,BRIDGE)],
         [(7,11,AMMO),(12,12,KEY),(16,6,HEART),(22,11,SPIKE)],[(3,5,7,3),(5,10,6,5),(4,17,12,4),(5,20,8,4),(4,26,12,3)])
    shaft([(11,23,1,14),(2,18,1,9),(7,13,4,15),(13,8,2,15),(3,4,1,12)],
          [(4,22,BEAM),(2,17,AMMO),(12,12,SPIKE),(6,7,HEART),(10,3,EXIT)],[(4,5,23,4),(5,3,17,4),(5,6,10,4),(3,2,7,4),(4,6,4,4)])
    hall([(0,7),(13,22),(25,32)],[(3,9,3),(7,13,6,SPIKE),(14,9,4),(18,7,5),(22,10,2),(26,9,3)],
         [(4,8,AMMO),(15,8,HEART),(21,6,KEY),(27,11,BEAM)],[(6,7,12,5),(5,6,6,4),(4,13,12,6),(5,17,5,4),(4,26,12,3)])

def core():
    hall([(0,8),(10,21),(23,32)],[(4,9,4),(8,7,5),(14,10,4),(19,8,3),(23,12,6,BELT),(25,9,4)],
         [(5,11,BEAM),(11,6,KEY),(15,11,56),(19,11,BEAM),(27,11,BEAM)],[(2,6,9),(5,10,5,4),(4,11,12,3),(2,20,8),(5,24,6,4)])
    shaft([(8,24,3,15),(12,20,5,14),(6,14,2,10),(3,10,1,14),(12,4,2,15)],
          [(10,23,BEAM),(9,19,BEAM),(2,13,KEY),(7,9,HEART),(4,3,GATE)],[(5,4,22,4),(2,8,20),(4,5,10,6),(5,9,7,4),(2,6,4)])
    hall([(0,10),(12,17,11),(19,25),(27,32)],[(4,12,5,BELT),(6,9,4),(10,7,3),(16,9,3),(20,10,3),(24,8,5)],
         [(7,11,PRESS),(11,6,AMMO),(15,10,BEAM),(21,11,KEY),(26,7,HEART)],[(4,4,12,4),(5,8,6,6),(2,13,11),(5,17,7,4),(4,27,12,3)])
    hall([(0,7),(9,20),(26,32)],[(4,9,3),(9,10,5),(13,8,2),(16,6,3),(20,13,6,BEAM),(27,9,4)],
         [(10,11,KEY),(14,7,AMMO),(17,5,LIFE),(18,11,PRESS),(28,11,BEAM)],[(5,4,6,6),(4,10,10,3),(2,17,12),(6,20,12,5),(5,23,7,5),(2,30,9)])
    shaft([(13,24,1,15),(2,19,1,12),(10,15,5,15),(6,9,3,13),(11,4,1,14)],
          [(9,23,BEAM),(5,18,PRESS),(13,14,KEY),(4,8,HEART),(7,3,BEAM),(2,3,GATE)],[(4,6,24,4),(5,4,17,4),(2,8,15),(5,6,7,5),(4,4,4,5)])
    hall([(0,8),(10,16),(18,24),(26,32)],[(5,9,3),(8,7,3),(12,9,3),(15,6,4),(19,9,4),(24,12,2,BRIDGE),(27,9,4)],
         [(6,11,BEAM),(10,6,AMMO),(14,11,PRESS),(16,5,KEY),(21,11,BEAM),(27,8,HEART)],[(2,7,9),(4,11,12,4),(5,13,5,4),(5,18,7,5),(2,22,9),(4,26,12,3)])
for w,stage in enumerate([canopy,temple,factory,nest,core]):
    data=bytearray()
    entities=bytearray()
    stage()
    arena()
    assert len(data)==7168 and len(entities)==448
    out.joinpath(f'w{w}').write_bytes(data+entities.ljust(1024,b'\0'))
