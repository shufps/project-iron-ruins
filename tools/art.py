"""Original 2bpp tile artwork. Coordinates are native NES pixels."""
from pathlib import Path
import math
out=Path('build')
def canvas(w=16,h=16):return [[0]*w for _ in range(h)]
def rect(a,x,y,w,h,c):
    for j in range(max(y,0),min(y+h,len(a))):
        for i in range(max(x,0),min(x+w,len(a[0]))):a[j][i]=c
def dot(a,x,y,c):rect(a,x,y,1,1,c)
def stamp(a,x,y,s):
    for j,row in enumerate(s.split('/')):
        for i,c in enumerate(row):
            if c!='.':dot(a,x+i,y+j,int(c))
def tile(a,x=0,y=0):
    return bytes(sum(((a[j][i]>>b)&1)<<(7-i+x) for i in range(x,x+8)) for b in (0,1) for j in range(y,y+8))
def pack(a):
    return b''.join(tile(a,x,y) for y in range(0,len(a),8) for x in range(0,len(a[0]),8))
def panel(a,x,y,w,h,c=2):
    rect(a,x,y,w,h,1)
    rect(a,x,y,w-1,h-1,c)
    rect(a,x,y,w-1,1,3)
    rect(a,x,y,1,h-1,3)
def leaf(a,x,y,n=3):
    stamp(a,x,y,'.....22/...232./..3321./.2321../2211.../1......'.replace('3',str(n)))
def orb(a,x,y,r,c):
    for j in range(-r,r+1):
        for i in range(-r,r+1):
            if i*i+j*j<=r*r:dot(a,x+i,y+j,c)
def gear(a,x,y,r):
    for n in range(12):
        t=n*math.pi/6
        rect(a,x+round(r*math.sin(t))-2,y+round(r*math.cos(t))-2,5,5,2)
    for d,c in [(0,2),(2,3),(3,1),(5,0),(8,2),(10,1)]:orb(a,x,y,r-d,c)
