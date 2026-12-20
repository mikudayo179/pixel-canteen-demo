-- Generate all previews in one batch. Only enlarge the selected frames, never
-- the whole acting library. Read the reopened master, including hand edits.
local id,view=app.params.character,app.params.view
local spec=dofile("read_view.lua")(id,view)
local source=assert(app.sprite)
local base="../../docs/"..id.."/"..view.."-"
local w,h=source.width,source.height
local function composite(i,k)
  local im=Image(source.spec)
  im:drawSprite(source,i)
  if k>1 then im:resize(w*k,h*k) end
  return im
end
for _,k in ipairs({1,4}) do composite(1,k):saveAs(base..k..".png") end
local tags={}
for _,tag in ipairs(source.tags) do tags[tag.name]=tag end
-- A prop left in the room must not include the hand holding it. Export its
-- original layer at native resolution from the handoff frame, including edits.
for name,prop in pairs(spec.detached or {}) do
  local clip=assert(tags[prop.tag],prop.tag)
  -- An object may change shape before release (e.g. an open ledger).
  local i=clip.fromFrame.frameNumber+(prop.sample or prop.step)-1
  assert(i>=clip.fromFrame.frameNumber and i<=clip.toFrame.frameNumber)
  local im=Image(source.spec)
  for _,layer in ipairs(source.layers) do
    if layer.name==prop.layer then
      local cel=assert(layer:cel(i),prop.layer)
      im:drawImage(cel.image,cel.position)
    end
  end
  local r=prop.rect
  local bounds=im:shrinkBounds()
  -- Existing crops can include transparent padding for a grip/hook anchor.
  assert(bounds.x>=r[1] and bounds.y>=r[2] and bounds.x+bounds.width<=r[1]+r[3]
         and bounds.y+bounds.height<=r[2]+r[4],
         "Check detached crop "..name)
  local crop=Image(im,Rectangle(r[1],r[2],r[3],r[4]))
  assert(not crop:isEmpty(),name)
  crop:saveAs("../../assets/characters/"..id.."/"..name..".png")
end
for _,name in ipairs(spec.preview) do
  local clip=assert(tags[name],name)
  local first,last=clip.fromFrame.frameNumber,clip.toFrame.frameNumber
  local out=Sprite(w*4,h*4,ColorMode.RGB)
  for i=first,last do
    local n=1+i-first
    if n>1 then out:newEmptyFrame() end
    out.frames[n].duration=source.frames[i].duration
    out:newCel(out.layers[1],n,composite(i,4),Point(0,0))
  end
  out:saveCopyAs(base..name..".gif")
  out:close()
end
if spec.overview then
  dofile("overview.lua")(spec,base,tags,composite)
end
print("PREVIEWS "..view.." "..#spec.preview)
