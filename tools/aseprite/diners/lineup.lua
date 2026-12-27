-- The first two rows use the same grid. The third is a counter-height
-- silhouette check in grayscale. No changes are saved to the open masters.
local guests={}
for id,color in app.params.guests:gmatch("([%w_]+)=(%x+)") do
  table.insert(guests,{id=id,coat=tonumber(color,16)})
end
local poses={}
for name,n in (app.params.poses or ""):gmatch("([%w_]+):(%d+)") do
  table.insert(poses,{name.."_right",tonumber(n)})
end
local width=68*#guests+8
local board=Image(width,242,ColorMode.RGB)
local function rgb(c)
  return app.pixelColor.rgba(c>>16,(c>>8)&255,c&255,255)
end
local function rect(x,y,w,h,c)
  local ink=rgb(c)
  for v=y,y+h-1 do for u=x,x+w-1 do board:drawPixel(u,v,ink) end end
end
local digits={"75557","26227","71747","71717","55711","74717","74757","71111","75757","75717"}
local function number(x,y,n)
  local rows=digits[n%10+1]
  for v=0,4 do for u=0,2 do
    if (tonumber(rows:sub(v+1,v+1)) & (4>>u))~=0 then rect(x+u,y+v,1,1,0xf5d6a7) end
  end end
end
rect(0,0,width,242,0x171724)
for i,g in ipairs(guests) do
  local s=assert(app.open(g.id.."/side.aseprite"))
  local function pose(name,step)
    for _,tag in ipairs(s.tags) do
      if tag.name==name then
        local image=Image(s.spec)
        image:drawSprite(s,tag.fromFrame.frameNumber+(step or 1)-1)
        return image
      end
    end
    error(name)
  end
  local x=38+(i-1)*68
  local row=poses[i] or {"wait_right",1}
  local full,seat=pose("idle_right"),pose(row[1],row[2])
  rect(x-32,5,64,98,0x353345)
  rect(x-32,5,64,2,g.coat)
  number(x-28,11,i//10)
  number(x-24,11,i)
  rect(x+19,11,9,5,g.coat)
  rect(x-32,90,64,13,0x473949)
  rect(x-32,91,64,1,0x71525a)
  rect(x-18,97,36,2,0x231f30)
  board:drawImage(full,Point(x-40,12))
  rect(x-32,106,64,85,0x593c40)
  rect(x-32,132,64,42,0x3c2732)
  for j=-27,30,8 do rect(x+j,137,2,31,0x56343b) end
  rect(x-32,128,64,3,0xe38b53)
  rect(x-32,128,64,1,0xffce8a)
  rect(x-32,132,64,2,0x934635)
  rect(x-32,174,64,17,0x382c3b)
  rect(x-32,176,64,1,0x735253)
  local u=x-((row[1]=="split_right" or row[1]=="tapcash_right" or row[1]=="waterline_right") and 5 or 0)
  if (app.params.stools=="mixed" and (row[1]=="me_right" or row[1]=="watchbus_right" or row[1]=="tapcash_right" or row[1]=="waterline_right")) or app.params.stools=="all" or row[1]=="wait_right" or row[1]=="split_right" then
    rect(u-12,161,24,5,0x321f2a)
    rect(u-11,161,22,3,0xa44d3f)
    rect(u-10,160,20,1,0xde7251)
    rect(u-2,166,4,21,0x191927)
    rect(u-1,167,1,19,0x917261)
    rect(u-10,186,20,2,0x191927)
    rect(u-10,179,22,1,0xc18d6c)
  end
  if row[1]=="tapcash_right" then
    rect(u+15,146,22,8,0x231d2d)
    rect(u+16,147,21,6,0xbf7142)
    rect(u+16,147,21,1,0xf3bf78)
    rect(u+25,154,4,32,0x3d2833)
  elseif row[1]=="waterline_right" then
    rect(u+15,144,22,8,0x231d2d)
    rect(u+16,145,21,6,0xbf7142)
    rect(u+16,145,21,1,0xf3bf78)
    rect(u+25,152,4,34,0x3d2833)
    rect(u+18,140,7,6,0x568a90)
    rect(u+18,141,7,1,0xd0edde)
  elseif row[1]=="split_right" then
    rect(u+15,147,21,8,0x1f1920)
    rect(u+16,148,20,5,0xbb764e)
    rect(u+16,148,20,1,0xffd58b)
    rect(u+24,155,4,33,0x2b2030)
  elseif row[1]=="note_right" then
    rect(x-13,155,26,5,0x955450)
    rect(x-12,160,3,27,0x232334)
    rect(x+9,160,3,27,0x232334)
  end
  board:drawImage(seat,Point(u-40,103))
  rect(x-32,194,64,43,0x414151)
  for v=0,37 do for u=10,70 do
    local z=seat:getPixel(u,v+(((app.params.stools=="mixed" and row[1]=="measure_right") or (i>=4 and #poses>0 and app.params.stools~="mixed" and app.params.stools~="all")) and 21 or 6))
    if app.pixelColor.rgbaA(z)>0 then
      local l=(app.pixelColor.rgbaR(z)*3+app.pixelColor.rgbaG(z)*6+app.pixelColor.rgbaB(z))//10
      board:drawPixel(x+u-40,196+v,app.pixelColor.rgba(l,l,l,255))
    end
  end end
  rect(x-32,234,64,1,0xb2a7a1)
  s:close()
end
local out=Image(width*3,board.height*3,ColorMode.RGB)
for px in out:pixels() do px(board:getPixel(px.x//3,px.y//3)) end
out:saveAs(app.params.output or "../../docs/diners/lineup.png")
print("LINEUP "..#guests)
