local night=dofile("diners/night.lua")
-- Heavy shoulders, a clipped crest and rolled sleeves. The forearms
-- turn at the elbow, with a watch on the same wrist in either direction.
local d={height=-1,width=13,meal_width=11,waist=11,arm=4,thigh=4,hem=46,neck=22,reach=0,
  arc=.86,lean=0,forward=-1,hands={-14,37,4,39},special="warm"}
function d.head(p,x,y,eyes,mouth,face)
  p.layer("Face")
  p.stamp(x-10,y+1,{".....kkkkkkkkkk","...kkutttttttsskk","..kttuuuuttttsssrkk",".ktttttutttttsssrrk",
    ".ktuttuuutttttssrrqk",".ktttttttttttsssrrqk","ktttssssstttssssrrrqk","kutttttttssssssrrsrqk",
    "kttutttttttttssssrrqk","ktttttttttttttsssrqk","kttttutttttssssssrqk","kssttttsssssttssrrqk",
    "kttuttttttssssssrrk","ktttttttttssssssrqk","kstttttttssssssrrk","ksssttttttsssssrrk",
    ".ksstttttsssrrrrk",".krrsttssssrrrrk","..kqrrrssssrrqk","...kkkkkkkkkkk"})
  p.layer("Hair")
  p.stamp(x-10,y-1,{".......kkkkkkkk","....kkkBCBCBCBBkk","...kABCCCCCCBBBBAkk","..kAAABBBBBBAAAAAABk",
    "..kkkAAAkkkAAkkBBBAAk","..............kABBBAk","...............kBCCBk","...............kBCBCk",
    "................kBCBk","................kBBBk","................kABAk",".................kAAk",".................kkk"})
  night.ear(p,x+6,y+9)
  face(p,x-7,y+8,eyes,mouth,6,3)
  p.stamp(x-10,y+11,{"ktu","kttuqq","krsrq"})
  p.line("r",x+1,y+12,x+4,y+12)
  p.stamp(x-8,y+15,{"r......r.q",".q....r.q","..r.qq..r",".qqr.rrq"})
end
function d.front(p,x,y,bottom)
  p.layer("Seams")
  p.box("a",x-10,y+25,17,bottom-y-26)
  p.box("c",x-9,y+26,14,bottom-y-28)
  p.box("d",x-9,y+26,10,bottom-y-30)
  p.line("H",x-8,y+24,x-8,bottom-5,1)
  p.line("H",x+3,y+24,x+3,bottom-5,1)
  p.line("F",x-8,y+28,x+3,y+28)
  p.stamp(x-7,y+30,{"aaabbbbbbb","beeeeddddc","accbbbbbbb","bdddcddcca","bdddcccbba","bbbabbbbaa"})
  p.line("g",x-2,y+23,x-2,bottom-2)
  p.box("E",x-10,bottom-4,20,4)
  p.box("F",x-9,bottom-4,17,1)
  p.stamp(x-5,bottom-4,{"gNNNNNg","gMgFgMg","gMMMMMg"})
  p.layer("Collar")
  p.stamp(x-10,y+19,{".kee...qrrq....ddk","kaefkgrrrrqggkfedak",".kbdkFgggggFkdcbk","..kabckFFFkcbbak","....kaakgkaak"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy,back)
  p.line("E",sx,sy,ex,ey,3)
  p.line("F",sx-1,sy,ex-1,ey,2)
  p.line("G",sx-2,sy,ex-2,ey)
  p.line("r",ex,ey,hx,hy,3)
  p.line("s",ex-1,ey,hx-1,hy,2)
  p.line("t",ex-2,ey,hx-2,hy)
  p.line("E",ex-3,ey,ex+3,ey-1,1)
  p.line("H",ex-3,ey-1,ex+2,ey-2)
  if near==p.right then night.cuff(p,hx,hy,"g","i") end
end
d.emotions={
  nudge={{"down","still"},{"open","say",1,-1,2},{"front","round",0,-2,3},{"search","short",0,-2,2},{"open","quiet"}},
  join={{"open","quiet"},{"search","round",-1},{"front","short",1,-2,1},{"lift","say",-1,0,2},{"pleased","soft"}},
  joke={{"front","still"},{"open","short",1,0,1},{"pleased","say",0,-1,2},{"pleased","grin",1,-1,3},{"front","soft",0,0,1}},
  warn={{"front","quiet"},{"down","say",1},{"open","short",2,-1,2},{"back","say",0,1,1},{"open","still"}},
  keep={{"lift","quiet"},{"open","still",1},{"blink","quiet",1},{"search","still",0,-2},{"front","quiet",0,-1}},
  wince={{"lift","still"},{"front","short",1},{"blink","quiet",1},{"pleased","soft",1,-1},{"front","quiet"}},
  tense={{"down","still"},{"search","quiet",1},{"blink","still"},{"lift","quiet",-1,-1},{"front","still",-1}},
  agree={{"back","quiet"},{"open","still",1},{"blink","quiet",2},{"front","still",1,-1},{"open","quiet"}}
}
function d.cue(act,i)
  if act=="follow" then return night.follow(d,i,"short") end
  if act=="beckon" then return night.wave(14,i,false)
  elseif act=="hush" then
    local y=({39,34,30,26,23,22,23,26,31,35,39})[i]
    local x=({3,0,-3,-6,-8,-9,-9,-7,-4,0,4})[i]
    return {near={x,y,6,math.min(y+10,37)},eyes=i<4 and "back" or i<7 and "front" or "search",
      mouth=i>3 and i<8 and "round" or "still",finish=function(p)
        if i>=4 and i<=8 then
          p.layer("Fingers");p.stamp(x-2,y-8,{"krk","ktk","ktk","ktk","ktk","ksk","ksrkk","kstsrk","kstrrk"})
        end
      end}
  elseif act=="cover" then
    local x=({2,-1,-4,-6,-7,-6,-4,-2,3})[i]
    local y=({38,31,25,21,18,19,24,31,39})[i]
    return {near={x,y,6,math.min(38,y+10)},eyes=i<4 and "lift" or i<=6 and "front" or "pleased",
      mouth=i<=4 and "round" or "soft",finish=function(p)
        if i>=4 and i<=6 then
          p.layer("Fingers");p.stamp(x-4,y-2,{".krrrrrk","kttttssrk","krsttssrk","ksssrrrqk",".krrrqqk"})
        end
      end}
  elseif act=="urge" then
    local y=({37,33,30,29,32,30,33,35,36,37})[i]
    local x=({-14,-16,-19,-22,-24,-23,-24,-21,-17,-13})[i]
    return {far={x,y},nod=i==5 and 1 or 0,eyes=i<7 and "search" or "open",mouth=i<5 and "short" or "quiet",
      finish=function(p)
        if i>2 and i<9 then
          p.layer("Fingers");p.stamp(x-7,y-1,{".kssssrk","kttttttsk","krsssrrqk",".kkkkkkk"})
        end
      end}
  end
end
return dofile("diners/acting.lua")(d)
