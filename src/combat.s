; X = moving object, Y = other. wide/tall are inclusive radii.
near:
 lda px,x
 sec
 sbc px,y
 sta dx
 lda xh,x
 sbc xh,y
 beq :+
 cmp #255
 bne @far
 lda dx
 beq @far
 eor #255
 clc
 adc #1
 sta dx
: lda wide
 cmp dx
 bcc @far
 lda py,x
 sec
 sbc py,y
 sta dy
 lda yh,x
 sbc yh,y
 beq :+
 cmp #255
 bne @far
 lda dy
 beq @far
 eor #255
 clc
 adc #1
 sta dy
: lda tall
 cmp dy
 rts
@far:clc
 rts
copypos:
 lda px,x
 sta px,y
 lda xh,x
 sta xh,y
 lda py,x
 sta py,y
 lda yh,x
 sta yh,y
 rts
platforms:
 ldx #8
@each:
 lda kind,x
 cmp #6
 bne @next
 stx ride
 jsr patrol
 jsr onlift
 bcc @next
 lda grounded
 beq @next
 lda vx,x
 clc
 adc px
 sta px
 lda vx,x
 bmi :+
 bcc @next
 inc xh
 bcs @next
: bcs @next
 dec xh
@next:
 dex
 bne @each
 rts
onlift:
 ldy ride
 lda py
 clc
 adc #16
 cmp py,y
 bne @miss
 lda yh
 cmp yh,y
 bne @miss
 txa
 pha
 ldx #0
 lda #19
 sta wide
 sta tall
 jsr near
 pla
 tax
 bcc @miss
 lda #50
 sec
 rts
@miss:clc
 rts
patrol:
 lda dir,x
 bne @back
 lda #1
 sta vx,x
 jsr movex
 lda px,x
 sec
 sbc base,x
 cmp span,x
 bcc @done
 inc dir,x
 rts
@back:
 lda #255
 sta vx,x
 jsr movex
 lda px,x
 cmp base,x
 bne @done
 dec dir,x
@done:rts
shooting:
 lda cooldown
 beq :+
 dec cooldown
: lda pad
 and #BKEY
 jeq @done
 and edge
 beq @gun
 lda pad
 and #UP
 beq @gun
 lda ammo
 beq @gun
 jsr slot
 bcs @gun
 dec ammo
 lda #5
 sta kind,y
 lda #<-4
 sta vy,y
 lda #3
 jsr muzzle
 lda #18
 sta cooldown
 jmp @sound
@gun:
 lda cooldown
 jne @done
 ldx gun
 lda rate,x
 sta cooldown
 lda #0
 sta tmp
 lda pad
 and #UP
 beq :+
 lda #<-3
 sta tmp
: lda pad
 and #DOWN
 beq :+
 lda grounded
 bne :+
 lda #3
 sta tmp
: lda #1
 ldy gun
 cpy #1
 bne :+
 lda #3
: sta part
@burst:
 jsr slot
 bcs @done
 ldx gun
 txa
 clc
 adc #1
 sta kind,y
 lda velocities,x
 jsr muzzle
 ldx part
 lda spread-1,x
 clc
 adc tmp
 sta vy,y
 dec part
 bne @burst
@sound:
 lda #2
 jmp sfx
@done:rts
rate:.byte 8,17,14,12
velocities:.byte 6,5,7,5
spread:.byte 0,<-2,2
slot:
 ldy #9
: lda kind,y
 beq @free
 iny
 cpy #15
 bne :-
 sec
 rts
@free:clc
 rts
muzzle:
 ldx facing
 beq :+
 eor #255
 clc
 adc #1
: sta vx,y
 ldx #0
 jsr copypos
 tya
 tax
 lda roll
 ora duck
 bne :+
 lda #<-5
 jsr movey
: lda #68
 sta age,x
 rts
enemies:
 ldx #8
@loop:
 lda kind,x
 beq @next
 cmp #6
 beq @next
 inc age,x
 lda blink,x
 beq :+
 dec blink,x
: lda kind,x
 cmp #7
 beq @boss
 cmp #2
 beq @aim
 cmp #4
 beq @hound
 cmp #1
 beq @walk
 lda age,x
 and #31
 tay
 lda wave,y
 jsr movey
@walk:
 lda frame
 and #1
 bne @aim
 jsr patrol
 jmp @aim
@hound:
 jsr patrol
@aim:
 jsr screen
 bcc @next
 lda kind,x
 cmp #2
 beq @turret
 cmp #5
 bne @contact
@turret:
 lda age,x
 and #127
 cmp #24
 bne @contact
 lda #0
 jsr fire
 jmp @contact
