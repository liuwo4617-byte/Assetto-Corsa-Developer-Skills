-- Run only in a standalone Lua process from this directory.
assert(script == nil and ac == nil, 'Do not run inside CSP')
local output, size
script = {}
ac = { currentDisplaySize = function() return size end }
function vec2(x, y) return {x = x, y = y} end
function rgbm(r, g, b, m) return {r, g, b, m} end

local function bounds(p, w, h)
  assert(w > 0 and h > 0 and p.x >= 0 and p.y >= 0)
  assert(p.x + w <= size.x + 1e-6 and p.y + h <= size.y + 1e-6)
end

display = {
  rect = function(p)
    assert(p.color and p.size == size)
    bounds(p.pos, p.size.x, p.size.y)
    output.background = true
  end,
  text = function(p)
    assert(p.color and p.font and p.alignment == 0 and p.spacing == 0)
    bounds(p.pos, #p.text * p.letter.x, p.letter.y)
    output[#output + 1] = p.text
  end,
  horizontalBar = function(p)
    assert(p.activeColor and p.inactiveColor and p.total == 20)
    assert(p.active >= 0 and p.active <= p.total and p.active % 1 == 0)
    assert(p.size.x > p.delta * (p.total - 1))
    bounds(p.pos, p.size.x, p.size.y)
    output.bar = p.active
  end
}
dofile('dashboard.lua')

local count = 0
local function frame(data, speed, gear, rpm, active, w, h)
  size, output, car = vec2(w or 640, h or 240), {}, data
  script.update(1 / 60)
  local prefix = active == nil and 'RPM SCALE --|' or ''
  local expected = prefix .. 'KM/H|GEAR|RPM|' .. speed .. '|' .. gear .. '|' .. rpm
  assert(output.background and table.concat(output, '|') == expected, expected)
  assert(output.bar == active, 'segment count')
  count = count + 1
end

frame({speedKmh=123.6, gear=4, engagedGear=0, rpm=4000, rpmLimiter=8000},
  '124','4','4000',10)
frame({speedKmh=0, gear=0, rpm=0, rpmLimiter=8000}, '0','N','0',0)
frame({speedKmh=6, gear=-1, rpm=8000, rpmLimiter=8000}, '6','R','8000',20,1024,512)
frame({speedKmh=999, gear=12, rpm=99999, rpmLimiter=8000}, '999','12','99999',20,1024,180)
frame({rpm=500, rpmLimiter=0}, '--','-','500',nil)
frame({rpm=500}, '--','-','500',nil)
frame({rpm=500, rpmLimiter=-1}, '--','-','500',nil)
frame({rpm=-1, gear=-2, speedKmh=-1, rpmLimiter=6000}, '--','-','--',nil)
frame({rpm=0/0, gear=1.5, speedKmh=math.huge}, '--','-','--',nil)
frame({rpm=99999.6, speedKmh=999.5, gear=100}, '--','-','--',nil)
frame({rpm='bad', speedKmh=false, gear='N'}, '--','-','--',nil)
frame(nil, '--','-','--',nil,320,400)
for _, invalid in ipairs({vec2(0, 240), vec2(640, -1), vec2(0/0, 240)}) do
  size, output = invalid, {}
  script.update(0)
  assert(next(output) == nil)
  count = count + 1
end
print('PASS: ' .. count .. ' simulated frames')
