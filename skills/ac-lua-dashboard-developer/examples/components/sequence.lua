-- AC-LUA-EX-0003 | Phase 1H. The caller supplies a confirmed power signal.
local function smooth(t)
  t=math.max(0,math.min(1,t))
  return t*t*(3-2*t)
end

return function(bootSeconds,stopSeconds)
  assert(bootSeconds>0 and bootSeconds<math.huge and stopSeconds>0 and stopSeconds<math.huge)
  local state,age,level,base='off',0,0,0
  return function(dt,power,skip,frozen)
    assert(type(power)=='boolean','provide a confirmed power state')
    local step=type(dt)=='number' and dt>0 and dt<math.huge and math.min(dt,.1) or 0
    if not frozen then
      if skip then
        state,level,age=power and 'live' or 'off',power and 1 or 0,0
      elseif power and (state=='off' or state=='stop') then
        state,age,base='boot',0,level
      elseif not power and (state=='live' or state=='boot') then
        state,age,base='stop',0,level
      end
      if state=='boot' or state=='stop' then
        age=age+step
        local opening=state=='boot'
        local u=math.min(1,age/(opening and bootSeconds or stopSeconds))
        level=base+((opening and 1 or 0)-base)*smooth(u)
        if u>=1 then state=opening and 'live' or 'off' end
      end
    end
    local t=state=='boot' and age/bootSeconds or 0
    return {state=state,alpha=level,head=smooth(t/.8),tail=smooth((t-.2)/.8)}
  end
end
