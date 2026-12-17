-- Synthetic edge cases, then a local-coordinate drawing spy.
local create = dofile('panel.lua')
local ready = {road=true, track=false}
local keys = {style=true, page=false, styleHold=true, pageHold=false}
local car = {gear=-1, speedKmh=-5.6, rpm=6900, rpmLimiter=7200}
local step = create()
local function tick(dt, frozen) return step(dt or .08, car, keys, ready, frozen) end
local f = tick()
assert(f.style == 'road' and f.speed == 6 and f.gear == 'R')
keys.style = false
assert(tick().style == 'road')
keys.style = true
assert(tick().style == 'road') -- pending while assets are unavailable
ready.track = true
assert(tick().split == 0)
keys.page = true
f = tick()
assert(f.old == 'road' and f.style == 'track' and f.page == 'rpm')
assert(f.split == .15625 and tick(.1,true).split == f.split)
keys.page = false
assert(tick().page == 'gear') -- toggle switch fires on both changes
keys.style = false
tick()
assert(not tick().old)
keys.style = true
tick(.1,true)
assert(tick().style == 'track') -- paused edge discarded
keys.brake = true
car.speedKmh, car.gear = 0, 0
for i=1,16 do f=tick(.1) end
assert(f.page == 'park')
keys.page = true
assert(tick().page == 'gear') -- dismiss, do not skip
for i=1,20 do assert(tick(.1).page == 'gear') end
car.rpmLimiter = 0
assert(not tick().fraction)
local missing = create()(.1, {speedKmh=0/0}, {}, ready)
assert(not missing.speed and missing.gear == '--' and not missing.rpm)
assert(create()(.1, {rpm=99,rpmLimiter=10}, {}, ready).fraction == 1)

local clips, depth, labels, fail = {}, 0, 0, false
function rgbm(...) return {...} end
function vec2(x,y)
  assert(x>=0 and x<=1812 and y>=0 and y<=676)
  return {x=x,y=y}
end
ui = {
  drawRectFilled=function() end,
  drawLine=function() assert(not fail, 'injected failure') end,
  pushClipRect=function(a,b) depth=depth+1; clips[#clips+1]={a.x,b.x} end,
  popClipRect=function() depth=depth-1 end,
  dwriteDrawText=function() assert(depth==0); labels=labels+1 end
}
local view = dofile('view.lua')
local wipe = {style='track',old='road',split=.5,page='gear',gear='N',fraction=.5}
view(wipe,1812,676)
assert(#clips==2 and clips[1][1]==0 and clips[1][2]==906)
assert(clips[2][1]==906 and clips[2][2]==1812 and labels==2)
fail=true
assert(not pcall(view,wipe,1812,676) and depth==0)
print('PASS: input, readiness, parking, telemetry, wipe, clip cleanup')

fail = false
local bind = require('adapter')
local samples, levels = 0, {style=false, styleHold=true}
local vehicle = {index=0, isActive=true, isConnected=true, gear=0, speedKmh=0}
local function read(index)
  assert(index == vehicle.index)
  samples = samples + 1
  return levels
end
local a, b = bind(read), bind(read)
local size = {x=640, y=240}
local session = {}
local function draw() return a(.08, vehicle, session, size) end
assert(draw().style == 'road')
levels.style = true
assert(draw().style == 'track')
assert(b(.08, vehicle, session, size).style == 'road')
assert(samples == 3 and labels == 8 and levels.brake == nil)
session.isReplayActive = true
vehicle.speedKmh = 42
local replay = draw()
assert(replay.split == 0 and replay.speed == 42)
session.isReplayActive = false
local before = labels
size.x = math.huge
assert(draw().split == .15625 and labels == before)
size.x = 640
vehicle.index = 1
assert(draw().style == 'road')
levels.style = false
draw()
levels.style = true
assert(draw().style == 'track')
vehicle.isConnected = false
before = samples
assert(not draw() and samples == before)
vehicle.isConnected = true
assert(draw().style == 'road')
levels = nil
vehicle.speedKmh, vehicle.handbrake = 0, 1
for i=1,19 do f=draw() end
assert(f.page == 'park')
vehicle.handbrake = nil
assert(draw().page == 'gear')
print('PASS: adapter isolation, replay, canvas, owner, reconnect, missing inputs')
