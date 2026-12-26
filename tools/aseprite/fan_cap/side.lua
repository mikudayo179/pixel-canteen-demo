local night=dofile("diners/night.lua")
-- Berry knit hat with two cream rows. The braid follows the turning head,
-- the padded collar and short blue jacket stay with the shoulders.
local d={height=2,width=9,waist=9,arm=3,thigh=3,hem=49,neck=21,reach=-1,
  arc=1.02,lean=0,forward=-1,hands={-12,39,2,38},special="warm"}
function d.head(p,x,y,eyes,mouth,face)
  p.layer("Face")
  p.stamp(x-8,y+3,{"...kkkkkkkkk","..kstttttttssrk",".ksttuutttttssrk",".ktutttuttttssrrk",".ktttttttttsssrqk",
    "ktutttttttttssrrk","kutttttttttsssrqk","ktuttuttsttssssrk","kttutttttttssrrk","kssttttstsssssrrk",
    ".kstttttttssrrrk",".ktsttttsssrqrk","..ktsttttsssrrk","..kssssssrrrk","...krsssrrqk","....kkkkkk"})
  p.layer("Hair")
  p.stamp(x-10,y+1,{"...kkkkkkkkkkkkk","..kBBBBBBCCBBBBBBkk",".kBBBBBCCCCCCBBBCBBk","kBBBCBBBAABBBBBBBABBk",
    "kABCBBk....kBBAABBBBk","kABBk.......kBAABABAk","kABk.........kABBAABk",".kAk..........kABBAAk",".kk...........kABBAAk",
    "..............kBABABk","..............kABABAk","..............kABBBBAk","...............kBAABAk",
    "...............kCBBBAk","................kAAABk"})
  night.ear(p,x+5,y+9)
  p.stamp(x+7,y+14,{"kBBBBAk","kCBACBAk","kBACBBk",".kBBABk",".kACBAk",".kBBBAk","..kAAk","..kMMk","..kABAk","..kBCBk","...kBAk","....kk"})
  face(p,x-6,y+8,eyes,mouth,5,2)
  p.stamp(x-8,y+11,{"kt","ktuq",".kq"})
  p.stamp(x+1,y+12,{"ssr","rs"})
  p.layer("Cap")
  p.stamp(x-11,y-6,{".............kkk","...........kkGHGkk",".......kkkkGFGFGGk",".....kkHGGGGFGGFGkk",
    "...kkHGHGGFGGFFFEFEk","..kGHGGGGFGGFGFFFEFEk",".kGGFGFGGGFFGFFFFEFEk",".kHGGGGGFFFFFFFEEEEEk",
    ".kMMMMNNNNMNNNNNNMMMEk","kGHHGGGGGGGGGGGGGFFFEk","kGHGGGFGGGFGGFGFFFEFEk",".kEEEEEEEEEEEEEEEEEEEk"})
end
function d.front(p,x,y,bottom)
  p.layer("Seams")
  p.box("d",x-6,y+24,9,bottom-y-25)
  p.line("b",x-4,y+24,x-4,bottom-3)
  p.line("f",x-3,y+24,x-3,bottom-3)
  for i=1,3 do
    p.line("c",x-8,y+24+5*i,x-5,y+25+5*i)
    p.line("b",x-2,y+25+5*i,x+5,y+24+5*i)
    p.line("e",x-1,y+26+5*i,x+4,y+25+5*i)
  end
  p.box("E",x-7,bottom-3,14,3)
  p.line("F",x-5,bottom-2,x+5,bottom-2)
  p.layer("Collar")
  p.stamp(x-10,y+17,{"..kk..........kkkk",".kHMkgggggggkkHGGFk","kGHFMNNNNMMMHGGFFFEk","kHHGFHHGGGGGGFFEEEk",
    ".kGHHGGGGGGGFFEFFk","..kFFGGGGFFFFEEEkk","...kEEFFFFEEEkk","....kkkkkkk"})
  p.layer("Fastener");p.stamp(x-5,y+25,{"kMk","kNk","kMk","kMk"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy)
  p.line("b",sx-2,sy+3,sx+2,sy+4)
  p.line("b",ex-2,ey-3,ex+2,ey-2)
  p.line("e",ex-2,ey-2,ex+1,ey-1)
  night.cuff(p,hx,hy,"F","H")
end
function d.boot(p,x,y,near)
  p.stamp(x-3,y-8,{"gFFFGFg","gHHHGFg","gggEggg"})
end
d.emotions={
  hint={{"open","still"},{"down","short",1},{"lift","round",-1,-1,1},{"front","say",0,-1,2},{"open","quiet"}},
  whistle={{"open","quiet"},{"search","round",-1},{"front","short",1,-2,1},{"lift","say",-1,0,2},{"pleased","soft"}},
  dispute={{"front","quiet"},{"down","say",1},{"open","short",2,-1,2},{"back","say",0,1,1},{"open","still"}},
  chuckle={{"front","still"},{"open","short",1,0,1},{"pleased","say",0,-1,2},{"pleased","grin",1,-1,3},{"front","soft",0,0,1}},
  waitkick={{"lift","quiet"},{"open","still",1},{"blink","quiet",1},{"search","still",0,-2},{"front","quiet",0,-1}},
  worry={{"front","still"},{"open","quiet",1},{"blink","still",1},{"down","quiet",2,-1},{"open","still",0,-1}},
  hide={{"lift","still"},{"front","short",1},{"blink","quiet",1},{"pleased","soft",1,-1},{"front","quiet"}},
  far={{"down","still"},{"search","quiet",1},{"blink","still"},{"lift","quiet",-1,-1},{"front","still",-1}}
}
function d.cue(act,i)
  if act=="follow" then return night.follow(d,i,"soft") end
  if act=="wavehigh" then
    local v=night.wave(2,i,true)
    v.near={2,39}
    return v
  elseif act=="outline" then
    local x=({-9,-12,-15,-17,-18,-20,-21,-22,-23,-17,-12})[i]
    local y=({40,32,25,19,17,18,19,19,21,31,43})[i]
    return {near={11,46},far={x,y,-13,math.min(36,y+10)},nod=i>6 and 1 or 0,
      eyes=i<6 and "lift" or "front",mouth=i==8 and "short" or "quiet",finish=function(p)
        if i>2 and i<10 then
          p.layer("Fingers")
          p.stamp(x-8,y-4,{"kkk","kttkkk",".krtttkk","...krrttk","......ksrk"})
        end
      end}
  elseif act=="restrain" then
    local x=({2,0,-2,-5,-6,-5,-2,1,3})[i]
    local y=({38,32,27,24,22,23,28,34,39})[i]
    return {near={x,y,5,math.min(36,y+9)},eyes=i<4 and "front" or i<7 and "pleased" or "back",
      nod=i==5 and 2 or 1,mouth=i<4 and "quiet" or "soft"}
  elseif act=="ear" then
    local x=({3,6,10,11,10,9,12,8,2})[i]
    local y=({38,32,26,21,18,17,24,32,39})[i]
    return {near={x,y,14,math.min(37,y+10)},lean=i>=3 and i<=6 and 1 or 0,
      eyes=i==5 and "front" or i<=7 and "lift" or "search",mouth=i<6 and "short" or "quiet"}
  end
end
return dofile("diners/acting.lua")(d)