@boss:
 jsr boss
@contact:
 lda #13
 sta wide
 sta tall
 ldy #0
 jsr near
 bcc @next
 jsr damage
@next:
 dex
 jne @loop
 rts
wave:.byte 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
.byte 255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255
fire:
 sta tmp
 ldy #15
: lda kind,y
 beq @free
 iny
 cpy #20
 bne :-
 rts
@free:
 jsr copypos
 lda #6
 sta kind,y
 lda #125
 sta age,y
 lda px
 sec
 sbc px,x
 lda xh
 sbc xh,x
 lda #<-2
 bcc :+
 lda #2
: sta vx,y
 lda py
 sec
 sbc py,x
 sta dy
 lda yh
 sbc yh,x
 bmi @above
 bne @below
 lda dy
 cmp #32
 bcc @level
@below:
 lda #1
 bne @save
@above:
 lda dy
 cmp #<-32
 bcs @level
 lda #255
 bne @save
@level:lda #0
@save:
 clc
 adc tmp
 sta vy,y
 rts
boss:
 lda maxhp
 lsr
 cmp bossHP
 bcc :+
 lda #1
 sta phase
: lda age,x
 and #63
 lsr
 tay
 lda wave,y
 jsr movey
 ; The reactor and hive also traverse the socket sideways.
 lda world
 cmp #3
 bcc @pattern
 lda age,x
 clc
 adc #8
 and #31
 tay
 lda wave,y
 jsr movex
@pattern:
 ldy world
 lda age,x
 and #63
 beq @volley
 cmp #32
 beq @counter
 cpy #4
 bne @done
 and #15
 bne @done
 lda phase
 beq @done
 lda #0
 jmp fire
@counter:
 lda phase
 bne @extra
 cpy #2
 bne @done
@extra:
 lda #0
 jsr fire
 ldy world
 cpy #3
 bne @done
 lda #255
 jmp fire
@volley:
 lda #0
 jsr fire
 lda world
 cmp #1
 beq @split
 cmp #3
 bcs @split
 lda phase
 beq @done
@split:
 lda #255
 jsr fire
 lda #1
 jsr fire
 lda world
 cmp #2
 bne @done
 lda #2
 jmp fire
@done:rts
bullets:
 ldx #19
@loop:
 lda kind,x
 jeq @next
 dec age,x
 jeq @kill
 cmp #5
 bne @go
 lda age,x
 and #3
 bne @go
 inc vy,x
@go:
 lda vx,x
 jsr movex
 jsr center
 bcc @y
 lda kind,x
 cmp #4
 bne @solid
 lda vx,x
 eor #255
 clc
 adc #1
 sta vx,x
 jsr movex
@y:
 lda vy,x
 jsr movey
 jsr center
 bcc @bounds
 lda kind,x
 cmp #4
 bne @solid
 lda vy,x
 eor #255
 clc
 adc #1
 sta vy,x
 jsr movey
 jmp @bounds
@solid:
 jsr center
 cmp #56
 bne :+
 lda #39
 bne @break
: cmp #51
 bne :+
 lda #0
@break:
 jsr replace
 jsr burst
: lda kind,x
 cmp #5
 jeq @blast
 jmp @kill
@bounds:
 jsr screen
 jcc @kill
 cpx #15
 bcc @player
 lda #8
 sta wide
 lda #12
 ldy roll
 bne :+
 ldy duck
 beq :++
: lda #6
: sta tall
 ldy #0
 jsr near
 jcc @next
 jsr damage
 jmp @kill
@player:
 lda #10
 ldy room
 cpy #6
 bne :+
 lda #14
: sta wide
 sta tall
 lda kind,x
 cmp #5
 bne @check
 lda age,x
 cmp #28
 bcc @blast
@check:
 ldy #8
@search:
 lda kind,y
 beq @skip
 cmp #6
 beq @skip
 jsr near
 bcc @skip
 lda kind,x
 cmp #5
 beq @blast
 jsr strike
 lda kind,x
 cmp #3
 bne @kill
@skip:
 dey
 bne @search
 beq @next
@blast:
 jsr burst
 lda #46
 sta wide
 sta tall
 ldy #8
: lda kind,y
 beq :+
 cmp #6
 beq :+
 jsr near
 bcc :+
 jsr strike
: dey
 bne :--
@kill:
 lda #0
 sta kind,x
@next:
 dex
 cpx #8
 jne @loop
 rts
strike:
 lda blink,y
 bne @done
 lda #5
 sta blink,y
 lda kind,x
 cmp #5
 beq @heavy
 cmp #3
 beq @medium
 lda #1
 bne @hit
