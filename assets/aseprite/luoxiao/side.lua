-- Close-cut sides, pressed oxblood blouson, heavy ribbed cuffs.
local d={height=-1,width=13,meal_width=12,waist=10,arm=3,thigh=4,hem=47,neck=22,reach=1,
  arc=.88,lean=0,forward=-1,hands={-14,39,3,40},special="warm"}
function d.head(p,x,y,eyes,mouth,face)
  p.layer("Face")
  p.stamp(x-9,y+3,{"....kkkkkkkkkkk","..ksssttttsssrrkk",".ksttuuuutttsssrrk",".ktttuttttttsssrrqk",
    ".kttttttttsssssrrqk",".ktttssrssstsssrrqk",".kstttuttttttsssrrk",".kssssstttttssrrrrk",
    "kttuttsttttssrssrrk","kutstttttssssrrsrrk","krrttssssrsssssrqk",".kttttttttsssrssrqk",
    ".ktsssstttsssssrrk",".ksssssssssssrrqk","..ksstttssrsrrqk","..krssssssrrrqk",
    "...krrssssrrqk","....krrrrrqqk",".....kkkkkk"})
  p.layer("Hair")
  p.stamp(x-11,y-2,{"........kkk...kk","....kkkkCCBkkkCBkkk","..kkBCCBDCCCCBABBCBkk",
    ".kCBCCDCBBCCBBAABCBBBk","kBBCBBBAAABBAABBBBBBAk","kBBBAAkkkkkkAAABBBBBAk",
    ".kAAk.......kkAABABAAk",".kAk.........kAAACCCBk","..k...........kACBCCBk",
    "...............kCCBBCk","...............kBBBCBk","...............kBBCBBk",
    "................kBBABk","................kABAk",".................kAAk","..................kk"})
  p.stamp(x+5,y+9,{"qrsrrk","rstssrk","ssrsrqk","qsrsrrk","qrrrqk",".kqqk"})
  face(p,x-6,y+8,eyes,mouth,6,3)
  p.stamp(x-8,y+11,{"ktu","ktuq",".krq"})
  p.stamp(x+2,y+12,{"..r",".r"})
  p.line("q",x-4,y+16,x-1,y+16)
  p.stamp(x+6,y+13,{"kNk","kMk",".k"})
end
function d.front(p,x,y,bottom)
  p.layer("Seams")
  p.box("a",x-9,y+24,14,bottom-y-24)
  p.box("E",x-7,y+24,9,bottom-y-27)
  p.box("F",x-6,y+25,5,bottom-y-28)
  p.line("G",x-6,y+27,x-6,bottom-6)
  p.line("N",x-8,y+26,x-8,bottom-4)
  p.line("N",x+2,y+25,x+2,bottom-4)
  p.line("d",x+3,y+27,x+3,bottom-4)
  p.box("g",x-8,bottom-4,17,4)
  p.box("h",x-7,bottom-4,13,1)
  p.stamp(x-5,bottom-4,{"kNNNNk","kMhMNk","kNNNNk"})
  p.stamp(x+3,y+30,{"abbbba","effeed","aabbba"})
  p.layer("Collar")
  p.stamp(x-11,y+18,{"kcdck..........kdddk","kfedbk........kdeefdk",
   ".kdcck.kkkkkkkccbdk",".kbdcbkEEFFFEkdcbk","..kcccckGGGGkbbck","...kcbckFEEkbdck",
   "....kbbkGFkbdck",".....kakGFkbbk","......kkFFkak"})
  p.layer("Fastener")
  p.stamp(x+1,y+27,{"kMk","kNk","kMk","kNk"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy,back)
  p.line("c",ex-2,ey-1,ex+2,ey-2,1)
  p.line("b",ex-2,ey+1,ex+2,ey)
  p.box("g",hx-3,hy-2,7,4)
  p.box("h",hx-2,hy-2,4,3)
  p.box("N",hx-3,hy,7,1)
  p.box("M",hx-2,hy,2,1)
end
d.emotions={
  plain={{"search","quiet"},{"open","short",1},{"down","say",1,-1},{"front","short",0,-1,2},{"open","still",1}},
  ask={{"down","still"},{"front","short",0,-1},{"search","say",0,-2},{"lift","round",-1,-1},{"back","quiet"}},
  settle={{"front","quiet"},{"down","round",1,-1,1},{"open","short",1,0,2},{"pleased","say",0,0,3},{"open","soft"}},
  amused={{"open","quiet"},{"search","short",-1},{"front","say",1},{"pleased","grin",1,-1},{"back","soft"}},
  gauge={{"open","still"},{"down","quiet",1},{"blink","still",1},{"search","still",0,-1},{"front","still"}},
  accept={{"front","quiet"},{"open","quiet",1},{"blink","quiet",2},{"down","still",2,-1},{"open","quiet"}},
  uneasy={{"down","quiet"},{"front","still",0,1},{"blink","still"},{"back","short",-1,1},{"search","quiet"}},
  respect={{"search","still"},{"front","quiet",0,-1},{"blink","quiet",1,-1},{"pleased","soft",1,-1},{"open","quiet",1}}
}
function d.cue(act,i)
  if act=="salute" then
    local q=({0,1,2,3,4,3,2,0})[i]
    return {near={14-q,48},far={-14-q,47},lean=-q,nod=q,shift=-(q//2),
      eyes=i==1 and "front" or i<6 and "down" or "open",mouth=i>=5 and "quiet" or "still"}
  elseif act=="cuff" then
    local a=({13,10,7,3,0,-3,-4,1,6,12})[i]
    local b=({-14,-13,-11,-10,-9,-8,-8,-10,-12,-14})[i]
    local v=({46,42,38,35,33,33,34,37,41,46})[i]
    return {near={a,v,12,35},far={b,v+1,-15,37},eyes=i==1 and "front" or i>=9 and "search" or "down",
      nod=math.min(2,i-1,10-i),finish=function(p)
        if i>=5 and i<=7 then
          p.layer("Fingers")
          p.stamp(a-5,v-2,{".krrrkk","kttstssk","krsssrqk",".krrqqk"})
        end
      end}
  elseif act=="palm" then
    local x=({-14,-16,-18,-21,-23,-24,-21,-17,-14})[i]
    local y=({39,35,31,28,29,32,33,36,38})[i]
    return {far={x,y},near={2,40},lean=i>=3 and i<=7 and -2 or 0,eyes=i==6 and "front" or "search",
      mouth=i==4 and "short" or "quiet",finish=function(p)
        if i>=3 and i<=7 then
          p.layer("Fingers");p.stamp(x-7,y-1,{".krrrkkk","kstttttsr","krrrrrsrq",".kkkkkrq"})
        end
      end}
  elseif act=="knuckle" then
    local x=({-14,-16,-18,-20,-21,-21,-21,-21,-19,-17,-14})[i]
    local y=({39,36,33,30,31,29,30,31,34,36,38})[i]
    return {far={x,y},near={2,40},eyes=i<5 and "down" or i<8 and "open" or "front",
      nod=i==5 and 1 or 0,finish=function(p)
        if i>=3 and i<=9 then
          p.layer("Fingers");p.stamp(x-5,y,{".krsst","ksstsr","kskrqk","krkkk"})
        end
      end}
  end
end
return dofile("diners/acting.lua")(d)
