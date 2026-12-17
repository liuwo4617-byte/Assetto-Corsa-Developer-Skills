-- AC-LUA-EX-0003 | Phase 1G. Input distances in km, fuel in L, track in m.
local function finite(v)
  return type(v)=='number' and math.abs(v)<math.huge
end
local function nonnegative(v)
  if finite(v) and v>=0 then return v end
end
local function positive(v)
  return finite(v) and v>0
end

return function(window,maxGap,minKm)
  assert(positive(window) and positive(maxGap) and nonnegative(minKm))
  local last,origin,age,consumption
  return function(car,sim,dt)
    local out={}
    local rpm,limit=nonnegative(car.rpm),car.rpmLimiter
    out.rpm=rpm
    if rpm and positive(limit) then out.load=math.min(1,rpm/limit) end
    if finite(car.speedKmh) then out.speed=math.abs(car.speedKmh) end
    local gear=car.gear
    if finite(gear) and gear%1==0 and gear>=-1 then
      out.gear=gear==-1 and 'R' or gear==0 and 'N' or tostring(gear)
    end
    local fuel,capacity=nonnegative(car.fuel),car.maxFuel
    out.fuel=fuel
    if fuel and positive(capacity) then out.tank=math.min(1,fuel/capacity) end
    if finite(car.waterTemperature) then out.water=car.waterTemperature end
    local live=car.physicsAvailable==true and not sim.isReplayActive
    if live and finite(car.engineLifeLeft) then out.failed=car.engineLifeLeft<=0 end
    if live and fuel and positive(car.fuelPerLap) and positive(sim.trackLengthM) then
      out.range=nonnegative(fuel/car.fuelPerLap*(sim.trackLengthM/1000))
    end
    local km=nonnegative(car.distanceDrivenSessionKm)
    if not live or not km or not fuel or not nonnegative(dt) then
      last,origin,age,consumption=nil,nil,0,nil
      return out
    end
    local now={km=km,fuel=fuel,index=car.index,reset=car.resetCounter,session=sim.currentSessionIndex}
    if not last or now.index~=last.index or now.session~=last.session or now.reset~=last.reset
        or dt>maxGap or km<last.km or fuel>last.fuel+.005 then
      origin,age,consumption=now,0,nil
    elseif not sim.isPaused then
      age=age+dt
      if age>=window then
        local distance,used=km-origin.km,origin.fuel-fuel
        consumption=nil
        if distance>minKm and used>=0 then consumption=nonnegative(100*used/distance) end
        origin,age=now,0
      end
    end
    last=now
    out.l100=consumption
    return out
  end
end
