-- AC-LUA-EX-0003 | Standalone Scriptable Display entry template.
-- No default key or disk writes. Set a verified, free ui.KeyIndex and unique prefix locally.
local keyboardKey=nil
local storagePrefix=nil
local prefs={layout='road',page='drive'}
if storagePrefix then
  local ok,store=pcall(ac.storage,prefs,storagePrefix)
  if ok and store then prefs=store
  else ac.log('Display preferences unavailable, using memory') end
end

local update=require('dashboard')({
  read=function() return {layout=prefs.layout,page=prefs.page} end,
  write=function(layout,page)
    prefs.layout,prefs.page=layout,page
    return true
  end
})
local paint=require('paint')
local texture=__dirname..'/digits.png'

local function readButton()
  if keyboardKey then return ac.isKeyDown(keyboardKey) end
end

local function powerOn()
  -- No verified ignition field. Replace only with a validated boolean signal.
  return true
end

function script.update(dt)
  local frame=update(dt,car,sim,readButton(),powerOn())
  local size=ac.currentDisplaySize()
  if size then paint(frame,size.x,size.y,texture) end
end
