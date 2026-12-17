-- AC-LUA-EX-0003. Each recipe imports one module. Run from this folder.
local recipes={}

function recipes.needle()
  local pin=require('needle')(100,100,80,420,-180,0,240,6,8)
  return pin(120)  -- degrees=330, fraction=.5
end

function recipes.scale()
  local dial=require('scale')(100,100,88,135,270,40,5)
  return dial.ticks,dial.arc(.25,.75)
end

function recipes.atlas()
  local grid=require('atlas')(6,2,{['0']=0,['1']=1,['!']=11})
  return grid.run('101!',20,16)
end

function recipes.sequence()
  local animate=require('sequence')(1,.5)
  local frame
  for i=1,5 do frame=animate(.1,true,false,false) end
  return frame  -- independent of telemetry
end

function recipes.pages()
  local choose=require('pages')({'road','sport'},{'gear','range'},.32)
  choose(0,'layout')
  return choose(.08,'page')  -- page remains requested during transition
end

function recipes.button()
  local key=require('button')('hold',.25)
  key(false,0,'driver')
  key(true,.05,'driver')
  return key(false,.05,'driver')
end

function recipes.alerts()
  local update=require('alerts')({
    {id='temp',kind='high',trip=110,clear=105},
    {id='fuel',kind='low',trip=5,clear=6,dismissible=true}
  })
  update({temp=112,fuel=4})
  return update({temp=108,fuel=4}) -- high temperature remains active
end

function recipes.telemetry()
  local sample=require('telemetry')(2,2,.01)
  local sim={trackLengthM=5000}
  local car={physicsAvailable=true,fuel=40,fuelPerLap=2,distanceDrivenSessionKm=0}
  sample(car,sim,0)
  car.fuel,car.distanceDrivenSessionKm=39.98,.2
  return sample(car,sim,2)
end

function recipes.preferences()
  local saved={layout='road',page='gear'}
  local function read() return saved end
  local function write(l,p) saved={layout=l,page=p}; return true end
  local open=require('preferences')
  local initial,commit=open({'road','sport'},{'gear'},read,write)
  assert(commit('sport','gear',false))
  local restored=open({'road','sport'},{'gear'},read,write)
  return initial,restored
end

return recipes
