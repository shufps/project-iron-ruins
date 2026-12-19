"""Score compiler. 16 sixteenth notes per bar. Lead uses relative semitones.
A dot is a rest, '-' continues the previous note. Each track fills one MMC3 bank.
"""
from pathlib import Path
from math import pow
# title, jungle, temple, factory, hive, reactor, guardian, defeat, home
# root (MIDI), frames per tick, lead duty, harmonic progression, phrases, kit
songs=[
(38,7,2,[0,-2,-5,-3,0,3,-2,-5],
 ['0--7-AC-E--C-A7-','3-7-A---5-7-32--','C--E-F-E-C-7-5--','7-.-A---C-------'],'K.h.s.h.K.K.s.hh'),
(40,7,2,[0,0,3,-2,0,5,3,-5],
 ['0.7.3-5.7..A.73.','5-7.C.7-A-7.5.3.','3..5.7.A.C-A.7..','7-5-3-2.0..2.3.5'],'K.hhS.h.KhK.S.hh'),
(36,10,1,[0,7,3,5,0,-2,3,-5],
 ['C---.7..A--7.5..','3--5..7-.3--0---','7---A--C.F--E---','A---7---5--3-2..'],'K...h...s..h..h.'),
(37,6,2,[0,1,0,6,0,-2,3,1],
 ['0.0.7.0.6-3.1.0.','C.07.0.76.0.3.1.','7.76.30.0.1.3.6.','0.3.6.7.C.7.6.3.'],'K.KhS.hKK.h.S.Kh'),
(39,7,1,[0,3,-1,2,0,6,5,-1],
 ['0.37.A.7B.73.7..','3-6.7.3.A.7.31..','C..B7..6.3.1.0.3','7-..6..3-0..3.6.'],'K.h.s.Kh.Kh.s.hh'),
(41,6,2,[0,-2,1,-4,0,5,1,3],
 ['0-7.C-7.A-7.3.5.','7.77.C.E.F.E.C.A','0.3.7.A.C--A-7.5','3.5.7-..0--.7.6.'],'Khh.S.h.KK.hS.hh'),
(35,5,2,[0,0,1,3,0,6,5,1],
 ['0070.307.670.310','0.C.7.6.3.1.0.1.','7.7.C-7.F-E.C-7.','A76.310.6.3.1.0.'],'K.KhShK.KhKKShhh'),
(38,11,1,[0,-2,-5,-7,0,-2,-5,-7],
 ['C---A---7-------','5---3---2-------','0-------........','................'],'K.......h.......'),
(41,9,2,[0,5,7,0,-3,5,7,0],
 ['0-4-7---C--B-7--','9--7-4--2-4-7---','C---E-C-B-9-7---','4-7-9---7---4---'],'K...s.h.K.h.s.h.')]
def period(m,tri=False):
    v=round(1789773/((32 if tri else 16)*440*pow(2,(m-69)/12))-1)
    assert 8<=v<2048
    return [v%256,v//256]
def compile_song(song):
    root,tempo,duty,prog,motifs,drums=song
    out=bytearray()
    last=root+24
    note_age=0
    for bar in range(16):
        chord=root+prog[bar%8]
        motif=motifs[[0,1,0,3,0,1,2,3,2,1,2,3,0,2,1,3][bar]]
        assert len(motif)==len(drums)==16
        for n,ch in enumerate(motif):
            if ch not in '.-':
                note_age=0
                last=chord+24+int(ch,16)+(0 if bar<12 or n<8 else 12)
            if ch=='.':note_age=100
            arp=[0,7,12,4 if song==songs[-1] else 3][(n+bar//4)%4]
            harmony=chord+12+arp
            bass=chord+[0,0,12,0,0,7,0,12][n//2]
            drum=drums[n]
            if n>12 and bar%4==3:drum='shSh'[n%4]
            snare=drum in 'sS'
            kick=drum=='K'
            # 3 period pairs, duty, tempo, drum period, bass gate + envelope data
            out.extend(period(last)+period(harmony)+period(bass,True)+[duty*64,tempo,12 if snare else 8 if kick else 3, 0 if n%4==3 else 255])
            for i in range(11):
                t=note_age+i
                lead=max(0,11-t//2) if t<20 else 0
                echo=max(0,6-i) if n%2==0 or bar>=8 else 0
                out.append(lead*16+echo)
            for i in range(11):
                out.append(max(0,(11 if snare else 7 if kick else 4 if drum=='h' else 0)-i*(2 if snare else 3)))
            note_age+=tempo
    return out
Path('build/tracks').write_bytes(b''.join(map(compile_song,songs)))
