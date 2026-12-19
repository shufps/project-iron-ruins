blank:
 lda #1
 sta loading
 lda #0
 sta $2000
 sta $2001
 sta dirty
 sta cx
 sta cxh
 sta cy
 sta cyh
 sta sy
 sta oam
 lda #$88
 sta control
 bit $2002
 jmp hide
enable:
 bit $2002
: bit $2002
 bpl :-
 lda control
 sta $2000
 lda #0
 sta loading
 rts
; A = first 1K CHR bank, BG uses two 2K registers
chr:
 ldx #0
 stx $8000
 sta $8001
 inx
 stx $8000
 clc
 adc #2
 sta secondbank
 sta $8001
 rts
palette:
 lda #$3f
 sta $2006
 lda #0
 sta $2006
 ldx #16
: lda colors,y
 sta $2007
 iny
 dex
 bne :-
 ldx #0
: lda spritepal,x
 sta $2007
 inx
 cpx #16
 bne :-
 lda #$3f
 sta $2006
 lda #0
 sta $2006
 sta $2006
 sta $2006
 lda #$28
 sta color
 rts
colors:
.byte $0f,$01,$0c,$1c, $0f,$0a,$2a,$38, $0f,$02,$11,$31, $0f,$06,$16,$28
.byte $0f,$01,$02,$12, $0f,$08,$18,$37, $0f,$0c,$1c,$31, $0f,$04,$15,$28
.byte $0f,$0c,$00,$16, $0f,$06,$16,$28, $0f,$02,$11,$30, $0f,$07,$17,$28
.byte $0f,$03,$04,$14, $0f,$0b,$2b,$39, $0f,$04,$15,$35, $0f,$06,$16,$28
.byte $0f,$01,$0c,$11, $0f,$06,$16,$30, $0f,$0c,$1c,$31, $0f,$04,$15,$28
.byte $0f,$01,$11,$30, $0f,$06,$16,$28, $0f,$02,$21,$30, $0f,$06,$17,$28
spritepal:
.byte $0f,$07,$27,$30, $0f,$01,$2c,$30, $0f,$04,$16,$38, $0f,$07,$28,$30

loadroom:
 lda #0
 beq setup
resume:
 lda #1
setup:
 pha
 jsr blank
 lda #6
 sta $8000
 lda world
 sta $8001
 ldx room
 lda orientations,x
 sta vert
 sta $a000
 lda world
 cpx #6
 bne :+
 adc #4 ; carry set
: asl
 asl
 pha
 clc
 adc #8
 jsr chr
 pla
 lsr
 lsr
 sta tmp
 lda #0
 sta lut+1
 lda tmp
 asl
 asl
 asl
 asl
 asl
 rol lut+1
 asl
 rol lut+1
 clc
 adc #<attributes
 sta lut
 lda lut+1
 adc #>attributes
 sta lut+1
 lda world
 asl
 asl
 asl
 asl
 tay
 jsr palette
 pla
 pha
 bne redraw
 lda room
 asl
 asl
 ora #$80
 sta src+1
 lda #>MAP
 sta dst+1
 ldy #0
 sty src
 sty dst
 ldx #4
: lda (src),y
 sta (dst),y
 iny
 bne :-
 inc src+1
 inc dst+1
 dex
 bne :-
redraw:
 lda #0
 sta ox
 sta oy
 lda #$20
 jsr drawpage
 lda vert
 beq :+
 lda #15
 sta oy
 lda #$28
 bne @second
: lda #16
 sta ox
 lda #$24
@second:
 jsr drawpage
 pla
 bne :+
 jsr spawn
:
 lda #PLAY
 sta mode
 jsr camera
 jsr render
 jmp enable
orientations:.byte 0,1,0,0,1,0,0
; Map is 32 metatiles wide, contiguous across both nametables.
rowptr:
 lda ty
 lsr
 lsr
 lsr
 ora #>MAP
 sta ptr+1
 lda ty
 asl
 asl
 asl
 asl
 asl
 ora tx
 sta ptr
 rts
drawpage:
 sta $2006
 lda #0
 sta $2006
 sta cursor
 lda ox
 sta tx
 lda oy
 sta ty
@row:
 jsr rowptr
 ldy #0
: lda (ptr),y
 asl
 asl
 sta $2007
 ora #1
 sta $2007
 iny
 cpy #16
 bne :-
 ldy #0
: lda (ptr),y
 asl
 asl
 ora #2
 sta $2007
 ora #1
 sta $2007
 iny
 cpy #16
 bne :-
 inc ty
 inc cursor
 lda cursor
 cmp #15
 bne @row
 lda oy
 sta ty
 lda #8
 sta cursor
@arow:
 lda ox
 sta tx
 ldx #8
@acol:
 jsr rowptr
 ldy #33
 jsr lookup
 asl
 asl
 sta tmp
 ldy #32
 jsr lookup
 ora tmp
 asl
 asl
 sta tmp
 ldy #1
 jsr lookup
 ora tmp
 asl
 asl
 sta tmp
 ldy #0
 jsr lookup
 ora tmp
 sta $2007
 inc tx
 inc tx
 dex
 bne @acol
 inc ty
 inc ty
 dec cursor
 bne @arow
 rts
lookup:
 lda (ptr),y
 tay
 lda (lut),y
 rts
; Replace a single metatile. Pointer and tile coords come from probe.
replace:
 ldy dirty
 bne @busy
 ldy #0
 sta (ptr),y
 asl
 asl
 sta newtile
 lda #$20
 sta addrh
 lda tx
 cmp #16
 bcc :+
 lda #$24
 sta addrh
