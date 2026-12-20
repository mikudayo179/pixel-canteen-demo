-- An optional ordered set of performances can be shared by several outfits.
-- Keep the original clips and their atlas indices ahead of the extra poses.
return function(id,view)
  local function read(file)
    local f=assert(io.open(id.."/"..file,"r"))
    local data=json.decode(f:read("a"))
    f:close()
    return data
  end
  local spec=assert(read("config.json")[view],view)
  if spec.acting then
    if not spec.extra then spec.extra={} end
    if not spec.distinct_expressions then spec.distinct_expressions={} end
    for _,item in ipairs(read(spec.acting)) do
      local name=item.name
      assert(not spec.clips[name],"Duplicate clip "..name)
      -- Aseprite JSON arrays are userdata. Copy durations before nesting them
      -- inside a Lua table that is written back into the decoded config.
      local ms={}
      for i,duration in ipairs(item.ms) do ms[i]=duration end
      spec.clips[name]={ms=ms,when=name,once=not item.loop,acting=true}
      table.insert(spec.extra,name)
      for _,dir in ipairs(spec.dirs) do
        spec.distinct_expressions[name.."_"..dir]=item.poster
      end
    end
  end
  return spec
end
