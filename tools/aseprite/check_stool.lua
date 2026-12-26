-- Check the reopened artwork, including manual edits. Do not import the pose keys.
return function(sprite,cfg,clips)
  local entry=cfg.stool
  local crown=cfg.crown_layer or "Hair"
  local layers={}
  for _,layer in ipairs(sprite.layers) do layers[layer.name]=layer end
  local function cell(name,i)
    return assert(assert(layers[name],"Missing "..name):cel(i),name.." missing at "..i)
  end
  local function limits(name,i)
    local c=cell(name,i)
    local first,last=math.huge,-math.huge
    for px in c.image:pixels() do
      if app.pixelColor.rgbaA(px())>0 then
        first,last=math.min(first,px.y),math.max(last,px.y)
      end
    end
    assert(first<=last,"Empty "..name)
    return c.position.y+last,c.position.y+first
  end
  local function picture(i)
    local im=Image(sprite.spec)
    im:drawSprite(sprite,i)
    return im.bytes
  end
  local floor,rail=cfg.foot[2],cfg.origin[2]+entry.rail
  -- Low stools have no raised foot rail. Read the ground contact from
  -- each shoe layer so a full-body preview cannot hide a sliding sole.
  local function contact(name,i)
    local c=cell(name,i)
    local y=floor-c.position.y
    if y<0 or y>=c.image.height then return nil end
    for x=0,c.image.width-1 do
      if app.pixelColor.rgbaA(c.image:getPixel(x,y))>0 then return x+c.position.x end
    end
  end
  local rest=picture(assert(clips[entry.rest]).fromFrame.frameNumber)
  -- The last displayed walking frame depends on the actual approach distance,
  -- entry phase and tick rate. The arrival tick already renders the sit clip.
  if entry.approach then
    local path=entry.approach
    local tag=assert(clips[path.tag],path.tag)
    local step=cfg.clips[path.action]
    local first=clips[entry.sit].fromFrame.frameNumber
    local start,stop=tag.fromFrame.frameNumber,tag.toFrame.frameNumber
    local period=0
    for i=start,stop do period=period+sprite.frames[i].duration end
    for _,distance in ipairs(path.distances or {path.distance}) do
      for _,hz in ipairs({30,60,120}) do
        local ticks=math.ceil(distance*hz/path.speed)-1
        local elapsed=(ticks*path.speed/hz % step.stride)*period/step.stride
        local i=start+(step.entry or 0)
        while elapsed>=sprite.frames[i].duration do
          elapsed=elapsed-sprite.frames[i].duration
          i=i==stop and start or i+1
        end
        local _,head=limits(crown,i)
        local _,next_head=limits(crown,first)
        assert(math.abs(head-next_head)<=entry.head_step,"Head jump into seat at "..hz.." Hz / "..distance.." px")
        for _,leg in ipairs({"Near leg","Far leg"}) do
          local a,b=limits(leg,i),limits(leg,first)
          assert(math.abs(a-b)<=entry.foot_step and (a==floor)==(b==floor),
            leg.." loses support entering seat at "..hz.." Hz / "..distance.." px")
        end
      end
    end
  end
  for _,name in ipairs({entry.sit,entry.rise}) do
    local tag=assert(clips[name],"Missing "..name)
    local start,stop=tag.fromFrame.frameNumber,tag.toFrame.frameNumber
    -- Read both clips in ground-to-seat order. One foot must be on the rail
    -- before the last supporting shoe lifts. Check their layers separately.
    local sitting=name==entry.sit
    local prev,landed,split=nil,false,false
    for i=sitting and start or stop,sitting and stop or start,sitting and 1 or -1 do
      local a=limits("Near leg",i)
      local b=limits("Far leg",i)
      local _,head=limits(crown,i)
      local where=name.." frame "..(i-start+1)
      if rail==floor then
        assert(math.max(a,b)==floor,"No support on low stool "..where)
        if prev then
          for _,leg in ipairs({"Near leg","Far leg"}) do
            local x,u=contact(leg,prev.i),contact(leg,i)
            assert(not x or not u or x==u,"Sliding sole "..leg.." "..where)
          end
        end
      end
      if not prev then assert(math.max(a,b)==floor,"No starting support "..where) end
      if prev then
        assert(math.abs(head-prev.head)<=entry.head_step,"Head jump "..where)
        assert(math.abs(a-prev.a)<=entry.foot_step and math.abs(b-prev.b)<=entry.foot_step,
          "Shoe jump "..where)
      end
      if a==floor and b==floor then landed=true end
      if landed and math.max(a,b)==floor and math.min(a,b)==rail then split=true end
      if math.max(a,b)<floor then
        assert(split and math.min(a,b)==rail,"Both feet left the floor together "..where)
      end
      prev={head=head,a=a,b=b,i=i}
    end
    assert(split and prev.a==rail and prev.b==rail,name.." does not settle on both feet")
    assert(picture(sitting and stop or start)==rest,"Pose pops at rest boundary "..name)
  end
end
