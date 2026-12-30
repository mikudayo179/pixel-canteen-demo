-- Re-open the layered masters. Keep one source of truth for events, timing and pivots.
local orders={"luwen","shuichi","minato","mei","han"}
local index={}
local function ink(hex) return app.pixelColor.rgba(hex>>16,(hex>>8)&255,hex&255,255) end
local board=Image(400,190,ColorMode.RGB)
local function preview(sprite,action,x,y)
  local tag
  for _,v in ipairs(sprite.tags) do if v.name==action then tag=v end end
  assert(tag,action)
  local pose=Image(sprite.spec)
  pose:drawSprite(sprite,tag.fromFrame.frameNumber)
  board:drawImage(pose,Point(x+(80-pose.width)//2,y+91-pose.height))
end
for j,id in ipairs(orders) do
  local handle=assert(io.open("../../assets/characters/"..id.."/atlas.json","r"))
  local base=json.decode(handle:read("a")).side
  handle:close()
  local s=assert(app.open(id.."/past.aseprite"))
  local w,h=s.width,s.height
  assert(w==base.cell[1] and h==base.cell[2] and #s.layers>=8,id)
  local first={}
  local count=0
  for _,tag in ipairs(s.tags) do
    local clip=assert(base.clips[tag.name],tag.name)
    local start=tag.fromFrame.frameNumber
    assert(not first[tag.name] and tag.toFrame.frameNumber-start+1==#clip.cells,tag.name)
    first[tag.name]=start-1
    for i,ms in ipairs(clip.ms) do
      assert(math.floor(s.frames[start+i-1].duration*1000+.5)==ms,tag.name.." timing")
      count=count+1
    end
  end
  assert(count==#s.frames and first.idle_right,id)
  index[id]=first
  local sheet=Image(w*16,h*math.ceil(count/16),ColorMode.RGB)
  for i=0,count-1 do
    local cell=Image(s.spec)
    cell:drawSprite(s,i+1)
    local r=cell:shrinkBounds()
    assert(r.width>0 and r.x>0 and r.y>0 and r.x+r.width<w and r.y+r.height<h,id.." clipped "..i)
    sheet:drawImage(cell,Point(i%16*w,i//16*h))
  end
  sheet:saveAs("../../assets/characters/"..id.."/past.png")
  local x=(j-1)*80
  for y=2,188 do
    local tone=y<92 and 0x292838 or 0x3a3040
    if y==86 or y==181 then tone=0x594554 end
    if y==91 or y==92 then tone=({0x799db9,0x899aaf,0xd58b50,0xba5f6e,0x86aca9})[j] end
    for u=x+2,x+78 do board:drawPixel(u,y,ink(tone)) end
  end
  local current=assert(app.open(id.."/side.aseprite"))
  preview(current,"idle_right",x,0)
  preview(s,"idle_right",x,95)
  print(("PAST %s %d frames %d clips %d layers"):format(id,count,#s.tags,#s.layers))
  current:close()
  s:close()
end
board:resize(1200,570)
board:saveAs("../../docs/flashbacks/lineup.png")
local output=assert(io.open("../../assets/characters/flashbacks.json","w"))
output:write(json.encode(index).."\n")
output:close()
print('PAST_EXPORT_PASS')
