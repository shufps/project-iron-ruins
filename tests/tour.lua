dofile(os.getenv('RUINS')..'/tests/common.lua')
local w=memory.writebyte
run(80)
press('start')
for j=0,4 do
 for k=0,6 do
  w(mode,2)
  w(world,j)
  w(room,k)
  w(timer,1)
  w(hp,8)
  run(80)
  check(r(mode)==3 and r(world)==j and r(room)==k,'room load')
  state('sample')
  if k==0 or k==6 then snap((k==6 and 'boss' or 'world')..j) end
 end
end
finish()
