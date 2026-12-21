-- Inspect the reopened cels in screen coordinates. A named hand layer alone
-- is insufficient if a sleeve hides it or the foreground dish covers the grip.
return function(sprite,cfg,tags,layers)
  local ox,oy=cfg.origin[1],cfg.origin[2]
  local frame,n
  local function select(tag,index)
    local t=assert(tags[tag],tag)
    n=t.fromFrame.frameNumber+index-1
    assert(n<=t.toFrame.frameNumber,tag.." contact outside clip")
    frame=Image(sprite.spec)
    frame:drawSprite(sprite,n)
  end
  local function count(name,x,y,w,h,raw)
    local l=assert(layers[name],name)
    local c=l:cel(n)
    if not c or not l.isVisible then return 0 end
    local total=0
    for px in c.image:pixels() do
      local u,v=c.position.x+px.x,c.position.y+px.y
      if u>=ox+x and u<ox+x+w and v>=oy+y and v<oy+y+h and app.pixelColor.rgbaA(px())>0
         and (raw or frame:getPixel(u,v)==px()) then total=total+1 end
    end
    return total
  end
  if cfg.diner then
    select("eat_right",3)
    local contact=cfg.clips.eat.contact
    assert(count("Utensils",contact[1]-1,contact[2]-1,3,3)>=2,"Missing food pickup")
    select("eat_right",7)
    local mouth=assert(layers.Expression:cel(n))
    local tools=assert(layers.Utensils:cel(n))
    local y,tip=-math.huge,math.huge
    for px in mouth.image:pixels() do
      if app.pixelColor.rgbaA(px())>0 then y=math.max(y,mouth.position.y+px.y-oy) end
    end
    for px in tools.image:pixels() do
      if app.pixelColor.rgbaA(px())>0 then tip=math.min(tip,tools.position.x+px.x-ox) end
    end
    assert(count("Utensils",tip,y-2,2,4)>=2 and count("Expression",tip-2,y-2,5,3,true)>2,
      "Chopsticks miss the lip")
    assert(count("Fingers",tip+2,y+1,10,8)>9,"No visible utensil grip")
  end
  local check=cfg.sip_check
  if not check then return end
  local path=assert(cfg.clips[check.action].bowl)
  for step=check.first,check.last do
    select(check.tag,step)
    local x,y=path[step][1],path[step][2]
    local where=check.tag.." #"..step
    -- Check outside the 14 px icon as well as below the lip, not behind the food.
    assert(count(check.far,x-4,y+8,5,7)>=6,"Hidden far hand "..where)
    assert(count(check.near,x+10,y+10,9,7)>=9,"Hidden supporting hand "..where)
    assert(count(check.arm,x-5,y+14,14,13)>=10 and count("Near arm",x+13,y+12,15,15)>=12,
      "Detached forearm "..where)
    assert(count("Near arm",x-6,y+4,10,24,true)==0,"Crossed sleeves "..where)
    if check.front then
      assert(count(check.near,x+11,y+13,8,5)>=3,"Dish covers the hand "..where)
    else
      for u=x+4,x+9 do
        for v=y+4,y+8 do
          assert(app.pixelColor.rgbaA(frame:getPixel(ox+u,oy+v))==0,"Body covers the bowl "..where)
        end
      end
    end
    if step==check.sip then
      assert(count("Expression",x+8,y+3,9,7,true)>3,"Bowl misses mouth "..where)
    end
  end
end
