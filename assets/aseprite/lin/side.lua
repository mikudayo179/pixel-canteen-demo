-- Pixel coordinates are relative to the top of the actor, facing left.
-- Near side is her right side when facing right. The dressing stays on her left.
local art={
  layers={"Back swing","Far leg","Near leg","Scrubs","Coat","Kit","Face","Expression","Hair",
          "Far arm","Near arm","Cooler","Hands","Dressing","Instruments"},
  order={"idle","loaded","leave","walk","carry","stow","fetch","visit","talk","farewell",
         "sit","rise","wait","speak","listen","greet","care","dry","eat","taste","ease","probe","warn",
         "bowl","pocket","place","push","pay","glance","watch"}
}

-- Five rows from brow to lower lid. On a 19 px face even a single raised
-- brow reads at play scale. Keep the tired lower lid across all expressions.
local looks={
  open=  {"qq...qDDq","..s..stts","kD...Dkkq","aj...ajts","rs...rrss"},
  blink= {"qq...qDDq","..s..stts","ss...ssss","qq...Dqqq","rs...srrs"},
  down=  {"qq...qDDq","..s..stts","st...stts","Dq...kDDq","rs...rrs."},
  tired= {"rq...qDqr","ss...sssr","qs...qssr","kq...kkDq","rs...qrrs"},
  quick= {"q....sDDq","sD...Dstu","kk...kkka","aj...kjts","rs...qrrs"},
  care=  {".D..DDs..","qs...tsqq","qk...kkDq","as...kjts","rs...srss"},
  firm=  {"q....tsqD","sD...Dqtu","ss...stts","kD...kkDk","qs...rrrs"},
  dry=   {"rq..Dtsrq","ss...tutt","sq...qDDk","qD...tikD","rs...rrss"},
  salt=  {"q....s..q","sq..sDqDs","rD...qsts","kq...DkkD","rs...qrss"},
  soften={"rq...rqqs","ts...sttt","ru...sqqs","Dq...DssD","rs...srrs"},
  relief={"sr...rqqs","tt...sttu","sr...sDDs","Dq...DssD","ss...srss"},
  alert= {"qq..DttsD","ts...sttu","Dk..skkkD","kj..skajq","ss..tsrrs"},
  study= {"qs...rrqD","sD...Dstu","Dk...akkD","sj...tskq","rr...qrrs"},
  focus= {"q....stDq","sD..sDDqs","sr...sskk","kD...kkDj","rs...qrrs"},
  listen={"sq...qDqr","rt...ttts","qk...DkkD","ij...tkit","rs...srrs"},
  visit= {"rq...rDqr","ts...sttu","qk...Dkka","ik...tjkt","ss...srrs"}
}
local lips={
  [0]={"qqrr"}, {"qDqq",".rs."},{"qDDq",".qr."},
  press={"Dqqq","srrs"}, clipped={"qDq",".r."}, breath={".qr.",".Dq."},
  rue={"...q","qDq."}, half={"....D",".qDqs",".suu."},
  quiet={"...q",".rr."}, frown={".qq.","qsrq"}, flat={"DqqD"}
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
  p.layer("Expression")
  p.stamp(x-6,y+8,assert(looks[eyes],eyes))
  p.stamp(x-5,y+12,{".s","rs",".u"})
  if eyes=="dry" or eyes=="alert" then p.stamp(x-1,y+7,{"DDq"}) end
  if eyes=="relief" or eyes=="soften" then p.stamp(x,y+13,{"rs"}) end
  p.stamp(x-4,y+(mouth=="half" and 14 or 15),assert(lips[mouth],tostring(mouth)))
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
    "kaak.k.....akaaabkk",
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
    pivot={"..kPPPPPk","..kSTTTPk",".kTJSSSTPk",".kSSSTTPPk",".kTTTPPPPk",".kgffffeek",".kkkkkkkkk"},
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

local function coat(p,x,y,walk,hem,sit,fold)
  p.layer("Scrubs")
  p.stamp(x-4,y+16,{"kqrrrrqk","kqrsrrqk","krstsrqk","ksttssqk","krsrrqkk"})
  local middle=walk and -3 or -1
  for j=0,fold and math.min(28,31-y) or 28 do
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
  local length=fold or (sit and 25 or 34)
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
  if not sit and length==34 then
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

local function cooler(p,x,y,edge)
  p.layer("Cooler")
  local rows={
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
  }
  -- The case disappears behind the end of the counter, not the actor.
  if edge then
    for i,row in ipairs(rows) do
      local visible=math.min(18,math.max(0,edge-(p.right and -x or x)+9))
      if p.right then rows[i]=("."):rep(18-visible)..row:sub(19-visible)
      else rows[i]=row:sub(1,visible) end
    end
  end
  p.stamp(x-9,y,rows)
end

local function standing(p,n,action)
  local speaking=action=="talk" or action=="farewell"
  local carrying=action=="carry"
  local y=n==2 and -1 or 0
  leg(p,false,-5,45,-6,60,-7,79)
  leg(p,true,4,45,5,60,5,79)
  coat(p,0,0,false,0,false)
  local eyes=action=="visit" and "visit" or action=="carry" and "tired" or "open"
  local mouth=action=="visit" and "quiet" or 0
  if speaking then
    if action=="talk" then
      eyes=({"quick","quick","tired","quick"})[n]
      mouth=({"clipped",2,"flat",0})[n]
    else
      eyes=({"dry","listen","dry","visit"})[n]
      mouth=({1,2,"clipped","rue"})[n]
    end
  elseif n==3 then eyes="blink" end
  head(p,0,1+y,mouth,eyes)
  for _,near in ipairs({false,true}) do
    local side=near and 1 or -1
    local left=near~=p.right
    local hx=side*(left and 13 or (p.right and 14 or 9))
    local hy=left and 47+y or 48
    arm(p,near,side*10,25,side*13,36,hx,hy)
    if carrying and not left then cooler(p,hx,hy) end
    hand(p,hx,hy,left,false,carrying and not left)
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

-- Keep the cooler local to the entrance. Screen-space handle x/y, right
-- wrist x/y after release, crouch, and the short push with the right foot.
local stow={
  {-14,48,-14,48,0}, {-13,49,-13,49,1}, {-12,50,-12,50,2},
  {-10,52,-10,52,3}, {-8,54,-8,54,5}, {-5,56,-5,56,6},
  {-2,58,-2,58,8}, {1,60,1,60,9}, {4,62,4,62,10},
  {6,63,6,63,11}, {7,64,7,64,11}, {8,63,6,62,10},
  {9,61,5,60,9,2}, {11,59,2,58,8,5}, {14,57,-1,56,7,8},
  {17,55,-5,54,6,10}, {20,54,-8,52,4,8}, {23,54,-11,50,3,6},
  {26,54,-13,49,2,3}, {29,54,-14,48,1,1}, {30,54,-14,48,0}
}
local fetch={
  {30,54,-9,48,0}, {26,54,-7,49,1}, {23,54,-4,51,2},
  {19,55,-1,53,4}, {16,57,2,55,6}, {13,59,5,58,8},
  {11,61,7,61,10}, {10,63,9,63,11}, {9,64,9,64,11},
  {8,63,8,63,11}, {6,62,6,62,10}, {4,60,4,60,9},
  {2,58,2,58,8}, {0,56,0,56,7}, {-3,54,-3,54,5},
  {-5,52,-5,52,3}, {-7,50,-7,50,2}, {-8,49,-8,49,1}, {-9,48,-9,48,0}
}
local function doorway(p,n,enter)
  local bx,by,hx,hy,y,kick=table.unpack((enter and stow or fetch)[n])
  local sign=enter and -1 or 1
  local held=enter and n<=11 or not enter and n>=9
  local x=sign*math.floor(y*0.4)
  local bend=math.floor(y*0.55)
  local push=kick or 0
  leg(p,false,-5,45+bend,-6-bend,60+math.floor(bend/2),-7,79)
  leg(p,true,4,45+bend,5-bend-push//2,60+bend//2,5-push,79-math.min(push,2))
  coat(p,x,y,false,0,false)
  head(p,x+sign*(bend//2),y+1,0,y>1 and "down" or "open")
  cooler(p,sign*bx,by,enter and 16 or 17)
  for _,near in ipairs({false,true}) do
    local left=near~=p.right
    local side=near and 1 or -1
    local wrist=left and side*13 or sign*hx
    local high=left and 47+bend or hy
    local ax=x+side*10
    local ex=left and side*(13+bend//2) or (ax+wrist)//2+side*2
    arm(p,near,ax,25+y,ex,(25+y+high)//2,wrist,high)
    hand(p,wrist,high,left,false,held and not left)
  end
end

local stool_pose=dofile("stool.lua")

local function drape(p,x,y)
  p.layer("Scrubs")
  p.stamp(-6,47,{"SSSTTTTTTTTTTP","TTTTTTTTTTTTTP","TTTTTTTTTTTTTP","TTTTTTTTPPPPPk","PPPPPPPPPPPPk","kkkkkkkkkkk"})
  coat(p,x,y,false,1,true,math.min(25,28-y))
  p.layer("Coat")
  p.stamp(3,46,{"iihhggffk","ihhhggffk","hhhgfggek","hgggfggfk","gggffggfk","ggfgghgfk","gfhghhgfk",".kfggfek","..kkkkk"})
end

local function stool(p,x,y)
  leg(p,false,-4,48,-14,48,-13,70)
  leg(p,true,3,49,-5,50,-2,70)
  drape(p,x,y)
end

-- Turn just the head. Keep the dressing, pockets and arms on their own side.
local function turn(p,x)
  local opposite={layer=p.layer,right=false}
  function opposite.stamp(u,v,rows)
    for j,row in ipairs(rows) do p.stamp(2*x-u-#row+1,v+j-1,{row:reverse()}) end
  end
  return opposite
end

-- The fringe parts for an instant as she turns towards the exit.
local function turn_front(p,x,y,blink)
  p.layer("Face")
  p.stamp(x-7,y+5,{
    "..qrssstsssrq..", ".qrstttttttsrq.", "qrstttutttttsrq", "qrsttuuttuutsrq",
    "qrtttttttttttrq", "qrtttttttttttrq", "qrsttttuttttsrq", "qrsstttstttssrq",
    ".qrstttstttsrq.", "..qrstttttsrq..", "..krsstttssrk..", "...krsstssrk...",
    "....kqrrrqk....", ".....kkkkk....."
  })
  p.layer("Expression")
  p.stamp(x-5,y+8,{"rDDq...qDDr","ttss...sstt"})
  if blink then p.stamp(x-5,y+11,{"qDDq...qDDq","ssrs...srss"})
  else p.stamp(x-5,y+10,{"qDkk...qDkk","stkq...stkq","srrs...srrs"}) end
  p.stamp(x-2,y+13,{"..r","..u","rqDqr"})
  p.layer("Hair")
  p.stamp(x-9,y,{
    ".......kkakkk......","....kkkabababkk....","...kaabbbbbbaabk...",
    "..kaabccbcbcbbaak..",".kaabbcbbccbbbbaak.",".kabbbaaababbbaaak.",
    "kabbaaak.kaaaaabbak","kabaaak...k..kaaaak","kaak.k....k....kaak",
    "kak.k......k....kak","ka..k...........kak","kak.k...........kak",
    "ka..k..........k.ak","kak............kk.k",".ak............k.kk",
    "..k............kk.k","..ak..........k.k..","...k..........k..k."
  })
end

local function transition(p,action,i)
  local t=stool_pose(action,i)
  local x,y,hx=t.x,t.y,t.head
  local a,b=t.near,t.far
  local pivot=t.pivot and "pivot" or nil
  leg(p,false,-4,math.max(46,t.hip-1),b.knee,b.bend,b.ankle,b.sole,pivot)
  leg(p,true,3,t.hip,a.knee,a.bend,a.ankle,a.sole,pivot or a.shoe)
  if t.seated then drape(p,x,y)
  else coat(p,x,y,t.lean<=3,1,false,t.fold) end
  arm(p,false,x-t.shoulder,25+y,b.elbow,36+y,b.hand,b.height,t.behind)
  hand(p,b.hand,b.height,true,t.behind)
  arm(p,true,x+t.shoulder,25+y,a.elbow,math.min(39,36+y),a.hand,a.height)
  hand(p,a.hand,a.height,false)
  local eyes=t.lean<=3 and "open" or (t.lean<14 and "down" or "open")
  if action=="sit" and (i==13 or i==14) then eyes="blink" end
  if action=="rise" and (i==13 or i==14) then
    turn_front(p,hx,y+1,i==13)
  elseif action=="rise" and i==15 then
    head(turn(p,hx),hx,y+1,0,"open")
  else
    head(p,hx,y+1,0,eyes)
  end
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
-- Beats follow specific Tuesday lines. A cue ends on a closed mouth, so a
-- reader can pause without replaying a squint, nod, or the same line of speech.
-- eyes, lips, neck x/y, bandaged wrist x/y, optional chin offset and turn.
local reads={
  greet={ -- Saeki is at the far end of the counter, opposite Tao.
    {"listen",1,0,3,-10,43,0,true}, {"visit",2,1,3,-10,43,0,true},
    {"blink",0,1,4,-10,43,0,true}, {"visit","quiet",1,3,-10,43,0,true}
  },
  care={ -- Notice the injured wrist first, then meet Tao's eyes.
    {"down",0,0,3,-10,43}, {"down",1,-1,4,-11,42,-1},
    {"care","clipped",-1,4,-14,38,-1}, {"care",2,-1,3,-17,35,-1},
    {"care",0,-1,3,-18,34,-1}, {"care",1,0,3,-14,39,-1}, {"care","press",0,3,-10,43}
  },
  dry={ -- No argument. One arched brow and a short answer.
    {"dry","clipped",0,3}, {"dry",1,0,2}, {"firm",2,-1,3},
    {"firm","flat",-1,4}, {"dry","press",0,3}
  },
  taste={ -- A sharp first taste, still facing the bowl.
    {"down",0,1,3,-10,43,0,true}, {"salt","press",2,4,-10,43,0,true},
    {"salt","breath",2,5,-11,43,0,true}, {"salt","clipped",1,4,-11,43,0,true},
    {"tired","flat",1,3,-10,43,0,true}
  },
  ease={ -- Explain, pause for breath, almost smile on the last two words.
    {"listen",1,0,3}, {"open",2,0,2}, {"listen","clipped",0,2},
    {"blink",0,0,3}, {"soften","breath",0,4}, {"relief","rue",0,4},
    {"relief","half",0,3}, {"visit","quiet",0,3}
  },
  probe={ -- Raise one brow and lean in before waiting for a reply.
    {"study",0,0,3}, {"alert",1,-1,3,-11,42}, {"alert",2,-2,2,-12,41,-2},
    {"alert",0,-2,2,-12,41,-2}, {"study",1,-2,2,-12,42,-2},
    {"alert","clipped",-1,3,-11,42,-1}, {"alert","press",-1,3,-11,43}
  },
  warn={ -- Look up from the chip. Pin the last imperative on one beat.
    {"down",1,-1,4,-11,42}, {"study",2,-1,3,-13,40}, {"study",0,-1,3,-14,38},
    {"focus","flat",-1,3,-16,36,-1}, {"focus",2,-1,3,-17,35,-1},
    {"focus","clipped",-1,4,-14,38,-1}, {"focus","press",0,3}
  }
}

local function dining(p,action,n)
  local eating=action=="eat"
  local sip=eating and n<=8
  local talk=action=="speak"
  local beat=reads[action] and reads[action][n]
  local gaze=action=="glance" or action=="watch"
  local reaching=gestures[action]
  local x,y=0,3
  local eyes,mouth="open",0
  if beat then
    eyes,mouth,x,y=table.unpack(beat)
  elseif eating then
    x=sip and 2 or 1
    y=({3,4,4,5,5,4,4,3,3,2})[n]
    eyes=sip and "down" or n==9 and "soften" or "tired"
    mouth=(n==4 or n==5) and 1 or 0
  elseif talk then
    y=n==2 and 2 or 3
    eyes=({"open","listen","open","tired","listen"})[n]
    mouth=({1,2,0,"clipped",0})[n]
  elseif action=="listen" then
    eyes=({"listen","blink","study","listen"})[n]
    y=n==3 and 4 or 3
    x=n>=3 and -1 or 0
  elseif action=="watch" then
    eyes=({"study","focus","down","study"})[n]
    x=n==1 and 0 or -1
    y=n>=3 and 4 or 3
    mouth="press"
  elseif gaze then
    eyes=n==3 and "blink" or "down"
    y=n==2 and 5 or 3
  elseif reaching then
    x=-math.max(0,math.floor((-reaching[n][1]-13)/3))
    y=n==1 and 3 or 4
    eyes=action=="push" and n>=5 and "focus" or "down"
  else
    eyes=({"open","tired","blink","listen"})[n]
    y=n==2 and 2 or 3
  end
  stool(p,x,y)
  -- Turn the head towards the bowl without mirroring the coat, belt or hands.
  local hx=x+(beat and beat[7] or 0)
  local turned=eating or action=="bowl" or (beat and beat[8])
  head(turned and turn(p,hx) or p,hx,y+1,mouth,eyes)
  local lx,ly=-10,43
  if reaching then lx,ly=table.unpack(reaching[n]) end
  if beat and beat[5] then lx,ly=beat[5],beat[6] end
  if talk and n==2 then lx,ly=-11,41 end
  local extending=lx<=-15
  local ex=extending and not beat and math.floor(lx*0.7) or x-13
  arm(p,false,x-9,25+y,ex,extending and not beat and 32 or 36+y,lx,ly)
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
  elseif action=="idle" or action=="talk" or action=="farewell" or action=="visit" or action=="carry" then
    standing(p,n,action)
  elseif action=="stow" or action=="fetch" then
    doorway(p,n,action=="stow")
  elseif action=="sit" or action=="rise" then
    transition(p,action,n)
  else
    dining(p,action,n)
  end
end
return art
