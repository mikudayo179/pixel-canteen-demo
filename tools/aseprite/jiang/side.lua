local art={
  layers={"Ponytail","Back swing","Coat lining","Far leg","Near leg","Shirt","Coat",
    "Face","Expression","Hair","Far arm","Near arm","Terminal","Umbrella","Hands","Utensils","Water"},
  order={"idle","walk","loaded","leave","sit","rise","wait","speak","chat","greet","carry","window","online","drain","signal","ceiling","stow","fetch","readout","numbers","eat","poke","sip","pay","pocket","putaway","smooth","pivot"}
}
local head=dofile("jiang/face.lua")
local stool=dofile("stool.lua")
local function round(n) return math.floor(n+.5) end

-- Separate heel, level sole, push-off and toe silhouettes. The ankle stays
-- under the folded trouser hem, with a two-pixel brass bar on the vamp.
local soles={
  front={"....kPPPk","...kopppok","...kppppok","..koMNNpok","..kpppppok","..kooooook","..kkkkkkkk"},
  flat={"....kPPPPk","...kopppok","..koMMppok",".kppNNopok","koMpppoook","kooooookok","kkkkkkkkkk"},
  heel={"..kkppppok",".koMNNopok","koMppooook","kpppoooook","kooooooook",".kkkkookok",".....kkkkk"},
  roll={"....kPpppk","...kopppok","...koMppok","..kMNNopok","..kpppoook",".kMppookkk","kppookk","koook","kkkk"},
  toe={"....kPppk","....kppook","...kopppok","...koMook","..kMNppok","..kMppok",".kpppok",".kppok","kppok","kook","kkk"}
}
local function leg(p,near,hx,hy,kx,ky,x,y,shape)
  p.layer(near and "Near leg" or "Far leg")
  local mid,lit=near and "T" or "P",near and "S" or "T"
  local function line(c,w)
    p.line(c,hx,hy,kx,ky,w+1)
    p.line(c,kx,ky,x,y-6,w)
  end
  line("k",4)
  line(mid,3)
  p.line(lit,hx-1,hy,kx-2,ky,1)
  p.line(lit,kx-2,ky,x-2,y-8,1)
  p.line("P",kx+2,ky,x+2,y-7)
  p.line("a",x-3,y-7,x+3,y-7)
  local tint={M="p",N="M",o="a",p="o"}
  for j,row in ipairs(soles[shape or "flat"]) do
    p.stamp(x-6,y-7+j,{near and row or row:gsub("[MNop]",tint)})
  end
end

