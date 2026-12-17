-- AC-LUA-EX-0003 | Phase 1F. Degrees, clockwise with Y down. See example.md.
local function finite(x)
  return type(x)=='number' and math.abs(x)<math.huge
end

return function(cx,cy,r,start,span,low,high,width,tail)
  assert(finite(cx) and finite(cy) and finite(r) and r>0)
  assert(finite(start) and finite(span) and span~=0)
  assert(finite(low) and finite(high) and high>low)
  assert(finite(width) and width>0 and finite(tail) and tail>=0)
  return function(value)
    if not finite(value) then return nil end
    local f=math.max(0,math.min(1,(value-low)/(high-low)))
    local deg=start+span*f
    local a=math.rad(deg)
    local x,y=math.cos(a),math.sin(a)
    local bx,by=cx-tail*x,cy-tail*y
    return {fraction=f,degrees=deg,tip={cx+r*x,cy+r*y},
      left={bx-y*width/2,by+x*width/2},right={bx+y*width/2,by-x*width/2}}
  end
end
