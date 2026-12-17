-- AC-LUA-EX-0003 | Phase 1F. Uniform zero-based grid, normalized UVs.
local function whole(x)
  return type(x)=='number' and x>=0 and x%1==0
end

return function(cols,rows,map)
  assert(whole(cols) and cols>0 and whole(rows) and rows>0)
  local function cell(index)
    if not whole(index) or index>=cols*rows then return nil end
    local x,y=index%cols,math.floor(index/cols)
    return {u=x/cols,v=y/rows,u2=(x+1)/cols,v2=(y+1)/rows,index=index}
  end
  local glyphs={}
  for token,index in pairs(map or {}) do
    glyphs[token]=assert(cell(index),'glyph outside atlas')
  end
  local function run(text,x,advance)
    assert(type(text)=='string' and type(x)=='number' and type(advance)=='number' and advance>0)
    local out={}
    for i=1,#text do
      local sprite=glyphs[text:sub(i,i)]
      if not sprite then return nil,i end
      out[i]={x=x+(i-1)*advance,sprite=sprite}
    end
    return out
  end
  return {cell=cell,glyphs=glyphs,run=run}
end
