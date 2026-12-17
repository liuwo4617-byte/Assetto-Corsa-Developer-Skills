-- AC-LUA-EX-0002. One closure per display. No CSP globals or storage.
local function finite(x)
  return type(x) == 'number' and x == x and math.abs(x) < math.huge
end

local function edge()
  local last
  return function(value, hold)
    if type(value) ~= 'boolean' then last = nil; return false end
    local changed = last ~= nil and value ~= last
    last = value
    return changed and (not hold or value)
  end
end

local function newPanel()
  local styleKey, pageKey = edge(), edge()
  local active, requested, previous, phase = 'road', 'road', nil, 1
  local page, parked, dismissed, dwell = 'gear', false, false, 0
  return function(dt, car, keys, ready, frozen)
    -- Inputs are levels. Sample even when frozen to discard stale presses.
    local toggle = styleKey(keys.style, keys.styleHold)
    local advance = pageKey(keys.page, keys.pageHold)
    local step = not frozen and finite(dt) and math.min(.1, math.max(0, dt)) or 0
    local speed = finite(car.speedKmh) and math.abs(car.speedKmh) or nil
    local gear = car.gear
    local rpm = finite(car.rpm) and car.rpm >= 0 and car.rpm or nil
    local limit = car.rpmLimiter
    if not frozen then
      if toggle then requested = requested == 'road' and 'track' or 'road' end
      phase = math.min(1, phase + step / .32)
      if phase >= 1 then previous = nil end
      if not previous and active ~= requested and ready[requested] then
        previous, active, phase = active, requested, 0
      end

      if keys.brake and gear == 0 and speed and speed < .5 then
        dwell = dwell + step
      else
        dwell, dismissed = 0, false
      end
      if advance then
        if dwell > 0 then dismissed = true end
        if not parked then page = page == 'gear' and 'rpm' or 'gear' end
      end
      parked = dwell >= 1.5 and not dismissed
    end
    local label = gear == -1 and 'R' or gear == 0 and 'N'
    if finite(gear) and gear > 0 and gear % 1 == 0 then label = tostring(gear) end
    return {
      style = active, old = previous, split = phase * phase * (3 - 2 * phase),
      page = parked and 'park' or page, gear = label or '--',
      speed = speed and math.floor(speed + .5) or nil,
      rpm = rpm and math.floor(rpm + .5) or nil,
      fraction = rpm and finite(limit) and limit > 0 and math.min(1, rpm / limit) or nil
    }
  end
end

return newPanel
