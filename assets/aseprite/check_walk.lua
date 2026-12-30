-- Read visible extremities directly from the reopened master. No rig coordinates
-- are shared with the generator, so this also checks hand-edited frames.
local function edge(layer,i,origin,sign)
  local cel=assert(layer:cel(i),"Missing "..layer.name.." at "..i)
  local first,last,bottom,top=math.huge,-math.huge,-math.huge,math.huge
  for px in cel.image:pixels() do
    if app.pixelColor.rgbaA(px())>0 then
      local y=cel.position.y+px.y
      local x=sign*(cel.position.x+px.x-origin)
      top=math.min(top,y)
      if y>bottom then first,last,bottom=x,x,y
      elseif y==bottom then first,last=math.min(first,x),math.max(last,x) end
    end
  end
  assert(top<=bottom,"Empty "..layer.name.." at "..i)
  return {l=first,r=last,x=(first+last)/2,y=bottom,top=top}
end

return function(sprite,cfg,tag,clip,kind)
  local layers={}
  for _,layer in ipairs(sprite.layers) do layers[layer.name]=layer end
  local function require_layer(name)
    local key=cfg.gait_layers and cfg.gait_layers[name] or name
    return assert(layers[key],"Missing gait layer "..key)
  end
  local total,n=0,#clip.ms
  local function check(ok,reason,k)
    assert(ok,tag.name.." / "..reason..(k and " / frame "..k or ""))
  end
  for _,ms in ipairs(clip.ms) do total=total+ms end
  check(clip.stride and n%2==0,"Expected two steps")
  local function sample(name,k)
    return edge(require_layer(name),tag.from+k,cfg.origin[1],clip.dir=="right" and -1 or 1)
  end
  local function touches(name,k,point)
    local cel=require_layer(name):cel(tag.from+k)
    if not cel then return false end
    local x=cfg.origin[1]+point[1]-cel.position.x
    local y=cfg.origin[2]+point[2]-cel.position.y
    return x>=0 and y>=0 and x<cel.image.width and y<cel.image.height and
      app.pixelColor.rgbaA(cel.image:getPixel(x,y))==255
  end
  if kind=="street" then
    -- The face and hair move together on the tiny grid.
    if clip.dir=="up" then return end
    local gap=sample("Face",1).top-sample("Hair",1).top
    for k=2,n do
      check(sample("Face",k).top-sample("Hair",k).top==gap,"Face moves under hair",k)
    end
    return
  end

  check(kind=="walk" or kind=="carry" or kind=="luggage" or kind=="umbrella" or kind=="tow","Unknown gait")
  local floor=cfg.foot[2]
  local crown=cfg.crown_layer or "Hair"
  local height=floor-sample(crown,1).top+1
  local contacts={}
  for _,name in ipairs({"Near leg","Far leg"}) do
    local feet,flat={},0
    for k=1,n do
      local foot=sample(name,k)
      feet[k]=foot
      if foot.y==floor then flat=math.max(flat,foot.r-foot.l) end
    end
    local flats=0
    for k,a in ipairs(feet) do
      local j=k%n+1
      local b=feet[j]
      if a.y<floor and b.y==floor then
        check(not contacts[name],"Multiple contacts on "..name,j)
        contacts[name]=j
      elseif a.y==floor and b.y==floor then
        local travel=clip.stride*clip.ms[k]/total
        -- Heel and toe rotate around a shared ground pixel. A flat sole
        -- must stay put to within one pixel after accounting for travel.
        check(b.l-travel<=a.r+1 and b.r-travel>=a.l-1,"Lost ground contact",j)
        if a.r-a.l==flat and b.r-b.l==flat then
          check(math.abs(b.x-a.x-travel)<=1,"Sliding sole on "..name,j)
          flats=flats+1
        end
      end
    end
    check(contacts[name] and flats>0,"No complete support phase on "..name)
  end
  local a,b=contacts["Near leg"],contacts["Far leg"]
  check(math.abs(a-b)==n/2,"Feet do not alternate by half a stride")
  for k=1,n do
    local next=k%n+1
    check(math.abs(sample(crown,k).top-sample(crown,next).top)<=math.ceil(height/80),"Head jumps",k)
    if kind=="carry" then
      local tool=sample("Tools",k)
      local base=sample("Tools",1)
      check(tool.x==base.x and tool.y==base.y and clip.grip[k][1]==clip.grip[1][1]
        and clip.grip[k][2]==clip.grip[1][2],"Tray moves",k)
    else
      if kind=="tow" then
        local grip=clip.grip[k]
        check(sample("Case",k).y==floor,"Rollers off floor",k)
        check(touches("Case",k,grip) and touches("Palm",k,grip),"Lost pull handle",k)
      elseif kind=="umbrella" then
        local handle=sample("Umbrella",k)
        local grip={handle.x*(clip.dir=="right" and -1 or 1),handle.top+6-cfg.origin[2]}
        check(touches("Hands",k,grip) and touches("Umbrella",k,grip),"Palm off umbrella",k)
        check(math.abs(handle.y-sample("Umbrella",next).y)<=1,"Umbrella jumps",k)
      elseif kind=="luggage" then
        local bag=sample("Cooler",k)
        local grip=clip.grip[k]
        local x=grip[1]*(clip.dir=="right" and -1 or 1)
        check(math.abs(bag.x-x)<=1 and bag.top==cfg.origin[2]+grip[2],"Lost handle",k)
        check(touches("Cooler",k,grip) and touches("Hands",k,grip),"Palm off handle",k)
        check(bag.x==sample("Cooler",1).x and bag.y==sample("Cooler",1).y,"Case swings",k)
      end
      for _,arm in ipairs({"Near arm","Back swing"}) do
        local hand,after=sample(arm,k),sample(arm,next)
        check(math.abs(after.x-hand.x)<=height*0.08 and math.abs(after.y-hand.y)<=height*0.05,
          "Wrist jumps on "..arm,k)
      end
    end
  end
  if kind=="walk" or kind=="luggage" or kind=="umbrella" or kind=="tow" then
    if kind=="walk" or clip.dir=="left" then
      check(sample("Near arm",a).x>sample("Near arm",b).x,"Near arm must oppose the leg")
    end
    if kind=="walk" or clip.dir=="right" then
      check(sample("Back swing",a).x<sample("Back swing",b).x,"Far arm must oppose the leg")
    end
    check(require_layer("Back swing").stackIndex<require_layer("Near leg").stackIndex,
          "Far arm must pass behind the body")
  end
end
