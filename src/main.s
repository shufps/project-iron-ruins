.setcpu "6502"
.macpack longbranch
.segment "HEADER"
.byte "NES",$1a,8,8,$41,0,1,0,0,0,0,0,0,0
.segment "BANKS"
.incbin "build/w0"
.incbin "build/w1"
.incbin "build/w2"
.incbin "build/w3"
.incbin "build/w4"
.incbin "build/tracks"
.segment "CHR"
.incbin "build/tiles.chr"
.segment "VECTORS"
.addr nmi,reset,irq
.segment "ZEROPAGE"
.macro var name
name: .res 1
.endmacro
var loading
var ready
var frame
var pad
var prev
var edge
var mode
var world
var room
var vert
var hp
var lives
var gun
var ammo
var inv
var grounded
var climb
var roll
var duck
var facing
var speed
var fraction
var cooldown
var key
var bridge
var bridgeX
var bridgeY
var timer
var choice
var bossHP
var phase
var sx
var sy
var cx
var cy
var cxh
var cyh
var control
var dirty
var addr
var addrh
var newtile
var ox
var oy
var tx
var ty
var sign
var delta
var dist
var dx
var dy
var tmp
var tmp2
var tmp3
var oam
var tile
var attr
var maxhp
var secondbank
var wide
var tall
var cursor
var color
var walk
var coyote
var jumptime
var wet
var exitTime
var ride
var part
var track
var sound
var duration
var bpm
var particle
music: .res 2
var beat
var oldframe
var unlocked
ptr: .res 2
src: .res 2
dst: .res 2
lut: .res 2
.segment "BSS"
count=24
.macro array name
name: .res count
.endmacro
array px
array xh
array py
array yh
array vx
array vy
array kind
array age
array life
array span
array dir
array base
array blink
; 0 pilot, 1..8 hostiles/lifts, 9..14 shots, 15..19 hostile fire, 20..23 FX
.segment "CODE"
AKEY=$80
BKEY=$40
SEL=$20
START=$10
UP=8
DOWN=4
LEFT=2
RIGHT=1
TITLE=0
STORY=1
CARD=2
PLAY=3
PAUSE=4
OVER=5
ENDING=6
CREDITS=7
MAP=$6000
OAM=$200
reset:
 sei
 cld
 ldx #$ff
 txs
 inx
 stx $2000
 stx $2001
 stx $4010
 stx $4015
 stx $e000
 lda #$40
 sta $4017
 bit $2002
: bit $2002
 bpl :-
 txa
: sta $00,x
 sta $100,x
 sta $200,x
 sta $300,x
 sta $400,x
 sta $500,x
 sta $600,x
 sta $700,x
 inx
 bne :-
: bit $2002
 bpl :-
 lda #$80
 sta $a001
 lda #$0f
 sta $4015
 ldx #2
: stx $8000
 txa
 clc
 adc #2
 sta $8001
 inx
 cpx #6
 bne :-
 jsr menu
main:
 lda #1
 sta ready
: lda ready
 bne :-
 inc frame
 jsr readpad
 jsr audio
 lda mode
 cmp #PLAY
 beq :+
 jsr menus
 jmp main
: jsr update
 jmp main

nmi:
 pha
 lda ready
 jeq @skip
 txa
 pha
 lda #0
 sta $2003
 lda #2
 sta $4014
 lda #1
 sta $8000
 lda secondbank
 sta $8001
 bit $2002
 lda dirty
 beq @palette
 lda addrh
 sta $2006
 lda addr
 sta $2006
 ldx newtile
 stx $2007
 inx
 stx $2007
 lda addrh
 sta $2006
 lda addr
 ora #32
 sta $2006
 inx
 stx $2007
 inx
 stx $2007
 lda #0
 sta dirty
@palette:
 lda #$3f
 sta $2006
 lda #15
 sta $2006
 lda color
 sta $2007
 ; Park the palette address at its mirror before reloading the scroll.
 lda #$3f
 sta $2006
 lda #0
 sta $2006
 sta $2006
 sta $2006
 lda control
 sta $2000
 lda cx
 sta $2005
 lda sy
 sta $2005
 lda #$1e
 sta $2001
 lda #0
 sta ready
 pla
 tax
@skip:
 pla
irq:rti
readpad:
 lda pad
 sta prev
 lda #1
 sta $4016
 sta pad
 lsr
 sta $4016
: lda $4016
 and #3
 cmp #1
 rol pad
 bcc :-
 lda prev
 eor #255
 and pad
 sta edge
 rts
.include "video.s"
.include "menu.s"
.include "physics.s"
.include "combat.s"
.include "audio.s"
.include "pal.inc"
