-- Cross-check the reopened master, the CLI frame rectangles and the exported pixels.
local id,view=app.params.character,app.params.view
local function read(name)
  local f=assert(io.open(id.."/"..name..".json","r"))
  local data=json.decode(f:read("a"))
  f:close()
  return data
end
local cfg=dofile("read_view.lua")(id,view)
-- Only opt in for designs with dedicated eye colors. Check the composited
-- frame so a fringe drawn over the eyes cannot pass on the face layer alone.
local eyes=cfg.eye_check
local sclera={}
if eyes then
  for _,hex in ipairs(eyes.colors) do
    local rgb=assert(tonumber(hex,16))
    sclera[app.pixelColor.rgba(rgb>>16,(rgb>>8)&255,rgb&255,255)]=true
  end
end
local check_walk=dofile("check_walk.lua")
local data=read(view)
local s=assert(app.sprite)
local w,h=cfg.width,cfg.height
local function sheet(part)
  local image=Image{fromFile="../../assets/characters/"..id.."/"..view..part..".png"}
  assert(image and image.width==data.meta.size.w and image.height==data.meta.size.h,"Sheet dimensions")
  return image
end
local full=sheet("")
local bg=cfg.front and sheet("-back")
local fg=cfg.front and sheet("-front")
assert(full.width%w==0 and full.height%h==0 and s.width==w and s.height==h)
assert(#s.frames==#data.frames and #s.tags==#data.meta.frameTags)
assert(cfg.order=="columns" or cfg.order=="rows","Unknown sheet order")
for _,point in ipairs({cfg.origin,cfg.foot}) do
  assert(point[1]>=0 and point[1]<w and point[2]>=0 and point[2]<h,"Anchor outside canvas")
end
local function check_offset(pt)
  local x,y=cfg.origin[1]+pt[1],cfg.origin[2]+pt[2]
  assert(x>=0 and x<w and y>=0 and y<h,"Contact or grip outside canvas")
end
local function xy(v)
  if v then return {v[1],v[2]} end
end
local result={origin=xy(cfg.origin),foot=xy(cfg.foot),cell={w,h},columns=full.width//w,count=#s.frames,clips={},events={}}
-- A bag on the floor must not hide a floating shoe on a stool's foot rail.
local legs={}
if cfg.seat then
  result.seat=xy(cfg.seat)
  for _,layer in ipairs(s.layers) do
    if layer.name=="Near leg" or layer.name=="Far leg" then table.insert(legs,layer) end
  end
  assert(#legs==2 and cfg.seat[1]>=0 and cfg.seat[1]<w and cfg.seat[2]>=0 and cfg.seat[2]<h,"Seat or legs")
end
local function check_support(i,support,frame)
  local low=-1
  for _,layer in ipairs(legs) do
    local cel=assert(layer:cel(i),"Missing leg at "..i)
    for px in cel.image:pixels() do
      if app.pixelColor.rgbaA(px())>0 then low=math.max(low,cel.position.y+px.y) end
    end
  end
  assert(low==support,"Wrong shoe height at "..i..": "..low.." vs "..support)
  if support<cfg.foot[2] then
    assert(frame:getPixel(cfg.seat[1],cfg.seat[2])~=0,"Missed seat at "..i)
  end
end
local expected,visited,occupied={},{},{}
for action,clip in pairs(cfg.clips) do
  for _,dir in ipairs(cfg.dirs) do
    if not clip.dir or clip.dir==dir then expected[action.."_"..dir]={clip,dir} end
  end
end
for _,tag in ipairs(data.meta.frameTags) do
  local item=assert(expected[tag.name],"Missing clip spec "..tag.name)
  local spec,dir=item[1],item[2]
  local key=spec.when..(spec.dir and "" or "_"..dir)
  assert(not result.events[key],"Ambiguous event "..key)
  result.events[key]=tag.name
  expected[tag.name]=nil
  local clip={ms={},cells={},loop=not spec.once,pose=spec.pose,dir=dir,stride=spec.stride,contact=xy(spec.contact),
              release=spec.release,entry=spec.entry}
  if clip.contact then check_offset(clip.contact) end
  if spec.bowl then
    assert(#spec.bowl==#spec.ms,"Bowl path length "..tag.name)
    clip.bowl={}
    for i,point in ipairs(spec.bowl) do
      check_offset(point)
      clip.bowl[i]=xy(point)
    end
  end
  if spec.slide then
    local prop=assert(cfg.detached[spec.prop],"Missing sliding prop "..tag.name)
    assert(prop.tag==tag.name and spec.release==prop.step and #spec.slide+spec.release==#spec.ms,"Prop release "..tag.name)
    clip.slide={}
    for i,x in ipairs(spec.slide) do clip.slide[i]=x end
  end
  if spec.support then
    assert(cfg.seat and (type(spec.support)=="number" or #spec.support==#spec.ms),"Bad support list")
    clip.support={}
  end
  if clip.stride then assert(clip.stride>0 and clip.loop,tag.name) end
  if spec.entry then assert(spec.stride and spec.entry>=0 and spec.entry<#spec.ms and spec.entry%1==0,tag.name) end
  if spec.hold then
    assert(not spec.grip and not spec.release,tag.name)
    clip.grip={}
    local point=xy(spec.hold)
    if dir=="right" then point[1]=-point[1] end
    check_offset(point)
    for i=1,#spec.ms do clip.grip[i]=point end
  elseif spec.grip then
    assert(#spec.grip==(spec.release or #spec.ms) and #spec.grip<=#spec.ms,"Check release frame "..tag.name)
    clip.grip={}
    for _,pt in ipairs(spec.grip) do
      local point=xy(pt)
      if dir=="right" then point[1]=-point[1] end
      check_offset(point)
      table.insert(clip.grip,point)
    end
  end
  result.clips[tag.name]=clip
  local unique={}
  local closed_ms,first_closed,saw_open=0,0,false
  assert(tag.to-tag.from+1==#spec.ms and tag.direction=="forward",tag.name)
  for i=tag.from+1,tag.to+1 do
    local entry=data.frames[i]
    local r=entry.frame
    assert(not entry.trimmed and not entry.rotated and r.w==w and r.h==h and r.x%w==0 and r.y%h==0)
    assert(r.x>=0 and r.y>=0 and r.x+w<=full.width and r.y+h<=full.height)
    local cell=(r.y//h)*result.columns+r.x//w
    assert(not visited[i] and not occupied[cell],"Double mapping")
    visited[i],occupied[cell]=true,true
    if cfg.order=="columns" then
      assert(r.x//w==((i-1)//cfg.span) and r.y//h==(i-1)%cfg.span,"Facing mismatch")
    else
      assert(r.x//w==(i-1)%cfg.span and r.y//h==((i-1)//cfg.span),"Row order mismatch")
    end
    assert(entry.duration>0 and entry.duration==math.floor(1000*s.frames[i].duration+0.5))
    table.insert(clip.ms,entry.duration)
    table.insert(clip.cells,cell)
    local frame=Image(w,h,ColorMode.RGB)
    frame:drawSprite(s,i)
    assert(not frame:isEmpty() and not unique[frame.bytes],"Empty or duplicate in "..tag.name.." at "..i)
    unique[frame.bytes]=true
    local baseline=cfg.foot[2]
    if spec.support then
      local v=type(spec.support)=="number" and spec.support or spec.support[i-tag.from]
      baseline=cfg.origin[2]+v
      assert(baseline>=cfg.seat[2] and baseline<=cfg.foot[2],"Rail outside seat and floor")
      table.insert(clip.support,v)
    end
    if cfg.seat then check_support(i,baseline,frame) end
    local foot=false
    local left,right=w,-1
    for it in frame:pixels() do
      local x,y=it.x,it.y
      local col=it()
      if eyes and sclera[col] then left,right=math.min(left,x),math.max(right,x) end
      local u,v=r.x+x,r.y+y
      assert(col==full:getPixel(u,v),"Mismatch at "..i)
      if fg then
        local front=fg:getPixel(u,v)
        assert((front~=0 and front or bg:getPixel(u,v))==col,"Layer mix "..i)
      end
      if col~=0 then
        assert(x>0 and x<w-1 and y>0 and y<h-1 and app.pixelColor.rgbaA(col)==255,"Edge or alpha "..i)
        assert(y<=cfg.foot[2],"Foot slipped down "..i)
        if y==baseline then foot=true end
        local connected=false
        for j=-1,1 do for k=-1,1 do
          if (j~=0 or k~=0) and frame:getPixel(x+j,y+k)~=0 then connected=true end
        end end
        assert(connected,"Stray pixel "..i.." at "..x..","..y)
      end
    end
    assert(foot,"Floating "..i)
    if eyes and spec.rear then
      assert(not spec.acting and left>right,"Unexpected eyes on rear view "..tag.name)
    elseif eyes then
      local open=right-left>=eyes.span
      closed_ms=open and 0 or closed_ms+entry.duration
      saw_open=saw_open or open
      if not saw_open then first_closed=closed_ms end
      assert(closed_ms<=eyes.max_closed_ms,"Check eye visibility in "..tag.name.." at "..i)
      if (spec.acting or (eyes.open_end and not clip.loop)) and i==tag.to+1 then
        assert(open,"Eyes hidden on final pose in "..tag.name)
      end
    end
  end
  if eyes and clip.loop and not spec.rear then
    assert(saw_open and first_closed+closed_ms<=eyes.max_closed_ms,"Closed eyes across loop in "..tag.name)
  end
  if spec.gait then check_walk(s,cfg,tag,clip,spec.gait) end
end
assert(not next(expected) and #visited==#data.frames,"Missing tag")
local tags,layers={},{}
for _,tag in ipairs(s.tags) do tags[tag.name]=tag end
for _,layer in ipairs(s.layers) do layers[layer.name]=layer end
-- Check the visible pixels in the flattened artwork, not just the existence
-- of a layer. A sleeve covering a signature detail should fail the export.
for tag,details in pairs(cfg.visible_details or {}) do
  local t=assert(tags[tag],"Missing detail pose "..tag)
  for i=t.fromFrame.frameNumber,t.toFrame.frameNumber do
    local frame=Image(s.spec)
    frame:drawSprite(s,i)
    for name,minimum in pairs(details) do
      local layer=assert(layers[name],name)
      local c=layer:cel(i)
      local count=0
      if c and layer.isVisible then
        for px in c.image:pixels() do
          if px()~=0 and px()==frame:getPixel(c.position.x+px.x,c.position.y+px.y) then count=count+1 end
        end
      end
      assert(count>=minimum,"Hidden detail "..name.." in "..tag.." at "..i)
    end
  end
end
if cfg.stool then dofile("check_stool.lua")(s,cfg,tags) end
if cfg.diner or cfg.sip_check then dofile("check_meal.lua")(s,cfg,tags,layers) end
-- Compare only selected acting beats. A different hand pose or a one-pixel
-- shift of the whole head must not disguise the same eyes and mouth.
local seen={}
for name,step in pairs(cfg.distinct_expressions or {}) do
  local tag=assert(tags[name],"Unknown expression tag "..name)
  local i=tag.fromFrame.frameNumber+step-1
  assert(step>=1 and step%1==0 and i<=tag.toFrame.frameNumber,"Expression index "..name)
  local layer=assert(layers.Expression,"Missing Expression layer")
  local im=assert(layer:cel(i),"No expression in "..name).image
  assert(not im:isEmpty(),"Blank expression in "..name)
  local face=Image(im,im:shrinkBounds())
  local key=face.width.."x"..face.height.."/"..face.bytes
  assert(not seen[key],"Repeated expression in "..name.." and "..tostring(seen[key]))
  seen[key]=name
end
-- A temporary story prop can enter and leave within its own clip. No
-- non-empty cel may leak into another scene, portrait or idle cycle.
for name,names in pairs(cfg.prop_tags or {}) do
  local layer,allowed=assert(layers[name],"Missing prop layer "..name),{}
  for _,tag in ipairs(names) do allowed[tag]=true end
  for _,tag in ipairs(data.meta.frameTags) do
    local present=false
    for i=tag.from+1,tag.to+1 do
      local c=layer:cel(i)
      if c and not c.image:isEmpty() then present=true break end
    end
    assert(present==(allowed[tag.name]==true),name.." visibility in "..tag.name)
    allowed[tag.name]=nil
  end
  assert(not next(allowed),"Unknown tag for "..name)
end
-- A detached object has exactly one owner per rendered frame. Derive both
-- handoffs from the edited cels, including the first and last hand poses.
for name,prop in pairs(cfg.detached or {}) do
  local layer=assert(layers[prop.layer],prop.layer)
  local function transfer(key,starts_held)
    local clip=assert(result.clips[key],key)
    assert(not clip.loop and not clip.held,"Expected one handoff in "..key)
    local first=tags[key].fromFrame.frameNumber
    -- The prop may start in a pocket and become visible just before release.
    local start=starts_held and (prop.acquired or 1) or 1
    assert(start>=1 and start<=#clip.cells and start%1==0,"Pickup index "..key)
    local previous,changes=starts_held,0
    clip.held={}
    for j=1,#clip.cells do
      local cel=layer:cel(first+j-1)
      local held=cel~=nil and not cel.image:isEmpty()
      if j<start then
        assert(not held,"Premature prop "..name.." at "..j)
      else
        if held~=previous then changes=changes+1 end
        previous=held
      end
      clip.held[j]=held
    end
    assert(clip.held[start]==starts_held and changes==1,"Broken handoff "..name.." in "..key)
    if starts_held then
      assert(clip.held[prop.step] and clip.held[prop.step+1]==false,"Check detached frame "..name)
      if clip.slide then
        local c=layer:cel(first+prop.step-1)
        local r,b=prop.rect,c.image:shrinkBounds()
        assert(r[1]==c.position.x+b.x and r[2]==c.position.y+b.y and r[3]==b.width and r[4]==b.height,
          "Check detached crop "..name)
        local previous_x=r[1]-cfg.origin[1]
        local sign=clip.slide[#clip.slide]>previous_x and 1 or -1
        for i,x in ipairs(clip.slide) do
          local dx=(x-previous_x)*sign
          assert(dx>=0 and dx<r[3] and (i>1 or dx<=2),"Discontinuous slide "..name)
          previous_x=x
        end
      end
    end
  end
  transfer(prop.tag,true)
  if prop.pickup then transfer(prop.pickup,false) end
end
print("MAP "..json.encode(result))
