; R7 maps one 16-bar score. 256 rows of 32 bytes including envelope curves.
song:
 sta track
 clc
 adc #5
 ldx #7
 stx $8000
 sta $8001
 lda #$a0
 sta music+1
 lda #0
 sta music
 sta beat
 sta sound
 sta duration
 sta $4001
 sta $4005
 sta $4008
 lda #$30
 sta $4000
 sta $4004
 sta $400c
 rts
audio:
 lda mode
 cmp #PAUSE
 bne :+
 lda #$30
 sta $4000
 sta $4004
 sta $400c
 lda #0
 sta $4008
 rts
: lda beat
 bne @env
 ldy #0
 lda (music),y
 sta $4002
 iny
 lda (music),y
 sta $4003
 ldy #9
 lda (music),y
 sta $4008
 ldy #4
 lda (music),y
 sta $400a
 iny
 lda (music),y
 sta $400b
 ldy #7
 lda (music),y
 sta bpm
 lda sound
 bne @env
 ldy #2
 lda (music),y
 sta $4006
 iny
 lda (music),y
 sta $4007
@env:
 lda beat
 clc
 adc #10
 tay
 lda (music),y
 sta tmp
 lsr
 lsr
 lsr
 lsr
 ora #$30
 ldy #6
 ora (music),y
 sta $4000
 lda sound
 beq @harmony
 jsr effects
 jmp @advance
@harmony:
 lda tmp
 and #15
 ora #$70
 sta $4004
 ldy #8
 lda (music),y
 sta $400e
 lda beat
 clc
 adc #21
 tay
 lda (music),y
 ora #$30
 sta $400c
 lda #8
 sta $400f
@advance:
 inc beat
 lda beat
 cmp bpm
 bcc @end
 lda #0
 sta beat
 lda music
 clc
 adc #32
 sta music
 bcc @end
 inc music+1
 lda music+1
 and #$1f
 ora #$a0
 sta music+1
@end:rts
; A=effect. Preserve X/Y for entity loops, protect explosions and pickups.
sfx:
 cmp #2
 bne :+
 lda duration
 cmp #4
 bcs @end
 lda #2
: sta sound
 txa
 pha
 ldx sound
 lda lengths,x
 sta duration
 pla
 tax
@end:rts
lengths:.byte 0,10,5,12,16,19
effects:
 ldx sound
 lda duration
 asl
 asl
 sta tmp
 lda #$30
 sta $4004
 sta $400c
 cpx #3
 beq @noise
 cpx #5
 beq @noise
 cpx #4
 beq @item
 cpx #2
 beq @zap
 lda tmp
 asl
 asl
 clc
 adc #64
 bne @pulse
@item:
 lda duration
 lsr
 lsr
 tay
 lda notes,y
 bne @pulse
@zap:
 lda #122
 sec
 sbc tmp
 sbc tmp
 sbc tmp
@pulse:
 sta $4006
 lda #0
 sta $4007
 lda #$79
 sta $4004
 bne @dec
@noise:
 lda duration
 lsr
 ora #$30
 sta $400c
 lda #14
 cpx #5
 beq :+
 lda #10
: sta $400e
 lda #0
 sta $400f
@dec:
 dec duration
 bne @done
 lda #0
 sta sound
 ; Restore pulse frequency before releasing the channel.
 ldy #2
 lda (music),y
 sta $4006
 iny
 lda (music),y
 sta $4007
@done:rts
notes:.byte 53,66,79,106,133
