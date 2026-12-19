-- Pixel coordinates are relative to the top of the actor, facing left.
-- Near side is her right side when facing right. The dressing stays on her left.
local art={
  layers={"Back swing","Far leg","Near leg","Scrubs","Coat","Kit","Face","Hair",
          "Far arm","Near arm","Cooler","Hands","Dressing","Instruments"},
  order={"idle","loaded","leave","walk","visit","talk","farewell","sit","rise","wait","speak","listen","eat","taste","bowl","pocket","place","push","pay","glance"}
}

local function head(p,x,y,mouth,eyes)
  p.layer("Face")
  p.stamp(x-8,y+4,{
    "...kaqqqqqqqak",
    "..kqrssssssrrqk",
    ".krsstttttssrrqk",
    ".ksttuutttttssrqk",
    ".ktttuuttttttsrqk",
    ".ktttttttuttssrqk",
    ".kttsttttutsssrqk",
    ".ktsttuttttssrrqk",
    "kutsttutttssrrqk",
    ".krssttttssrrqk",
    ".ksttuuutssrqk",
    "..ksttttssrrqk",
    "..krsttssrrqk",
    "...krssrrqqk",
    "....kqqqkkk"
  })
  -- Shallow bags, angular upper lashes and a closed, level mouth.
  p.stamp(x-6,y+8,{"qq...qDDq","..s..stts"})
  if eyes=="blink" then
    p.stamp(x-6,y+10,{"ss...ssss","qq...Dqqq","rs...srrs"})
  elseif eyes=="down" then
    p.stamp(x-6,y+10,{"st...stts","Dq...kDDq","rs...rrs."})
  elseif eyes=="side" then
    p.stamp(x-6,y+10,{"Dk...qDkk","sW...sukq","rs...srrs"})
  else
    p.stamp(x-6,y+10,{"kD...Dkkq","aj...ajts","rs...rrss"})
  end
  p.stamp(x-5,y+12,{".s","rs",".u"})
  if mouth==2 then p.stamp(x-4,y+15,{"qDDq",".qr."})
  elseif mouth==1 then p.stamp(x-4,y+15,{"qDqq",".rs."})
  else p.stamp(x-4,y+15,{"qqrr"}) end
  -- Low pinned knot with an uneven underside, flyaways and one dull brass pin.
  p.layer("Hair")
  p.stamp(x+6,y+8,{
    "..kkakk..",
    ".kaabbbak",
    "kabccbbbak",
    "kabbbaaabk",
    "kaabaaabbk",
    ".kaabbabk",
    "k.kbabakk",
    "..kaakk.k",
    ".kk.k..k.",
    ".k..ak..."
  })
  p.stamp(x-9,y,{
    ".......kkakkk......",
    "....kkkabbabakk....",
    "...kaabbbbbbaabkk..",
    "..kabbcccbbbbaaak..",
    ".kabccccbbcbbbaakk.",
    ".kabbbbbbabbbaaabk.",
    "kabbbaaaaaaabbbaak.",
    "kaabak...kaaaabaabk",
    "kaak.k....kakaaabkk",
    "kak..k.....kaakabk.",
    "kk...k......kakakk.",
    ".k..........k.kak..",
    ".k...........kaak..",
    ".............kaak..",
    ".............kakk..",
    "............kak.k..",
    "............kk..k..",
    "............k...ak.",
    "............k....k."
  })
  p.stamp(x+4,y+10,{"krrq","qtsq","qsrq",".rrq"})
  p.stamp(x+2,y+10,{"a","a","k","k",".a",".k",".k","k"})
  p.stamp(x+9,y+15,{"b","a",".a",".k","k","k"})
  if p.right then
    p.stamp(x+7,y+9,{"aM","AL","La"})
    p.stamp(x-5,y+6,{"bbka",".ak","..a","..k"})
  else
    p.stamp(x+7,y+9,{"aA","LA","Ma"})
    p.stamp(x+1,y+6,{"abb","ka",".k",".a","..k","..k","..k"})
  end
end

