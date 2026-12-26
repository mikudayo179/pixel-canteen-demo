-- A light repair smock over rolled amber sleeves. The padded headset rests
-- around the collar. Only the check gesture brings out the short patch lead.
local d={height=1,width=10,waist=9,arm=3,thigh=3,hem=47,neck=22,reach=1,
  arc=1.03,lean=0,forward=-1,hands={-13,38,2,40},special="warm",relax=true,
  parts={"Back swing","Far leg","Near leg","Coat","Shirt","Seams","Headphones",
    "Far arm","Near arm","Face","Hair","Expression","Fingers","Utensils"},layers={"Cable","Connector"}}
function d.head(p,x,y,eyes,mouth,face)
  p.layer("Face")
  p.stamp(x-8,y+3,{"....kkkkkkkkkk","..kstttttttsssrrk",".ktuuutuutttssrrk",
    ".ktttttttttsssrqk",".ktutttttttssrrrqk",".kttttttttttssrrqk",".kttttttutttssrrqk",
    ".ksttttttttssssrrk","ktuuttussssssssrrk","kuttsstutttssrrrqk","krstttssssssrrrqk",
    ".kstttttttsssrqk",".ksttttttssssrqk","..kssstutssrrqk","...ksssstssrqk","....ksssrrrqk",".....kkkkkk"})
  p.layer("Hair")
  p.stamp(x-11,y-4,{".........kk...k","....kk..kCCkkkCkk","...kBBkkCDCBCDBCCkk..k",
    "..kBCCCDDDCCBBCCCDCkkBk",".kBCDDCCBBCCDDCBBCCBBk","kkBCDCBBBBCBBCCDCBBBAk",
    "kCBCCBBBBABBABBBCBBCCBk",".kBCBBBAAkBBBAkABBCBBBk","kCBBABAAk.kBAk.kABBBCBAk",
    "kkAkAAkk..kAk..kABBCBBk","..kBAk.....k....kABCBBAk","..kk............kABBABk",
    ".................kBBBAk",".................kABBAk","..................kBBk","..................kAk",
    "..................kk"})
  p.stamp(x+5,y+9,{"qssrq","rtssrk","srtrrq","rsrrqk","qrrqk",".kk"})
  face(p,x-6,y+8,eyes,mouth,5,2)
  p.stamp(x-8,y+11,{"kt","ktuq",".krq"})
  p.stamp(x,y+12,{"r.r",".r"})
  p.dot("r",x-5,y+12)
