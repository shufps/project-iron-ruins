.macro at col,row
 lda #>($2000+(row)*32+col)
 sta $2006
 lda #<($2000+(row)*32+col)
 sta $2006
.endmacro
.macro say col,row,txt
.local msg,skip
 at col,row
 lda #<msg
 sta src
 lda #>msg
 sta src+1
 jsr write
 jmp skip
msg:.asciiz txt
skip:
.endmacro
write:
 ldy #0
: lda (src),y
 beq :+
 sec
 sbc #32
 sta $2007
 iny
 bne :-
: rts
menu:
 jsr blank
 lda #0
 sta choice
 sta frame
 sta $a000
 jsr chr
 ldy #80
 jsr palette
 at 0,0
 lda #0
 ldy #4
 ldx #0
: sta $2007
 inx
 bne :-
 dey
 bne :-
 lda mode
 beq title
 jsr framepanel
 lda mode
 cmp #STORY
 jeq intro
 cmp #CARD
 jeq card
 cmp #OVER
 jeq gameover
 cmp #ENDING
 jeq ending
 cmp #CREDITS
 jeq credits
 jmp paused
title:
 lda #0
 jsr song
 at 0,0
 ldx #0
: lda titlemap,x
 sta $2007
 inx
 bne :-
: lda titlemap+256,x
 sta $2007
 inx
 bne :-
: lda titlemap+512,x
 sta $2007
 inx
 bne :-
: lda titlemap+768,x
 sta $2007
 inx
 bne :-
 say 13,18,"DEPLOY"
 say 13,20,"BRIEFING"
 say 7,27,"2187  /  SECTOR 09"
 jmp enable
titlemap:.incbin "build/title.map"
framepanel:
 at 0,30
 ldx #0
: txa
 lsr
 lsr
 lsr
 tay
 lda shades,y
 sta $2007
 inx
 cpx #64
 bne :-
 say 4,2,"--- +   IR / 09    + ---"
 say 4,27,"--- +   / 2187 /   + ---"
 rts
shades:.byte $aa,$55,0,$aa,0,0,$55,$aa
orbitmap:.incbin "build/orbit.map"
vista:
 lda #60
 jsr chr
 at 0,16
 ldx #0
: lda orbitmap,x
 sta $2007
 inx
 bne :-
 at 0,31
 ldx #8
 lda #$aa
: sta $2007
 dex
 bne :-
 ldx #8
 lda #$55
: sta $2007
 dex
 bne :-
 rts
flight:
 lda #0
 sta oam
 lda frame
 lsr
 lsr
 sta tmp
 lda #184
 sec
 sbc tmp
 ldx mode
 cpx #ENDING
 beq :+
 lda tmp
 clc
 adc #121
: sta oy
 lda #136
 sta sx
 lda #0
 sta attr
 lda frame
 and #4
 ora #224
 sta tile
 jsr quad
 jmp hide
intro:
 jsr vista
 say 6,4,"DISTRESS CALL / 2187"
 say 4,8,"A DEAD WORLD IS SENDING"
 say 4,9,"A SIGNAL FROM BELOW."
 say 4,11,"THE MACHINES ARE AWAKE."
 say 4,12,"BREAK THE FIVE SEALS."
 say 4,13,"KILL THE REACTOR."
 say 10,25,"START / DROP"
 jmp enable
card:
 lda #100
 sta timer
 say 11,7,"IRON RUINS"
 jsr worldname
 lda room
 cmp #6
 beq cardboss
 say 11,17,"SECTOR "
 at 18,17
 lda world
 clc
 adc #17
 sta $2007
 lda #13
 sta $2007
 lda room
 cmp #3
 lda #17
 adc #0
 sta $2007
 jmp cardlife
cardboss:
 say 11,17,"GUARDIAN"
 ldx world
 lda bosslo,x
 sta src
 lda bosshi,x
 sta src+1
 at 10,19
 jsr write
cardlife:
 say 11,23,"SUITS  X"
 at 20,23
 lda lives
 clc
 adc #16
 sta $2007
 jmp enable
worldname:
 at 6,12
 ldx world
 lda namelo,x
 sta src
 lda namehi,x
 sta src+1
 jmp write
