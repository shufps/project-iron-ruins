dofile(os.getenv('RUINS')..'/tests/common.lua')
run(80)
press('select')
press('start')
run(80)
check(r(mode)==1,'briefing')
snap('intro')
press('start')
press('start')
run(75)
run(3,{down=true})
check(r(duck)==1,'duck')
run(3,{A=true,down=true})
check(r(roll)==1,'roll')
run(3)
press('A')
check(r(roll)==0,'stand')
run(2,{B=true,up=true})
check(r(ammo)==4,'grenade')
run(70)
for i=1,3 do
 press('select')
 check(r(gun)==i,'select')
 run(3,{B=true})
 local seen=0
 for n=9,14 do if r(kind+n)==i+1 then seen=seen+1 end end
 check(seen==(i==1 and 3 or 1),'gun pattern')
 run(80)
end
for n=1,3 do
 if n>1 then press('start') end
 run(3)
 for i=1,235 do
  run(1,{right=true,B=true,A=i>=88 and i<=110})
  if r(mode)~=3 then break end
 end
 run(15)
 state('fall')
 check(r(lives)==3-n,'life debit')
end
check(r(mode)==5,'game over')
snap('over')
press('start')
press('start')
run(75)
check(r(mode)==3 and r(lives)==3 and r(hp)==8,'continue')
finish()
