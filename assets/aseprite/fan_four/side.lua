local night=dofile("diners/night.lua")
-- Long shift. Broken fringe, tired cheeks, broad cream chevron, old wrist timer.
local d={height=0,width=11,waist=9,arm=3,thigh=3,hem=48,neck=22,reach=1,
  arc=.98,lean=-1,forward=0,hands={-13,38,2,39},special="warm",layers={"Sticks","Grip"}}
function d.head(p,x,y,eyes,mouth,face)
  p.layer("Face")
  p.stamp(x-9,y+2,{"....kkkkkkkkkk","..kssttttttsssrrk",".kstuutttttttssrrk",".ktutttuuttttsssrrk",
    ".kttttttttttssssrqk",".kttssssstttssssrqk",".ktutttttttsssssrrk",".ktttttttttsssrssrk",
    "ktuttttttttssssrrqk","kutttsstttsssssrrqk","krstsssstssssssrqk",".ktutttttssssrrrqk",
    ".kstttttttsssrrqk",".ksstttttssrrrqk","..ktsttssssrrrk","..ksssssssrrrk","...ksstsssrrk",
    "....krrrsrrqk",".....kkkkkkk"})
  p.layer("Hair")
  p.stamp(x-11,y-3,{"...........kk...k","....kk..kkkBCkkkBk","...kCBkkCCCBBBCCBkk","..kBBCCCDBBBBAABBCBBkk",
    "kkCCBBBABBCCBBBBAAACBBk",".kBBBAABAABBBABBBBBBBBk","kCABBAkkAABBAAkAAABBABAk","kkABAkk..kABk....kBABBAk",
    ".kAAk...kABk.....kBBABAk","kAAk....kAk......kABBAk","kk......kk.......kABAAk","..................kAAAk",
    "..................kABAk","...................kAAk","...................kBk","..................kAAk","..................kAk",
    ".................kAAk","................kAAk",".................kk"})
  night.ear(p,x+5,y+9)
  face(p,x-6,y+8,eyes,mouth,5,1)
  p.stamp(x-9,y+11,{".kt","kttu","krsq"})
  p.line("r",x-6,y+12,x-4,y+12)
  p.stamp(x-1,y+12,{"rrrs","..r"})
  p.stamp(x,y+16,{"r..r",".r"})
end
function d.front(p,x,y,bottom)
  p.layer("Seams")
  p.box("a",x-4,y+23,3,bottom-y-24)
  p.line("b",x-3,y+25,x-3,bottom-2)
  p.line("G",x-9,y+27,x-3,y+32,1)
  p.line("G",x-3,y+32,x+7,y+25,1)
  p.line("H",x-9,y+26,x-3,y+31)
  p.line("H",x-3,y+31,x+7,y+24)
  p.line("a",x-3,y+29,x-3,bottom-2)
  p.stamp(x+1,y+34,{"aaabbba","eefeeed","accccca","...NN"})
  p.box("a",x-8,bottom-3,15,3)
  p.line("d",x-7,bottom-2,x+4,bottom-2)
  p.layer("Collar")
  p.stamp(x-9,y+18,{"kk............kk","kHGk..kkkk..kGHk",".kHGkbabbbbkGHGk",".kGFbbdeebbbFGk",
    "..kebbaaaabbek","...kbbeeebbdk","....kkkkkkkk"})
  p.layer("Fastener");p.stamp(x-4,y+26,{"kNk","kMk","kNk"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy,back)
  p.line("G",sx-2,sy,ex-2,ey-3,1)
  p.line("H",sx-2,sy,ex-2,ey-3)
  night.cuff(p,hx,hy,"b","e")
  if near==p.right then p.stamp(hx-2,hy-1,{"kNNMk","kMbMk","akkk"}) end
end
d.emotions={
  waitplay={{"down","still"},{"open","say",1,-1,2},{"front","round",0,-2,3},{"search","short",0,-2,2},{"open","quiet"}},
  guess={{"down","quiet",1},{"front","round",1,-1},{"search","say",0,-2},{"lift","short",-1,-1,2},{"front","still"}},
  callout={{"front","still"},{"open","short",1,0,1},{"pleased","say",0,-1,2},{"pleased","grin",1,-1,3},{"front","soft",0,0,1}},
  argue={{"search","quiet"},{"front","short",0,1},{"lift","say",-1,1},{"down","round",1,0,1},{"open","still",1}},
  watchball={{"down","still"},{"search","quiet",1},{"blink","still"},{"lift","quiet",-1,-1},{"front","still",-1}},
  grin={{"search","still"},{"front","quiet",-1},{"blink","still"},{"front","soft",1,-1},{"pleased","quiet"}},
  sidelong={{"open","quiet"},{"search","still",0,1},{"blink","still",1},{"back","short",0,1},{"front","still",1}},
  fading={{"front","still"},{"open","quiet",1},{"blink","still",1},{"down","quiet",2,-1},{"open","still",0,-1}}
}
function d.cue(act,i)
  if act=="borrow" then return night.reach(d,i,true)
  elseif act=="hurry" then return night.wave(12,i,false)
  elseif act=="chewstick" then
    local x=({-15,-15,-14,-13,-12,-12,-12,-12,-13,-14,-14,-13})[i]
    local y=({36,31,26,22,20,19,18,19,23,27,32,37})[i]
    local hold=i>=5 and i<=8
    local u=hold and -6 or x+6
    local v=hold and 18 or y-3
    return {far={x,y,-17,31+math.max(0,y-30)//2},eyes=i<4 and "down" or i<=6 and "lift" or i<10 and "back" or "search",
      mouth=hold and "bite" or i>9 and "soft" or "quiet",nod=i>=9 and 1 or 0,
      finish=function(p)
        p.layer("Sticks")
        p.line("Q",x-8,y+2,u,v+1)
        p.line("V",x-8,y,u,v)
        night.grasp(p,x,y)
      end}
  elseif act=="liftpair" then
    local h=({37,32,28,23,19,17,16,20,25,31,38})[i]
    local x=({-12,-15,-17,-18,-18,-18,-17,-17,-16,-14,-13})[i]
    return {far={x,h,-15,math.min(36,h+11)},lean=-1,eyes=i<4 and "front" or i<=7 and "lift" or "pleased",
      mouth=i==6 and "say" or i>7 and "soft" or "short",finish=function(p)
        night.sticks(p,x,h,x-7,h-11)
      end}
  end
end
return dofile("diners/acting.lua")(d)
