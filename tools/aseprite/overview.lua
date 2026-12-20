-- Optional review plates from the reopened master, including hand edits.
-- Pose cells stay transparent. The stool, light and floor belong only to
-- the presentation board, never to the character sheet.
return function(spec,base,tags,composite)
  local settings=spec.overview
  local function rgba(n)
    return app.pixelColor.rgba(n>>16,(n>>8)&255,n&255,255)
  end
  local function box(im,x,y,w,h,c)
    local ink=rgba(c)
    for u=x,x+w-1 do
      for v=y,y+h-1 do im:drawPixel(u,v,ink) end
    end
  end
  local function pose(name,i)
    local tag=assert(tags[name],name)
    local cell=tag.fromFrame.frameNumber+i-1
    assert(i>0 and cell<=tag.toFrame.frameNumber,name)
    return composite(cell,1)
  end
  local w,h=spec.width,spec.height
  local strip=Image(#settings.poses*w,h,ColorMode.RGB)
  local board=Image(#settings.poses*(w+3)+3,h+14,ColorMode.RGB)
  board:clear(rgba(0x15141f))
  local floor=7+spec.foot[2]
  for j,shot in ipairs(settings.poses) do
    local im=pose(shot[1],shot[2])
    strip:drawImage(im,Point((j-1)*w,0))
    local x=3+(j-1)*(w+3)
    local cx=x+spec.origin[1]
    local warm=j==2 or j==3
    local wall=warm and 0x633e3b or 0x354251
    local seam=warm and 0x503039 or 0x293341
    local lit=warm and 0x845144 or 0x445664
    box(board,x,3,w,h+8,wall)
    for u=4,w-5,12 do
      box(board,x+u,3,1,floor-17,seam)
      box(board,x+u+1,3,1,floor-17,lit)
    end
    box(board,x,3,w,2,seam)
    box(board,x,6,w,1,lit)
    box(board,x,floor-17,w,3,seam)
    box(board,x,floor-14,w,3,0x292336)
    box(board,x,floor-11,w,15,0x453948)
    for n=0,2 do
      box(board,x,floor-11+6*n,w,1,0x2b2434)
      box(board,x+3+7*n,floor-10+6*n,12,1,0x5a4550)
    end
    box(board,x,floor+4,w,4,0x2b2434)
    local accent=warm and 0xffb06b or 0x9bc1c2
    box(board,x+4,10,9,1,accent)
    for k=0,j-1 do box(board,x+4+2*k,12,1,1,accent) end
    box(board,cx-18,floor-1,37,4,0x292334)
    box(board,cx-20,floor,41,2,0x292334)
    if shot[3]=="stool" then
      local left=cx-15
      for _,u in ipairs({left+2,left+18}) do
        box(board,u,floor-23,4,24,0x201928)
        box(board,u+1,floor-22,2,21,0x72403a)
      end
      box(board,left,floor-25,24,5,0x231928)
      box(board,left+1,floor-24,22,3,0x924d3a)
      box(board,left+1,floor-24,22,1,0xd58c53)
    end
    board:drawImage(im,Point(x,7))
  end
  strip:saveAs(base.."transparent.png")
  board:resize(board.width*4,board.height*4)
  board:saveAs(base.."lineup.png")

  if not settings.faces then return end
  -- Use the script's label order. Exclude alternate poses of the same face.
  local faces={}
  for _,name in ipairs(spec.extra) do
    local key=name.."_"..settings.faces
    local i=spec.distinct_expressions[key]
    if i then faces[#faces+1]=pose(key,i) end
  end
  assert(#faces>0,"No face posters")
  local sheet=Image(6*37+2,math.ceil(#faces/6)*32+2,ColorMode.RGB)
  sheet:clear(rgba(0x191520))
  for i,im in ipairs(faces) do
    local x,y=2+(i-1)%6*37,2+((i-1)//6)*32
    box(sheet,x,y,35,30,i<=#faces/2 and 0x604040 or 0x354251)
    local crop=Image(im,Rectangle(spec.origin[1]-17,spec.origin[2]-1,35,30))
    sheet:drawImage(crop,Point(x,y))
  end
  sheet:resize(sheet.width*4,sheet.height*4)
  sheet:saveAs(base.."expressions.png")
end
