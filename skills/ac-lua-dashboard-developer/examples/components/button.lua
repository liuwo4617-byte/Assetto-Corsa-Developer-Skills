-- AC-LUA-EX-0003 | Phase 1H. One owner per press. Nil focus cancels.
return function(mode,threshold)
  assert(mode=='hold' or mode=='toggle')
  assert(mode=='toggle' or (threshold>0 and threshold<math.huge))
  local last,owner,age
  return function(level,dt,focus)
    if type(level)~='boolean' then last,owner=nil,nil; return end
    local previous=last
    last=level
    if not focus or previous==nil then owner=nil; return end
    if mode=='toggle' then
      if level~=previous then return 'short' end
      return
    end
    if level and not previous then owner,age=focus,0 end
    if owner~=focus then owner=nil; return end
    if not level then
      owner=nil
      return 'short'
    end
    if previous and type(dt)=='number' and dt>0 and dt<math.huge then
      age=age+math.min(.1,dt)
    end
    if age>=threshold then owner=nil; return 'long' end
  end
end