local function shoe(p,x,y,near,shape)
  local soles={
    flat={"...kPPPPPk","..kSTTTTPk",".kTJSSSTPk","kSSSTTTPPk","kTTTPPPPPk","kggffffeek","kkkkkkkkkk"},
    heel={"..kkPPPPPk",".kTJSSSTPk","kSSSTSTTPk","kTTTPPPPPk","kggffTTPPk",".kkkfffeek","....kkkkkk"},
    roll={"....kPPPPk","...kSTTTPk","..kTJSSTPk",".kTTSSTTPk",".kTTPPPeek","kSTPPefkkk","kTTffkk","kgfkk","kkk"},
    toe={"....kPPPk","....kSTTPk","...kTTSTek","...kJSTPfk","..kSSTPfk","..kTTPfk",".kSTPek",".kTTPk","kSTfk","kggk","kkk"}
  }
  local tint={g="f",f="e",e="S",T="P",S="T",J="S"}
  for j,row in ipairs(soles[shape or "flat"]) do
    p.stamp(x-6,y-7+j,{near and row or row:gsub("[gfeTSJ]",tint)})
  end
end

local function leg(p,near,hip,hy,kx,ky,x,y,shape)
  p.layer(near and "Near leg" or "Far leg")
  local mid,hi=near and "T" or "P",near and "S" or "T"
  local function limb(c,r)
    p.line(c,hip,hy,kx,ky,r+1)
    p.line(c,kx,ky,x,y-5,r)
  end
  limb("k",4)
  limb(mid,3)
  p.line(hi,hip-2,hy,kx-2,ky,1)
  p.line(hi,kx-2,ky,x-2,y-7)
  p.line("P",kx+2,ky,x+2,y-6)
  p.line("a",kx-3,ky+1,kx+2,ky-1)
  p.line(hi,x-3,y-8,x+2,y-7)
  p.line("k",x-3,y-6,x+3,y-6)
  shoe(p,x,y,near,shape)
end