local function coat(p,x,y,hem,sit,fold)
  local end_y=fold or (sit and 46 or 58+y)
  local depth=end_y-20-y
  p.layer("Coat lining")
  for i=0,depth do
    local cx=x+round((hem-x)*i/depth)
    local w=math.min(9,5+i)+math.max(0,(i-19)//5)
    p.box("A",cx-w,20+y+i,2*w+1,1)
  end
  p.layer("Shirt")
  p.stamp(x-4,y+16,{"kqrrrssqk","krssttsqk","krstttsrk","ksstuusqk","krsstssrk"})
  for j=0,math.min(depth,27) do
    local w=math.min(8,6+j)
    local row=y+j+21
    p.box("k",x-w,row,2*w+1,1)
    p.box(j<15 and "w" or "P",x-w+1,row,w*2-1,1)
    p.box(j<15 and "W" or "T",x-w+1,row,w,1)
  end
  p.line("v",x-2,y+24,x-2,y+35)
  p.stamp(x-6,y+19,{"..Wssstrw","..WIssrIW",".wIWIWIWv",".wWWvIWWv","..wv.Wvw","..v..v"})
  p.box("k",x-7,y+36,14,2)
  p.box("M",x-4,y+36,4,2)
  p.box("R",x-4,y+36,2,1)
  if sit then
    p.box("T",-8,44,17,6)
    p.box("P",-6,49,13,2)
  end
  p.layer("Coat")
  -- Long flat planes with a narrow two-piece lapel. The vent follows the hips.
  for i=0,depth do
    local cx=x+round((hem-x)*i/depth)
    local row=y+20+i
    local w=math.min(10,5+i*2)-(i>9 and i<18 and 1 or 0)+math.max(0,(i-19)//6)
    local gap=math.max(1,5-i//3)+math.max(0,(i-22)//4)
    local l,r=cx-w,cx+w
    local a,b=cx-2-gap,cx-1+gap
    if a>l then
      p.box("k",l,row,a-l+1,1)
      if i<depth then
        p.box("B",l+1,row,a-l-1,1)
        p.box("C",l+1,row,math.max(0,a-l-2),1)
        if a-l>3 then p.dot("F",l+1,row) end
      end
    end
    if b<r then
      p.box("k",b,row,r-b+1,1)
      if i<depth then
        p.box("B",b+1,row,r-b-1,1)
        p.box("C",b+1,row,math.max(0,r-b-3),1)
        p.box("F",b+1,row,math.min(3,r-b-1),1)
        if i==depth-1 then p.box("A",b+1,row,r-b-1,1) end
      end
    end
  end
  p.stamp(x-9,y+19,{"...kFk","..kGHF",".kFFCG","kFCBCF","..CFFFG","...AGGF","....AGF",".....CF","......F"})
  p.stamp(x-2,y+19,{"......kFGk",".....kHGGF",".....GHGFF","....GHGFC","...GHGFC","...GFFCC",
    "..GFCCGFF","..GFGGFC",".HGFFCB",".GFFCB","GFFCB","GFCB","FCB","FB"})
  p.stamp(x,y+32,{"NR","M","", "", "","MR","M","","","","MN","M"})
  p.line("A",x+4,y+40,x+8,y+38)
  p.line("F",x+4,y+41,x+8,y+39)
  if sit then
    -- The back panel falls behind the rail, the front panel lies along the thigh.
    for j=0,9 do
      local l=3+j//3
      p.box("k",l,45+j,10-j//2,1)
      if j<9 then p.box("B",l+1,45+j,8-j//2,1) end
      if j<8 then p.box("C",l+1,45+j,4-j//3,1) end
    end
    p.line("A",-11,45,-2,46,1)
    p.line("F",-10,44,-2,45)
  end
end

local function arm(p,near,sx,sy,ex,ey,hx,hy,back)
  p.layer(back and "Back swing" or near and "Near arm" or "Far arm")
  local function sleeve(c,r)
    p.line(c,sx,sy,ex,ey,r)
    p.line(c,ex,ey,hx,hy,r)
  end
  sleeve("k",4)
  sleeve(near and "C" or "B",3)
  p.line(near and "F" or "C",sx-1,sy-1,ex-1,ey,1)
  p.line(near and "F" or "C",ex-1,ey,hx-1,hy,1)
  p.line("A",ex+2,ey,hx+2,hy)
  p.line(near and "G" or "F",sx-2,sy-2,sx+1,sy-2)
  local dx,dy=hx-ex,hy-ey
  local mag=math.max(math.abs(dx),math.abs(dy),1)
  local function cuff(c,depth,span)
    local x,y=hx+round(dx/mag*depth),hy+round(dy/mag*depth)
    local u,v=round(dy/mag*span),round(dx/mag*span)
    p.line(c,x-u,y+v,x+u,y-v)
  end
  cuff("A",-2,3)
  cuff("B",-1,3)
  cuff("w",0,3)
  cuff("W",1,2)
end
local function hand(p,x,y,pose,back)
  p.layer(back and "Back swing" or "Hands")
  local pixels={
    rest={".krrk","kstsqk","kstsrk","ksrsrk","krssrk",".krrk","..kk"},
    grip={".kkkk","kstsrk","kustsrk","krtssqk","kttsrrk",".krrqk","..kkk"},
    flat={"..kkkkk",".kstttsqk","kstsssrqk","krssrrqk",".kkkkk"},
    open={"kk...kk","ktskktsk",".kstttsrk","..ksssrqk","...krrqk","....kkk"},
    point={"..kk","..ksk","..ktk","..ktk",".kssrqk","kssttsqk","krsrsrqk",".krrrqk","..kkk"}
  }
  local off=pose=="open" or pose=="flat"
  p.stamp(x-(off and 5 or 3),y-(pose=="point" and 6 or 2),pixels[pose])
end

local function watch(p,x,y,mode,back)
  p.layer(back and "Back swing" or "Terminal")
  p.stamp(x-4,y-2,{".kMMMNkk","kNJJEEEMk","kRkEEEkNk","kMkEEEkMk",".kMMNNkk"})
  if mode=="lit" then p.stamp(x-2,y-1,{"JKKKJ","EJEKK","KKKEJ"})
  elseif mode=="read" then p.stamp(x-2,y-1,{"vWvWv","EEEEE","wwEww"})
  elseif mode=="spin" then p.stamp(x-2,y-1,{"EvvwE","vEEEW","EwEEE"})
  elseif mode=="stall" then p.stamp(x-2,y-1,{"EwvvE","WEEEv","EEEvE"})
  else p.stamp(x-2,y-1,{"EJJE","EEJE"}) end
end

local function limb(p,near,x,y,v,back)
  local hx,hy=v[3],v[4]
  local sx=x+(near and 9 or -9)
  local ex,ey=v[1],v[2]
  local dx,dy=hx-ex,hy-ey
  local len=math.max(math.abs(dx),math.abs(dy),1)
  local wx,wy=hx-round(dx*4/len),hy-round(dy*4/len)
  arm(p,near,sx,25+y,ex,ey,wx,wy,back)
  if near~=p.right then watch(p,wx,wy,v[6],back) end
  hand(p,hx,hy,v[5] or "rest",back)
end

local function standing(p,n,action)
  local y=n==2 and 1 or 0
  leg(p,false,-4,45,-6,60,-5,79)
  leg(p,true,4,46,5,60,5,79)
  coat(p,0,y,0)
  head(p,0,1+y,n==3 and "blink" or "calm","rest")
  limb(p,false,0,y,{-12,36+y,-13,48+y})
  limb(p,true,0,y,{12,36+y,12,48+y})
end
-- A measured 52 pixel stride. Carrying an umbrella shortens only the
-- unoccupied arm arc. The terminal and the umbrella stay on opposite arms.
local step={
  {-12,0,-9,61,"heel"},{-9,0,-8,61},{-6,0,-6,61},{-2,0,-3,60},
  {1,0,-1,60},{4,0,1,60},{7,0,3,61},{10,2,4,61,"roll"},
  {13,4,5,61,"toe"},{12,6,4,61,"toe"},{10,7,1,60,"toe"},{7,7,-1,60,"toe"},
  {2,6,-5,60,"roll"},{-3,4,-8,60,"roll"},{-8,3,-10,60},{-11,1,-10,60,"heel"}
}
local swing={6,6,5,3,1,-1,-4,-6,-8,-8,-7,-5,-3,-1,2,4}
local function parasol(p,x,y,wet,limit)
  p.layer("Umbrella")
  -- The narrow, telescoping canopy is folded. The ring drains through
  -- the two vertical channels before losing signal. Stop at the bucket lip.
  p.stamp(x-3,y-6,{".kkkkk","kNRRRNk","kNMokMk",".kk.kMk","...kNRk","...kRNk","...kNk","...kNk",
    "...kMk","...kMk","...kMk","..kMMMkk","..kNWRNk","..kEEEJk"})
  local length=math.min(35,(limit or 100)-y)
  for i=8,length do
    local w=i<16 and 3 or i<24 and 2 or i<31 and 1 or 0
    local l=x+1-w
    p.box("k",l,y+i,2*w+1,1)
    if w==3 then p.stamp(l+1,y+i,{"FGBCB"})
    elseif w==2 then p.stamp(l+1,y+i,{"FBC"})
    elseif w==1 then p.dot("C",x+1,y+i) end
  end
  if length>=20 then p.stamp(x-1,y+18,{"MNNNM","MJJEM"}) end
  if length>=34 then p.stamp(x,y+32,{"MN","kN","kk"}) end
  if wet then
    p.stamp(x,y+6,{"KKJ","JEJ"})
    p.layer("Water")
    for k=1,3 do
      local t=(wet+2*k)%7
      local a=k==2 and 1 or -1
      local dx=x+1+a*(3+t)
      local dy=y+9+k*3+t+t*t//5
      if t<5 then
        p.stamp(dx,dy,{a==1 and "JK" or "KJ",".J"})
      end
    end
  end
end

local function walk(p,n,action)
  local phase=(n-1)%8+1
  local bob=({0,1,1,0,0,-1,-1,0})[phase]
  local dx=({0,0,0,0,-1,-1,-1,-1,-1,-1,-1,-1,0,0,0,0})[n]
  local hem=({1,0,0,-1,-1,0,0,1})[phase]
  local wet=action=="loaded"
  for _,near in ipairs({false,true}) do
    local i=near and n or (n+7)%16+1
    local t=step[i]
    leg(p,near,near and 2 or -2,45+bob,t[3],t[4],t[1],79-t[2],t[5])
    local arc=swing[i]
    local sign=near and 1 or -1
    local held=action~="walk" and near==p.right
    if held then
      local x=p.right and 13 or -10
      local hy=39+math.max(0,bob)
      limb(p,near,dx,bob,{sign*13,34+bob,x,hy,"grip"},not near)
      parasol(p,x,hy,wet and n)
      hand(p,x,hy,"grip")
    else
      if action~="walk" then arc=round(arc*.75) end
      local wrist=sign*6+arc+dx
      limb(p,near,dx,bob,{sign*8+round(arc*.42)+dx,36+bob,wrist,48+bob-math.abs(arc)//4},not near)
    end
  end
  coat(p,dx,bob,hem)
  head(p,-1,1+bob,"calm","rest",hem,phase<4 and 1 or 0)
end

-- This seat uses origin y=90 instead of 88. Map the joint sample to seat
-- height 49 and rail 68, with an extra key for each shoe on standing up.
local function seat_pose(action,n)
  local rise=action=="rise"
  local i=rise and (n<=6 and n or n<=12 and n-1 or n-2) or n
  local t=stool(action,i)
  local a,b=t.near,t.far
  if rise then
    a.sole=math.min(79,68+(n-1)*2)
    b.sole=math.min(79,68+math.max(0,n-7)*2)
  else
    if n>=11 then b.sole=({78,76,74,72,70,68})[math.min(n-10,6)] end
    if n>=17 then a.sole=({78,76,74,72,70,68})[n-16] end
  end
  t.hip=t.hip-math.min(2,math.max(0,t.hip-46))
  t.y=t.y-(t.y>=3 and 1 or 0)
  if t.seated then
    a.bend=a.bend-2
    b.bend=b.bend-2
  end
  return t
end
local function lower(p,t)
  local a,b=t.near,t.far
  leg(p,false,-4,t.hip-1,b.knee,b.bend,b.ankle,b.sole)
  leg(p,true,3,t.hip,a.knee,a.bend,a.ankle,a.sole,a.shoe)
end
local function transition(p,action,n)
  local t=seat_pose(action,n)
  local a,b=t.near,t.far
  lower(p,t)
  local x,y=t.x,t.y
  local length=math.max(46,58-math.max(0,t.lean-4)*2)
  coat(p,x,y,t.seated and 0 or 1,t.seated,t.seated and 46 or length)
  local look=t.lean>=6 and t.lean<=12 and "down" or "calm"
  head(p,t.head,y,look,"rest",t.lean>6 and t.lean<14 and 1 or 0)
  limb(p,false,x,y,{b.elbow,36+y,b.hand,b.height-1},t.behind)
  local rest=t.lean>=18
  limb(p,true,x,y,{a.elbow,36+y,a.hand,a.height-1,rest and "flat" or "rest"})
end

-- Turn the head towards the dish without exchanging the two sleeves.
local function turn(p,x)
  local opposite={layer=p.layer,right=not p.right}
  function opposite.stamp(u,v,rows)
    for j,row in ipairs(rows) do p.stamp(2*x-u-#row+1,v+j-1,{row:reverse()}) end
  end
  return opposite
end

local function seated(p,x,y)
  lower(p,seat_pose("sit",22))
  coat(p,x,y,0,true,46)
end

local intentions=dofile("jiang/acting.lua")
local moves={
  -- Head offsets, then shoulder drop. She chooses her words before moving.
  still={{0,0,0,0,0,0},{0,0,0,0,1,0}},
  lift={{0,0,0,-1,-1,0},{0,0,-1,-1,-1,0}},
  back={{0,1,2,2,1,1},{0,0,-1,-1,0,0}},
  soft={{0,0,0,-1,-1,0},{0,0,1,1,1,0}},
  tilt={{0,0,-1,-2,-1,-1},{0,1,0,0,0,0}},
  lean={{0,-1,-2,-3,-2,-1},{0,0,1,1,1,0}},
  turn={{0,1,1,-1,-1,0},{0,0,0,1,0,0}},
  nod={{0,0,-1,-1,-1,0},{0,1,2,2,1,0}},
  shake={{0,1,0,-1,0,0},{0,0,1,0,0,0}}
}
local reaches={
  -- Left wrist, palm or fingertips. The right hand stays on a carried umbrella.
  wrist={{-13,39,-12,45},{-14,38,-14,39},{-16,36,-15,32},
         {-15,34,-12,26},{-15,34,-12,25},{-15,35,-12,26}},
  palm={{-13,38,-10,43},{-14,37,-13,41},{-14,36,-17,36},
        {-15,36,-22,32},{-14,36,-17,36},{-13,38,-11,42}},
  offer={{-15,35,-12,26},{-15,35,-13,28},{-15,35,-15,30},
         {-15,35,-17,31},{-14,36,-14,37},{-13,38,-11,42}},
  collar={{-13,38,-11,42},{-14,37,-10,38},{-14,36,-8,33},
          {-13,35,-5,29},{-13,36,-7,34},{-13,38,-10,41}},
  chin={{-13,38,-10,43},{-13,37,-11,37},{-14,35,-11,30},
        {-13,34,-6,23},{-13,34,-7,25},{-13,38,-10,38}},
  cool={{-14,38,-11,38},{-15,37,-13,33},{-16,34,-12,26},
        {-15,34,-11,24},{-14,35,-12,30},{-13,38,-12,38}}
}
local function outfit(p,mode,x,y)
  if mode=="" then seated(p,x,y)
  else
    leg(p,false,-4,45,-6,60,-5,79)
    leg(p,true,4,46,5,60,5,79)
    coat(p,x,y,0)
  end
end
local function free_hands(p,mode,x,y,far,near)
  local seat=mode==""
  limb(p,false,x,y,far or (seat and {-13,36+y,-10,42} or {-12,36+y,-13,48+y}))
  if mode=="rain_" then
    limb(p,true,x,y,{13,35+y,13,40,"grip"})
    parasol(p,13,40)
  else
    limb(p,true,x,y,near or (seat and {13,36+y,5,43,"flat"} or {12,36+y,12,48+y}))
  end
end
local function expression(p,mode,key,n)
  local seq=assert(intentions[key],key)
  local motion=seq[1]
  local move=moves[motion] or (motion=="cool" and moves.back or moves.soft)
  local dx,dy=move[1][n],move[2][n]
  local x=round(dx/2)
  local y=(mode=="" and 2 or 0)+round(dy*.5)
  if motion=="release" and n>3 then y=y+1 end
  outfit(p,mode,x,y)
  local look,lip=table.unpack(seq[n+1])
  head(p,dx,(mode=="" and 2 or 1)+dy,look,lip,dx==-3 and 1 or 0)
  local far
  local points=reaches[motion]
  if motion=="release" then points=reaches.wrist end
  if points then
    local q=points[motion=="release" and 7-n or n]
    local shape=(n>1 and n<6) and (motion=="palm" and "open" or "flat") or "rest"
    far={q[1],q[2],q[3],q[4],shape,(motion=="wrist" or motion=="offer") and "read" or nil}
  end
  free_hands(p,mode,x,y,far)
end

-- A slight pause to read the offline indicator. Her free hand is still on
-- the folded umbrella until the owner brings the bucket.
local function network(p,action,n)
  local index=math.min(6,n)
  local rain=action=="drain" or action=="signal" or action=="window"
  local outside=action=="window" or action=="online"
  local wet=rain and n
  local look,lip="down","rest"
  local x,y=0,n==3 and 1 or 0
  local grip=13
  local arm_index=6
  local display=n%2==1 and "spin" or "stall"
  if action=="drain" then
    arm_index=1
    grip=({13,14,14,13,12,12,13})[n]
    look=({"calm","down","scan","down","curious","keen","calm"})[n]
  elseif action=="signal" then
    arm_index=index
    look=({"calm","curious","down","down","scan","focus","low","scan"})[n]
    if n<=3 then display="lit" end
  elseif action=="window" then
    arm_index=math.min(6,math.max(1,n-2))
    look=({"up","keen","curious","blink","down","scan","scan","down","focus","calm"})[n]
    if n==7 then x=-1 end
    display="lit"
  elseif action=="online" then
    arm_index=index
    display=n>=4 and "lit" or display
    look=({"calm","down","scan","start","bright","down","focus","scan","down"})[n]
  elseif action=="ceiling" then
    look=({"scan","down","blink","keen","up","arch","curious"})[n]
    if n>=4 then arm_index=8-n end
    if n==5 then lip="part" end
  end
  outfit(p,"rain_",x,y)
  head(p,x,look=="up" and 0 or (look=="down" and 2 or 1),look,lip)
  local u=reaches.wrist[arm_index]
  local wx,wy=u[3],u[4]
  if outside and n>=6 then wy=wy+(n%2) end
  local arm={u[1],u[2],wx,wy,arm_index>=4 and "flat" or "rest",display}
  if p.right then
    limb(p,false,x,y,arm)
    limb(p,true,x,y,{13,34,grip,40,"grip"})
  else
    grip=-12
    limb(p,false,x,y,{-13,34,grip,40,"grip"})
    limb(p,true,x,y,{11,36,({10,7,3,-1,-4,-5,-5,-4,-4})[n],wy,"flat",display})
  end
  parasol(p,grip,40,wet)
end

-- Handle trajectory into a bucket centred at stage x=77. The hand
-- lets go only after insertion. The dry hand then steadies the bucket.
local path={
  {13,40},{11,38},{8,36},{4,34},{-1,32},{-6,31},{-11,30},{-16,30},
  {-20,31},{-21,33},{-21,36},{-21,39},{-21,41}
}
-- The last leftward stride ends on her right foot. Plant the other shoe,
-- look back at the bucket and turn on the ball of the supporting foot.
local function pivot(p,n)
  local h=({74,76,78,79,79})[n]
  leg(p,false,-3,45,-4,60,-5,h,n<=2 and "roll" or n==3 and "front" or "flat")
  leg(p,true,3,46,4,60,math.min(n+1,5),79,n<4 and "front" or "flat")
  local y=(n==3 or n==4) and 1 or 0
  coat(p,0,y,math.max(0,3-n))
  if n==1 then head(turn(p,0),0,1,"aside","rest",-4)
  elseif n<=3 then head(p,0,1+y,"pivot","rest",n==2 and -2 or 2)
  else head(p,0,1+y,"down","rest",n==4 and -4 or -1) end
  limb(p,false,0,y,{-12,36+y,-math.min(5+2*n,13),47+y})
  limb(p,true,0,y,{12,36+y,math.min(6+2*n,12),48+y})
end

local function bucket(p,action,n)
  local stow=action=="stow"
  local i=stow and n or 22-n
  local handover=i<=13
  local x=-math.min(5,math.max(0,i-6))
  local y=math.min(3,math.max(0,(i-7)//2))
  local q=path[math.min(13,i)]
  local hx,hy=q[1],q[2]
  if not stow and i>=9 then hx=hx-1 end
  local other={x-11,37+y,x-12,47+y}
  if not handover then
    local release=i-13
    local move={{-18,43},{-15,45},{-11,47},{-7,48},{-2,48},{3,47},{8,47},{12,48}}
    hx,hy=table.unpack(move[release])
    x=-math.max(0,5-math.max(0,release-3))
    y=math.min(4,8-release)
    local touch={{-19,50},{-20,53},{-20,57},{-20,60},{-19,57},{-17,53},{-15,50},{-13,48}}
    other={-16,40+y,touch[release][1],touch[release][2],"flat"}
  end
  outfit(p,"rain_",x,y)
  local look=i>18 and (i==19 and "aside" or i==20 and "keen" or "calm") or i<4 and "calm" or "down"
  head(p,x-(i>9 and i<18 and 2 or 0),1+y,look,"rest",x<0 and 1 or 0)
  limb(p,false,x,y,other)
  limb(p,true,x,y,{math.max(-6,round(hx*.68)+5),35+y,hx,hy,handover and "grip" or "rest"})
  if handover then parasol(p,hx,hy,nil,i>=9 and 62 or nil) end
end

-- Present a silent wrist to the till, pat a pocket, close the cuff.
local function sleeves(p,action,n)
  local x,y=0,0
  local look="down"
  local far,near
  if action=="readout" or action=="numbers" then
    y=2
    local high=({26,25,26,25,25,26})[n]
    far={-15,34,-11,high,"flat","read"}
    look=n==2 and "focus" or n==4 and "scan" or "down"
  elseif action=="pay" or action=="putaway" then
    local i=action=="pay" and n or 9-n
    local t={{-13,48},{-15,44},{-17,40},{-18,36},{-19,33},{-20,30},{-21,29},{-22,28}}
    far={-15,36,t[i][1],t[i][2],i>3 and "flat" or "rest",i%2==1 and "spin" or "stall"}
    look=i==1 and "calm" or i<5 and "down" or i==6 and "worry" or "scan"
    x=i>=7 and -1 or 0
  elseif action=="pocket" then
    local t={{11,47},{10,45},{8,43},{6,41},{6,42},{7,41},{8,44},{11,47}}
    near={13,35,t[n][1],t[n][2],"flat"}
    look=n<4 and "down" or n<7 and "low" or n==7 and "rue" or "calm"
  elseif action=="smooth" then
    local t={{-12,46},{-10,41},{-8,35},{-6,29},{-5,28},{-6,32},{-6,38},{-9,43},{-13,48}}
    far={-13,36,t[n][1],t[n][2],"flat"}
    look=n<7 and "down" or n==7 and "blink" or n==8 and "aside" or "calm"
  end
  local mode=y==2 and "" or action=="smooth" and "rain_" or "stand_"
  outfit(p,mode,x,y)
  local lip=({"rest","say","part","round","say","thin"})[n]
  if action=="numbers" then lip=({"part","round","say","thin","part","rest"})[n] end
  head(p,x,y+1,look,y==2 and lip or "rest")
  free_hands(p,mode,x,y,far,near)
end

-- The near/right hand reaches across to the dish at screen x=-20.
-- The bowl and steam remain the game's own objects, behind her sleeves.
local utensils={
  eat={{9,39,18,30},{12,34,19,26},{14,30,20,20},{14,27,19,19},
    {12,25,10,19},{10,23,6,18},{11,26,10,20},{10,31,16,24},{9,38,17,30},{8,39,16,31}},
  poke={{8,40,17,34},{11,35,19,28},{13,30,21,23},{13,27,20,19},
    {13,26,20,20},{14,27,21,21},{15,29,23,22},{14,31,23,24},
    {13,33,20,28},{12,30,20,25},{14,28,22,22},{13,27,19,21},{12,29,17,23},{10,34,15,28},{8,40,15,34}},
  sip={{8,39,16,33},{11,34,18,28},{14,30,21,22},{14,27,19,20},
    {13,25,12,20},{11,24,6,19},{10,24,5,19},{11,25,9,21},{11,29,16,24},{10,34,17,29},{8,40,16,32}}
}
local function meal(p,action,n)
  local q=utensils[action][n]
  local hx,hy,tx,ty=table.unpack(q)
  local high=hy<=25
  local y=high and 4 or hy<33 and 3 or 2
  local x=high and 1 or 0
  local look=high and (n==6 and "blink" or "down") or n==1 and "calm" or "scan"
  if action=="poke" and n>=6 and n<=9 then look=n==6 and "start" or "curious" end
  if action=="sip" and n==11 then look="keen" end
  seated(p,x,y)
  head(turn(p,x),x,y,look,high and "sip" or action=="poke" and n==7 and "part" or "rest")
  limb(p,false,x,y,{-13,38,-10,42})
  limb(p,true,x,y,{15,high and 35 or 38,hx,hy,"grip"})
  p.layer("Utensils")
  if action=="sip" or (action=="poke" and n>=10) then
    p.line("v",hx,hy,tx,ty,1)
    p.line("I",hx,hy-1,tx,ty-1)
    p.stamp(tx-2,ty-1,{"vWWv","wIIW","vwwv"})
  else
    for j=0,1 do
      p.line(j==0 and "R" or "M",hx+(hx>tx and 4 or -4),hy+3+j*2,tx,ty+j)
    end
  end
end

function art.draw(p,action,dir,n,spec)
  if spec.acting then expression(p,spec.pose,spec.expression,n)
  elseif action=="idle" then standing(p,n,action)
  elseif action=="pivot" then pivot(p,n)
  elseif action=="walk" or action=="loaded" or action=="leave" then walk(p,n,action)
  elseif action=="sit" or action=="rise" then transition(p,action,n)
  elseif action=="wait" then
    local y=n==2 and 3 or 2
    seated(p,0,y)
    head(p,0,y,n==3 and "blink" or n==4 and "soften" or "calm","rest")
    limb(p,false,0,y,{-13,36+y,-10,42})
    limb(p,true,0,y,{13,36+y,5,43,"flat"})
  elseif action=="stow" or action=="fetch" then bucket(p,action,n)
  elseif action=="window" or action=="drain" or action=="signal" or action=="ceiling" or action=="online" then network(p,action,n)
  elseif utensils[action] then meal(p,action,n)
  elseif action=="speak" or action=="chat" or action=="greet" then
    local mode=action=="speak" and "" or action=="chat" and "stand_" or "rain_"
    local y=mode=="" and 2 or 0
    outfit(p,mode,0,y)
    head(p,0,math.max(1,y),n==4 and "soften" or "calm",({"part","say","round","rest"})[n])
    free_hands(p,mode,0,y)
  elseif action=="carry" then
    local y=n==2 and 1 or 0
    outfit(p,"rain_",0,y)
    head(p,0,1+y,n==3 and "blink" or "calm","rest")
    free_hands(p,"rain_",0,y)
  else sleeves(p,action,n) end
end
return art
