dofile(os.getenv('RUINS')..'/tests/common.lua')
local function X() return r(px)+256*r(xh) end
local function Y() return r(py)+256*r(yh) end
local sector
local failed
local function active() return r(mode)==3 and r(room)==sector and not failed end
local function step(keys)
 if not active() then return end
 run(1,keys)
end
local function go(dest,jump,limit)
 step({B=true})
 local right=X()<dest
 for i=1,limit or 240 do
  if not active() then return end
  local delta=dest-X()
  if right and delta<=7 or not right and delta>=-7 then break end
  step({right=right,left=not right,A=jump and i<=19,B=true})
 end
 for i=1,50 do
  if not active() then return end
  step({B=true,A=jump and i<=18})
  if r(speed)==0 and r(grounded)==1 and (not jump or i>1) then break end
 end
end
local function shaft()
 for y=28,3,-1 do
  for x=0,15 do
   local tile=r(0x6000+y*32+x)
   if tile==32 and r(0x6000+(y-1)*32+x)~=32 then
    go(16*x+8)
    for i=1,72 do
     step({up=true})
     if Y()<=16*y-8 then break end
    end
    step({})
    if math.abs(Y()-(16*y-8))>2 then state("ladder "..x.." "..y) failed=true return end
    if y==14 and sector==1 and r(world)==0 then snap('shaft') end
    for xx=0,15 do
     local t=r(0x6000+(y-1)*32+xx)
     if t==36 then go(xx*16+8) end
    end
   end
  end
 end
 for y=2,5 do
  for x=0,15 do
   local t=r(0x6000+y*32+x)
   if t==42 then go(16*x+8) end
  end
 end
end
local function bossfight()
 while r(gun)~=2 do step({select=true}) step({}) end
 for i=1,1300 do
  if not active() then break end
  step({B=true,A=(i%39)<22})
  if i==96 then snap('battle'..r(world)) end
  if r(exitTime)==43 and r(world)==4 then snap('meltdown') end
 end
end
local paths={
 {{13,-17,21,-24.5,30},{3.5,-5.7,6.6,-9,10.6,-13,15.4,-18,21,-24,30},{4,-6,9,-12,14,18.9,"L",-27,30},{5,-10,11,-14,-17,21.8,-25.5,"R",30}},
 {{11.8,-16,20,-23,30},{8.9,"L",-16.6,17,"R",26, "R",-29,30},{8,10.8,-14,18.9,-22,"R",30},{8,-11,13,-16,22,-26,30}},
 {{10,-14,14.4,-16,19,-23,30},{6,-9,-12,14,-17,20,23,-26,-28,30},{8,"L",-16,20,-24,30},{3.5,-5.5,6.8,-10,16,-20,30}},
 {{4,-6,7,-10,11,-15,17,"R",20,22,"R",-25,30},{5,-9,-11,12,-15,16,-20,23,-27,30},{11,14,-17,30},{5.9,"L",-14,15,-17,17,-20,21,-25,30}},
 {{3.5,-5,7,-11,19,-23,30},{5,-8,9,-12,15,-18,23,"R",21,24,"R",-27,30},{6,-10,15,"R",10,19,"R","L",-26,30},{3.5,-6,7,-9,10,-13,14,-17,20,-23,30}}
}
local function hall(j,k)
 local path=paths[j+1][({[0]=1,[2]=2,[3]=3,[5]=4})[k]]
 for _,target in ipairs(path) do
  if not active() then break end
  if target=="R" then
   step({}) step({down=true,A=true}) step({})
  elseif target=="L" then
   local idx=1
   while idx<=8 and r(kind+idx)~=6 do idx=idx+1 end
   local function lift() return r(px+idx)+256*r(xh+idx) end
   for i=1,170 do
    if not active() or lift()-X()<=25 and r(dir+idx)==0 then break end
    step({B=true})
   end
   for i=1,60 do step({B=true,A=i<22,right=i<32}) end
  else
  go(math.floor(math.abs(target)*16+8),target<0,180)
  end
  state(' x'..target..' key'..r(key))
 end
end
run(60)
press('start')
for j=0,4 do
 for k=0,6 do
  sector=k
  failed=false
  if r(mode)==2 then press('start') end
  if r(world)~=j or r(room)~=k or not active() then
   check(false,'unexpected room')
  end
  while r(gun)~=0 do step({select=true}) step({}) end
  while active() and r(frame)<16 do step({}) end
  if k==1 or k==4 then shaft()
  elseif k==6 then bossfight() else hall(j,k) end
  run(10)
  state('after '..j..'/'..k)
 end
end
check(r(mode)==6,'ending')
snap('escape')
press('start')
check(r(mode)==7,'credits')
snap('credits')
press('start')
check(r(mode)==0,'return to title')
finish()