local function coat(p,x,y,walk,hem,sit)
  p.layer("Scrubs")
  p.stamp(x-4,y+16,{"kqrrrrqk","kqrsrrqk","krstsrqk","ksttssqk","krsrrqkk"})
  local middle=walk and -3 or -1
  for j=0,28 do
    local row=y+21+j
    local w=math.min(8,6+j)
    p.box("k",x-w,row,w*2+1,1)
    p.box("P",x-w+1,row,w*2-1,1)
    p.box("T",x-w+1,row,w,1)
  end
  p.stamp(x+middle-4,y+20,{"kSsssrqkTT","SPrrqkkTSP","TSPPaTSSTP","TTSPPTTTPP","TTTPTTTPPP"})
  p.line("S",x+middle,y+25,x+middle,y+35)
  p.box("g",x+middle,y+26,1,2)
  p.line("S",x-6,y+34,x+3,y+36)
  p.box("k",x-7,y+37,15,3)
  p.box("e",x+middle-1,y+37,4,2)
  p.box("b",x+middle,y+38,2,1)
  -- Long split panels. Shape the lapels and leave the dark work trousers visible.
  p.layer("Coat")
  local length=sit and 25 or 34
  for j=0,length do
    local width=math.min(10,5+j)-((j>=12 and j<18) and 1 or 0)+(j>=24 and 1 or 0)
    local shift=math.floor((hem-x)*j/length+0.5)
    local row=y+20+j
    local l=x+shift-width+(walk and 1 or 0)
    local r=x+shift+width
    local center=x+shift+middle
    local gap=math.max(2,4-j//4)+math.max(0,(j-22)//5)
    local a,b=center-gap,center+gap+1
    if a>l then
      p.box("k",l,row,a-l+1,1)
      p.box("f",l+1,row,a-l-1,1)
      p.box(j>length-4 and "g" or "h",l+1,row,math.max(0,a-l-2),1)
      if j<28 and a-l>=3 then p.dot("i",l+1,row) end
      if j==length then p.box("k",l,row,a-l+1,1) end
    end
    if r>b then
      p.box("k",b,row,r-b+1,1)
      p.box("f",b+1,row,r-b-1,1)
      p.box("g",b+1,row,r-b-2,1)
      p.box((j>length-4) and "h" or "i",b+1,row,math.max(0,r-b-4),1)
      if j<length-4 then p.dot("h",b+2,row) end
      if j==length then p.box("k",b,row,r-b+1,1) end
    end
  end
  p.stamp(x+middle-7,y+19,{"..fhgk","..ijig",".hiihk",".gjihk","..figk",".hijhg","..hihg","...hhg","....fg"})
  p.stamp(x+middle+1,y+19,{"....khhf","...kijjh","..kijihg","..hjiih","..hiigg","..hhjii","..hjig","..hig","..ig","..g","..f"})
  p.box("f",x+middle+3,y+31,1,2)
  p.box("g",x+middle+3,y+36,1,1)
  if not walk or not p.right then
    local pen=x+(p.right and -7 or 4)
    p.stamp(pen,y+27,{"v..L","w..M","v.gA","effff","hiiig","hiiig","hihgg"})
  end
  if not sit then
    p.line("g",hem+5,y+44,hem+7,y+52)
    p.line("h",hem+6,y+45,hem+8,y+51)
    p.box("f",hem+7,y+53,2,1)
    p.box("g",hem+8,y+51,1,2)
    p.box("f",hem+5,y+50,1,1)
  end
  p.layer("Kit")
  if not walk or not p.right then
    local pouch=x+(p.right and -10 or 3)
    p.stamp(pouch,y+37,{"..D..D..","kDDDDDDk","kLLMMLAk","kLMLLLAk","kAADAAAk","kLLRLLAk","kLMDLAAk","kLLLAAAk",".kkkkkk."})
  end
end

local function arm(p,near,ax,ay,ex,ey,hx,hy,back)
  p.layer(back and "Back swing" or (near and "Near arm" or "Far arm"))
  local function sleeve(color,r)
    p.line(color,ax,ay,ex,ey,r)
  end
  sleeve("k",4)
  sleeve(near and "g" or "f",3)
  p.line(near and "i" or "h",ax-1,ay-1,ex-1,ey,2)
  p.line(near and "j" or "i",ax-2,ay-2,ax+1,ay-2)
  p.line("g",ex-2,ey-4,ex+2,ey-5)
  p.line("k",ex,ey,hx,hy-1,3)
  p.line("q",ex,ey,hx,hy-1,2)
  p.line(near and "s" or "r",ex-1,ey,hx-1,hy-1,1)
  p.line(near and "t" or "s",ex-1,ey,hx-1,hy-1)
  p.stamp(ex-4,ey-2,{".ffffff.","khhiiihgk","kijjjihgk","kghhhgffk",".eeefffe."})
end

local function hand(p,x,y,left,back,grip)
  p.layer(back and "Back swing" or "Hands")
  if grip then
    p.stamp(x-3,y-2,{".qsssq.","krsutsk","ksttssq","krsrrrq",".qqqqk."})
  else
    p.stamp(x-3,y-2,{".qssrq.",".sttsq.","ksttssq","qrssrrq",".qrqrq.","..kqk.."})
  end
  if left and not back then
    p.layer("Dressing")
    p.stamp(x-2,y-1,{"hFF",".FrF",".hFj"})
  end
end

local function cooler(p,x,y)
  p.layer("Cooler")
  p.stamp(x-9,y,{
    "......kkkkkk......",
    ".....kgffffgk.....",
    ".....kek..kek.....",
    ".kkkkkekkkkekkkkk.",
    "kgfhhhhhhhhhhhhgfk",
    "kfgiiijjiiiiiihffk",
    "kefgghhhhhhhgggfek",
    "kTeeeeeeeeeeeeeeTk",
    "kffeeeegeeeeggeefk",
    "kfghhhhihhhhhihgek",
    "kfgiivvvhhhhhihgek",
    "kfgiivGGhffhhihgek",
    "kfgihvvvhhhhhihgek",
    "kfgighhhhhhhgihgek",
    "kefgfffffggffffeek",
    ".kkkkkkkkkkkkkkkk."
  })
end

local function standing(p,n,speaking,visit)
  local y=n==2 and -1 or 0
  leg(p,false,-5,45,-6,60,-7,79)
  leg(p,true,4,45,5,60,5,79)
  coat(p,0,0,false,0,false)
  head(p,0,1+y,speaking and n-1 or 0,not speaking and n==3 and "blink" or "open")
  for _,near in ipairs({false,true}) do
    local side=near and 1 or -1
    local left=near~=p.right
    local hx=side*(left and 13 or (p.right and 14 or 9))
    local hy=left and 47+y or 48
    arm(p,near,side*10,25,side*13,36,hx,hy)
    if not visit and not left then cooler(p,hx,hy) end
    hand(p,hx,hy,left,false,not visit and not left)
  end
end

-- At 85 stage pixels per second the loaded step covers 28 pixels. Hold the
-- case against the hip and shorten the free swing compared with an empty walk.
local stride={
  {-13,0,-9,61,"heel"}, {-10,0,-8,61}, {-6,0,-6,61}, {-3,0,-4,60},
  {1,0,-2,60}, {4,0,0,60}, {8,0,3,60}, {11,2,4,60,"roll"},
  {14,4,5,61,"toe"}, {13,6,4,61,"toe"}, {10,7,1,61,"toe"}, {7,7,-2,60,"toe"},
  {2,6,-6,60,"roll"}, {-4,4,-9,59,"roll"}, {-9,3,-10,60}, {-12,1,-10,60,"heel"}
}
local swing={6,6,5,3,1,-2,-5,-8,-9,-10,-9,-7,-4,-1,2,4}
local function walk(p,n,carrying)
  local phase=(n-1)%8+1
  local bob=({0,1,1,0,0,-1,-1,0})[phase]
  local hem=({1,1,0,0,-1,-1,-1,0})[phase]
  local turn=({1,1,1,0,0,0,-1,-1,-1,-1,-1,0,0,0,1,1})[n]
  local dx=turn-1
  for _,near in ipairs({false,true}) do
    local i=near and n or (n+7)%16+1
    local a=stride[i]
    leg(p,near,near and 1 or -1,46+bob,a[3],a[4],a[1],79-a[2],a[5])
    local left=near~=p.right
    local weight=carrying and not left
    local sign=near and 1 or -1
    local sx=sign*(weight and 8 or 6)+dx
    local arc=math.floor(swing[i]*(carrying and 0.74 or 1)+0.5)
    local ex=weight and sign*12 or sx+math.floor(arc*0.47+1.5)
    local ey=36+bob-(math.abs(arc)>6 and 1 or 0)
    local hx=weight and (near and 13 or -9) or sx+arc
    local hy=weight and 48 or 47+bob-math.floor(math.abs(arc)/4)
    arm(p,near,sx,25+bob,ex,ey,hx,hy,not near)
    if weight then cooler(p,hx,hy) end
    hand(p,hx,hy,left,not near and not weight,weight)
  end
  coat(p,dx,bob,true,hem,false)
  head(p,-2,1+bob,0,"open")
end

-- Right-facing at the middle stool. Knee, shoe, coat and grip keyframes for
-- lowering the case, a short foot nudge, and shifting weight onto the seat.
-- torso x/y, bag x/y, right ankle x/sole y, left ankle x/sole y, knee y
local lower={
  {0,0,14,48,5,79,-7,79,60},
  {1,3,15,51,5,79,-7,79,59},
  {2,8,16,56,5,79,-8,79,57},
  {3,12,17,61,5,79,-9,79,55},
  {4,14,18,64,7,79,-10,79,53},
  {3,10,20,64,9,79,-11,79,52},
  {1,6,22,64,7,75,-12,75,51},
  {0,4,22,64,3,72,-13,72,50},
  {0,3,22,64,-2,70,-13,70,49}
}

local function stool(p,x,y)
  leg(p,false,-4,48,-14,48,-13,70)
  leg(p,true,3,49,-5,50,-2,70)
  -- The coat tails drape past the front edge, leaving the brass rail visible.
  p.layer("Scrubs")
  p.stamp(-6,47,{"SSSTTTTTTTTTTP","TTTTTTTTTTTTTP","TTTTTTTTTTTTTP","TTTTTTTTPPPPPk","PPPPPPPPPPPPk","kkkkkkkkkkk"})
  coat(p,x,y,false,1,true)
  p.layer("Coat")
  p.stamp(3,46,{"iihhggffk","ihhhggffk","hhhgfggek","hgggfggfk","gggffggfk","ggfgghgfk","gfhghhgfk",".kfggfek","..kkkkk"})
  cooler(p,22,64)
end

local function transition(p,i)
  local f=lower[i]
  local x,y,bx,by=f[1],f[2],f[3],f[4]
  if i==9 then
    stool(p,x,y)
  else
    local crouch=math.min(y,9)
    leg(p,false,-5,45+crouch,-6-i,f[9],f[7],f[8])
    leg(p,true,4,45+crouch,5-i,f[9]+1,f[5],f[6])
    coat(p,x,y,false,0,i>2)
    cooler(p,bx,by)
  end
  local hx,hy=bx,by
  if i>5 then
    hx=({17,14,9,5})[i-5]
    hy=({57,51,47,44})[i-5]
  end
  arm(p,true,x+9,25+y,x+13,36+y,hx,hy)
  hand(p,hx,hy,false,false,i<=5)
  local lx,ly=-13,47
  if i>1 then lx,ly=-13-math.min(3,i),43+math.min(6,y) end
  if i>=7 then lx,ly=-12,43 end
  arm(p,false,x-9,25+y,x-13,36+y,lx,ly)
  hand(p,lx,ly,true)
  head(p,x,y+1,0,i>1 and i<9 and "down" or "open")
end

-- Offsets are in left-facing coordinates. The scene supplies the dish and
-- steam; only the hand and chopsticks are on the sprite.
local bites={
  {14,31,17,25},{17,27,20,21},{17,24,14,20},{16,23,7,21},
  {15,22,6,21},{17,25,12,20},{17,27,18,22},{14,31,19,25},
  {9,38,16,32},{7,40,14,34}
}
local gestures={
  bowl={{-10,43},{-8,39},{-7,38},{-8,40},{-10,42}},
  pocket={{-8,42},{-6,39},{-7,37},{-8,34},{-10,31}},
  place={{-10,31},{-13,28},{-17,25},{-20,22},{-15,28},{-10,39}},
  push={{-10,39},{-16,30},{-19,23},{-23,22},{-28,22},{-18,28},{-10,38}},
  pay={{-7,40},{-6,37},{-10,31},{-16,26},{-20,23},{-12,36}}
}
local function dining(p,action,n)
  local eating=action=="eat"
  local sip=eating and n<=8
  local talk=action=="speak" or action=="taste"
  local gaze=action=="glance"
  local reaching=gestures[action]
  local x,y=0,3
  if eating then
    x=sip and 2 or 1
    y=({3,4,4,5,5,4,4,3,3,2})[n]
  elseif action=="taste" then
    y=({3,4,5,4,3})[n]
    x=n==5 and -1 or 0
  elseif action=="listen" then
    y=n==2 and 4 or 3
    x=n==3 and -1 or 0
  elseif reaching then
    x=-math.max(0,math.floor((-reaching[n][1]-13)/3))
    y=n==1 and 3 or 4
  elseif n==2 then y=gaze and 5 or 2 end
  stool(p,x,y)
  local eyes=((not talk and not eating and not reaching and n==3) or (action=="taste" and n==2)) and "blink"
    or (sip or reaching or gaze) and "down" or "open"
  local mouth=talk and ({1,2,0,1,0})[n] or (sip and (n==4 or n==5)) and 1 or 0
  -- Turn the head towards the bowl without mirroring the coat, belt or hands.
  if eating or action=="bowl" then
    local opposite={layer=p.layer,right=false}
    function opposite.stamp(u,v,rows)
      for j,row in ipairs(rows) do p.stamp(2*x-u-#row+1,v+j-1,{row:reverse()}) end
    end
    head(opposite,x,y+1,mouth,eyes)
  else
    head(p,x,y+1,mouth,eyes)
  end
  local lx,ly=-10,43
  if reaching then lx,ly=table.unpack(reaching[n]) end
  if talk and n==2 then lx,ly=-11,41 end
  local extending=lx<=-15
  local ex=extending and math.floor(lx*0.7) or x-13
  arm(p,false,x-9,25+y,ex,extending and 32 or 36+y,lx,ly)
  hand(p,lx,ly,true)
  local rx,ry=5,44
  if eating then rx,ry=bites[n][1],bites[n][2] end
  if action=="bowl" then
    rx,ry=table.unpack(({{9,39},{14,32},{16,25},{19,24},{13,34}})[n])
  end
  arm(p,true,x+9,25+y,x+13,(sip or action=="bowl") and 35 or 36+y,rx,ry)
  hand(p,rx,ry,false)
  p.layer("Instruments")
  if eating then
    local tx,ty=bites[n][3],bites[n][4]
    for j=0,1 do
      p.line(j==0 and "R" or "M",rx+(rx>tx and 4 or -3),ry+2+j*2,tx,ty+j)
    end
  elseif (action=="pocket" and n>=4) or (action=="place" and n<4) then
    p.stamp(lx-4,ly-4,{"kkkk","kWwk","kvgk","kkkk"})
  elseif action=="pay" and n>=2 and n<=5 then
    p.stamp(lx-6,ly-4,{"..MMRRRM",".RjjjMMR","MWWwwwvM","MiihihhM","RRRRRMMM"})
  end
end

function art.draw(p,action,dir,n)
  if action=="loaded" or action=="leave" or action=="walk" then
    walk(p,n,action~="walk")
  elseif action=="idle" or action=="talk" or action=="farewell" or action=="visit" then
    standing(p,n,action=="talk" or action=="farewell",action=="visit")
  elseif action=="sit" or action=="rise" then
    transition(p,action=="sit" and n or 10-n)
  else
    dining(p,action,n)
  end
end
return art
