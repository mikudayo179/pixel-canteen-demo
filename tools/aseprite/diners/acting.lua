-- Poses have independent arm rests. A dialogue beat can be staged on the
-- high stool, on a folding seat, or standing without mixing their foot rails.
local function copy(a) return {a[1],a[2],a[3],a[4]} end
return function(d)
  local custom=d.cue
  d.cue=function(act,i,pose)
    local key=act:gsub("^stand_",""):gsub("^desk_","")
    local row=d.emotions[key]
    if not row then return custom(key,i,pose) end
    local v=row[i]
    local near=copy(pose=="stand" and {d.width+2,47+d.reach} or {d.hands[3],d.hands[4]})
    local far=copy(pose=="stand" and {-d.width-2,46+d.reach} or {d.hands[1],d.hands[2]})
    if v[5] then near[1]=near[1]-v[5];near[2]=near[2]-v[5] end
    return {eyes=v[1],mouth=v[2],nod=v[3],lean=v[4],near=near,far=far}
  end
  return dofile("diners/rig.lua")(d)
end
