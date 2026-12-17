-- AC-LUA-EX-0003 | Phase 1F. Cache ticks. Return ordered radian arc limits.
local function finite(x)
  return type(x)=='number' and math.abs(x)<math.huge
end

return function(cx,cy,r,start,span,count,majorEvery)
  assert(finite(cx) and finite(cy) and finite(r) and r>0)
  assert(finite(start) and finite(span) and span~=0 and math.abs(span)<=360)
  assert(finite(count) and count%1==0 and count>=1 and count<=4096)
  assert(finite(majorEvery) and majorEvery>=1 and majorEvery%1==0)
  local ticks={}
  local last=math.abs(span)==360 and count-1 or count
  for i=0,last do
    local a=math.rad(start+span*i/count)
    local x,y=r*math.cos(a),r*math.sin(a)
    local major=i%majorEvery==0
    local k=major and .86 or .94
    ticks[#ticks+1]={major=major,index=i,outer={cx+x,cy+y},inner={cx+k*x,cy+k*y}}
  end
  local function arc(from,to)
    if not finite(from) or not finite(to) then return nil end
    local function angle(f)
      return math.rad(start+span*math.max(0,math.min(1,f)))
    end
    local a,b=angle(from),angle(to)
    if a==b then return nil end
    return {lo=math.min(a,b),hi=math.max(a,b),segments=math.max(3,math.ceil(math.abs(b-a)*32))}
  end
  return {ticks=ticks,arc=arc}
end
