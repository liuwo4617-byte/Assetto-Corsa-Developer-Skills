-- AC-LUA-EX-0002. Construct once per display. Caller owns input bindings.
local create = require('panel')
local paint = require('view')
local ready = {road=true, track=true}  -- no external assets in this example

local function positive(x)
  return type(x) == 'number' and x > 0 and x < math.huge
end

return function(readKeys)
  local update, owner
  return function(dt, vehicle, session, size)
    if not vehicle or not vehicle.isActive or not vehicle.isConnected
        or vehicle.index == nil then
      update, owner = nil, nil
      return
    end
    if not update or owner ~= vehicle.index then
      update, owner = create(), vehicle.index
    end
    local input = readKeys(owner) or {}
    local keys = {
      style=input.style, page=input.page,
      styleHold=input.styleHold, pageHold=input.pageHold,
      brake=positive(vehicle.handbrake) and vehicle.handbrake > .1
    }
    local frozen = not session or session.isPaused or session.isReplayActive
    local frame = update(dt, vehicle, keys, ready, frozen)
    if size and positive(size.x) and positive(size.y) then
      paint(frame, size.x, size.y)
    end
    return frame
  end
end
