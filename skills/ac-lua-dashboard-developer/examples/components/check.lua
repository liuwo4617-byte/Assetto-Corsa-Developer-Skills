-- Offline only. CSP spies accept local coordinates; they do not emulate GPU output.
local r=require('recipes')
assert(r.needle().degrees==330)
local marks,arc=r.scale()
assert(#marks==41 and arc.lo<arc.hi)
assert(r.atlas()[4].sprite.index==11)
assert(r.sequence().alpha==.5)
assert(r.pages().requested=='range')
assert(r.button()=='short')
assert(r.alerts()=='temp')
assert(math.abs(r.telemetry().l100-10)<1e-6)
local first,restored=r.preferences()
assert(first.layout=='road' and restored.layout=='sport')

local depth,images,texts,fail,loaded=0,0,0,false,true
local width,height=800,320
function vec2(x,y)
  assert(x>=0 and x<=width and y>=0 and y<=height)
  return {x=x,y=y}
end
function rgbm(r,g,b,a)
  assert(a>=0 and a<=1)
  return {r,g,b,a}
end
ui={
  drawRectFilled=function() end,
  drawLine=function() end,
  drawTriangleFilled=function() assert(not fail,'needle probe') end,
  pathClear=function() end,
  pathArcTo=function(_,radius,a,b,n) assert(radius>0 and a<b and n>=3) end,
  pathStroke=function(_,closed,t) assert(not closed and t>0) end,
  pushClipRect=function() depth=depth+1 end,
  popClipRect=function() depth=depth-1 end,
  dwriteDrawText=function() texts=texts+1 end,
  isImageReady=function() return loaded end,
  drawImage=function(_,a,b,_,u,v)
    assert(depth==0 and a.x<b.x and a.y<b.y)
    assert(u.x<v.x and u.y<v.y and v.x<=1 and v.y<=1)
    images=images+1
  end
}

local create=require('dashboard')
local draw=require('paint')
local writes={}
local env={
  read=function() return {layout='road',page='drive'} end,
  write=function(l,p) writes[#writes+1]=l..'/'..p; return true end
}
local update=create(env)
local car={index=1,isActive=true,isConnected=true,physicsAvailable=true,gear=3,
  speedKmh=128,rpm=5200,fuel=20,waterTemperature=85,engineLifeLeft=1000}
local sim={}
local function step(down)
  return update(.1,car,sim,down,true)
end
local f=step(false)
assert(f.animation.state=='live' and f.nav.page=='drive')
draw(f,width,height,'digits.png')
assert(images==3 and depth==0)
loaded=false
local before=texts
draw(f,width,height,'digits.png')
assert(images==3 and texts>before)
loaded=true

step(true)
assert(step(false).nav.page=='fuel' and writes[1]=='road/fuel')
for i=1,9 do f=step(true) end
assert(f.nav.layout=='sport' and f.nav.old=='road' and #writes==2)
f=step(false)
assert(f.nav.page=='fuel' and f.nav.split>0 and f.nav.split<1)
fail=true
local ok,err=pcall(draw,f,width,height,'digits.png')
assert(not ok and err:find('needle probe') and depth==0)
fail=false
width,height=1812,676
draw(f,width,height,'digits.png')
assert(depth==0 and images==6)
car.fuel=3
assert(step(false).alert=='fuel')
step(true)
f=step(false)
assert(not f.alert and f.nav.page=='fuel')
car.waterTemperature=120
assert(step(false).alert=='water')
car.engineLifeLeft=0
f=step(false)
assert(f.alert=='failed')
draw(f,width,height,'digits.png')
assert(images==10)
sim.isReplayActive=true
step(true)
step(false)
assert(#writes==2)
car.isConnected=false
assert(not step(false))
draw(nil,width,height)
print('PASS: 9 independent recipes, composition, UV, fallback, input, warnings, clip recovery')
