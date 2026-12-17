-- AC-LUA-EX-0002. Accept one snapshot, never advance time in paint.
local ink = rgbm(.94, .97, 1, 1)
local colors = {road = rgbm(.2, .81, .9, 1), track = rgbm(1, .49, .22, 1)}
local dark = rgbm(.02, .04, .07, 1)
return function(frame, width, height)
  assert(width > 0 and height > 0)
  local k = math.min(width / 640, height / 240)
  local function p(x,y)
    return vec2(width / 2 + (x - 320) * k, height / 2 + (y - 120) * k)
  end
  local function paint(style)
    local color = colors[style]
    local y = style == 'road' and 58 or 182
    ui.drawLine(p(55,y), p(585,y), ink, 2*k)
    if frame.fraction and frame.fraction > 0 then
      ui.drawLine(p(55,y), p(55+530*frame.fraction,y), color, 8*k)
    end
  end
  local function slice(style, left, right)
    if left >= right then return end
    ui.pushClipRect(vec2(left,0), vec2(right,height), true)
    local ok, err = pcall(paint, style)
    ui.popClipRect()
    if not ok then error(err) end
  end
  ui.drawRectFilled(vec2(0,0), vec2(width,height), dark)
  if frame.old then
    local cut = math.floor(width * frame.split + .5)
    slice(frame.style, 0, cut)
    slice(frame.old, cut, width)
  else paint(frame.style) end

  -- Shared content survives both halves of the wipe.
  local center = frame.page == 'park' and 'PARK'
    or frame.page == 'gear' and 'GEAR '..frame.gear
    or 'RPM '..(frame.rpm or '--')
  ui.dwriteDrawText((frame.speed or '--')..' km/h', 38*k, p(65,92), ink)
  ui.dwriteDrawText(center, 34*k, p(351,94), ink)
end
