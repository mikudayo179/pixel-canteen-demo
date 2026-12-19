local art={
  layers={"Far leg","Near leg","Shirt","Apron","Linen and spoon","Face","Hair","Implant","Far arm","Near arm","Terminal","Tools"},
  order={"idle","walk","talk","listen","carry_idle","carry_walk","carry_talk","carry_listen","chop","tap","cook_start","heat","pickup","serve"}
}

-- Geometry faces left. The ear, parting, kit, apron folds and wrist are handed.
local function head(p,x,y,mouth,eyes)
  p.layer("Face")
  p.stamp(x-8,y+5,{
    "..kqrrrrrrqqqk",
    ".krrstttttssrqqk",
    ".krsuttttttsrrqk",
    ".ktttutttttsssqk",
    ".kttsttttssrrrqk",
    ".ksssttusssrstsrk",
    ".kttsttuuutsqtrrk",
    "kttsrtttttsrqsqk",
    ".kssssutttsrqqk",
    "..kttttttssrqk",
    "..ksssttssrrqk",
    "...kttttsrqqk",
    "...kstsssqqk",
    "....kkqqqk"
  })
  p.stamp(x-7,y+9,{"Dqq..qDDq","..s..sss."})
  if eyes=="blink" then
    p.stamp(x-7,y+11,{"Dq...Dqqq","......rr."})
  elseif eyes=="down" then
    p.stamp(x-7,y+11,{"rs...qDqq",".q...rrr."})
  elseif eyes=="up" then
    p.stamp(x-7,y+10,{"kW...kkWq","rt...stts","st...tttr"})
  else
    p.stamp(x-7,y+10,{"st...stts","kW...kkWq","rs...rss."})
  end
  p.stamp(x-6,y+12,{"..s",".rs","..t"})
  if mouth==1 then p.stamp(x-5,y+15,{"Dqqq",".rs."})
  elseif mouth==2 then p.stamp(x-5,y+15,{"aDDq",".qr."})
  else p.stamp(x-5,y+15,{"qrrq"}) end
  p.layer("Hair")
  p.stamp(x-10,y,{
    ".........kk..kk.....",
    ".....kkkkaakkkak....",
    "...kkaabbbaabbakk.k.",
    "...kbbcbbbbbbaabak..",
    "..kbbccbbcbabbbaakk.",
    ".kabbcbabbabbbaaaak.",
    "..kabbaabaabaaabaakk",
    ".kaabaakabkkaaaabak.",
    "kkaakkak.k..kaaaakk.",
    ".k...kk.....kkaaak..",
    ".....k.......kakaak.",
    ".............k...kk.",
    ".................ak.",
    ".................k..",
    "................kk..",
    "...............ka..."
  })
  if p.right then
    p.stamp(x-8,y+4,{"...bbcbb","..cbbab","bbbaakk","baakk","aak","k"})
  else
    p.stamp(x+2,y+4,{"cb...","bba.b","baabb","..baa","...aa"})
  end
  p.layer("Implant")
  if not p.right then
    -- A fine cheek seam and two contacts, ahead of the natural ear.
    p.stamp(x+2,y+10,{".q",".w",".q","vq","q"})
    p.stamp(x+3,y+17,{".kk","kEk","kCk","kEk",".k"})
  end
end

