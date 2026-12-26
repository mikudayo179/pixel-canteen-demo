local night=dofile("diners/night.lua")
-- The old partner. Large belly, thinning pepper-grey hair and a quilted
-- ochre jacket. His spoon stays in hand through the silence.
local d={height=0,width=13,meal_width=11,waist=14,arm=4,thigh=4,hem=48,neck=23,reach=1,arc=.82,
  lean=0,forward=0,hands={-14,39,4,40},special="warm",layers={"Spoon","Saucer","Stack","Grip"}}
function d.head(p,x,y,eyes,mouth,face)
  p.layer("Face")
  p.stamp(x-10,y+1,{".....kkkkkkkkkkk","...kkstuuttttssskk","..kttuuuuttttsssrkk",".kuttttutttttsssssrrk",
    ".ktutttuuuttttssssrrk","ktttttttttttttsssrqrk","ktttssssttttssssrrrqk","kutttttttssssssrrsrqk",
    "kttutttttttttssssrrqk","ktttttttttttttsssrqk","kttttutttttsssssrrrqk","kssttttsssssttssrrrqk",
    "kttuttttttssssssrrqk","ktstttttttssssssrrqk","kstttttttssssssssrqk","ksssttttttsssssrrqk",
    ".ksttuuutttsssrrrqk",".ksstttttssssrrrqk","..krrsttsssrrrqqk","...kqqrrrrrrqqk","....kkkkkkkkkk"})
  p.layer("Hair")
  p.stamp(x-11,y-1,{".............kkk",".......kkkkkkBCCkk","....kkkCBABABBBCCBkk","...kDBCkk...kkABCDBBk",
    "...kkk........kkABBCBk","...............kBCDCBak","...............kBCDBCBAk","................kBCDCCAk",
    "................kBCCCCBk","................kBCCDBBk","................kABCBBBk",".................kBBBBBk",
    ".................kAAABAk","..................kBBCBk","..................kBCBBk","..................kCDBk",
    "..................kBAk","..................kkk"})
  night.ear(p,x+6,y+10)
  face(p,x-7,y+8,eyes,mouth,6,2)
  p.line("s",x-6,y+4,x+2,y+4)
  p.line("s",x-4,y+6,x+3,y+6)
  p.stamp(x-10,y+10,{"ktu","kuttt","ktsrsq"})
  p.stamp(x-9,y+13,{"rBCBBABBr","BAA....ABC","B.......AB"})
  p.layer("Hair")
  p.stamp(x-5,y+18,{"q.CBBCCr","rrrBBr"})
  p.stamp(x+2,y+11,{"..r",".r.r","..r"})