def world(w,boss=False,alternate=False):
    a=[canvas() for _ in range(64)]
    p=[0]*32+[2,3,2,1,3,3,2,1,3,3,1,2,0,0,0,0]+[1,2,2,3,3,2,2,2]+[0]*8
    for i in range(1,32):
        b=a[i]
        if w==0:
            if i<4:
                for j in range(i):dot(b,(j*7+3)%16,3+j*4,1)
                if i==1:
                    for x in (2,8,14):rect(b,x,9,1,2,1)
                if i==3:stamp(b,10,5,'.1./121/.1.')
            elif i<12 or i>=20:
                for j in range(6):
                    x=(j*7+i*3)%17-4
                    y=(j*5+i)%12-3
                    if 8<=i<=11:y-=4
                    if i>=20:y+=5
                    leaf(b,x,y,2)
                if i<8 or i>=20:
                    p[i]=1 if i<8 else 0
                    rect(b,0,0 if i<8 else 12,16,4,1)
                    for j in range(4):leaf(b,j*5-3,(i*5+j*7)%7+(0 if i<8 else 7))
                if i in (9,11):rect(b,5,0,1,16,2)
            elif i in (12,13):
                rect(b,0,0,16,16,1)
                for x in (0,3,11,15):rect(b,x,0,1,16,2)
                for j in range(3):
                    rect(b,j*4,6-j*2,4,2,0)
                    leaf(b,j*6-1,7-j*3,2)
                rect(b,8,2,1,3,3)
            elif i==14:
                rect(b,4,0,1,16,1)
                leaf(b,4,6,2)
                stamp(b,1,1,'21./.21/..1')
            elif i==15:leaf(b,6,6,2)
            elif 16<=i<=19:
                # A distant derelict gantry in the canopy
                rect(b,0,12,16,2,2)
                for x in range(16):rect(b,x,abs(x-8)+4,1,2,1)
                rect(b,0,2,16,2,1)
                rect(b,2,0,2,13,1)
                if i==17:
                    rect(b,8,1,6,10,1)
                    rect(b,10,3,2,4,3)
                if i==19:leaf(b,6,7,2)
        else:
            rect(b,0,0,16,16,0)
            rect(b,1,1,14,1,1)
            rect(b,2,14,12,1,1)
            if i in (8,9,12,13):
                for x in (0,4,11):panel(b,x,0,4,18,1)
                if i<10:panel(b,0,2,16,12)
                if w==1:stamp(b,5,3,'..22../.2112./211112/.2112./..22..')
            elif i in range(4,8):
                for x in range(16):
                    rect(b,x,x if i%2 else 15-x,1,4,2)
                for y in (0,13):rect(b,0,y,16,2,2)
            else:
                for j in range(3):
                    rect(b,2+4*j,4,2,(i*3+j)%7,1)
                if i%3==0:rect(b,3,2,3,1,3)
    if w:
        mural=canvas(64,64)
        if w==1:
            for j in range(5):
                r=22-4*j
                for i in range(-r,r+1):
                    for s in (-1,1):dot(mural,23+i,30+s*(r-abs(i)),3 if j==2 else 1)
            stamp(mural,20,27,'...33../.32223./3223223/.32223./...33..')
        elif w==2:
            gear(mural,19,25,16)
            gear(mural,39,45,11)
        elif w==3:
            for j in range(0,64,12):
                for x in range(64):
                    y=int(j+6*math.sin(x*math.pi/32))
                    for s,c in enumerate((1,2,1)):dot(mural,x,(y+s)%48,c)
            for x,y in [(14,15),(49,32)]:
                for r,c in [(9,2),(8,1),(6,0),(4,2),(2,3)]:orb(mural,x,y,r,c)
        else:
            for x in (2,18,34):
                panel(mural,x,0,13,64,1)
                for y in range(4,64,8):rect(mural,x+3,y,6,3,2 if y%16==4 else 3)
        for i in range(12):
            cols=4 if w==3 else 3
            a[16+i]=[r[i%cols*16:i%cols*16+16] for r in mural[i//cols*16:i//cols*16+16]]
    # Interactive surfaces
    for x in (2,12):
        rect(a[32],x,0,2,16,2)
        rect(a[32],x,0,1,16,3)
    for y in (2,10):rect(a[32],4,y,8,2,3)
    for x in (0,8):
        stamp(a[33],x,3,'...3..../...3..../...32.../..232.../..232.../..2322../.23212../.23112../.221122./2311112./2211112./11111111/33333333')
        stamp(a[34],x,4,'..3333../33....33/22222222/12222112/11111111/11111221/11111111/11111111/11111111/11111111/11111111/11111111')
    for i in (35,36,37,38,39,42,43):
        b=a[i]
        if i in (35,42):
            for x in (0,13):panel(b,x,0,3,16)
            for x in (5,8):stamp(b,x,4,'3../33./233/223/223/233/33./3..')
            if i==35:stamp(b,5,4,'.2222./.2..2./.2..2./333333/332233/332233/332233/333333')
        elif i==43:rect(b,3,0,2,16,3);rect(b,5,0,9,7,2)
        else:
            panel(b,1,1,14,14)
            rect(b,3,3,9,9,0)
            if i==36:stamp(b,4,4,'..333../..333../..333../3333333/.33333./..333../...3...')
            if i==37:rect(b,6,4,3,7,3);rect(b,4,6,7,3,3)
            if i==38:stamp(b,5,4,'.3333./..22../.3332./333322/333222/332222/.2222.')
            if i==39:stamp(b,4,4,'.33..33./33333333/33333333/.333333./..3333../...33...')
    p[44]=3
    panel(a[44],1,12,14,4)
    rect(a[44],4,10,8,2,3)
    p[56]=1
    a[56]=a[51] # share the cracked casing with the hidden cache
    for y in range(16):rect(a[40],7+(y%5)//2,y,2,1,3)
    panel(a[41],0,0,16,14)
    for j in range(4):rect(a[41],0,3*j,16,1,1)
    for i in range(48,56):
        b=a[i]
        panel(b,0,0,16,16)
        rect(b,1,4,14,11,1)
        if i==48:
            for j in range(6):rect(b,j*3,(j%2),2,3+(j*7)%6,2)
            for j in range(3):
                if w==0:leaf(b,j*6-3,3-j)
                else:rect(b,j*5+1,6,3,2,3)
            rect(b,0,0,16,2,3)
        if i==49:
            rect(b,0,0,16,16,1)
            for y in (0,8):
                for x in range(-8+y,16,8):
                    rect(b,x,y,7,7,0);rect(b,x+1,y+1,6,5,1);rect(b,x+1,y+1,4,1,2)
        if i in (50,51,53,55):
            for x in (1,12):panel(b,x,5,3,8)
            for y in (5,12):rect(b,2,y,11,1,2)
            if i==50:
                rect(b,0,10,16,6,0)
                for x in (2,7,12):rect(b,x,7,2,2,3)
            if i==51:stamp(b,3,0,'....00.../...00..00/..00.000./.00000.../...00..../....00.../...00..../..00...../.00000.../00...00../......00./......0../.....00../....00.../...00..../..00.....')
            if i==53:rect(b,0,8,16,8,0);rect(b,6,0,2,6,0)
        if i==52:
            for x in (1,8):stamp(b,x,4,'33..../.33.../..33../...33./..33../.33.../33....')
        if i==54:
            rect(b,0,0,16,16,0)
            for x in (1,9):panel(b,x,0,6,19,1);rect(b,x+2,0,1,16,2)
    # The other half of the 2K pattern pair shows the retracted ram.
    if alternate:
        a[41]=canvas()
        panel(a[41],0,0,16,4)
        for x in (2,11):rect(a[41],x,5,3,2,2)
        a[40]=canvas()
        for y in (0,13):panel(a[40],4,y,8,3)
        for i,k in ((52,4),(34,3),(53,8)):
            a[i]=[row[k:]+row[:k] for row in a[i]]
    if boss:bossart(w,a,p)
    return b''.join(pack(b) for b in a),p
def sprites():
    tiles=[bytes(16)]*256
    def put(i,b):
        s=pack(b)
        for k in range(len(s)//16):tiles[i+k]=s[k*16:k*16+16]
    for i in range(8):
        b=canvas(16,24)
        stamp(b,1,0,'...111111.../..13333331../.1322222221./.13211111111/.12213333331/.1122122221./..11221111../.13111121...')
        stamp(b,0,8,'113333322211..../1322223222233331/1221122111333331/1213322211222221/111322233211111./.1122221111...../..133333331...../..111221111.....')
        stamp(b,0,16,[
            '..13221.1321..../..13221.1321..../..1221..1221..../..1111..1111..../.13221..13221.../.12221..12221.../.133331.1333331./.111111.1111111.',
            '...1221.1321..../..13221..1321.../.13221...1221.../13221.....1111../1221......13221./11121.....12221./.111......133331/..........111111',
            '...13211321...../....132221....../....13221......./..112221......../..132211......../...12221......../....133331....../....111111......',
            '...1221.1321..../....12211321..../....132211321.../.....1221.1321../..1111221.11121./..132221...121../...1111....111../................',
            '..13221..13221../.13221..132221../13221...11111.../1221....13221.../11121...11111.../.111............/................/................',
            '..13221..1221.../..12221..1321.../..11111..1321.../.........1111.../........13221.../........12221.../........133331../........111111..',
            '...13221.13221../.13333311333331./.11111111111111.',
            '..1221..1121..../..1321..13221.../..1321...1221.../..1111...1111.../.13221...13221../.12221...12221../.133331..133331./.111111..111111.'
        ][i])
        if i==6:b=canvas(16,8)+b[:6]+b[8:14]+b[16:20]
        if i==7:stamp(b,0,7,'13311111111331../12212233221221../11112333321111../..1222332221..../..1222332221..../..1222332221....')
        put(i*6,b)
    for i in range(2):
        b=canvas()
        for r,c in [(7,1),(6,3),(5,2),(4,1),(2,2),(1,3)]:orb(b,7,8,r,c)
        if i:rect(b,6,2,3,13,2)
        else:rect(b,1,7,13,3,2)
        put(48+4*i,b)
    for k in range(8):
        for f in range(2):
            b=canvas()
            if k in (0,3):
                stamp(b,0,2,'..11111111111.../.1333332222221../132222222222221./121111111111121./1123333322232111/.12222222222221./..111111111111../.12221333312221./.12111222211121./1212211111122121')
                stamp(b,f*2,12,'131..121..131./121..121..121./11...11...11..')
                if k==3:stamp(b,4,0,'1......1/21....12/221..122/22211222')
            if k==1:
                stamp(b,0,1,'.....11111111.../....1333322221../...132222111221./1111111113331211/1333333323331221/1222222221111221/1111111112222221/...111111111111./....1222222221../...132222222221./..13333333333221/.111111111111111/1321212121212121/1222222222222221/1111111111111111')
                if f:rect(b,0,5,4,2,3)
            if k in (2,4):
                for r,c in [(6,1),(5,2),(3,1),(2,3)]:orb(b,8,7,r,c)
                for x in (0,12):stamp(b,x,6 if f else 0,'1331/1321/1221/1211/1111')
                stamp(b,6,13,'12121/.232./..3..')
            if k==5:
                panel(b,0,1,16,7);rect(b,0,3,16,2,3)
                for x in (2,10):rect(b,x,8,3,2+f*2,2)
            if k==6:
                for r,c in [(7,1),(6,2),(5,1),(4,3),(3,2),(2,1)]:orb(b,8,8,r,c)
                rect(b,7,5,2,6,3 if f else 1)
            if k==7:
                for j in range(8):
                    orb(b,8+round(6*math.cos(j*.785)),8+round(6*math.sin(j*.785)),1+f,2)
                orb(b,8,8,6-f*3,3)
            put(56+k*8+4*f,b)
    for j,s in enumerate(['......../......../.222222./23333333/22333332/.222222./......../........','...22.../..2332../.233332./.233332./..2332../...22...','......../..22222./23333333/33333333/23333333/..22222.','..2222../.233332./232..232/23....32/232..232/.233332./..2222..','..3333../...22.../.333222./33222221/33222221/32222221/.222221./..1111..','..1111../.122221./12333221/12332221/12222221/.122221./..1111..','...3..../...3..../..232.../3323233./..232.../...3..../...3....','..333.../.32223../3223323./3232323./3233223./.32223../..333...']):
        b=canvas(8,8);stamp(b,0,0,s);put(120+j,b)
    for i in range(3):
        b=canvas(8,8)
        for x in (0,4):
            rect(b,x,0,4,8,1);rect(b,x,1,3,6,2 if i>x//4 else 0)
            if i>x//4:rect(b,x,1,3,2,3)
        put(128+i,b)
    for i in range(3):
        b=canvas(8,8)
        rect(b,0,0,8,6,1)
        rect(b,1,1,3*i,4,2)
        rect(b,1,1,3*i,1,3)
        put(131+i,b)
    for i in range(2):
        b=canvas()
        stamp(b,0,0,'.......33......./......3333....../......3223....../.....332223...../.....312213...../.....311113...../....13333331..../...1333222331.../..133222222331../.13211222211231./1321.133331.1231/11....1221....11/......2332....../.......33.......')
        if i:stamp(b,6,13,'2332/.33./.22.')
        put(224+4*i,b)
    for i in range(10):
        b=canvas(8,8)
        rect(b,0,0,8,8,2)
        for j,row in enumerate(bits[str(i)]):
            for k in range(5):
                if row&(16>>k):dot(b,k+1,j,1)
        put(136+i,b)
    for j in range(64):tiles[160+j]=glyph(chr(j+32))
    return b''.join(tiles)
font='A:0E11111F111111 B:1E11111E11111E C:0F10101010100F D:1E11111111111E E:1F10101E10101F F:1F10101E101010 G:0F10101711110F H:1111111F111111 I:0E04040404040E J:0702020212120C K:11121418141211 L:1010101010101F M:111B1515111111 N:11191915131311 O:0E11111111110E P:1E11111E101010 Q:0E11111115120D R:1E11111E141211 S:0F10100E01011E T:1F040404040404 U:1111111111110E V:11111111110A04 W:11111115151B11 X:11110A040A1111 Y:11110A04040404 Z:1F01020408101F 0:0E11131519110E 1:040C040404040E 2:0E11010204081F 3:1E01010E01011E 4:02060A121F0202 5:1F10101E01011E 6:0E10101E11110E 7:1F010204080808 8:0E11110E11110E 9:0E11110F01010E .:00000000000C0C -:0000001F000000 !:04040404040004 /:01010204081010 >:00080402040800 +:0004041F040400'
bits={k:bytes.fromhex(v) for k,v in (s.split(':') for s in font.split())}
def glyph(c):
    b=bytes(i<<2 for i in bits.get(c,bytes(7)))+bytes(1)
    return b+b
def menus():
    a=canvas(256,240)
    for txt,top,scale in [('IRON',32,8),('RUINS',80,7)]:
        for i,c in enumerate(txt):
            for j,row in enumerate(bits[c]):
                for k in range(5):
                    if row&(16>>k):
                        x=128-(6*len(txt)-1)*scale//2+(i*6+k)*scale
                        y=top+j*6
                        rect(a,x,y,scale,6,2 if j in (0,1,4,5) else 3 if j in (2,6) else 1)
        # Bevel and shadow the extruded stencil.
        b=[r[:] for r in a]
        for y in range(top,top+46):
            for x in range(8,248):
                if not b[y][x]:
                    if b[y-3][x-3]:a[y][x]=1
                elif not b[y-1][x] or not b[y][x-1]:a[y][x]=3
                elif not b[y+1][x] or not b[y][x+1]:a[y][x]=1
    for x in [8,16,24,216,224,232,240]:
        for y in (44,51,58):rect(a,x,y,8,3,2)
    for x in range(8,256,16):
        dot(a,x+3,10+(x//16%3)*6,2)
    for x in range(0,256,8):
        h=[6,17,13,30,6,17,6,13][x//8%8]
        rect(a,x,208-h,8,h,1)
        rect(a,x+3,208-h-6,1,7,1)
        rect(a,x+2,208-h+2,2,2,2)
        rect(a,x,206,8,2,2)
    for x in (4,228):
        panel(a,x,140,21,68,1)
        rect(a,x+4,124,3,16,2)
        rect(a,x+14,132,2,8,1)
        for y in range(145,207,8):rect(a,x+3,y,14,2,2)
    tiles=[glyph(chr(j+32)) for j in range(64)]
    nt=[]
    for y in range(0,240,8):
        for x in range(0,256,8):
            t=tile(a,x,y)
            if t not in tiles:tiles.append(t)
            nt.append(tiles.index(t))
    for y in range(8):
        for x in range(8):
            val=0
            for j in range(4):
                row=y*2+j//2
                pal=2 if 2<=row<=4 else 3 if 5<=row<=7 else 1 if row==12 else 0
                val|=pal<<(j*2)
            nt.append(val)
    print('Title tiles:',len(tiles))
    out.joinpath('title.map').write_bytes(bytes(nt))
    return b''.join(tiles).ljust(4096,b'\0')
def bossart(w,a,p):
    b=canvas(96,80)
    for i in range(31):a[i]=canvas()
    # Recessed cables, lamps and intake grilles behind each guardian.
    rect(a[31],4,0,7,16,1)
    rect(a[31],5,0,1,16,2)
    rect(a[31],6,4,3,5,3)
    for y in (1,12):rect(a[31],2,y,11,2,2)
    # The five ancient gate engines. Mirror individual armour plates.
    for j in range(6):
        rect(b,8+j*7,0,4,80,1)
        rect(b,9+j*7,0,1,80,2)
        panel(b,3,j*14+3,38,10,1)
        rect(b,7,j*14+7,17,2,2)
    if w==0:
        for y in range(0,80,8):
            for x in range(0,46,7):leaf(b,x,y)
        panel(b,8,13,36,55)
        panel(b,3,23,42,18,1)
        for j in range(4):panel(b,13+7*j,52,6,24-j*2)
        for j in range(10):rect(b,j*3+9,j+21,4,6,0)
        for j in range(7):rect(b,j*3+13,j+24,4,2,3)
        for x in (4,11,26,35):leaf(b,x,6)
    if w==1:
        for j in range(7):panel(b,j*5,6+j*4,5,58-j*3)
        for j in range(8):panel(b,6+j*3,40+j*3,26,4)
        orb(b,18,28,12,1);orb(b,18,28,8,0);orb(b,18,28,5,3);orb(b,18,28,3,2)
    if w==2:
        gear(b,21,20,16)
        gear(b,18,59,15)
        panel(b,3,24,30,32)
        for j in range(7):rect(b,5,j*4+26,26,2,0)
        panel(b,8,32,14,16,1)
        for j in range(3):rect(b,j*4+10,35,2,10,3)
    if w==3:
        for j in range(7):
            for y in range(80):
                x=int(7+5*math.sin(y*.16+j)+j*5)
                for k,c in enumerate((0,1,2,3,1)):dot(b,x+k,y,c)
        for x,y,r in [(20,20,14),(12,44,8),(25,57,10)]:
            for d,c in [(0,1),(1,3),(3,2),(4,1),(6,3)]:orb(b,x,y,r-d,c)
    if w==4:
        for j in range(5):
            panel(b,j*6,10+j*3,6,60-j*6,1)
            rect(b,j*6+2,12+j*3,2,37,3)
        for j in range(3):gear(b,20,12+j*28,11)
    for j in range(2):
        panel(b,28,2+j*52,20,24)
        for y in range(4):rect(b,30,6+j*52+y*5,17,2,1)
    for r,c in [(23,1),(21,3),(20,2),(18,1),(16,0),(14,2),(12,1),(10,0)]:orb(b,48,40,r,c)
    for row in b:row[48:]=row[:48][::-1]
    for i in range(30):
        a[i+1]=[r[i%6*16:i%6*16+16] for r in b[i//6*16:i//6*16+16]]
        p[i+1]=3 if i%6 in (2,3) else 1 if i//6 in (0,4) or w in (0,1) else 2
def orbit():
    # Letterbox cutscene. Individual 16px rows use cold sky and hot horizon.
    a=canvas(256,64)
    for x in range(0,256,8):
        dot(a,x+3,4+(x//8%4)*8,2)
    for x in (4,102,132,164,203,220,239):
        stamp(a,x,4+x%13,'.1./131/.1.')
    for y in range(36):
        for x in range(15,96):
            d=(x-56)**2+(y-38)**2
            if d<35**2:
                c=3 if d>33**2 else 2 if d>30**2 else 1
                if (y+x//9)%13 in (0,1) and c!=3:c=2
                dot(a,x,y,c)
    for x in range(256):
        y=31-abs(x-128)//23
        rect(a,x,y,1,64-y,1)
        rect(a,x,y+3,1,2,2)
        rect(a,x,37,1,11,2)
        rect(a,x,44,1,6,3)
    for x in range(0,256,8):
        h=[10,16,7,9,13,6,8,7][x//8%8]
        rect(a,x,54-h,8,h,1)
        rect(a,x+5,51-h,2,5,1)
        rect(a,x+1,55-h,2,3,2)
    rect(a,0,51,256,13,0)
    for x in range(0,256,16):
        h=[14,8,4,10][x//16%4]
        rect(a,x,54-h,12,h,0)
        rect(a,x+1,51-h,4,h,0)
        for j in range(2):rect(a,x+3,54-h+4*j,5,1,1)
    for x in (22,84,172,212):
        h=19+x%13
        rect(a,x,52-h,11,h,0)
        rect(a,x+5,42-h,2,h,0)
        rect(a,x+5,42-h,2,2,3)
        for j in range(3):rect(a,x-3,56-h+j*6,17,3,0)
        for j in range(4):rect(a,x+1,53-h+j*5,3,2,2)
    tiles=[glyph(chr(j+32)) for j in range(64)]
    nt=[]
    for y in range(0,64,8):
        for x in range(0,256,8):
            t=tile(a,x,y)
            if t not in tiles:tiles.append(t)
            nt.append(tiles.index(t))
    print('Cutscene tiles:',len(tiles))
    out.joinpath('orbit.map').write_bytes(bytes(nt))
    return b''.join(tiles).ljust(4096,b'\0')

rom=menus()+sprites()
with out.joinpath('pal.inc').open('w') as f:
    f.write('attributes:\n')
    for boss in (False,True):
        for i in range(5):
            data,p=world(i,boss)
            rom+=data
            f.write('.byte '+','.join(map(str,p))+'\n')
for i in range(5):rom+=world(i,alternate=True)[0][2048:]
rom=rom.ljust(60*1024,b'\0')+orbit()
out.joinpath('tiles.chr').write_bytes(rom)
