spawn:
 lda #0
 ldx #0
: sta $300,x
 sta $400,x
 inx
 bne :-
 ; reset movement, hazards and checkpoint-local flags
 sta speed
 sta fraction
 sta cooldown
 sta key
 sta unlocked
 sta grounded
 sta bossHP
 sta roll
 sta duck
 sta climb
 sta facing
 sta bridge
 sta exitTime
 sta coyote
 sta walk
 sta phase
 sta frame
 lda #60
 sta inv
 lda #32
 sta px
 lda #184
 sta py
 lda vert
 beq :+
 lda #200
 sta py
 inc yh
: lda room
 cmp #6
 bne @table
 lda world
 asl
 asl
 adc #24
 sta bossHP
 sta maxhp
 lda #7
 sta kind+1
 lda #192
 sta px+1
 lda #120
 sta py+1
 rts
@table:
 lda room
 asl
 asl
 asl
 asl
 asl
 asl
 sta src
 lda #$9c
 adc #0
 sta src+1
 ldy #0
 ldx #1
@next:
 lda (src),y
 beq @end
 sta kind,x
 iny
 lda (src),y
 sta px,x
 sta base,x
 iny
 lda (src),y
 sta xh,x
 iny
 lda (src),y
 sta py,x
 iny
 lda (src),y
 sta yh,x
 iny
 lda (src),y
 sta span,x
 iny
 lda #3
 sta life,x
 txa
 asl
 asl
 asl
 asl
 sta age,x
 inx
 cpx #9
 bne @next
@end:rts

; Offset a world coordinate by a signed byte. A=horizontal, Y=vertical.
probe:
 sta dx
 sty dy
 cmp #128
 lda #0
 sbc #0
 eor #255
 sta sign
 lda px,x
 clc
 adc dx
 sta tx
 lda xh,x
 adc sign
 cmp #2
 bcs @wall
 cmp #1
 bne :+
 ldy vert
 bne @wall
 ldy room
 cpy #6
 beq @wall
: lsr
 lda tx
 ror
 lsr
 lsr
 lsr
 sta tx
 lda dy
 cmp #128
 lda #0
 sbc #0
 eor #255
 sta sign
 lda py,x
 clc
 adc dy
 sta ty
 lda yh,x
 adc sign
 bmi @wall
 lsr
 lda ty
 ror
 lsr
 lsr
 lsr
 sta ty
 jsr rowptr
 ldy #0
 lda (ptr),y
 cmp #50
 bne @gate
 ; Grates catch descending boots. Projectiles and upward jumps pass through.
 cpx #0
 bne @pass
 ldy dy
 cpy #8
 bne @pass
 ldy py
 tya
 and #15
 cmp #8
 bne @pass
 lda #50
 sec
 rts
@pass:
 lda #50
 clc
 rts
@gate:
 cmp #35
 bne :+
 ldy key
 bne :+
@wall:lda #55
: cmp #48
 rts

.macro step lo,hi
.local pos
 cmp #128
 ldy #0
 bcc pos
 dey
pos:
 clc
 adc lo,x
 sta lo,x
 tya
 adc hi,x
 sta hi,x
.endmacro
movex:
 step px,xh
 rts
movey:
 step py,yh
 rts
center:
 lda #0
 tay
 jmp probe
canstand:
 lda #<-5
 ldy #<-14
 jsr probe
 bcs :+
 lda #5
 ldy #<-14
 jsr probe
: rts
update:
 lda edge
 and #START
 beq :+
 lda frame
 sta oldframe
 jmp pausegame
: lda exitTime
 beq @live
 dec exitTime
 jeq advance
 jsr explodeboss
 jsr particles
 jmp render
@live:
 lda inv
 beq :+
 dec inv
: lda edge
 and #SEL
 beq :+
 inc gun
 lda gun
 and #3
 sta gun
 lda #4
 jsr sfx
: lda #0
 sta wet
 sta ride
 jsr platforms
 ldx #0
 jsr center
 cmp #34
 bne :+
 inc wet
: jsr movement
 jsr interact
 lda mode
 cmp #PLAY
 bne @done
 lda hp
 beq @dead
 jsr shooting
 jsr enemies
 jsr bullets
 jsr particles
 jsr alarm
 lda hp
 beq @dead
 jsr camera
 jmp render
@dead:jmp death
@done:rts
movement:
 lda #0
 sta duck
 lda pad
 and #UP|DOWN
 beq @ground
 jsr center
 cmp #32
 beq @attach
 lda #0
 ldy #8
 jsr probe
 cmp #32
 bne @ground
@attach:
 lda #1
 sta climb
 lda #0
 sta roll
@ground:
 lda climb
 jeq @normal
 lda edge
 and #AKEY
 jne @jump
 lda px
 and #$f0
 ora #8
 sta px
 lda #0
 sta speed
 sta vy
 sta grounded
 lda pad
 and #UP
 beq @down
 lda #0
 ldy #7
 jsr probe
 cmp #32
 bne @release
 jsr canstand
 bcs @release
 lda #<-2
 jsr movey
 lda #0
 ldy #7
 jsr probe
 cmp #32
 beq @rest
 lda py
 clc
 adc #1
 and #$fe
 sta py
 jmp @release
@down:
 lda pad
 and #DOWN
 beq @still
 lda #0
 ldy #8
 jsr probe
 bcs @release
 cmp #32
 bne @release
 lda #2
 jmp movey
@still:
 lda pad
 and #3
 beq @rest
@release:
 lda #0
 sta climb
@rest:rts
@normal:
 lda roll
 beq @crouch
 lda edge
 and #AKEY
 beq @run
 jsr canstand
 bcs @run
 lda #0
 sta roll
 jmp @run
