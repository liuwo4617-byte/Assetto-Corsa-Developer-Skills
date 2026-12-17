-- AC-LUA-EX-0003 | CSP drawing boundary. Expects an exclusive local canvas.
local map={['-']=10,['!']=11}
for i=0,9 do map[tostring(i)]=i end
local atlas=require('atlas')(6,2,map)
-- One calibrated RPM scale for all display styles.
local start,span=140,260
local gauge={pin=require('needle')(186,160,104,start,span,0,8000,7,12),
  dial=require('scale')(186,160,116,start,span,40,5)}

local function value(n,fmt)
  return n and string.format(fmt,n) or '--'
end

return function(frame,w,h,texture)
  if not (w and h and w>0 and h>0 and w<math.huge and h<math.huge) then return end
  local k=math.min(w/800,h/320)
  local function p(x,y)
    return vec2((w-800*k)/2+x*k,(h-320*k)/2+y*k)
  end
  local function point(v) return p(v[1],v[2]) end
  ui.drawRectFilled(vec2(0,0),vec2(w,h),rgbm(.015,.027,.047,1))
  if not frame or frame.animation.state=='off' then return end
  local seq,data,nav=frame.animation,frame.data,frame.nav
  local function color(r,g,b) return rgbm(r,g,b,seq.alpha) end
  local bright,muted=color(.94,.97,1),color(.50,.63,.75)
  local mint,amber=color(.22,.91,.77),color(1,.55,.21)
  local function text(s,x,y,size,c)
    ui.dwriteDrawText(s,size*k,p(x,y),c)
  end
  local function arc(segment,c,width)
    if not segment then return end
    ui.pathClear()
    ui.pathArcTo(p(186,160),126*k,segment.lo,segment.hi,segment.segments)
    ui.pathStroke(c,false,width*k)
  end
  local function draw(name)
    local g=gauge
    local c=name=='road' and mint or amber
    local pin=g.pin(data.rpm)
    arc(g.dial.arc(0,1),color(.12,.20,.29),7)
    if seq.state=='boot' then
      arc(g.dial.arc(seq.tail,seq.head),c,8)
    elseif pin then arc(g.dial.arc(0,pin.fraction),c,7) end
    for _,tick in ipairs(g.dial.ticks) do
      ui.drawLine(point(tick.inner),point(tick.outer),tick.major and bright or muted,
        k*(tick.major and 3 or 1))
    end
    if pin and seq.state~='boot' then
      ui.drawTriangleFilled(point(pin.left),point(pin.right),point(pin.tip),c)
    end
    text(name:upper(),152,225,18,c)
  end
  local function slice(name,a,b)
    if a>=b then return end
    ui.pushClipRect(vec2(a,0),vec2(b,h),true)
    local ok,err=pcall(draw,name)
    ui.popClipRect()
    if not ok then error(err) end
  end
  if nav.old then
    local cut=math.floor(w*nav.split+.5)
    slice(nav.layout,0,cut)
    slice(nav.old,cut,w)
  else draw(nav.layout) end

  -- Shared content is drawn once, outside both clips.
  local ready=texture and ui.isImageReady(texture)
  local function digits(s,x,y,size,c)
    local run=ready and atlas.run(s,x,size*.76)
    if not run then text(s,x,y,size,c); return end
    for _,item in ipairs(run) do
      local uv=item.sprite
      ui.drawImage(texture,p(item.x,y),p(item.x+size*7/9,y+size),c,
        vec2(uv.u,uv.v),vec2(uv.u2,uv.v2))
    end
  end
  ui.drawLine(p(354,46),p(354,274),color(.16,.25,.35),1.5*k)
  text('RPM   /   '..value(data.rpm,'%.0f'),106,277,16,muted)
  text('SPEED',404,44,18,muted)
  local speed=data.speed and data.speed<999.5 and value(data.speed,'%.0f') or '--'
  digits(speed,394,72,94,bright)
  text('km/h',617,124,22,muted)
  local line
  if frame.alert then
    digits('!',396,214,44,amber)
    line=({fuel='LOW FUEL',water='COOLANT HOT',failed='ENGINE FAULT'})[frame.alert]
  elseif nav.page=='drive' then
    line='GEAR   '..(data.gear or '--')
  elseif nav.page=='fuel' then
    line='FUEL   '..value(data.fuel,'%.1f L')
  else
    line='TRIP   '..value(data.l100,'%.1f L/100 km')
  end
  text(line,frame.alert and 440 or 404,216,27,frame.alert and amber or bright)
end
