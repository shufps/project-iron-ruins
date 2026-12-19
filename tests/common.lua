root=os.getenv('RUINS')..'/'
dofile(root..'build/symbols.lua')
emu.speedmode("maximum")
log=io.open(root..'build/states','w')
r=memory.readbyte
local counted,stalls,cycles=0,0,0
function check(value,msg)
 if not value then
  state('FAIL '..msg)
  log:close()
  emu.exit()
  error(msg)
 end
end
function run(n,t)
 for i=1,n do
  local before,oldmode,oldroom=r(frame),r(mode),r(room)
  local blanking=r(loading)
  joypad.set(1,t or {})
  emu.frameadvance()
  cycles=cycles+1
  if oldmode==3 and r(mode)==3 and r(room)==oldroom and blanking==0 and r(loading)==0 and before>1 and r(exitTime)==0 then
   counted=counted+1
   if r(frame)==before then stalls=stalls+1 end
  end
 end
end
function snap(name)
 local f=io.open(root..'build/'..name..'.gd','wb')
 f:write(gui.gdscreenshot())
 f:close()
end
function state(s)
 log:write(s," ")
 for _,a in ipairs({mode,world,room,frame,px,xh,py,yh,hp,grounded,vy,roll,exitTime,lives,bossHP}) do log:write(r(a)," ") end
 log:write("\n")
 log:flush()
end
function press(button)
 run(2,{[button]=true})
 run(10)
end
function finish()
 log:write("PASS frames=",cycles," gameplay=",counted," repeated=",stalls,"\n")
 log:close()
 emu.exit()
end
