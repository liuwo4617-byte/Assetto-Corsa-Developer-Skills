-- AC-LUA-EX-0004. Opt-in diagnostic helpers. No global hooks or logging.
local function valid(v)
  return type(v)=='number' and v>=0 and v<math.huge
end

-- Pass nil as group to discard a partial window on pause or session changes.
local function window(intervals)
  assert(valid(intervals) and intervals>0 and intervals%1==0)
  local key,lastTime,lastFrame,count,elapsed,frames,peak,gaps
  local function begin(group,ms,frame)
    key,lastTime,lastFrame=group,ms,frame
    count,elapsed,frames,peak,gaps=0,0,0,0,0
  end
  return function(group,ms,frame)
    if type(group)~='string' or group=='' or not valid(ms) or not valid(frame)
        or frame%1~=0 then
      begin(nil,nil,nil)
      return nil,'reset'
    end
    if key~=group or lastTime>=ms or lastFrame>=frame then
      begin(group,ms,frame)
      return nil,'baseline'
    end
    local dt,step=ms-lastTime,frame-lastFrame
    lastTime,lastFrame=ms,frame
    count,elapsed,frames=count+1,elapsed+dt,frames+step
    peak=math.max(peak,dt)
    if step>1 then gaps=gaps+1 end
    if count==intervals then
      local report={group=key,intervals=count,elapsedMs=elapsed,frameSpan=frames,
        hz=1000*count/elapsed,meanMs=elapsed/count,maxMs=peak,gapIntervals=gaps}
      begin(group,ms,frame)
      return report,'complete'
    end
    return nil,'collecting'
  end
end

-- One result only. Callback failures must still end the measurement.
local function measured(api,label,fn,...)
  assert(type(label)=='string' and label~='' and type(fn)=='function')
  local start,finish=api.perfBegin,api.perfEnd
  if type(start)~='function' or type(finish)~='function' then
    local value=fn(...)
    return value
  end
  start(label)
  local ok,value=pcall(fn,...)
  finish(label)
  if not ok then error(value,0) end
  return value
end

return {window=window,measured=measured}
