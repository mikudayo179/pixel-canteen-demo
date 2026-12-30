local art={
  layers={"Case","Back swing","Far leg","Near leg","Canvas","Belt","Poncho","Reflector","Repairs",
    "Face","Stubble","Expression","Hair","Receiver","Signal","Far arm","Near arm","Palm","Alloy","Tape","Utensils","Parcel"},
  order={"idle","enter","drag","leave","sit","rise","wait","speak","arrival","hello","ready","talk","carry","bye","unload","hoist","inspect","signal","knock","flex","cheek","indicate","eat","taste","spoon","finish","parcel"}
}
local face=dofile("tao/face.lua")
local stool=dofile("stool.lua")
local function round(f) return math.floor(f+.5) end
-- Local x points to the back. Use a second local frame for turns at the stool.
local function flip(p)
  local f={layer=p.layer,right=not p.right}
  function f.dot(c,x,y) p.dot(c,-x,y) end
  function f.box(c,x,y,w,h) p.box(c,-x-w+1,y,w,h) end
  function f.line(c,x,y,u,v,r) p.line(c,-x,y,-u,v,r) end
  function f.stamp(x,y,rows)
    for i,row in ipairs(rows) do p.stamp(-x-#row+1,y+i-1,{row:reverse()}) end
  end
  return f
end
local soles={
  flat={"....kTUUUVUk","....knoonnok","...kopnoohok","..kpophoonok",".kphoooonnok","knnnoonnmmmk","kmmmmmmmmmmk","kaaaaaakkbkk","kkkkkkkkkkkk"},
  heel={"...kTUUUUVk","..kopnoohok",".khpohoonok","kphooooonnok","koonnoonnnnk","knmmmnonnmmk","kakkmmmmmmmk",".kkkkaaakbkk",".....kkkkkkk"},
  roll={"....kTUUVUUk","...kpoohonok","...kpopnoopk","..khohooonnk","..kpooonnmk",".kpoonnmmk","knonnmmkk","knnmmkk","kaakk","kkk"},
  toe={"....kTUUUUk","...kpopnohk","...khooohok","..koohpoonk","..khpoonnmk",".kpooonmmk",".koonnmmk","knnnmmkk","knnmmk","kmaak","kakk","kkk"},
  front={"..kTUUUUk","..kopppok","..kohonok","..kpohpok",".kpooooonk",".khponnnnk",".knnnnnmmk",".kaaakaakk",".kkkkkkkkk"}
}
local function leg(p,near,hx,hy,kx,ky,x,y,shape)
  p.layer(near and "Near leg" or "Far leg")
  local shade,lit=near and "U" or "T",near and "V" or "U"
  local function contour(c,r)
    p.line(c,hx,hy,kx,ky,r+1)
    p.line(c,kx,ky,x,y-7,r)
  end
  contour("k",5)
  contour(shade,4)
  p.line(lit,hx-2,hy,kx-3,ky,1)
  p.line(lit,kx-3,ky,x-3,y-9,1)
  p.line("T",kx+3,ky,x+3,y-9)
  p.line("a",x-5,y-9,x+5,y-9)
  p.line(lit,x-4,y-8,x+2,y-8)
  if near then
    p.stamp(kx-4,ky-3,{"VWWWVVV","VUUUUTV","WUUUUTV","VUUVVTV","TUTTUTT"})
    p.line("T",hx-3,hy+2,kx,ky-5)
  end
  for i,row in ipairs(soles[shape or "flat"]) do
    p.stamp(x-7,y-#soles[shape or "flat"]+i,{near and row or row:gsub("[hpon]",{h="p",p="o",o="n",n="m"})})
  end
end

-- A rust canvas jacket shows through the overlapping rain film. Keep the
-- collar thick, the belly rounded, and stop the apron clear of the boots.
local function torso(p,x,y,seated,hem)
  local bottom=seated and 50 or 52+y
  p.layer("Canvas")
  for h=0,bottom-21-y do
    local row=21+y+h
    local a=x-math.min(14,8+2*h)-math.min(2,h//9)+math.max(0,h-21)//2
    local b=x+math.min(14,8+2*h)-math.max(0,h-20)//2
    p.box("k",a,row,b-a+1,1)
    if row<bottom then
      p.box("m",a+1,row,b-a-1,1)
      p.box("n",a+2,row,b-a-5,1)
      p.box("o",a+3,row,math.max(1,7-h//7),1)
    end
  end
  p.stamp(x-9,y+21,{"krrssssssrqk","kUrrsssrqbbk","kVUqrrrqVUbk","kUVVUUVVUbk","kkUUUVUUbk"})
  p.line("m",x-7,y+26,x-9,y+40)
  p.line("p",x-6,y+26,x-8,y+40)
  for h=30,40,4 do p.stamp(x-9,h+y,{"ag","mn"}) end
  p.stamp(x-5,y+35,{"ppooono","onmnnno","onmngnm","onmmnmm","nmmmnmm"})
  p.layer("Belt")
  local belt=seated and 42 or 41+y
  p.box("k",x-14,belt,27,5)
  p.box("a",x-13,belt+1,25,3)
  p.stamp(x-11,belt,{"giiiiig","gTaaagi","gTggagi","gnnnnog","mmmmmmn"})
  p.stamp(x-2,belt-2,{"..ko..kZk",".kphkkbok",".kookkook","kkkkkkkkkk","kphppohppok","kppoolooonk","konnilnignk","knnnmlnnmnk","konnnmnonmk","kpponmonnnk","kmmnnmmnmmk",".kkkkkkkkk"})
  p.stamp(x+9,belt-1,{"kppook","khpoik","konngk","konnmk","knnnmk","kmmmk",".kkk"})
  p.layer("Poncho")
  for h=0,22 do
    local row=y+19+h
    local w=math.min(19,9+h*2)
    local split=x-4-h//4
    local left=x-w+math.max(0,h-13)//2
    local right=x+w+(hem or 0)*h//22
    local lo,hi=split-1-h//6,split+1+h//5
    for i=left+1,right-1 do
      local t=math.abs(i-split)
      local edge=14+t//5+math.min(3,t//7)
      if (i<lo or i>hi) and h<=edge then
        local color=h==edge and "k" or h>edge-2 and "A" or t>20 and "B" or t>12 and "C" or "D"
        p.dot(color,i,row)
        if h<edge-2 then
          if (i==hi+1 or i==lo-1) then p.dot("E",i,row) end
          if i==hi+3 or i==hi+4 then p.dot("C",i,row) end
          local stripe=h-math.max(0,t-5)//5
          if stripe>=8 and stripe<=11 then
            p.layer("Reflector")
            p.dot(({"O","Q","P","O"})[stripe-7],i,row)
            if stripe==9 and i%7<2 then p.dot("R",i,row) end
            p.layer("Poncho")
          end
        end
      end
    end
    if h<=15 then p.dot("k",left,row) end
    if h<=19 then p.dot("k",right,row) end
  end
  p.stamp(x-15,y+17,{
    "..........kkkkkkkkkkkkkkkkkk",".....kkkkkDDDEFFEEEDDDDCCCCBk",
    "..kkkCCBBAAAAABBCCDDEEDDBBBBAk","kkDEDCBBArrrqkrqBAAABBCCCBBAk",
    "kDEEDDBBBkrrrqAAABBCCCCCBBAk","kCDEEDDCCCkaABCCDDDEEEDDCAk",
    ".kBBCCDDCBAACDDEEFFFEDCAAk","..kABBBBAABDEEFDDDDCCAkk",
    ".....kkAAkBCDCBBBAAkkk",".........kAAABBkkk","..........kAk"})
  -- Triangular rain flaps fall past each elbow. A slanted, sewn-on piece
  -- of denim catches the light on the near panel.
  for i=0,21 do
    local left=x+2+i//3
    local right=x+15+i//4+(hem or 0)
    local w=right-left
    local row=y+30+i
    if not seated or row<=47 then
      if i<4 then
        p.box("C",left,row,w,1)
      else
        p.box("k",left,row,w,1)
        if i<=20 then p.box("B",left+1,row,w-2,1) end
        if i<=19 then p.box("C",left+1,row,math.min(4,w-2),1) end
      end
      if i<6 then p.dot("E",left,row) end
      if i>=14 and i<=16 then
        p.layer("Reflector")
        p.box(({"O","P","Q"})[i-13],left+1,row,w-2,1)
        p.layer("Poncho")
      end
    end
  end
  p.stamp(x-10,y+24,{"ABBBACDD","kAABADFG","..kABDDE","...kgABC","...kikBB","....kABB"})
  p.layer("Repairs")
  p.stamp(x+1,y+24,{"aZYYa","ZXXYY","YYZgY","aYYXa"})
  p.stamp(x-15,y+32,{"g.n","n.g","g.n"})
end

local function sleeve(p,near,x,y,ex,ey,hx,hy,back,raised)
  p.layer(back and "Back swing" or near and "Near arm" or "Far arm")
  local sx=x+(near and 12 or -12)
  local sy=y+26
  local dx,dy=hx-ex,hy-ey
  local dist=math.max(1,math.abs(dx),math.abs(dy))
  local ux,uy=dx/dist,dy/dist
  local wx,wy=hx-round(ux*4),hy-round(uy*4)
  local function base(c,r)
    p.line(c,sx,sy,ex,ey,r+1)
    p.line(c,ex,ey,wx,wy,r)
  end
  local function band(c,d,r)
    local a,b=wx+round(ux*d),wy+round(uy*d)
    local i,j=round(uy*r),round(ux*r)
    p.line(c,a-i,b+j,a+i,b-j)
  end
  local function forearm()
    p.line(near and "p" or "o",ex-2,ey,wx-2,wy,1)
    band("a",-2,4)
    band(near and "V" or "U",-1,4)
    band("a",0,4)
    band(near and "o" or "n",-5,3)
    band(near and "p" or "o",-6,2)
  end
  base("k",5)
  base(near and "n" or "m",4)
  if not raised then forearm() end
  local rain=near and "D" or "C"
  for i=0,12 do
    local cx=round(sx+(ex-sx)*i/15)
    local v=sy-4+i
    local w=math.min(6,3+i)
    p.box("k",cx-w,v,w*2+1,1)
    if i<12 then
      p.box("B",cx-w+1,v,2*w-1,1)
      p.box(rain,cx-w+1,v,2*w-4,1)
      if i==1 or i==2 then p.box("E",cx-w+2,v,w,1) end
      if i>=6 and i<10 then
        p.box(({"O","Q","P","O"})[i-5],cx-w+1,v,2*w-1,1)
        if i==7 then p.box("R",cx-w+2,v,3,1) end
      end
      if i==10 then p.box("A",cx-w+1,v,2*w-1,1) end
    end
  end
  if raised then
    -- Keep the bent forearm in front of the poncho, from elbow to taped hand.
    p.line("k",ex,ey,wx,wy,5)
    p.line(near and "n" or "m",ex,ey,wx,wy,4)
    forearm()
  end
  if near then p.stamp(sx-2,sy-1,{"agYgXa","ZXYYXa","gYXgXa"}) end
end

local function palm(p,hx,hy,pose,back)
  p.layer(back and "Back swing" or "Palm")
  local shapes={
    rest={".krsrkk","ktsstsrk","kutsstsk","kssrttsk","krstsrrk",".krstrqk","..krrqk","...kkk"},
    grip={".kkkkk","ksutttk","kutsrssk","kssrsstk","krrstsrk",".krrsrk","..kkkk"},
    offer={".ksrrkk","kttttrrkk","ksttsttsrk","krrsssrrqk",".krrrrqqk","..kkkkkk"},
    point={".....kkk","kkkkksstk","ksttttttsk","krrrsstssk","..kkkttsrk",".....krrk","......kk"}
  }
  p.stamp(hx-4,hy-3,shapes[pose or "rest"])
end
-- A broad salvaged palm, an off-colour replacement knuckle and fabric tape.
local function alloy(p,hx,hy,pose,back)
  p.layer(back and "Back swing" or "Alloy")
  local shapes={
    rest={"..kkkkkkkk","..kZZYYZXk",".kYMNNMZZXk",".kZMMYMMZYk","kYZMZXZYZXXk","kZXYMMZYXXYk","kMYXXXXZXXZk","kZkkMYMZYXZk",".kkkZYZYZXk","...kMXMYZk","...kZkMXZk","....kkXkk","......k"},
    grip={"..kkkkkkkk",".kXMZYYZXk","kYZNMMZXXYk","kMMXYMMYXXZk","kZXYMMYYXZZk",".kkXYYZXXXk",".kZMXMZMZXk",".kYZYZYZYXk","..kXkXkXkk","...kkkkkk"},
    offer={"......kkk",".....kMZZk","kkkkkZYZZXk","kZMZMZMMZYXk","kZZXZMYMMZXk","kMXMZYZZYZXk",".kYZXMZYXXk","..kkZYXYYk","....kkkkk"},
    point={"......kkk","kkkkkkYZZk","kMZMZMMYZYk","kYXZYYZZYZXk",".kkkkMZMZXXk","....kZYZYYXk","....kMZMZXXk",".....kkkkkk"}
  }
  local s=shapes[pose or "rest"]
  local x,y=hx-6,hy-4
  p.stamp(x,y,s)
  p.layer(back and "Back swing" or "Tape")
  if pose=="offer" or pose=="point" then
    p.stamp(x+2,y+2,{"gI","ig",pose=="offer" and "ig" or "..",pose=="offer" and "gI" or ".."})
  else
    p.stamp(x+3,y+5,{"...Igi",".iIigg","...gI"})
  end
  p.stamp(x+7,y+2,{"oQ","n"})
end
local function arm(p,near,x,y,v,back)
  sleeve(p,near,x,y,v[1],v[2],v[3],v[4],back)
  if near~=p.right then alloy(p,v[3],v[4],v[5],back) else palm(p,v[3],v[4],v[5],back) end
end
local function standing(p,x,y)
  leg(p,false,-5,46,-7,60,-8,79)
  leg(p,true,5,46,6,60,8,79)
  torso(p,x,y)
end
local function idle(p,n)
  local y=n==2 and 1 or 0
  standing(p,0,y)
  face(p,-1,1+y,n==3 and "blink" or "grin","smile")
  arm(p,false,0,y,{-17,38+y,-18,49+y})
  arm(p,true,0,y,{17,38+y,15,49+y})
end
-- The kit is a padded, portable salvage case. Small rollers, top rail,
-- crossed-out property marks, two sticker colours and a stitched pocket.
local function kit(p,cx,bottom,worn,pull)
  p.layer("Case")
  local w=worn and 17 or 23
  local x=cx-w//2
  local y=bottom-28
  if pull then
    p.line("k",x+1,y+2,pull[1],pull[2],2)
    p.line("d",x+1,y+2,pull[1],pull[2],1)
    p.line("b",x+2,y+2,pull[1]+1,pull[2])
  else p.stamp(cx-4,y-3,{"..kkkkkk",".kYMMMMYk",".kZkkkkZk",".kYkkkkYk"}) end
  for i=0,25 do
    local d=(i==0 or i==25) and 2 or (i==1 or i==24) and 1 or 0
    p.box("k",x+d,y+i,w-2*d,1)
    if i>0 and i<25 then
      p.box("a",x+d+1,y+i,w-2*d-2,1)
      if i<23 then
        p.box("X",x+d+2,y+i,w-2*d-6,1)
        p.box("Y",x+w-d-5,y+i,3,1)
      end
    end
  end
  p.box("Z",x+3,y+2,w-6,1)
  p.box("a",x+1,y+8,w-2,2)
  p.box("b",x+1,y+20,w-2,1)
  p.stamp(x+w-11,y+4,{"fffggggg","fXfgXggg","fXXgggii","ggggiiig"})
  p.stamp(x+w-6,y+7,{"kggk","kQPk","kOnk","kkkk"})
  p.stamp(x+w-13,y+12,{"..gigi","igffgg","gmmgog","gffggo","gggiig"})
  p.stamp(x+w-7,y+16,{"JMMY","YJZJ","YJZY",".ZZY"})
  if not worn then
    p.stamp(x-1,y+10,{"kkkkkkkk","kobooook","kgpgpgpk","koonnnnk","konkknnk","knnnmonk","koomnoak","kmmmmmak",".kkkkkk"})
    p.stamp(x+2,y+4,{"PPQPo","oPoOo","POQOo"})
  end
  for _,u in ipairs({x+2,x+w-7}) do
    p.stamp(u,y+23,{"kaZYk","kabbk","kabbk","kVbkk","kacbk",".kkk"})
  end
end

local function strap(p,x,y)
  p.layer("Repairs")
  p.line("k",x+7,y+22,x-10,y+42,2)
  p.line("m",x+7,y+22,x-10,y+42,1)
  p.line("o",x+6,y+22,x-11,y+42)
  p.stamp(x-2,y+29,{"gggi","gmmg","gngg","ggg"})
end
local function dressed(p,mode,x,y)
  if mode=="" then
    leg(p,false,-5,48,-16,50,-14,70)
    leg(p,true,4,49,-4,50,-1,70)
    torso(p,x,y,true)
    kit(p,30,79)
  else
    standing(p,x,y)
    if mode=="stand_" then kit(p,30,79)
    elseif mode=="door_" or mode=="pack_" then
      kit(p,21,51+y,true)
      strap(p,x,y)
    end
  end
end
local function hands(p,mode,x,y,far,near)
  local sit=mode==""
  local pack=mode=="door_" or mode=="pack_"
  arm(p,false,x,y,far or (sit and {-19,39,-16,43,"grip"} or {-17,38+y,-18,49+y}))
  arm(p,true,x,y,near or (sit and {15,40,3,43,"offer"} or pack and {14,36+y,4,30+y,"grip"} or {17,38+y,15,49+y}))
end
local function rest(p,mode,n,speak)
  local y=(mode=="" and 3 or 0)+(n==2 and 1 or 0)
  dressed(p,mode,0,y)
  face(p,-1,1+y,speak and (n==2 and "kind" or "open") or n==3 and "blink" or "grin",
       speak and ({"part","talk","open","smile"})[n] or "smile")
  hands(p,mode,0,y)
end

-- Shorter, planted steps under a load. Arm phases follow the opposite boot.
local feet={
  {-10,0,-8,61,"heel"},{-7,0,-7,61},{-5,0,-5,61},{-2,0,-3,60},
  {1,0,-1,60},{3,0,1,60},{6,0,3,61},{9,0,4,61,"roll"},
  {11,4,5,61,"toe"},{10,6,4,61,"toe"},{9,7,1,60,"toe"},{7,7,-1,60,"toe"},
  {3,6,-4,60,"roll"},{-2,4,-7,60,"roll"},{-6,3,-9,60},{-9,1,-9,60,"heel"}
}
local swing={5,5,4,2,1,-1,-3,-5,-6,-6,-5,-4,-2,-1,2,4}
local function walk(p,action,n)
  local towing=action=="drag"
  local phase=(n-1)%8+1
  local bob=({0,1,1,0,0,-1,-1,0})[phase]
  local hem=({1,0,0,-1,-1,0,0,1})[phase]
  local x=phase>=6 and -2 or -1
  for _,near in ipairs({false,true}) do
    local i=near and n or (n+7)%16+1
    local step=feet[i]
    leg(p,near,near and 3 or -3,45+bob,step[3],step[4],step[1],79-step[2],step[5])
    local arc=swing[i]
    local side=near and 1 or -1
    if towing and near then
      arm(p,true,x,bob,{16,36+bob,21,46+bob,"grip"})
      kit(p,31,79,false,{21,46+bob})
    else
      local wx=side*9+arc
      if not near and p.right then wx=wx-3 end
      -- The far arm swings behind the rain film. The palm stays visible
      -- beyond the front edge where it moves clear of the body.
      arm(p,near,x,bob,{side*12+round(arc*.5),37+bob,wx,49+bob-math.abs(arc)//3},not near)
    end
  end
  torso(p,x,bob,false,hem)
  if not towing then kit(p,20,51+bob,true) strap(p,x,bob) end
  face(p,-2,1+bob,"open","smile")
end

-- The trailing kit rolls through behind him as he pivots on the far boot.
-- Entering from the left, the final right-facing stride ends on local +4.
local function change_seat(p,action,n)
  if action=="rise" and n==1 or action=="sit" and n==22 then
    rest(p,"",1,false)
    return
  end
  local t=stool(action,n)
  local a,b=t.near,t.far
  local sit=action=="sit"
  local x,y=t.x,t.y
  local c=30
  if sit and n<=11 then
    c=({-30,-28,-25,-21,-15,-8,0,8,16,23,28})[n]
    local function blend(v,w) return round(v+(w-v)*(n-1)/10) end
    a.ankle=blend(-7,6)
    b.ankle=blend(3,-5)
    a.knee=blend(1,-5)
    b.knee=blend(3,-14)
    x=blend(1,-2)
  end
  local endrise=not sit and n>=11
  if endrise then
    a.ankle=6+math.min(2,(n-10)//2)
    b.ankle=-7-(n>=13 and 1 or 0)
  end
  if sit and n<=3 then
    local f=flip(p)
    leg(f,false,-3,45,-b.knee,b.bend,-b.ankle,b.sole)
    leg(f,true,3,46,-a.knee,a.bend,-a.ankle,a.sole,a.shoe)
  else
    leg(p,false,-5,t.hip-1,b.knee,b.bend,b.ankle,b.sole,sit and n<=6 and "front" or nil)
    leg(p,true,4,t.hip,a.knee,a.bend,a.ankle,a.sole,sit and n<=8 and "front" or nil)
  end
  if sit and n<5 then
    local f=flip(p)
    torso(f,-x,y)
    face(f,n<3 and -1 or 0,1+y,n<3 and "open" or "side","rest")
    arm(f,true,-x,y,{15,36+y,22-n,46,"grip"})
    arm(f,false,-x,y,{-16,38+y,-13-n,47+y})
    kit(f,-c,79,false,{22-n,46})
    return
  end
  local dip=t.lean>6 and t.lean<15
  local head=t.head-1
  if sit and n<=9 then head=2-n//2 end
  torso(p,x,y,t.seated)
  face(p,head,y+1,sit and n==5 and "side" or dip and "down" or "grin",dip and "rest" or "smile")
  local far={math.min(-14,b.elbow-2),37+y,math.min(-12,b.hand-4),b.height,"grip"}
  local near={math.max(13,a.elbow),37+y,a.hand,a.height,"offer"}
  if sit and n<9 then
    far={-16,38+y,-17,46}
    near={16,38+y,17-(n-5),47,"rest"}
  elseif endrise then
    near={16,38+y,14,48,"rest"}
    far={-17,38+y,-18,49}
  end
  arm(p,false,x,y,far)
  arm(p,true,x,y,near)
  kit(p,c,79)
end

local function handle(p,key,n)
  if key=="unload" then
    local u=({0,1,3,6,10,15,20,24,27,28,28,28,28})[n]
    local y=math.min(4,u//5,(13-n))
    local x=-math.min(3,y)
    standing(p,x,y)
    kit(p,21+round(u*10/28),51+u,n<=4,n>7 and {21,46} or nil)
    if n<=3 then strap(p,x,y) end
    face(p,x-1,1+y,n<3 and "side" or n<11 and "down" or "open","rest")
    arm(p,false,x,y,{-17,38+y,-18,49+y})
    arm(p,true,x,y,{15,36+y,math.min(21,4+2*(n-1)),math.min(46,30+2*n),"grip"})
  else
    local u=({28,28,28,27,25,22,18,14,10,7,4,2,0,0,1,0})[n]
    local y=math.min(4,(n-1),u//4)
    local x=n<=6 and y or -y
    standing(p,x,y)
    kit(p,21+round(u*9/28),51+u,n>=10)
    if n>=11 then strap(p,x,y) end
    face(p,x-1,1+y,n<5 and "down" or n<10 and "focus" or n<13 and "blink" or n==14 and "side" or "kind",n<10 and "firm" or n<16 and "rest" or "smile")
    local v=({{15,49},{19,48},{22,47},{25,46},{25,44},{23,41},{22,37},{20,34},{18,31},{15,28},{11,26},{8,26},{5,27},{4,29},{4,30},{4,31}})[n]
    if n>=3 and n<=12 then
      p.layer("Case")
      p.line("k",v[1],v[2],21+round(u*9/28),24+u,2)
      p.line("o",v[1],v[2],21+round(u*9/28),24+u,1)
    end
    arm(p,true,x,y,{16,36+y,v[1],v[2],"grip"})
    arm(p,false,x,y,{-17,38+y,-18,49+y})
  end
end
local performances=dofile("tao/acting.lua")
local moves={
  still={{0,0,0,0,-1,0},{0,1,1,0,1,0}},
  lift={{0,-1,-1,0,0,-1},{0,0,-1,-1,0,0}},
  tilt={{0,1,1,-1,-2,-1},{0,1,0,-1,0,1}},
  lean={{0,-1,-2,-3,-2,-1},{0,0,1,2,2,1}},
  nod={{0,0,-1,-1,0,0},{0,1,2,3,1,0}},
  bounce={{0,0,1,2,1,0},{0,-1,0,-1,1,0}},
  bob={{0,1,0,-1,-2,0},{0,1,2,1,1,0}},
  back={{0,1,2,3,2,1},{0,-1,-1,0,0,0}},
  shake={{0,-1,1,2,-1,0},{0,1,0,1,0,0}}
}
local beats={
  tell={-12,32,"point"}, wave={3,23,"offer"}, palm={-9,37,"offer"},
  chin={-3,25,"grip"}, count={-14,29,"point"}, wrist={-6,31,"grip"},
  show={-11,34,"offer"}, fan={-5,26,"offer"}
}
local function perform(p,mode,key,n)
  local seq=assert(performances[key])
  local move=moves[seq[1]]
  local dx,dy=move[1][n],move[2][n]
  local x,y=round(dx*.5),(mode=="" and 3 or 0)+round(dy*.5)
  dressed(p,mode,x,y)
  local look,mouth=table.unpack(seq[n+2])
  face(p,dx-1,1+(mode=="" and 3 or 0)+dy,look,mouth)
  local beat=beats[seq[2]]
  local near,far
  if beat then
    local reach=({0,.34,.76,1,.57,0})[n]
    if seq[2]=="wrist" or seq[2]=="chin" then reach=({0,.4,.82,1,.92,.8})[n] end
    if mode=="door_" then
      local hx=round(-18+reach*(seq[2]=="wrist" and -3 or -6))
      local hy=round(49+reach*(beat[2]-49))
      far={-18,36+y,hx,hy,n<=1 and "rest" or n>=6 and "rest" or beat[3]}
    else
      local hx=mode=="" and 3 or mode=="pack_" and 4 or 15
      local hy=mode=="" and 43 or mode=="pack_" and 30 or 49
      local u,v=round(hx+reach*(beat[1]-hx)),round(hy+reach*(beat[2]-hy))
      near={round(15-(seq[2]=="wave" and 1 or 8)*reach),round(38-(40-v)*.3),u,v,
            reach>.15 and beat[3] or mode=="" and "offer" or mode=="pack_" and "grip" or "rest"}
    end
  end
  hands(p,mode,x,y,far,near)
end
-- Only the left ear has a receiver. At the threshold he glances back,
-- exposing the light for two short beats.
local function entrance(p,action,n)
  local show=action=="inspect"
  local y=n==4 and 1 or 0
  dressed(p,"door_",0,y)
  local back=not show and n>=3 and n<=8
  local look=show and ({"grin","down","focus","low","down","kind","focus","down","soft","grin"})[n]
    or ({"open","side","brow","alert","focus","blink","side","wary","side","brow","kind"})[n]
  local light=not show and (n==3 and 1 or n==4 and 2 or nil)
  local dx=back and 1 or -1
  face(back and flip(p) or p,dx,1+y,look,n<5 and "pause" or n<9 and "rest" or "smile",light)
  local q=show and ({{-18,49},{-20,46},{-22,43},{-23,38},{-23,34},{-22,32},{-21,32},{-20,35},{-19,41},{-18,46}})[n]
  hands(p,"door_",0,y,q and {-18,38+y,q[1],q[2],n<4 and "rest" or n==6 and "grip" or "offer"})
end
local gestures={
  knock={{3,43},{1,41},{-3,38},{-6,36},{-9,32},{-12,27},{-14,24},{-15,28},{-14,27},{-13,29},{-11,31},{-10,32}},
  flex={{3,43},{0,40},{-2,36},{-5,32},{-6,31},{-6,30},{-6,30},{-5,32},{-6,31},{-4,34},{-1,38},{3,42}},
  cheek={{3,43},{1,40},{-2,35},{-3,30},{-2,26},{0,24},{1,23},{0,25},{-3,29},{-1,36},{2,41}},
  indicate={{3,43},{-1,39},{-7,35},{-13,32},{-17,29},{-15,30},{-10,34},{-5,39},{1,43}}
}
local function gesture(p,key,n)
  local q=gestures[key][n]
  local look="down"
  local shape="offer"
  local lip="rest"
  if key=="knock" then
    look=({"grin","open","kind","down","focus","down","down","alert","sharp","side","rue","kind"})[n]
    if n>=8 then shape="grip" lip=n<=9 and "part" or "wry" end
  elseif key=="flex" then
    look=({"down","focus","down","low","down","focus","low","down","focus","soft","kind","grin"})[n]
    shape=({"offer","rest","grip","rest","offer","point","grip","point","offer","grip","rest","offer"})[n]
    lip=n<=8 and "firm" or "smile"
  elseif key=="cheek" then
    look=({"grin","brow","open","tease","side","rue","blink","tease","side","grin","kind"})[n]
    lip=n<6 and "rest" or "wry"
    shape=n>3 and n<9 and "point" or "grip"
  else
    look=({"focus","down","down","sharp","open","side","down","open","kind"})[n]
    shape=n>=3 and n<=7 and "point" or "offer"
  end
  local y=q[2]<33 and 4 or 3
  local x=key=="cheek" and 1 or key=="knock" and n>6 and -2 or 0
  dressed(p,"",x,y)
  face(p,x-1,y+1,look,lip)
  hands(p,"",x,y,nil,{math.max(3,round((q[1]+13)*.58)),math.max(33,round((q[2]+35)*.52)),q[1],q[2],shape})
end

-- The bowl belongs to the scene. The hand, spoon, chopsticks and short
-- strand of noodle belong to the animation, and wait for the actual serve.
local meals={
  eat={{-16,41,-19,31},{-17,36,-20,26},{-17,31,-21,20},{-16,28,-21,19},
       {-15,27,-16,20},{-14,26,-10,20},{-15,29,-15,24},{-16,34,-20,26},{-17,39,-20,29},{-16,42,-19,32}},
  taste={{-16,42,-19,31},{-17,37,-19,26},{-17,32,-21,21},{-16,29,-21,20},
         {-16,27,-17,21},{-15,26,-13,21},{-14,26,-10,21},{-15,27,-12,22},
         {-16,30,-17,24},{-17,35,-20,27},{-16,39,-19,28},{-16,42,-20,31}},
  spoon={{-15,42,-19,35},{-16,39,-20,31},{-17,36,-21,28},{-17,32,-21,24},
         {-17,31,-20,21},{-16,28,-20,19},{-17,29,-21,20},{-16,32,-21,23}}
}
local function meal(p,action,n)
  local v=meals[action][n]
  local hx,hy,tx,ty=table.unpack(v)
  local up=hy<31
  local y=up and 5 or hy<39 and 4 or 3
  local x=up and -2 or 0
  local look=n==1 and "kind" or up and (n==6 and "blink" or "low") or "down"
  if n==#meals[action] then look="grin" end
  dressed(p,"",x,y)
  face(p,x-1,y+1,look,up and "sip" or "rest")
  hands(p,"",x,y,{-21,39,hx,hy,"grip"},{14,40,1,44,"offer"})
  p.layer("Utensils")
  if action=="eat" then
    for k=0,1 do p.line(k==0 and "i" or "h",hx+(tx<hx and 3 or -3),hy+3+2*k,tx,ty+k) end
    if n==5 then p.stamp(tx-1,ty,{"ig","ig",".g",".i",".i"}) end
  else
    p.line("Y",hx,hy,tx,ty,1)
    p.line("M",hx,hy-1,tx,ty-1)
    p.stamp(tx-2,ty-1,{"ZNNM","YMMZ","kYYX"})
  end
end
-- The same top-left coordinates position the actual 14x14 dish in Godot.
local function drain(p,n,spec)
  local a=spec.bowl[n][1]
  local shift=math.min(5,n-1,16-n)
  local x,y=-shift,3+shift//2
  dressed(p,"",x,y)
  local look=(n<=3 or n==11) and "down" or n==9 and "blink" or n==10 and "focus" or n>13 and "kind" or "low"
  face(p,x-1,y+1,look,n<=4 and "pause" or n>12 and "smile" or "sip")
  local phase=math.min(n,17-n)
  if phase==1 then return hands(p,"",x,y) end
  local contact=phase>=4
  local h=contact and spec.bowl[n][2]+11 or phase==2 and 38 or 32
  local far=contact and a or phase==2 and -19 or -23
  local near=contact and a+13 or phase==2 and -3 or -9
  local ex=contact and (phase==8 and 5 or 6) or phase==2 and 12 or 9
  sleeve(p,false,x,y,-23,39,far,h,false,contact)
  local drop=n>=11 and n<=14 and 2 or n==10 and 1 or 0
  sleeve(p,true,x,y,ex,40+drop,near,h+1,false,phase>=3)
  palm(p,far,h,contact and "grip" or "offer")
  alloy(p,near,h+1,"offer")
end

-- Extract the parcel from the side pocket and slide it towards Saeki.
local parcelPath={{4,43},{10,43},{16,45},{20,49},{22,53},{23,57},{22,59},{23,55},
  {22,50},{19,46},{14,41},{8,37},{2,34},{-5,32},{-10,29},{-15,27},{-19,25},{-22,24},
  {-21,25},{-18,27},{-14,30},{-10,34},{-6,39},{0,42},{3,43}}
local function parcel(p,n)
  local hx,hy=table.unpack(parcelPath[n])
  local lean=math.min(n-1,math.max(0,14-n),6)
  local x=lean-math.max(0,4-math.abs(n-18))
  local y=3+math.min(4,lean)+math.max(0,2-math.abs(n-18))
  dressed(p,"",x,y)
  local back=n>=3 and n<=11
  local look=n<3 and "side" or n==12 and "blink" or n<19 and "down" or n<23 and "focus" or "open"
  face(back and flip(p) or p,back and -x-1 or x-1,y+1,look,n>22 and "smile" or "rest")
  hands(p,"",x,y,nil,{round((hx+14)*.6),round((hy+42)*.5),hx,hy,n<5 and "rest" or "offer"})
  if n>=7 and n<=18 then
    p.layer("Parcel")
    local px,py=hx-12,hy-8
    p.box("I",px+1,py,13,9)
    p.box("N",px,py+1,15,7)
    p.box("r",px+1,py+2,13,1)
    p.box("s",px+5,py+4,3,3)
    p.box("g",px,py+7,15,1)
    p.box("M",px+1,py+8,13,1)
  end
end
local modes={arrival="door_",hello="door_",ready="stand_",talk="stand_",carry="pack_",bye="pack_",wait="",speak=""}
function art.draw(p,action,dir,n,spec)
  if action=="idle" then idle(p,n)
  elseif modes[action] then rest(p,modes[action],n,action=="speak" or action=="hello" or action=="talk" or action=="bye")
  elseif action=="enter" or action=="leave" or action=="drag" then walk(p,action,n)
  elseif action=="sit" or action=="rise" then change_seat(p,action,n)
  elseif action=="unload" or action=="hoist" then handle(p,action,n)
  elseif spec.acting then perform(p,spec.pose,spec.expression,n)
  elseif action=="inspect" or action=="signal" then entrance(p,action,n)
  elseif gestures[action] then gesture(p,action,n)
  elseif meals[action] then meal(p,action,n)
  elseif action=="finish" then drain(p,n,spec)
  elseif action=="parcel" then parcel(p,n)
  else error(action) end
end
return art
