-- Called from assets/aseprite. Regeneration is opt-in: the .aseprite is the editable master.
local id, view = app.params.character, app.params.view
local spec = dofile("read_view.lua")(id,view)
local art = dofile(id.."/"..view..".lua")
local swatches = dofile(id.."/palette.lua")
local past = app.params.past and dofile("past/"..id..".lua")
if past then
  for _,entry in ipairs(swatches) do entry[2]=past.inks[entry[1]] or entry[2] end
  if past.prepare then past.prepare(art) end
end
local w,h = spec.width,spec.height
local s = Sprite(w,h,ColorMode.RGB)
local palette, colors = s.palettes[1], {}
palette:resize(#swatches+1)
palette:setColor(0,Color{r=0,g=0,b=0,a=0})
for i,entry in ipairs(swatches) do
  local c,n=entry[1],entry[2]
  local r,g,b=(n>>16)&255,(n>>8)&255,n&255
  palette:setColor(i,Color{r=r,g=g,b=b})
  colors[c]=app.pixelColor.rgba(r,g,b,255)
end

local layers = {}
for i,name in ipairs(art.layers) do
  local layer = i==1 and s.layers[1] or s:newLayer()
  layer.name=name
  layers[name]=layer
end
local frame = 0
local function paint(action,dir,step,ms)
  frame = frame+1
  if frame>1 then s:newEmptyFrame() end
  s.frames[frame].duration=ms/1000
  local images,im={},nil
  local p={right=dir=="right",past=past}
  function p.layer(name)
    assert(layers[name],name)
    im=images[name] or Image(s.spec)
    images[name]=im
  end
  local function dot(c,x,y)
    if c=="." then return end
    if spec.space=="origin" then
      x=spec.origin[1]+(p.right and -x or x)
      y=spec.origin[2]+y
    elseif p.right and spec.mirror_grid then x=w-1-x end
    assert(x>0 and x<w-1 and y>0 and y<h-1,("%s %s %d clipped at %d,%d"):format(action,dir,step,x,y))
    assert(colors[c],c)
    im:drawPixel(x,y,colors[c])
  end
  p.dot=dot
  function p.box(c,x,y,b,t)
    for j=y,y+t-1 do for i=x,x+b-1 do dot(c,i,j) end end
  end
  function p.stamp(x,y,rows)
    for j,row in ipairs(rows) do
      for i=1,#row do dot(row:sub(i,i),x+i-1,y+j-1) end
    end
  end
  -- Tapered scanlines used for articulated trouser legs and cloth folds.
  function p.rows(c,y,...)
    local ends={...}
    for i=1,#ends,2 do
      for x=ends[i],ends[i+1] do dot(c,x,y) end
      y=y+1
    end
  end
  function p.line(c,x,y,u,v,r)
    local n=math.max(1,math.abs(u-x),math.abs(v-y))
    r=r or 0
    for i=0,n do
      local a,b=math.floor(x+(u-x)*i/n+0.5),math.floor(y+(v-y)*i/n+0.5)
      for k=-r,r do
        local dx=r-((r>0 and math.abs(k)==r) and 1 or 0)
        p.box(c,a-dx,b+k,dx*2+1,1)
      end
    end
  end
  art.draw(p,action,dir,step,spec.clips[action])
  for name,image in pairs(images) do
    if not image:isEmpty() then s:newCel(layers[name],frame,image,Point(0,0)) end
  end
end
local ranges={}
local function clip(name,dir)
  local c=spec.clips[name]
  if past and not past.use(name,c) then return end
  local start=frame+1
  for i,ms in ipairs(c.ms) do
    paint(name,dir,i,ms)
    if app.params.fit then break end
  end
  ranges[#ranges+1]={start,frame,name.."_"..dir,c.once}
end
for _,dir in ipairs(spec.dirs) do
  for _,name in ipairs(art.order) do
    local c=spec.clips[name]
    if (not app.params.fit or name=="idle") and (not c.dir or c.dir==dir) then clip(name,dir) end
  end
end
if spec.extra and not app.params.fit then
  for _,dir in ipairs(spec.dirs) do
    for _,name in ipairs(spec.extra) do
      local c=spec.clips[name]
      if not c.dir or c.dir==dir then clip(name,dir) end
    end
  end
end
-- Appending frames extends tags that end at the previous last frame.
for _,range in ipairs(ranges) do
  local tag=s:newTag(range[1],range[2])
  tag.name=range[3]
  tag.aniDir=AniDir.FORWARD
  tag.color=range[4] and Color{r=247,g=163,b=80} or Color{r=55,g=165,b=167}
end
app.frame=s.frames[1]
s:saveAs(app.params.output or id.."/"..(past and "past" or view)..".aseprite")
print(("DRAWN %s %d cels %d frames"):format(view,#s.cels,frame))