@crouch:
 lda grounded
 beq @air
 lda #6
 sta coyote
 lda pad
 and #DOWN
 beq @air
 lda edge
 and #AKEY
 beq @low
 inc roll
 bne @run
@low:
 inc duck
 bne @run
@air:
 lda coyote
 beq @run
 dec coyote
 lda edge
 and #AKEY
 beq @run
@jump:
 lda #0
 sta climb
 sta grounded
 sta coyote
 sta jumptime
 lda #<-6
 sta vy
 lda #1
 jsr sfx
@run:
 lda pad
 and #3
 beq @brake
 and #RIGHT
 beq @west
 lda #0
 sta facing
 lda speed
 cmp #32
 beq @travel
 clc
 adc #4
 sta speed
 jmp @travel
@west:
 lda #64
 sta facing
 lda speed
 cmp #<-32
 beq @travel
 sec
 sbc #4
 sta speed
 jmp @travel
@brake:
 lda speed
 beq @travel
 bmi :+
 sec
 sbc #4
 jmp :++
: clc
 adc #4
: sta speed
@travel:
 lda speed
 bpl :+
 eor #255
 clc
 adc #1
: ldy duck
 bne :+
 ldy wet
 beq :++
: lsr
: clc
 adc fraction
 sta fraction
 lsr
 lsr
 lsr
 lsr
 sta dist
 lda fraction
 and #15
 sta fraction
 lda speed
 bpl :+
 lda #255
 bne :++
: lda #1
: sta delta
 lda grounded
 beq @loop
 lda #0
 ldy #8
 jsr probe
 cmp #52
 bne @loop
 lda delta
 bmi :+
 inc dist
 bne @loop
: lda dist
 beq @loop
 dec dist
@loop:
 lda dist
 beq @gravity
 lda delta
 bmi :+
 lda #6
 bne :++
: lda #<-6
: sta tmp2
 ldy #7
 jsr probe
 bcs @wall
 ldy #<-6
 lda tmp2
 jsr probe
 bcs @wall
 lda roll
 bne :+
 lda tmp2
 ldy #<-14
 jsr probe
 bcs @wall
: lda delta
 jsr movex
 inc walk
 dec dist
 jmp @loop
@wall:
 lda #0
 sta speed
@gravity:
 lda vy
 bpl @fall
 lda pad
 and #AKEY
 bne @fall
 lda vy
 cmp #<-2
 bcs @fall
 lda #<-2
 sta vy
@fall:
 inc jumptime
 lda jumptime
 cmp #3
 bcc :+
 lda #0
 sta jumptime
 lda vy
 cmp #6
 beq :+
 inc vy
: lda wet
 beq :+
 lda vy
 bmi :+
 cmp #3
 bcc :+
 lda #2
 sta vy
: lda #0
 sta grounded
 lda vy
 bmi @rise
 bne :+
 lda #1
: sta dist
@descend:
 lda py
 and #15
 cmp #8
 bne :+
 lda #0
 ldy #8
 jsr probe
 cmp #32
 beq @land
: lda #<-5
 ldy #8
 jsr probe
 bcs @land
 lda #5
 ldy #8
 jsr probe
 bcs @land
 lda ride
 beq :+
 jsr onlift
 bcs @land
: lda #1
 jsr movey
 dec dist
 bne @descend
 rts
@land:
 cmp #53
 bne :+
 ldy bridge
 bne :+
 lda #26
 sta bridge
 lda tx
 sta bridgeX
 lda ty
 sta bridgeY
: inc grounded
@stop:
 lda #0
 sta vy
 sta jumptime
 rts
@rise:
 lda vy
 eor #255
 clc
 adc #1
 sta dist
@up:
 jsr canstand
 bcs @stop
 lda #255
 jsr movey
 dec dist
 bne @up
 rts
interact:
 lda bridge
 beq :+
 dec bridge
 bne :+
 lda bridgeX
 sta tx
 lda bridgeY
 sta ty
 jsr rowptr
 lda #0
 jsr replace
: lda vert
 bne @shaft
 lda yh
 bne @kill
 lda py
 cmp #236
 bcs @kill
 bcc @tile
@shaft:
 lda yh
 beq @tile
 lda py
 cmp #220
 bcc @tile
@kill:
 lda #0
 sta hp
 rts
@tile:
 lda key
 beq @test
 lda unlocked
 bne @test
 lda dirty
 bne @test
 ; Gate position stored in the spare tail of the encounter record.
 lda room
 asl
 asl
 asl
 asl
 asl
 asl
 sta src
 lda #$9c
 adc #0
 sta src+1
 ldy #48
 lda (src),y
 sta tx
 iny
 lda (src),y
 sta ty
 jsr rowptr
 lda #42
 jsr replace
 inc unlocked
@test:
 jsr center
 cmp #35
 beq @exit
 cmp #42
 beq @exit
 cmp #33
 beq @hurt
 cmp #40
 beq @timed
 cmp #41
 beq @timed
 cmp #36
 bcc @done
 cmp #40
 bcs @done
 ldy dirty
 bne @done
 cmp #36
 bne :+
 inc key
 lda #44
 bne @apply
: cmp #37
 bne :+
 lda #8
 sta hp
 bne @pickup
: cmp #38
 bne :+
 lda #9
 sta ammo
 bne @pickup
: lda lives
 cmp #9
 bcs @pickup
 inc lives
@pickup:
 lda #0
@apply:
 jsr replace
 lda #4
 jmp sfx
@timed:
 lda frame
 and #127
 cmp #56
 bcs @done
@hurt:jmp damage
@exit:
 lda #1
 sta exitTime
@done:rts
