-- Han Qiming. Swept side part, fine brass frames, slate waistcoat and a
-- folded cuff. The desk and rolling chair belong to the set.
local d={height=-1,width=10,waist=8,arm=3,thigh=3,hem=44,neck=22,reach=0,arc=.81,lean=-1,
  hands={-13,39,3,42},forward=-1,layers={"Citrus"}}
function d.head(p,x,y,eyes,mouth,face)
  p.layer("Face")
  p.stamp(x-9,y+3,{"...kkkkkkkkkkk","..kssttttsssssrrk",".kstttuuttssstsrqk",
    ".ktttuuttttttssrqk",".ktstttttttsssrrqk",".ktsrsssttssrrsrqk",
    ".kttttttuttsssrrqk",".kstttustttttssrqk","ktttussstttttssrrk",
    "kstuuttutttttssrqk","kqsttsrrsstsssrrqk",".kttstttttsssrrrqk",
    ".ktttttuttsssrrqk",".ksttttsstssrrqk","..kssssssrrrqqk","..kqrrrrrrqqk","...kqqqqqqk"})
  p.layer("Hair")
  p.stamp(x-10,y-1,{"......kkkkkkk","....kkCCDDCCCkkk","..kkBCCCDCCBCBBkk",
    ".kBCCCCCBBBABCCCBkk","kBBCCBBBBBBAABBCCBBk","kBBBBBAAAkkkABBBBBAk",
    ".kAAkk.....kABBCCBAk","..k.........kABBBBAk",".............kABCCBk",
    "..............kABBAk","..............kABBAk","..............kBAAAk",
    "..............kAABAk","..............kAAAk","...............kAAk","................kk"})
  if p.past then p.past.hair(p,x,y) end
  p.stamp(x+4,y+9,{"krrrq","rttsrk","ssrsqk","rsrsqk","qrqqk",".kk"})
  face(p,x-7,y+8,eyes,mouth,6,1)
  p.stamp(x-9,y+11,{"ktu","ktsq",".krq"})
  p.layer("Glasses")
  local b=y+8+((eyes=="down" or eyes=="taste") and 1 or 0)
  p.stamp(x-9,b,{"kEEMEEEEEEMEECCC","E....E.E....EFFG","E....E.E....F",".FFFFr..FGFF"})
end
function d.front(p,x,y,bottom)
  if p.past then return p.past.front(p,x,y,bottom) end
  p.layer("Seams")
  p.box("a",x-7,y+24,12,bottom-y-24)
  p.box("b",x-6,y+24,9,bottom-y-25)
  p.box("c",x-6,y+24,2,bottom-y-25)
  p.line("a",x-3,y+28,x-3,bottom-1)
  for j=y+32,bottom-2,5 do p.dot("e",x-4,j) end
  p.stamp(x,y+28,{"akaa","aMak","affa","cdda","aaaa"})
  p.layer("Collar")
  p.stamp(x-8,y+18,{"...e.....eef","..fferrreffe",".efffeefffea",".dfefGGffeaa",
    ".cedfFEfdaab",".accfGGdaabb","..aceGFeabc","..bacFGeab","...bacGab","....baaa"})
  p.layer("Fastener")
  p.stamp(x-1,y+29,{"aMe","bNe","aaa"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy,back,layer)
  p.layer(layer)
  p.line(back and "b" or "e",sx,sy,ex,ey,2)
  p.line(back and "c" or "f",sx-1,sy-1,ex-1,ey)
  p.line("a",ex-2,ey+1,ex+2,ey)
  p.line("f",hx-2,hy,hx+2,hy)
  if near~=p.right then p.stamp(hx-2,hy-1,{"aaaMa","akNka"}) end
end
local react=dofile("diners/reactions.lua")({
  weigh={{"front","short"},{"down","still",1},{"search","say",1,-1},{"open","short",0,-1},{"front","quiet"}},
  wry={{"back","still"},{"lift","round",-1},{"pleased","say",0,-1},{"front","grin",1},{"pleased","soft"}},
  doubt={{"open","still"},{"search","short",-1},{"blink","still"},{"back","quiet",1,-1},{"lift","still",-1,-1}},
  quiet={{"down","quiet",1},{"front","quiet"},{"blink","quiet"},{"back","still",0,1},{"front","still",1}}
})
function d.cue(act,i)
  if act=="call" then
    return {eyes=({"front","lift","search","blink","pleased","open"})[i],
      mouth=({"quiet","short","say","short","soft","still"})[i],nod=({0,-1,0,0,1,0})[i],near={9,47},far={-12,46}}
  end
  if act=="desk" then
    return {near={-4,35,8,38},far={-18,32},eyes=({"down","front","blink","search"})[i],nod=({1,0,0,0})[i]}
  end
  if act=="roll" then
    return {near=({{-4,35},{-1,36},{3,39},{6,41},{4,40},{1,38},{-4,35}})[i],
      far={-18,32},lean=({0,1,2,1,0,-1,-2})[i],shift=({0,1,1,0,-1,-2,-1})[i],
      eyes=({"down","back","front","lift","open","front","search"})[i],mouth=i==6 and "short" or "still"}
  end
  if act=="offer" then
    local hand=({{-8,34},{-10,33},{-12,32},{-15,30},{-17,29},{-20,28},{-22,28},{-21,29},{-17,30},{-13,32},{-9,34}})[i]
    return {near=hand,far={-12,40},eyes=i<4 and "down" or i>8 and "back" or "front",
      mouth=i==5 and "say" or i==7 and "soft" or "still",lean=i>=4 and i<10 and -2 or 0,
      shift=math.max(-4,1-math.min(i,12-i)),finish=function(p,a,b,x,y)
        p.layer("Citrus")
        p.stamp(x-4,y-7,{".kPPPPPk","kHMHPMHHk","kHGGPGGHk","kPPPPPPPk","kGGGGGGFk",".kGFGFFk","..kEEkk"})
        p.stamp(x-5,y-2,{".krttts","kstsrrq",".krrq"})
      end}
  end
  if act=="review" then
    return {near=({{-5,35},{-8,32},{-11,28},{-15,25},{-17,25},{-12,30},{-7,34}})[i],far={-18,34},
      shift=i>=3 and i<=6 and -2 or 0,eyes=i==4 and "search" or i==5 and "front" or "down",
      mouth=i==4 and "short" or i==5 and "say" or "quiet",finish=function(p,a,b,x,y)
        if i>=3 and i<=5 then p.layer("Fingers");p.stamp(x-7,y-2,{"..krrrk","kstttts","krrrrq"}) end
      end}
  end
  local v=react(act,i)
  v.near,v.far={-4,35,8,38},{-18,32}
  return v
end
return dofile("diners/rig.lua")(d)
