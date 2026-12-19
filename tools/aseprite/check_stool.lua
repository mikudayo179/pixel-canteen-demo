-- Check the reopened artwork, including manual edits. Do not import the pose keys.
return function(sprite,cfg,clips)
  local entry=cfg.stool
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
  local rest=picture(assert(clips[entry.rest]).fromFrame.frameNumber)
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
      local _,head=limits("Hair",i)
      local where=name.." frame "..(i-start+1)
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
      prev={head=head,a=a,b=b}
    end
    assert(split and prev.a==rail and prev.b==rail,name.." does not settle on both feet")
    assert(picture(sitting and stop or start)==rest,"Pose pops at rest boundary "..name)
  end
end
