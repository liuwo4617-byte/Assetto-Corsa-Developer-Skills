local probe=require('probe')
assert(not pcall(probe.window,0))
local sample=probe.window(3)
local function expect(group,ms,frame,status)
  local result,state=sample(group,ms,frame)
  assert(state==status)
  return result
end
expect('road',1000,100,'baseline')
expect('road',1020,101,'collecting')
expect('road',1060,103,'collecting')
local a=expect('road',1100,105,'complete')
assert(a.hz==30 and a.intervals==3 and a.elapsedMs==100 and a.maxMs==40)
assert(a.meanMs==100/3 and a.gapIntervals==2 and a.frameSpan==5)
expect('road',1110,106,'collecting')
expect(nil,1120,107,'reset')
expect('road',1800,142,'baseline')
expect('sport',1820,143,'baseline')
expect('sport',1820,144,'baseline')
expect('sport',1840,144,'baseline')
expect('sport',1000,1,'baseline')
expect('sport',0/0,2,'reset')
expect('sport',1040,2.5,'reset')
expect('sport',1060,3,'baseline')
expect('sport',1080,4,'collecting')
expect('sport',1100,5,'collecting')
local b=expect('sport',1120,6,'complete')
assert(b.hz==50 and b.gapIntervals==0 and b.frameSpan==3 and b.group=='sport')

local keys={}
local ac={perfBegin=function(s) keys[#keys+1]='+'..s end,
          perfEnd=function(s) keys[#keys+1]='-'..s end}
local function inc(x) return x+1 end
assert(probe.measured(ac,'update',inc,2)==3)
local ok,err=pcall(probe.measured,ac,'paint',error,'paint failed')
assert(not ok and err:find('paint failed'))
assert(probe.measured({perfBegin=ac.perfBegin},'off',inc,9)==10)
assert(table.concat(keys,',')=='+update,-update,+paint,-paint')
print('PASS: cadence windows, discontinuities, paired timers and error propagation')
