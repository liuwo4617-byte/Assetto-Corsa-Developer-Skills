-- AC-LUA-EX-0003 | Phase 1H. Inject read() and write(layout,page).
-- Persist committed IDs only. The backend owns namespaces and durability.
local function options(list)
  local set={}
  for _,id in ipairs(list) do
    assert(type(id)=='string' and not set[id])
    set[id]=true
  end
  assert(list[1])
  return set
end

return function(layouts,pages,read,write)
  local modes,screens=options(layouts),options(pages)
  local ok,data=pcall(read)
  local status=ok and type(data)=='table' and 'read' or 'default'
  if status=='default' then data={} end
  local layout=modes[data.layout] and data.layout or layouts[1]
  local page=screens[data.page] and data.page or pages[1]
  local function commit(l,p,blocked)
    if blocked then return false,'blocked' end
    if not modes[l] or not screens[p] then return false,'invalid' end
    if l==layout and p==page then return true,'unchanged' end
    local success,result=pcall(write,l,p)
    if not success or result~=true then return false,'failed' end
    layout,page=l,p
    return true,'accepted'
  end
  return {layout=layout,page=page,status=status},commit
end