end
function d.front(p,x,y,bottom)
  p.layer("Seams")
  p.box("b",x-7,y+24,14,bottom-y-25)
  p.box("d",x-6,y+25,10,bottom-y-27)
  p.box("e",x-5,y+26,7,5)
  p.line("a",x-7,y+23,x-6,y+34,1)
  p.line("a",x+4,y+24,x+1,y+34,1)
  p.stamp(x-7,y+30,{"kMk....kMMk","kNk....kNNk","abbbbbbbbbb","beeeeeeeeed","bbbbbcccccb",
    "bdddddddccb","bcdddcccaab","bccccccaGMk","abbbbbbaFfk"})
  p.box("a",x-7,bottom-5,14,4)
  p.line("b",x-7,bottom-5,x+5,bottom-5)
  p.stamp(x+1,bottom-6,{"kNNkak","kMNkGk","kMMkFk","kNNkEk","kNNkkk","kFMk",".kk"})
  p.layer("Headphones")
  p.stamp(x-10,y+19,{"..kk.........kk",".kNhk.......kNHk","kiihk......khhNMk","khhhgkk..kkhgggik",
    "kNihhhhkkiigggNNk","kMNhgggiiiggkMNNk",".kkkgggggggkMFFMk","....kkkkkkkkiNHNk","............kkkk"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy,back,layer)
  p.line("F",sx,sy,ex,ey,2)
  p.line("G",sx-1,sy,ex-1,ey,1)
  p.line("H",sx-2,sy+1,ex-2,ey)
  p.line("E",ex-2,ey-1,ex+2,ey,1)
  p.line("G",ex-2,ey-2,ex+2,ey-1)
  p.line("r",ex,ey+1,hx,hy,2)
  p.line("s",ex-1,ey+1,hx-1,hy,1)
  p.line("t",ex-2,ey+2,hx-2,hy)
  p.box("a",hx-2,hy-1,5,2)
  p.box("e",hx-2,hy-1,2,1)
end
function d.boot(p,x,y,near,shape)
  p.stamp(x-3,y-7,{"igghh","egghi"})
end
d.emotions={
  idea={{"open","quiet"},{"lift","short",-1,0,1},{"front","say",0,-1,2},{"lift","round",-1,-2,3},{"pleased","soft",0,-1,1}},
  explain={{"down","quiet",1},{"open","short",1,-1,2},{"front","round",0,-2,3},{"search","say",0,-2,2},{"front","quiet"}},
  fumble={{"front","still"},{"open","short",0,1},{"down","round",1,1},{"back","short",1,2},{"pleased","quiet",1}},
  laugh={{"pleased","soft"},{"lift","say",-1},{"pleased","round"},{"front","grin",1,-1,1},{"pleased","grin"}},
  curious={{"down","still",1},{"front","quiet"},{"blink","quiet"},{"lift","short",-1,-2},{"front","soft",-1,-1}},
  tune={{"back","quiet"},{"front","soft",-1},{"blink","soft",1},{"pleased","soft",1,-1},{"front","quiet",-1}},
  lost={{"open","quiet"},{"down","short",1},{"blink","quiet",1},{"back","still",0,1},{"down","still",2}},
  focus={{"lift","quiet"},{"front","still",1},{"blink","still",1,-1},{"down","quiet",2,-2},{"search","still",1,-1}}
}
function d.cue(act,i)
  if act=="pulse" then
    local y=({37,33,30,33,34,30,33,34,31,32,36,38})[i]
    local x=({-13,-15,-17,-19,-19,-19,-19,-19,-19,-17,-15,-13})[i]
    local beat=i==5 or i==8
    return {far={x,y},near={2,40},eyes=i<5 and "down" or i==6 and "front" or i<=8 and "pleased" or "back",
      mouth=i>=7 and "soft" or "quiet",nod=beat and 1 or i==6 and -1 or 0,finish=function(p)
        if i>1 and i<=10 then
          p.layer("Fingers");p.stamp(x-5,y-1,{".krssr","ktstsr","krkrrq","kr..k"})
        end
      end}
  elseif act=="checkplug" then
    local x=({-3,-5,-7,-8,-9,-10,-9,-8,-7,-6,-4})[i]
    local y=({38,34,31,28,26,25,26,28,31,34,38})[i]
    return {near={x,y},far={x-10,y+6},eyes=i<6 and "down" or i>8 and "front" or "search",
      nod=i<6 and 1 or 0,lean=i>=3 and i<9 and -2 or 0,finish=function(p)
        p.layer("Cable")
        p.line("k",x-2,y,x-5,y+8,1);p.line("k",x-5,y+8,x-12,y+6,1)
        p.line("G",x-2,y,x-5,y+8);p.line("G",x-5,y+8,x-12,y+6)
        p.layer("Connector")
        p.stamp(x-6,y-6,{"..kMk",".kMNMk","kNMMMNk","kGEGGNk","kHGGFk",".kkFk"})
        p.stamp(x-4,y-1,{".krrk","kttssk","krssrk",".kqqk"})
        p.stamp(x-14,y+4,{".krrk","ksttsk","kssrqk",".kkk"})
      end}
  elseif act=="earcup" then
    local x=({11,11,10,8,6,5,6,9,11,12})[i]
    local y=({46,40,34,30,27,25,26,31,38,46})[i]
    return {near={x,y,14,35},far={-12,48},eyes=i<4 and "down" or i<7 and "back" or "pleased",
      nod=i==6 and 2 or 0,lean=i>=4 and i<8 and 1 or 0,finish=function(p)
        if i>=4 and i<8 then
          p.layer("Fingers");p.stamp(x-3,y-2,{".krrrk","kttssrk","ktssrrk","krrqqk"})
        end
      end}
  elseif act=="wave" then
    local x=({-12,-14,-16,-18,-20,-18,-16,-19,-18,-15,-12})[i]
    local y=({46,40,34,28,23,19,18,21,28,37,45})[i]
    return {far={x,y,-16,math.min(36,y+10)},near={11,47},eyes=i==5 and "lift" or "pleased",
      mouth=i>3 and i<=8 and "say" or "soft",finish=function(p)
        if i>=4 and i<=9 then
          p.layer("Fingers");p.stamp(x-3,y-6,{"..k.k",".ktktk","kttttk","kssttrk","kssrsqk",".krrqk"})
        end
      end}
  end
end
return dofile("diners/acting.lua")(d)
