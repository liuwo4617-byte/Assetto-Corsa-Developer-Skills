-- AC-LUA-EX-0001. See example.md for sources, target SDKs and test scope.
-- Reference canvas 640 x 240, centered in a display with a local origin.
local bg = rgbm(0.025, 0.04, 0.055, 1)
local dim = rgbm(0.13, 0.19, 0.22, 1)
local ink = rgbm(0.94, 0.98, 1, 1)
local mint = rgbm(0.24, 0.96, 0.72, 1)
local muted = rgbm(0.58, 0.70, 0.76, 1)
local segments = 20
local font = 'aria'

local function valid(n)
  return type(n) == 'number' and n == n and math.abs(n) < math.huge
end

local function digits(n, maximum)
  if not valid(n) or n < 0 then return '--' end
  local rounded = math.floor(n + 0.5)
  if rounded > maximum then return '--' end
  if rounded == 0 then return '0' end
  return tostring(rounded)
end

local function gearLabel(n)
  if n == -1 then return 'R' end
  if n == 0 then return 'N' end
  if valid(n) and n >= 1 and n <= 99 and n == math.floor(n) then
    return tostring(n)
  end
  return '-'
end

function script.update(dt)
  local size = ac.currentDisplaySize()
  if not size or not valid(size.x) or not valid(size.y)
      or size.x <= 0 or size.y <= 0 then return end
  local scale = math.min(size.x / 640, size.y / 240)
  local left = (size.x - 640 * scale) / 2
  local top = (size.y - 240 * scale) / 2
  local function point(x, y)
    return vec2(left + x * scale, top + y * scale)
  end
  local function label(value, x, y, w, h, color)
    display.text({
      text = value, pos = point(x, y), letter = vec2(w * scale, h * scale),
      font = font, color = color, alignment = 0, width = 0, spacing = 0
    })
  end

  display.rect({pos = vec2(0, 0), size = size, color = bg})
  local speed = car and car.speedKmh
  local gear = car and car.gear
  local rpm = car and car.rpm
  local limit = car and car.rpmLimiter
  local rpmText = digits(rpm, 99999)
  if rpmText ~= '--' and valid(limit) and limit > 0 then
    local ratio = math.min(1, rpm / limit)
    display.horizontalBar({
      text = '', pos = point(32, 28), size = vec2(576 * scale, 22 * scale),
      total = segments, active = math.floor(ratio * segments),
      delta = 4 * scale, activeColor = mint, inactiveColor = dim
    })
  else
    label('RPM SCALE --', 32, 28, 11, 20, muted)
  end

  label('KM/H', 32, 78, 12, 22, muted)
  label('GEAR', 276, 78, 12, 22, muted)
  label('RPM', 426, 78, 12, 22, muted)
  label(digits(speed, 999), 32, 114, 58, 92, ink)
  label(gearLabel(gear), 276, 114, 52, 92, mint)
  label(rpmText, 426, 132, 35, 66, ink)
end