end
function d.front(p,x,y,bottom)
  p.layer("Seams")
  p.box("a",x-8,y+23,12,bottom-y-24)
  p.box("E",x-7,y+24,10,bottom-y-26)
  p.box("F",x-6,y+26,7,bottom-y-29)
  for v=y+28,bottom-4,5 do
    p.line("G",x-6,v,x+1,v)
    p.line("b",x+4,v,x+9,v-1)
    p.line("e",x+4,v+1,x+8,v)
  end
  p.line("f",x-9,y+26,x-9,bottom-4)
  p.line("e",x+4,y+26,x+4,bottom-4)
  p.stamp(x+4,y+29,{"aaaaaaa","efeffed","cbbabbb","cccaMba","cddabba","baaaaab"})
  p.box("b",x-12,bottom-4,24,3)
  p.line("d",x-11,bottom-4,x+5,bottom-4)
  p.layer("Collar")
  p.stamp(x-11,y+19,{"kkk...qqqqq......kk","kefekgrrrssrrggkedek","kfedckEEEEEEEEkedcbk",
    ".kfeebkGGGFFFkdcbbk","..kfeckFFFFFkecbak","...kdbkEEEEkdcak","....kakGGGkcbak"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy,back)
  p.line("b",sx-2,sy+3,sx+3,sy+2)
  p.line("f",sx-2,sy+4,sx+1,sy+3)
  p.line("b",ex-3,ey-2,ex+2,ey-3)
  night.cuff(p,hx,hy,"E","G")
end
local function spoon(x,y,eyes,mouth,nod,t,meat)
  return {far={x,y,-16,35},eyes=eyes,mouth=mouth,nod=nod,finish=function(p)
    p.layer("Spoon")
    p.line("k",x+3,y+1,x-9,y+t,1)
    p.line("M",x+3,y,x-9,y+t-1)
    p.stamp(x-13,y+t-3,{"..kkkk",".kNNNNMk","kNMMMMMk",".kGGGGk","..kkkk"})
    if meat then p.stamp(x-12,y+t-4,{".aaba","kfecbk","abcbba"}) end
    night.grasp(p,x,y)
  end}
end
d.emotions={
  sharepay={{"open","still"},{"down","short",1},{"lift","round",-1,-1,1},{"front","say",0,-1,2},{"open","quiet"}},
  remember={{"front","quiet"},{"down","say",1},{"open","short",2,-1,2},{"back","say",0,1,1},{"open","still"}},
  fishhead={{"front","still"},{"open","short",1,0,1},{"pleased","say",0,-1,2},{"pleased","grin",1,-1,3},{"front","soft",0,0,1}},
  counted={{"down","still"},{"open","say",1,-1,2},{"front","round",0,-2,3},{"search","short",0,-2,2},{"open","quiet"}},
  reckon={{"lift","quiet"},{"open","still",1},{"blink","quiet",1},{"search","still",0,-2},{"front","quiet",0,-1}},
  miss={{"front","still"},{"open","quiet",1},{"blink","still",1},{"down","quiet",2,-1},{"open","still",0,-1}},
  relieved={{"lift","still"},{"front","short",1},{"blink","quiet",1},{"pleased","soft",1,-1},{"front","quiet"}},
  looking={{"down","still"},{"search","quiet",1},{"blink","still"},{"lift","quiet",-1,-1},{"front","still",-1}}
}
function d.cue(act,i)
  if act=="peer" then
    local z=({0,1,2,3,4,5,4,3,2,1})[i]
    return {near={13-z,47-z},far={-14-z,47-z},eyes=i<5 and "front" or i<7 and "back" or "search",
      lean=-z,shift=-z//2,nod=z//2,mouth=i==6 and "short" or i>6 and "still" or "quiet"}
  elseif act=="stophand" then
    local x=({-13,-16,-18,-21,-23,-24,-21,-18,-15,-14})[i]
    local y=({39,35,31,27,25,24,29,32,37,39})[i]
    return {far={x,y},eyes=i<=4 and "down" or i<8 and "front" or "pleased",mouth=i==5 and "short" or "quiet",
      finish=function(p)
        if i>2 and i<=7 then
          p.layer("Fingers")
          p.stamp(x-4,y-7,{"..k.k","kktktkk","ktktktk","kttttsk","ksttssk","kstrssk","krsssrk",".krrqk"})
        end
      end}
  elseif act=="spoon" then
    local x=({-12,-14,-16,-17,-18,-17,-16,-15,-14})[i]
    local y=({37,33,30,28,28,25,23,22,22})[i]
    return spoon(x,y,i<=6 and "down" or "search","quiet",i<=6 and 1 or 0,i<=5 and 3 or 0,i>=5)
  elseif act=="question" then
    return spoon(-14,22,({"search","front","lift","front","open"})[i],
      ({"quiet","short","say","round","still"})[i],i==3 and -1 or 0,0,true)
  elseif act=="hang" then
    return spoon(-14,22,({"open","down","blink","front","search"})[i],"still",i>=2 and 1 or 0,0,true)
  elseif act=="explainbill" then
    return spoon(-14,22,({"search","front","down","front","open"})[i],
      ({"still","say","short","round","quiet"})[i],i==3 and 1 or 0,0,true)
  elseif act=="murmur" then
    return spoon(-14,22,({"open","down","down","front","search"})[i],
      ({"still","quiet","short","still","quiet"})[i],i==3 and 2 or i==2 and 1 or 0,0,true)
  elseif act=="returnspoon" then
    local x=({-14,-16,-18,-20,-22,-23,-24,-25,-22,-19,-16,-14})[i]
    local y=({22,22,23,24,25,26,27,28,31,34,36,39})[i]
    if i<=8 then return spoon(x,y,i<=3 and "down" or "front","still",0,i==1 and 0 or 1,i<=5) end
    return {far={x,y},eyes="down",nod=1}
  elseif act=="dish" then
    local x=({-12,-14,-16,-17,-18,-19,-18,-17,-15,-14})[i]
    local y=({40,37,35,33,32,31,32,34,38,41})[i]
    return {near={14,47},far={x,y},nod=i>=7 and 1 or 0,eyes=i<=4 and "down" or "front",mouth=i==6 and "say" or "quiet",finish=function(p)
      p.layer("Saucer")
      p.stamp(x-9,y-6,{"..kkkkkkkkkkkk","kMNNNNNNNNNNNMk","kNMMMMMMMMMMMNk",".kHMMMMMMMMHHk","..kkGGGGGGkk","....kkkkkk"})
      night.grasp(p,x,y)
    end}
  elseif act=="packthree" then
    local y=({35,34,32,30,29,28,29,30,31,31,32})[i]
    local x=({-21,-20,-19,-18,-17,-16,-15,-15,-15,-15,-15})[i]
    return {near={x+9,y+4,5,38},far={x-8,y+2,-18,39},eyes=i<8 and "down" or i<10 and "front" or "pleased",
      nod=i<6 and 2 or 1,mouth=i>9 and "soft" or "quiet",finish=function(p)
        p.layer("Stack")
        for j=0,2 do
          local l=x-9+(2-j)*math.max(0,5-i)
          p.stamp(l,y+3-j*6,{"kkkkkkkkkkkkkkkkkkk","kNNNNNNNNNNNNNNNNMk","kMMMGGMMMMMMMMGGMMk",
            "kddddcdddddddcddcbk",".kecGcdcccccccGGck",".kbbabbbbbbbbbbabk","..kkkkkkkkkkkkkkk"})
        end
        night.grasp(p,x-8,y+2)
        night.grasp(p,x+9,y+4)
      end}
  end
end
return dofile("diners/acting.lua")(d)