@medium:lda #2
 bne @hit
@heavy:lda #6
@hit:
 sta tmp
 lda kind,y
 cmp #7
 beq @core
 lda life,y
 sec
 sbc tmp
 sta life,y
 beq @pop
 bcs @done
@pop:
 lda #0
 sta kind,y
 txa
 pha
 tya
 tax
 jsr burst
 txa
 tay
 pla
 tax
@done:rts
@core:
 lda bossHP
 sec
 sbc tmp
 sta bossHP
 beq @win
 bcs @ping
@win:
 lda #100
 sta exitTime
 lda #0
 sta bossHP
 sta kind,y
 ldy #19
: sta kind,y
 dey
 cpy #8
 bne :-
 ldy #1
@ping:
 lda #3
 jmp sfx
damage:
 lda inv
 bne @done
 lda #78
 sta inv
 dec hp
 lda #3
 jmp sfx
@done:rts
explodeboss:
 ; Tear away one plate every three frames in a staggered sequence.
 lda exitTime
 cmp #91
 bcs @done
 ldy #0
: cmp #3
 bcc :+
 sbc #3
 iny
 bne :-
: cmp #0
 bne @done
 lda rupture,y
 pha
 and #15
 sta tx
 asl
 asl
 asl
 asl
 ora #8
 sta px+1
 pla
 lsr
 lsr
 lsr
 lsr
 sta ty
 asl
 asl
 asl
 asl
 ora #8
 sta py+1
 jsr rowptr
 lda #0
 jsr replace
 ldx #1
 jsr burst
@done:rts
rupture:
.repeat 30, I
 .byte (6+((I*13) .mod 30)/6)*16+9+(I*13) .mod 6
.endrepeat
burst:
 inc particle
 lda particle
 and #3
 clc
 adc #20
 tay
 jsr copypos
 lda #8
 sta kind,y
 lda #16
 sta age,y
 lda #5
 jmp sfx
particles:
 ldx #23
: lda kind,x
 beq :+
 dec age,x
 bne :+
 lda #0
 sta kind,x
: dex
 cpx #20
 bcs :--
 rts
alarm:
 lda room
 cmp #6
 beq @light
 lda frame
 and #127
 cmp #56
 bcc @active
 lda world
 asl
 clc
 adc #48
 bne @switch
@active:
 lda world
 asl
 asl
 clc
 adc #10
@switch:
 sta secondbank
@light:
 lda frame
 and #127
 lsr
 lsr
 lsr
 lsr
 tay
 lda cycle,y
 sta color
 rts
cycle:.byte $30,$28,$30,$28,$06,$06,$06,$16
objects:
 lda frame
 and #7
 sta cursor
 lda #8
 sta part
@next:
 lda cursor
 and #7
 tax
 inx
 inc cursor
 lda kind,x
 beq @skip
 jsr screen
 bcc @skip
 lda sx
 cmp #8
 bcc @skip
 cmp #249
 bcs @skip
 lda oy
 cmp #8
 bcc @skip
 lda kind,x
 asl
 asl
 asl
 clc
 adc #48
 sta tile
 lda age,x
 lsr
 and #4
 ora tile
 sta tile
 lda #2
 ldy blink,x
 beq :+
 lda #1
: sta attr
 lda kind,x
 cmp #6
 bne @quad
 lda #1
 sta attr
 lda sx
 sec
 sbc #16
 sta sx
 lda oy
 sec
 sbc #8
 sta oy
 jsr pair
 lda sx
 clc
 adc #16
 sta sx
 lda oy
 sec
 sbc #8
 sta oy
 lda #96
 sta tile
 jsr pair
 jmp @skip
@quad:jsr quad
@skip:
 dec part
 jne @next
 ldx #9
@small:
 lda kind,x
 beq @inc
 jsr screen
 bcc @inc
 lda sx
 sec
 sbc #4
 sta sx
 lda oy
 sec
 sbc #4
 sta oy
 cpx #20
 bcs @fx
 lda #1
 cpx #15
 bcc :+
 lda #2
: sta attr
 lda kind,x
 clc
 adc #119
 sta tile
 jsr sprite
 jmp @inc
@fx:
 lda #3
 sta attr
 lda oam
 cmp #216
 bcs @spark
 lda sx
 clc
 adc #4
 sta sx
 lda oy
 clc
 adc #4
 sta oy
 lda #112
 sta tile
 lda age,x
 cmp #8
 bcs :+
 lda #116
 sta tile
: jsr quad
 jmp @inc
@spark:
 lda #126
 sta tile
 jsr sprite
@inc:
 inx
 cpx #24
 jne @small
 rts