: lda ty
 cmp #15
 bcc :+
 sbc #15
 ldy #$28
 sty addrh
: sta tmp3
 lsr
 lsr
 ora addrh
 sta addrh
 lda tmp3
 ror
 ror
 ror
 and #$c0
 sta addr
 lda tx
 and #15
 asl
 ora addr
 sta addr
 inc dirty
@busy:rts

camera:
 lda #$88
 sta control
 lda vert
 bne @vertical
 lda room
 cmp #6
 beq @done
 lda px
 sec
 sbc #120
 sta cx
 lda xh
 sbc #0
 bpl :+
 lda #0
 sta cx
: sta cxh
 beq @done
 lda #0
 sta cx
 inc control
@done:rts
@vertical:
 lda py
 sec
 sbc #128
 sta cy
 lda yh
 sbc #0
 bmi @top
 bne @bottom
 lda cy
 cmp #240
 bcc @ok
@bottom:
 lda #$8a
 sta control
 lda #240
 sta cy
 lda #0
 sta sy
 rts
@top:
 lda #0
 sta cy
@ok:
 sta sy
 rts
hide:
 ldy oam
 lda #$ff
: sta OAM,y
 iny
 iny
 iny
 iny
 bne :-
 rts
; Single 8px sprite at sx,sy (use oy for screen y here and below).
sprite:
 ldy oam
 lda oy
 sec
 sbc #1
 sta OAM,y
 lda tile
 sta OAM+1,y
 lda attr
 sta OAM+2,y
 lda sx
 sta OAM+3,y
 tya
 clc
 adc #4
 sta oam
 rts
; Convert object center to screen coords. C set when visible.
screen:
 lda px,x
 sec
 sbc cx
 sta sx
 lda xh,x
 sbc cxh
 bne @off
 lda py,x
 sec
 sbc cy
 sta oy
 lda yh,x
 sbc #0
 bne @off
 lda oy
 cmp #240
 bcs @off
 sec
 rts
@off:clc
 rts
pair:
 lda sx
 pha
 lda attr
 and #64
 beq :+
 inc tile
: jsr sprite
 lda sx
 clc
 adc #8
 sta sx
 lda attr
 and #64
 beq :+
 dec tile
 dec tile
: inc tile
 jsr sprite
 pla
 sta sx
 lda tile
 ora #1
 clc
 adc #1
 sta tile
 lda oy
 clc
 adc #8
 sta oy
 rts
quad:
 lda sx
 sec
 sbc #8
 sta sx
 lda oy
 sec
 sbc #8
 sta oy
 jsr pair
 jmp pair
render:
 lda #0
 sta oam
 jsr hud
 lda inv
 and #2
 jne @objects
 ldx #0
 jsr screen
 jcc @objects
 lda sx
 cmp #8
 bcs :+
 lda #8
: cmp #249
 bcc :+
 lda #248
: sta sx
 lda facing
 sta attr
 lda roll
 beq @suit
 lda frame
 and #4
 ora #48
 sta tile
 jsr quad
 jmp @objects
@suit:
 lda sx
 sec
 sbc #8
 sta sx
 lda oy
 sec
 sbc #16
 sta oy
 lda #0
 sta tile
 lda climb
 beq :+
 lda #42
 sta tile
 lda frame
 asl
 asl
 and #64
 sta attr
 jmp @body
: lda duck
 beq :+
 lda #36
 sta tile
 bne @body
: lda grounded
 bne :+
 lda #24
 sta tile
 bne @body
: lda speed
 beq @body
 lda walk
 lsr
 lsr
 and #3
 tay
 lda strides,y
 sta tile
@body:
 jsr pair
 jsr pair
 jsr pair
@objects:
 jsr objects
 jmp hide
strides:.byte 6,12,18,12
hud:
 lda #12
 sta sx
 sta oy
 lda #2
 sta attr
 ldx #0
@hp:
 lda hp
 sec
 sbc offsets,x
 bcs :+
 lda #0
: cmp #3
 bcc :+
 lda #2
: clc
 adc #128
 jsr icon
 inx
 cpx #4
 bne @hp
 lda #48
 sta sx
 lda #1
 sta attr
 lda gun
 clc
 adc #120
 jsr icon
 lda #62
 sta sx
 lda #3
 sta attr
 lda #124
 jsr icon
 lda ammo
 clc
 adc #176
 jsr icon
 lda #90
 sta sx
 lda #0
 sta attr
 lda lives
 clc
 adc #136
 jsr icon
 lda room
 cmp #6
 bne @end
 lda #180
 sta sx
 lda #22
 sta oy
 lda #2
 sta attr
 lda maxhp
 sec
 sbc #1
 ldx #10
 ldy #0
@ratio:
 clc
 adc bossHP
 cmp maxhp
 bcc :+
 sbc maxhp
 iny
: dex
 bne @ratio
 sty tmp
 lda #5
 sta tmp2
@bar:
 lda tmp
 cmp #2
 bcc :+
 lda #2
: pha
 clc
 adc #131
 jsr icon
 pla
 eor #255
 sec
 adc tmp
 sta tmp
 dec tmp2
 bne @bar
@end:rts
offsets:.byte 0,2,4,6
icon:
 sta tile
 jsr sprite
 lda sx
 clc
 adc #8
 sta sx
 rts
