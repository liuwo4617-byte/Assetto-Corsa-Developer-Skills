-- AC-LUA-EX-0003 | Phase 1H. Stable string IDs. Commit only a ready pair.
local function order(ids)
  assert(#ids>0)
  local nextId={}
  for i,id in ipairs(ids) do
    assert(type(id)=='string' and not nextId[id],'duplicate or invalid ID')
    nextId[id]=ids[i%#ids+1]
  end
  return nextId
end

return function(layouts,pages,duration,initial)
  assert(duration>0 and duration<math.huge)
  local cycle,advance=order(layouts),order(pages)
  initial=initial or {}
  local layout,page=layouts[1],pages[1]
  local target=cycle[initial.layout] and initial.layout or layout
  local requested=advance[initial.page] and initial.page or page
  local old,age=nil,duration
  return function(dt,event,ready,frozen)
    local changed=false
    if not frozen then
      if event=='layout' then target=cycle[target] end
      if event=='page' then requested=advance[requested] end
      if type(dt)=='number' and dt>0 and dt<math.huge then
        age=math.min(duration,age+math.min(.1,dt))
      end
      if age>=duration then old=nil end
      if not old and (target~=layout or requested~=page)
          and (not ready or ready(target,requested)) then
        if layout~=target then old,age=layout,0 end
        layout,page,changed=target,requested,true
      end
    end
    local u=age/duration
    return {layout=layout,page=page,old=old,split=u*u*(3-2*u),
      target=target,requested=requested,changed=changed}
  end
end
