-- Wind-chewed bun, cream binding, two-tone waterproof oversleeves.
local d={height=2,width=11,waist=10,arm=3,thigh=3,hem=48,neck=21,reach=1,arc=1.02,lean=0,
  forward=-1,hands={-14,39,2,40},layers={"Pencil","Sticks"},special="warm"}
function d.head(p,x,y,eyes,mouth,face)
  p.layer("Face")
  p.stamp(x-9,y+3,{"....kkkkkkkkk","..ksssssssssrrkk",".ksttuutttttsssrrk",".kttttttttttsssrrk",
    ".ktttttttttssssrqqk",".ktttttttttsssrrqqk",".ktttttuuttsssrqrqk",
    ".ksttstttttsrrsrqqk","ktuuuttttttssrsrqk","kttsstttssssrrsrqk","krttttssrsrrssrqk",
    ".ksttttttssssrqk",".kstttttsssssrrk",".ksssstutssrrqk","..ksssssssrrqk","...kssssrrrqk","....krssrrqk",".....kkkkk"})
  p.layer("Hair")
  p.stamp(x+6,y+1,{"...kkk...k",".kkABAk.kB","kBBCCBBCBk","kBCDBBBBAk","kCBBABAAABk","kBABBBAABk",".kAAABBBk","..kABBBAk","..kAkkBAk","..k...kk"})
  p.stamp(x-11,y-3,{"........kkk","....kkkkBCCkkkk","...kCBCBBCCCBBBkk","..kCBBBCDDCBBAABBkk",
    ".kCBBCCBBBABBBAAAABk","kCBBBCBABBAAABBBBBAk","kBBBAABBAk..kACBBAAAk",
    "kBBAAAkk....kABCCABAk",".kAAk........kABCCBAk",".kAk..........kABBAAk",
    ".kk...........kABBAAk",".k.............kBBAAk","...............kABBAk","................kAAk","................kAk"})
  p.stamp(x+8,y+3,{"kGk","kHGk",".kHk","..kGk"})
  if p.past then p.past.hair(p,x,y) end
  p.stamp(x+4,y+9,{"qrsrq","rttsrq","rssrqk","qsrrqk",".qqqk",".kMk","..k"})
  face(p,x-6,y+8,eyes,mouth,5,2)
  p.stamp(x-9,y+11,{".ku","ktuqr",".krq"})
  if not p.past then p.line("r",x+1,y+12,x+2,y+12) end
end
function d.front(p,x,y,bottom)
  if p.past then return p.past.front(p,x,y,bottom) end
  p.layer("Seams")
  p.box("b",x-7,y+25,9,bottom-y-26)
  p.line("F",x-5,y+24,x-5,bottom-3,1)
  p.line("H",x-5,y+24,x-5,bottom-3)
  p.line("c",x-2,y+27,x-2,bottom-4)
  for t=0,2 do p.stamp(x-4,y+29+5*t,{"kGNk","kNFk"}) end
  p.line("F",x-7,bottom-3,x+6,bottom-3)
  p.stamp(x+1,bottom-10,{"bcccccb","eGffGGe","baaaaab","bcddccb",".bbbbb"})
  p.layer("Collar")
  p.stamp(x-8,y+18,{"kFEk.......kFGGk","kHGFk.....kGHHFk","kGHGGkkkkGHHGFk",
    ".kFGGGHHHHGFkk","..kEFGGGGFEk","...kEEFFEEk","....kkFFFk",".....kEGFk"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy,back,layer)
  if p.past then return p.past.cuff(p,ex,ey,hx,hy) end
  p.line("g",ex,ey,hx,hy,2)
  p.line("i",ex-1,ey,hx-1,hy,1)
  p.line("h",ex+1,ey,hx+1,hy)
  p.line("F",ex-2,ey-2,ex+2,ey-2,1)
  p.line("G",ex-2,ey-2,ex+2,ey-2)
  p.box("N",hx-2,hy-1,5,2)
end
function d.boot(p,x,y,near,shape)
  p.stamp(x-4,y-6,{"lhhil","iiggg","gllhh"})
end
d.emotions={
  press={{"down","quiet"},{"open","short",1},{"lift","round",-1},{"search","say",0,-1},{"front","still",1}},
  dictate={{"front","still"},{"down","round",1},{"open","say"},{"front","short",-1},{"search","still",0,-1}},
  tease={{"back","quiet"},{"search","short",1},{"front","round"},{"pleased","grin",1,-2},{"open","soft"}},
  weigh={{"open","quiet"},{"down","short",1},{"blink","still",1},{"down","still",2,-1},{"back","quiet",1}},
  spot={{"down","quiet",1},{"down","still",2},{"blink","still"},{"lift","short",-1,-1},{"front","still",0,-2}},
  listenhard={{"open","still"},{"front","quiet",-1},{"blink","quiet",0,-1},{"back","quiet",0,1},{"search","quiet",1}}
}
function d.cue(act,i)
  if act=="fold" then
    return {near={-4,i==4 and 40 or 41},far={-17,42},eyes=({"open","blink","front","down"})[i],
      bob=i==3 and 1 or 0,nod=i==4 and 2 or 0}
  elseif act=="note" or act=="ready" then
    local note=act=="note"
    local u=(note and {-3,-5,-7,-8,-10,-9,-7,-6,-5,-3} or {2,0,-3,-6,-7,-6,-5})[i]
    local h=(note and {37,35,34,35,36,38,39,38,35,34} or {39,36,34,32,31,33,34})[i]
    return {near={u,h},far={-21,40},nod=i>3 and i<9 and 2 or 0,eyes=i>8 and "front" or "down",
      lean=i>2 and i<9 and -2 or 0,finish=function(p)
        p.layer("Pencil")
        p.box("k",-22,36,15,9);p.box("G",-21,37,13,7);p.box("H",-21,37,12,6)
        for n=0,2 do p.line("F",-19,38+n*2,-11,38+n*2) end
        if note then
          for j=4,math.min(i,8) do p.stamp(({-14,-16,-16,-13,-12})[j-3],({38,39,41,42,40})[j-3],{"cc"}) end
        end
        p.line("k",u-6,h+4,u+4,h-6,1);p.line("e",u-5,h+3,u+4,h-6)
        p.stamp(u-3,h-2,{".krrrk","kstttrk","krsssrk",".krqrk"})
        p.stamp(-24,39,{".krsk","ktsrq","krrqk",".kk"})
      end}
  elseif act=="halt" then
    local x=({-5,-7,-9,-10,-10,-9,-7,-5})[i]
    local y=({36,33,30,28,28,31,34,37})[i]
    return {near={x,y},far={-19,39},lean=-1,eyes=i<4 and "down" or i==4 and "lift" or "front",
      mouth=i==5 and "short" or "quiet",finish=function(p)
        p.layer("Sticks")
        for a=0,1 do
          p.line("E",x-13,y+6+a*3,x+4,y-4+a*2,1)
          p.line("H",x-13,y+6+a*3,x+4,y-4+a*2)
        end
        p.stamp(x-3,y-2,{"..krrk","ktttssk","krsssqk",".krrqk"})
      end}
  elseif act=="clasp" then
    return {near={1,40},far={-15,40},eyes=i==2 and "blink" or i<6 and "down" or "search",
      lean=({0,-1,-2,-3,-4,-2,0})[i],nod=({0,1,2,3,3,2,1})[i],mouth=i==6 and "short" or "quiet"}
  end
end
return dofile("diners/acting.lua")(d)
