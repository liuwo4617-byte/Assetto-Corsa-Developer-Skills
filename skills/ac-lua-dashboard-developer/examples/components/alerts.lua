-- AC-LUA-EX-0003 | Phases 1G/1H. Priority follows rule order.
-- A dismissed rule rearms after a valid clear. Missing data cannot clear it.
local function finite(x)
  return type(x)=='number' and math.abs(x)<math.huge
end

return function(rules)
  local active,muted,seen,age={},{},{},{}
  for _,r in ipairs(rules) do
    assert(type(r.id)=='string' and not seen[r.id])
    seen[r.id]=true
    if r.seconds then assert(finite(r.seconds) and r.seconds>0) end
    if r.kind=='high' or r.kind=='low' then
      assert(finite(r.trip) and finite(r.clear))
      assert(r.kind=='high' and r.trip>r.clear or r.kind=='low' and r.trip<r.clear)
    else assert(r.kind=='flag') end
  end
  local visible
  return function(values,dismissId,dt)
    -- Charge time only to the previous foreground layer. Preempted messages wait.
    if visible and finite(dt) and dt>0 then age[visible]=age[visible]+dt end
    local top,missing=nil,{}
    for _,r in ipairs(rules) do
      local id=r.id
      local v=values[id]
      local valid
      if r.kind=='flag' then
        valid=type(v)=='boolean'
        if valid then active[id]=v end
      else
        valid=finite(v)
        if valid then
          local threshold=active[id] and r.clear or r.trip
          active[id]=(r.kind=='high' and v>=threshold) or (r.kind=='low' and v<=threshold)
        end
      end
      if not valid then missing[id]=true
      elseif not active[id] then muted[id],age[id]=nil,nil
      elseif not top and not muted[id] then
        age[id]=age[id] or 0
        if r.seconds and age[id]>=r.seconds then muted[id]=true end
        if r.dismissible and dismissId==id then muted[id]=true
        elseif not muted[id] then top=id end
      end
    end
    visible=top
    return top,missing
  end
end
