-- AC-LUA-EX-0003 | Integration example. Create once per display.
-- env.read() -> {layout=...,page=...}, env.write(layout,page) -> true on acceptance.
-- env.ready(layout,page) is optional; first layout/page must work without images.
local layouts={'road','sport'}
local pages={'drive','fuel','trip'}
local rules={
  {id='failed',kind='flag'},
  {id='water',kind='high',trip=110,clear=105},
  {id='fuel',kind='low',trip=5,clear=6,dismissible=true,seconds=4}
}

return function(env)
  env=env or {}
  local owner,reset,session
  local sample,animation,route,input,alerts,commit,focus
  local function init()
    local saved
    saved,commit=require('preferences')(layouts,pages,env.read,env.write)
    route=require('pages')(layouts,pages,.32,saved)
    sample=require('telemetry')(10,2,.01)
    animation=require('sequence')(1.6,.6)
    input=require('button')('hold',.7)
    alerts=require('alerts')(rules)
    focus=nil
  end
  return function(dt,car,sim,level,power)
    if not car or not sim or not car.isActive or not car.isConnected then
      sample=nil
      return nil
    end
    if not sample or car.index~=owner or reset~=car.resetCounter or session~=sim.currentSessionIndex then
      owner,reset,session=car.index,car.resetCounter,sim.currentSessionIndex
      init()
    end
    local data=sample(car,sim,dt)
    local skip=sim.isReplayActive or (data.speed and data.speed>1)
    local seq=animation(dt,power,skip,sim.isPaused and not sim.isReplayActive)
    local frozen=sim.isPaused or sim.isReplayActive or seq.state~='live'
    local top,missing=alerts(data,nil,frozen and 0 or dt)
    local current=top or 'panel'
    local event=input(level,dt,not frozen and current==focus and current or nil)
    focus=current
    local command
    if top then
      if event=='short' then top=alerts(data,top) end
    elseif event=='short' then command='page'
    elseif event=='long' then command='layout' end
    local nav=route(dt,command,env.ready,frozen)
    local status
    if nav.changed then
      local ok
      ok,status=commit(nav.layout,nav.page,frozen)
    end
    return {data=data,animation=seq,nav=nav,alert=top,missing=missing,save=status}
  end
end
