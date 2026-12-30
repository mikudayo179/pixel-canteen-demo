-- An optional ordered set of performances can be shared by several outfits.
-- Keep the original clips and their atlas indices ahead of the extra poses.
return function(id,view)
  local function read(file)
    local f=assert(io.open(id.."/"..file,"r"))
    local data=json.decode(f:read("a"))
    f:close()
    return data
  end
  -- JSON converts an empty Lua table assigned to a decoded object into an
  -- array. Keep the generated name → frame index in a Lua table instead.
  local spec={}
  for k,v in pairs(assert(read("config.json")[view],view)) do spec[k]=v end
  if spec.diner or spec.visitor then dofile("diners/motion.lua")(spec) end
  if spec.acting then
    if not spec.extra then spec.extra={} end
    local posters={}
    for name,index in pairs(spec.distinct_expressions or {}) do posters[name]=index end
    spec.distinct_expressions=posters
    for _,item in ipairs(read(spec.acting)) do
      local name=item.name
      assert(not spec.clips[name],"Duplicate clip "..name)
      -- Aseprite JSON arrays are userdata. Copy durations before nesting them
      -- inside a Lua table that is written back into the decoded config.
      local ms={}
      for i,duration in ipairs(item.ms) do ms[i]=duration end
      -- A seated guest can use the same facial timing at the till or door,
      -- with different hands and support. Outfit-only actors keep both facings.
      for _,pose in ipairs(spec.poses or {{prefix=""}}) do
        local key=pose.prefix..name
        assert(not spec.clips[key],"Duplicate pose "..key)
        spec.clips[key]={ms=ms,when=key,once=not item.loop,acting=true,
          expression=name,pose=pose.prefix,dir=pose.dir,support=pose.support}
        table.insert(spec.extra,key)
        if pose.prop then table.insert(spec.prop_tags[pose.prop],key.."_"..pose.dir) end
        if pose.prefix=="" then
          for _,dir in ipairs(pose.dir and {pose.dir} or spec.dirs) do
            spec.distinct_expressions[name.."_"..dir]=item.poster
          end
        end
      end
    end
    assert(next(posters),"No named expression frames for "..id.." / "..view)
  end
  return spec
end