local function uniform(p,x,y,sway)
  p.layer("Shirt")
  p.stamp(x-5,y+16,{"..kqqqqqqqk","..kqrrssrrk","..krrsssrqk",".kqssttsrqk","kNqssttsrqNk","kBNqsssrqNBk",".kBBqsrqBBNk","..kBBqqBNNk"})
  p.rows("k",y+19,x-6,x+5,x-8,x+7,x-10,x+9,x-11,x+11,x-11,x+11)
  p.box("k",x-11,y+24,23,16)
  p.box("N",x-10,y+23,21,16)
  p.stamp(x-10,y+20,{
     "...BqsstssqNB",
     "..VFBrstsrNVFVB",
     ".VFFBNrsqNVFFVVBBN",
     ".VVFVBqqNBFVVVBBBBN",
     "VVVBVVNqNVVVVBBBBBN",
     "VBBBBVNBNVBBVBBBBBN",
     "VBBBBBNHNVBBBBBBBBN",
     "BBVBBBNBNBBBBBVBBBN",
     "BBBBBBNBNBBBBVBBBBN",
     "BNVBBBNBNBBBVBBBBNN"
  })
  p.box("B",x-9,y+30,17,8)
  p.line("V",x+8,y+27,x+4,y+36)
  p.line("N",x+7,y+33,x+3,y+39)
  p.layer("Apron")
  p.line("D",x-8,y+21,x-8,y+36,1)
  p.line("R",x-8,y+21,x-8,y+30)
  p.line("D",x+6,y+20,x+4,y+31,1)
  p.line("M",x+6,y+20,x+4,y+31)
  p.stamp(x-9,y+27,{
    "kRD...........LMD",
    "kMGLLLLLLLLLLLGRD",
    "kRMMMRMMMMMMMMMAA",
    "kMLMMLLLLLLLMLLAD",
    "kMLLLMLLLLLMLLLAD",
    "kMLLLLLLLLMLLLAAD",
    "kLLMLLLLLLLLLLAAD",
    "kLLMLLLLMLLLLAAAD",
    "kLLLMLLLMLLLLLAAD",
    "kMLLLMLLLLLLALAAD",
    "kLMLLLMLLLLLLAADD"
  })
  for j=0,18 do
    local shift=math.floor((sway-x)*j/18+0.5)
    local left=x-10+shift-(j//7)
    local right=x+9+shift+(j//10)
    p.box("k",left,y+j+37,right-left+1,1)
    p.box("A",left+1,y+j+37,right-left-1,1)
    p.box("L",left+1,y+j+37,12+math.floor(j/6),1)
    p.box("M",left+2,y+j+37,2,1)
    if j>10 then p.box("A",left+5,y+j+37,1,1) end
  end
  p.box("D",x-9,y+37,19,2)
  p.box("R",x-9,y+37,8,1)
  p.box("M",x-1,y+37,9,1)
  p.box("D",sway-11,y+55,21,2)
  p.box("M",sway-10,y+55,11,1)
  p.box("k",sway-10,y+57,19,1)
  p.box("A",x-7,y+42,13,9)
  p.box("D",x-7,y+42,13,2)
  p.box("M",x-6,y+44,11,1)
  p.box("L",x-6,y+45,10,5)
  p.box("R",x-6,y+45,1,1)
  p.box("R",x+3,y+45,1,1)
  p.layer("Linen and spoon")
  local a=p.right and -6 or 0
  local b=p.right and 2 or -6
  p.stamp(x+a,y+41,{"vvwwv","wWWWw","vWwWw","vwwWw","vWwwv","vwWwv","vwWwv","vBBVB","vwwWw","vvwwv","..vv."})
  p.stamp(x+b,y+34,{"DRRD","RGMMD","RMLMD","DMLRD",".DMD","..MR","..DM","..DR","..DR"})
end

local function leg(p,near,hip,knee,ankle,lift)
  p.layer(near and "Near leg" or "Far leg")
  local y=75-lift
  local coat=near and "T" or "P"
  local bright=near and "S" or "T"
  local function seam(col,dx,r)
    p.line(col,hip+dx,48,knee+dx,61,r+1)
    p.line(col,knee+dx,61,ankle+dx,y,r)
  end
  seam("k",0,4)
  seam(coat,0,3)
  p.line(bright,hip-2,51,knee-2,60,1)
  p.line(bright,knee-2,62,ankle-2,y-1,1)
  p.line("a",knee-2,61,knee+2,60)
  p.line("P",knee+2,62,ankle+2,y)
  p.stamp(ankle-4,y-4,{"kSSSSSSSk","kTTTTTTPk","kPaPPPPak"})
  if p.casual then
    p.stamp(ankle-7,y-2,{"...kTTTTTPk","...kSSSSTPk","...kvwwwvvk",".kkvWwwvvvk","kmmgggmmmEk","kgghhhgggmk","kkkkkkkkkkk"})
  else
    p.stamp(ankle-7,y-2,{"...kDDDDAAk","..kALMLLLDk",".kDMLLRMADk","kALRLLLAADk","kLMAAAADDkk","kRRMMMMLLDk","kkkkkkkkkkk"})
  end
end

local function arm(p,near,x,y,elbow,hand)
  p.layer(near and "Near arm" or "Far arm")
  local ex,ey,hx,hy=elbow[1],elbow[2],hand[1],hand[2]
  local ax,ay=x+(near and 10 or -10),y+25
  local function sleeve(ink,r)
    p.line(ink,ax,ay,ex,ey,r)
  end
  sleeve("k",4)
  sleeve(near and "B" or "N",3)
  p.line(near and "V" or "B",ax-1,ay-1,ex-1,ey-1,1)
  p.line("F",ax-2,ay-2,ax+1,ay-2)
  p.dot("H",ax-2,ay-1)
  p.line("N",ex-2,ey-3,ex+2,ey-4)
  p.line("k",ex,ey,hx,hy-1,3)
  p.line("q",ex,ey,hx,hy-1,2)
  p.line("s",ex-1,ey,hx-1,hy-1,1)
  p.line("t",ex-1,ey,hx-1,hy-1)
  p.stamp(ex-4,ey-3,{"kBBBBBNNk","kVFFFFVBk","kHFVVVVBk","kBBBBBNNk",".kNNNNNk"})
  if p.casual then
    sleeve("E",3)
    p.line("m",ax,ay,ex,ey,2)
    p.line("g",ax-1,ay-2,ex-1,ey,1)
    p.line("h",ax-2,ay-2,ax+1,ay-2)
    local u,v=math.floor(0.4*ex+0.6*hx),math.floor(0.4*ey+0.6*hy)
    p.line("k",ex,ey,u,v,3)
    p.line("m",ex,ey,u,v,2)
    p.line("g",ex-1,ey,u-1,v,1)
    p.line("E",u-2,v-1,u+2,v-1)
    p.line("h",u-2,v,u+2,v)
  end
  p.stamp(hx-3,hy-2,{".ksstqk","kttssrk","ktssrqk","ksrsrqk",".krrqk.","..kkk.."})
  if (near and not p.right) or (not near and p.right) then
    p.layer("Terminal")
    local wx,wy=math.floor((ex+hx*2)/3+0.5),math.floor((ey+hy*2)/3+0.5)
    if math.abs(ex-hx)>math.abs(ey-hy) then
      p.stamp(wx-2,wy-3,{"akkkk","kEEbk","kakak","kakkb","kakak","kbbbk",".kkk."})
    else
      p.stamp(wx-3,wy-2,{"kkkkkkk","kEbbbEk","kbkkkak","kbakabk","kkkkkkk"})
    end
  end
end

-- Each leg travels backward 10 pixels per contact, then clears the floor.
local gait={
  {-14,0,-10}, {-4,0,-6}, {6,0,1}, {14,2,6}, {7,6,-2}, {-6,4,-11}
}
local swing={9,4,-4,-9,-4,4}
local function stride(p,near,i)
  local a=gait[i]
  leg(p,near,near and 3 or -3,a[3],a[1],a[2])
end

local function sweatshirt(p,x,y,sway)
  p.layer("Knit")
  p.stamp(x-5,y+16,{"..kqqqqqqqk","..kqrrssrrk","..krrsssrqk",".kqssttsrqk","kEqssttsrqEk","kmEqsssrqEmk",".kmmqsrqmmEk","..kmmqqEmEk"})
  for j=0,29 do
    local l=x-10+math.floor((sway-x)*j/30)
    local r=l+20+(j>16 and 1 or 0)
    local t=y+21+j
    p.box("k",l-1,t,r-l+3,1)
    p.box("E",l,t,r-l+1,1)
    p.box("m",l,t,r-l-3,1)
    p.box("g",l+1,t,12+math.floor((29-j)/6),1)
  end
  p.stamp(x-10,y+20,{
    "...kmhqqrrrqkhmmk", "..khhErsstsrEmghggk", ".khhghEqrrqEmgghhggk",
    "khhggghEEEEEgggghhggk","hhgggggmmmmmggggghhg","hggggggggggggggggghh",
    "gggggggggggggggggggg","ghhgggggggggggggmmmg"
  })
  p.line("h",x-8,y+24,x-8,y+35)
  p.line("m",x-9,y+37,x-4,y+39)
  p.line("E",x+9,y+36,x+3,y+41)
  p.line("g",x+7,y+39,x+3,y+42)
  p.line("m",x-6,y+45,x+4,y+43)
  p.line("h",x-8,y+46,x-3,y+46)
  p.box("E",sway-10,y+48,21,3)
  p.box("m",sway-9,y+48,15,2)
  p.box("k",sway-9,y+51,20,1)
  p.box("v",sway+6,y+47,2,3)
end

local function plate(p,hold)
  local x,y=hold[1],hold[2]
  p.layer("Tools")
  p.stamp(x-8,y-1,{
    "kRRRRRRRRRRRRRRRk",
    "kGwwwwwwwwwwwwwGk",
    ".kLMMMMMMMMMMMLk.",
    "..kDDDDDDDDDDDk.."
  })
end

local function cut(p,n)
  local h=({37,42,47,43})[n]
  arm(p,false,-1,1,{-15,36},{-20,46})
  arm(p,true,-1,1,{9,36},{-7,h})
  p.layer("Tools")
  -- Knife tip reaches x=204 on the third contact, above the scallions.
  local d=({-3,-1,0,-2})[n]
  p.line("k",-16,h+d,-8,h)
  p.line("D",-10,h,-4,h,1)
  p.line("R",-9,h,-5,h)
  for i=0,6 do
    local y=h+math.floor(d*(6-i)/6)
    p.box("a",i-16,y,1,5)
    p.box(i<2 and "H" or "v",i-16,y+1,1,3)
    p.dot("W",i-16,y+4)
  end
  p.stamp(-9,h-1,{"tusr","rsrq"})
end

local function tap(p,n)
  local dy=({0,2,1,0})[n]
  arm(p,false,0,0,{-12,35},{-10,45+dy})
  arm(p,true,0,0,{12,35},{12,46})
  p.layer("Far arm")
  local tip=({49,53,49,51})[n]
  p.line("q",-9,45+dy,-8,tip)
  p.line("t",-10,45+dy,-9,tip-1)
  p.dot("s",-8,tip)
  p.line("s",-11,45+dy,-12,n==3 and 53 or 49)
  p.line("r",-12,46+dy,-14,48+dy)
end

local function kitchen(p,n,start)
  local dest=start and ({{-4,36},{-9,32},{-13,34},{-10,36}})[n]
    or ({{-5,40},{-9,45},{-4,39}})[n]
  arm(p,false,-1,1,{-13,33},{-13,39})
  arm(p,true,-1,1,{8,34},dest)
  p.layer("Tools")
  if start then
    local x,y=dest[1],dest[2]
    local tip=({-3,-6,-9,-6})[n]
    p.line("D",x,y-3,tip,43,1)
    p.line("G",x,y-3,tip,43)
    p.stamp(tip-1,41,{"RMR","GLM",".M."})
    p.stamp(x-2,y-1,{"tussr","ssrrq"})
  else
    p.line("s",dest[1],dest[2],dest[1]-2,dest[2]+3)
    p.dot("u",dest[1]-2,dest[2]+3)
  end
end

function art.draw(p,action,dir,n,spec)
  local walking=action=="walk" or action=="carry_walk"
  local lean=action=="chop" or action=="inspect" or action=="use_pc" or action=="cook_start" or action=="heat"
  local hold=spec.grip and spec.grip[n]
  local x=lean and -1 or 0
  local y=lean and 1 or 0
  local sway=0
  local i=(n+2)%6+1
  if walking then
    stride(p,false,i)
    stride(p,true,n)
    y=({1,0,-1,1,0,-1})[n]
    sway=({-2,0,1,2,1,0})[n]
  else
    leg(p,false,-5,-6,-8,0)
    leg(p,true,5,5,6,0)
    if (action=="idle" or action=="carry_idle") and n==2 then y=-1 end
    if action=="serve" then x=({0,-1,-2,-1})[n]; y=({0,0,2,1})[n] end
  end
  if p.casual then sweatshirt(p,x,y,sway) else uniform(p,x,y,sway) end
  local talking=action=="talk" or action=="carry_talk"
  local listening=action=="listen" or action=="carry_listen"
  local mouth=talking and (n-1) or 0
  local eyes=(action=="idle" and n==3) and "blink" or (lean or action=="tap" or (hold and not talking and not listening)) and "down" or "open"
  local nod=listening and n==2 or talking and n==3 or action=="chop" and n==3 or action=="inspect" and n==2
  if action=="inspect_photo" then
    -- The frame hangs above eye level. Hold the chin still while the gaze lifts.
    head(p,-2,n==2 and -2 or -1,0,n==3 and "blink" or "up")
  else
    head(p,x-1+(listening and -1 or 0),y+(nod and 1 or 0),mouth,eyes)
  end
  if hold then
    local a,b=hold[1],hold[2]
    arm(p,false,x,y,{-14,34},{a-4,b+3})
    arm(p,true,x,y,{math.min(10,a+22),36},{a+6,b+3})
    plate(p,hold)
  elseif action=="chop" then cut(p,n)
  elseif action=="tap" then tap(p,n)
  elseif action=="cook_start" or action=="heat" then kitchen(p,n,action=="cook_start")
  elseif action=="inspect_photo" then
    arm(p,false,x,y,{-12,35},{-10,46})
    arm(p,true,x,y,{7,35},{-6,n==2 and 19 or 20})
  elseif action=="inspect" or action=="use_pc" then
    local pc=action=="use_pc"
    arm(p,false,x,y,{-15,32},pc and {-27,29} or {-22,26+n})
    arm(p,true,x,y,{7,35},pc and {({-24,-26,-23})[n],({28,30,29})[n]} or {8,46})
  elseif action=="serve" then
    arm(p,false,x,y,{-14,35},{-17,45})
    arm(p,true,x,y,{8,36},{-4,43})
  elseif walking then
    arm(p,false,x,y,{-10+swing[i]//2,34+y},{-9+swing[i],45+y-math.abs(swing[i])//3})
    arm(p,true,x,y,{9+swing[n]//2,35+y},{4+swing[n]*2,45+y-math.abs(swing[n])//3})
  else
    arm(p,false,x,y,{-13,35+y},{-14,47})
    arm(p,true,x,y,{12,35+y},{11,46})
  end
end
return art
