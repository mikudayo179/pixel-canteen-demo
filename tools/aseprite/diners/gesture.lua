-- Keyed performances on the shared body. Coordinates are relative to the
-- actor, before mirroring. Elbows remain on their own side of the chest.
return function(leg,lower,torso,arm,head,stool)
  return function(p,d,act,i,pose)
    local desk,stand=pose=="desk",pose=="stand"
    local v=assert(d.cue(act,i,pose),act)
    local x=(stand and -1 or d.forward or 0)+(v.shift or 0)
    local y=d.height+(stand and 0 or 3)+(v.bob or 0)
    if v.legs then
      -- A floor-level task can bend the knees without moving the soles.
      for j,path in ipairs(v.legs) do leg(p,d,j==2,table.unpack(path)) end
    elseif stand then
      for _,s in ipairs({-1,1}) do leg(p,d,s==1,s*3,45,s*5,61,s*6,79) end
    elseif desk then
      -- A low rolling chair has no foot rail.
      leg(p,d,false,-4,46,-19,50,-17,79)
      leg(p,d,true,3,46,-9,52,-7,79)
    else
      lower(p,d,stool("sit",22))
    end
    torso(p,d,x,y,not stand,nil,v.drop)
    local w=d.width-1
    local a,b=v.far or {d.hands[1],d.hands[2]},v.near or {d.hands[3],d.hands[4]}
    local function reach(near,t)
      local sx=x+(near and w or -w)
      local ex=t[3] or (near and math.min(w+3,math.max(0,t[1]+10)) or math.min(-w-2,t[1]+6))
      local ey=t[4] or math.min(38,math.max(31,t[2]+10))
      if stand and d.emotions and t[2]>40 and not t[3] then ex=sx+(near and 2 or -2);ey=36 end
      arm(p,d,near,sx,y+25,ex,ey,t[1],t[2],false,false)
    end
    reach(false,a)
    reach(true,b)
    head(p,d,x+d.lean+(v.lean or 0),y+(v.nod or 0),v.eyes or "open",v.mouth or "still",v.turn,i)
    if v.finish then v.finish(p,a[1],a[2],b[1],b[2],i) end
  end
end
