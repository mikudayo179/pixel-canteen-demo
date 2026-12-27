local m=dofile("diners/ledger.lua")
local d={visitor=true,thigh=3,arm=3,width=11,waist=10,neck=23,hem=48,reach=0,lean=0,height=1,arc=.88,
  hands={-14,38,2,39},layers={"Bags","Grip"}}
function d.head(p,x,y,e,b,f)
  m.jaw(p,x,y,{{-7,7},{-8,8},{-9,8},{-9,9},{-9,9},{-9,9},{-9,9},{-9,9},{-9,9},
    {-9,9},{-9,9},{-9,9},{-9,9},{-9,8},{-8,8},{-8,7},{-8,7},{-7,6},{-6,5},{-5,3}})
  p.layer("Hair")
  p.stamp(x-11,y-4,{"......kkkkkkkkk","....kkbbbccdddcbkk","...kbddddddccccbbbk","..kbddccccccbccbbbck",
    ".kabccccbbbbbbbbabbak","kMMNNMMMMMMMMMMMMMMMMk","kGFGEFFFFFFEGFFFGFFFEk","kGGGGGGGGGGGGGGGGGGGGk",
    ".kBBBCCBCCBAAACBBBBBAk","..kAk...k.....kBCBCAk","...............kBCBBk","...............kBCBAk","...............kBBBAk","................kBAk"})
  m.ear(p,x+5,y+10)
  f(p,x-7,y+8,e,b,6,2)
  m.nose(p,x-11,y+11)
  p.layer("Glasses")
  p.stamp(x+1,y+10,{"...q","rrr.",".rs","sr","r.","..r",".r"})
  p.stamp(x-7,y+16,{"r.r.r.r.r",".r.r.r.r",".rr.r.r"})
end
function d.front(p,x,y,z)
  m.shirt(p,x,y,10,z)
  p.box("E",x-7,y+24,11,z-y-24)
  p.box("F",x-6,y+24,6,z-y-25)
  for j=1,4 do p.line("a",x-8,y+22+j*5,x+6,y+22+j*5) end
  p.box("d",x-2,y+23,2,z-y-24)
  p.box("M",x+2,y+27,4,6);p.box("N",x+2,y+27,4,1)
  p.layer("Collar")
  p.stamp(x-10,y+19,{"kkbbk.......kkbbkk","kMMMbkkkkkkbbNMMMk",".kaMNMMMMMMMMMMbk","..kbbaaFFaaabbkk","....kkbaabbkk"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy)
  p.box("b",sx-2,sy+4,5,3);p.box("M",sx-2,sy+4,5,1)
  m.cuff(p,hx,hy,"a","H")
end
local function bag(p,x,y,side,tilt)
  p.layer("Bags")
  for _,s in ipairs({-1,1}) do
    p.line("k",x,y,x+s*5+tilt,y+9,1)
    p.line("H",x,y,x+s*5+tilt,y+9)
  end
  x=x+tilt
  p.box("k",x-7,y+9,15,17)
  p.box("E",x-6,y+10,13,16)
  p.box("k",x-5,y+26,11,2)
  p.box("G",x-5,y+10,10,16)
  p.box("H",x-6,y+10,13,1)
  p.box("H",x-5,y+12,2,6)
  p.box("F",x-6,y+17,13,8)
  p.box("H",x-6,y+16,12,1)
  p.box("G",x-4,y+15,6,1)
  p.box("H",x+4,y+17,1,5)
  p.stamp(x-5,y+18,side==1 and {"M...MMM","MM.MNMMMk","..MMMMMMM","MM..MMM"} or {"...MMM..M",".MMMNMM.M","kMMMMMMM","..MMMM.MM"})
  p.dot("H",x+side*4,y+23)
end
local function pair(p,v,grip)
  for _,s in ipairs({-1,1}) do
    bag(p,s*16,v,s,0)
    if grip then m.grasp(p,s*16,v) end
  end
end
function d.cue(act,i)
  if act=="hourwait" then
    local n=({0,1,3,5,6,7,6,5,3,2,1,0,-1,-2})[i]
    return {far={-14,37},near={2-n,38-n*2},nod=n//3,lean=-n//3,eyes=i==5 and "blink" or i<4 and "back" or i<=10 and "down" or "search",
      mouth=i<7 and "still" or "quiet",finish=function(p) pair(p,51,false) end}
  end
  local j=act=="setbags" and i or 10-i
  local v=({46,47,49,50,51,49,47,46,45})[j]
  local n=({0,1,2,3,4,3,2,1,0})[j]
  return {near={16,v,13,36+n},far={-16,v,-14,36+n},nod=n,lean=-n,
    eyes=j<=2 and "front" or j==6 and "blink" or "down",mouth=j>=4 and j<=6 and "short" or "quiet",
    finish=function(p) pair(p,j<=5 and v or 51,j<=5) end}
end
d.emotions=dofile("fish_carrier/emotions.lua")
local handles={}
function d.loaded(s,rock,bob,arc)
  local x,y=s*16+math.floor(arc/5+.5),46+bob
  handles[s]={x,y}
  return x,y
end
local art=dofile("diners/acting.lua")(d)
local body=art.draw
function art.draw(p,act,dir,i,spec)
  local rock,bob=body(p,act,dir,i,spec)
  if act=="walk" then
    for _,s in ipairs({-1,1}) do
      local x,y=table.unpack(handles[s])
      bag(p,x,y,s,rock)
      m.grasp(p,x,y)
    end
  elseif act=="sit" or act=="rise" or act=="wait" then pair(p,51,false) end
  return rock,bob
end
return art
