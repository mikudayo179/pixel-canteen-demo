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
print("PREVIEWS "..view.." "..#spec.preview)