namelo:.lobytes jng,snk,ind,hiv,rea
namehi:.hibytes jng,snk,ind,hiv,rea
jng:.asciiz "  FORGOTTEN JUNGLE"
snk:.asciiz " THE SUNKEN TEMPLE"
ind:.asciiz "INDUSTRIAL NIGHTMARE"
hiv:.asciiz "    MACHINE HIVE"
rea:.asciiz "    REACTOR CORE"
bosslo:.lobytes b1,b2,b3,b4,b5
bosshi:.hibytes b1,b2,b3,b4,b5
b1:.asciiz " MOSS TITAN"
b2:.asciiz " TIDE IDOL"
b3:.asciiz "  FOUNDRY"
b4:.asciiz " BROOD EYE"
b5:.asciiz " ZERO HEART"
paused:
 say 13,6,"PAUSED"
 jsr worldname
 say 8,16,"SELECT    WEAPON"
 say 8,18,"DOWN + A    ROLL"
 say 8,20,"UP + B   GRENADE"
 say 9,25,"START / RESUME"
 jmp enable
gameover:
 lda #7
 jsr song
 say 10,7,"SIGNAL LOST"
 jsr worldname
 say 13,18,"CONTINUE"
 say 13,20,"TITLE"
 jmp enable
ending:
 lda #8
 jsr song
 jsr vista
 say 6,4,"CORE OFFLINE / 2187"
 say 4,7,"THE LAST TOWER FALLS."
 say 4,9,"YOUR SUIT BREAKS ORBIT"
 say 4,10,"AS THE SKY TURNS GOLD."
 say 4,13,"THE SIGNAL IS SILENT."
 say 11,25,"START / LOG"
 jmp enable
credits:
 say 11,5,"IRON RUINS"
 say 6,10,"CODE / ART / MUSIC"
 say 13,12,"CODEX"
 say 6,16,"EXPEDITION COMMAND"
 say 14,18,"YOU"
 say 8,23,"THANKS FOR PLAYING"
 say 12,25,"THE END"
 jmp enable
menus:
 lda mode
 cmp #PAUSE
 jeq @resume
 cmp #CARD
 jeq @count
 cmp #STORY
 jeq @story
 cmp #ENDING
 jeq @last
 cmp #CREDITS
 jeq @quit
 lda edge
 and #UP|DOWN|SEL
 beq :+
 lda choice
 eor #1
 sta choice
 lda #4
 jsr sfx
: lda #0
 sta oam
 lda choice
 asl
 asl
 asl
 asl
 clc
 adc #144
 sta oy
 lda #87
 sta sx
 lda #3
 sta attr
 lda #190
 sta tile
 jsr sprite
 lda mode
 bne @select
 lda frame
 lsr
 lsr
 lsr
 and #3
 tay
 lda glow,y
 sta color
 ldx #6
@dust:
 lda frame
 lsr
 clc
 adc dustx,x
 sta sx
 lda dusty,x
 sta oy
 lda frame
 eor dustx,x
 and #16
 beq :+
 lda #126
 sta tile
 jsr sprite
: dex
 bpl @dust
@select:
 jsr hide
 lda edge
 and #START|AKEY
 beq @done
 lda mode
 beq @new
 lda choice
 bne @title
 lda #3
 sta lives
 jmp retry
@new:
 lda #0
 sta world
 sta room
 sta gun
 lda #3
 sta lives
 lda choice
 beq @begin
 lda #STORY
 jmp @switch
@story:
 jsr flight
 lda edge
 and #START|AKEY
 beq @done
@begin:
 lda #5
 sta ammo
 lda #8
 sta hp
 jmp sector
@count:
 dec timer
 beq @load
 lda edge
 and #START|AKEY
 beq @done
@load:jmp loadroom
@last:
 jsr flight
 lda edge
 and #START|AKEY
 beq @done
 lda #CREDITS
 bne @switch
@quit:
 lda edge
 and #START|AKEY
 beq @done
@title:lda #TITLE
@switch:
 sta mode
 jmp menu
@resume:
 lda edge
 and #START
 beq @done
 lda oldframe
 sta frame
 jmp resume
@done:rts
glow:.byte $28,$38,$30,$38
dustx:.byte 5,45,91,122,160,169,242
dusty:.byte 28,116,22,123,17,112,37
pausegame:
 lda #PAUSE
 sta mode
 jmp menu
death:
 dec lives
 bne retry
 lda #OVER
 sta mode
 jmp menu
retry:
 lda #8
 sta hp
 lda #5
 sta ammo
 jmp sector
advance:
 inc room
 lda room
 cmp #7
 bcc @same
 inc world
 lda world
 cmp #5
 bne @next
 lda #ENDING
 sta mode
 jmp menu
@next:
 lda #0
 sta room
 jmp retry
@same:
 cmp #3
 beq @stage
 cmp #6
 beq @stage
 jmp loadroom
@stage:
 lda #8
 sta hp
 lda ammo
 cmp #5
 bcs sector
 lda #5
 sta ammo
sector:
 lda room
 cmp #6
 beq :+
 lda world
 clc
 adc #1
 bne :++
: lda #6
: jsr song
 lda #CARD
 sta mode
 jmp menu
