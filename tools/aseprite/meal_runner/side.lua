local m=dofile("diners/supper.lua")
-- Soft triangular sideburn against a clipped undercut, scored work mitts.
local d={width=10,waist=9,height=0,hem=46,thigh=3,arm=3,neck=23,reach=1,arc=1.05,lean=0,
  hands={-14,37,4,40},forward=-1,special="warm",layers={"Carriers","Receipt","Grip"}}
function d.head(p,x,y,eyes,mouth,face)
  p.layer("Face")
  p.stamp(x-9,y+2,{".....kkkkkkkk","...kuttsttttssk","..ktttuuttstttsrk",
    ".ktttttttttttssrrk",".ktttttttttttssssrk","kttttttttttssssrrk","kttsssssrsssssrrrk",
    "ktttstttttttssssrrk","ktttttttttsssrssrrk","kuttttutttttttsrsqk","ktttstssttttssssrqk",
    "kttttttstttsrrsrqk","ksttttttttssrstrqk",".krsttttsssrsrrk",".krsttttssrsrrk",
    "..ksssstrsrrqk","..krssrrsrrqk","...kqqrrrqkk","....kkkkkk"})
  p.layer("Hair")
  p.stamp(x-10,y-1,{"........kk..kkk",".....kkkCCkkBCCkk","..kkkDCDCCDCCBBCBk",
    ".kCBCCBCBCBCBBABBBk","kABAABABABAABAAAAABk",".kkAAAkkAAAAAAAABBBAk","....kk.....kkABABABAk",
    ".............kABCCBCk","..............kABBBCk","..............kACBBCk","..............kABAAAk",
    "..............kAAkkBk","..............kAk..Bk","..............kk...kk"})
  m.ear(p,x+6,y+10)
  face(p,x-7,y+8,eyes,mouth,6,3)
  p.stamp(x-10,y+11,{".tt","kttt","ktsrq",".qrr"})
  p.stamp(x-7,y+13,{"rrr...rssrrr",".........rqr","........rrq","q.r...r.rq",".rrsrrqrr"})
  p.dot("t",x+1,y+6)
end
function d.front(p,x,y,b)
  m.shirt(p,x,y,9,b)
  p.line("a",x-3,y+24,x-3,b-3,1)
  p.line("f",x-2,y+24,x-2,b-4)
  p.line("E",x-8,y+29,x+5,y+29,1)
  p.line("G",x-8,y+28,x+5,y+28)
  p.line("F",x+5,y+21,x-7,b-3,2)
  p.line("G",x+5,y+21,x-7,b-3,1)
  p.line("E",x+6,y+21,x-6,b-3)
  p.stamp(x-4,y+30,{"..kMMMk",".kNFFMk","kMFGEMk","kNNMMk",".kkkk"})
  p.stamp(x-8,b-8,{"kkEEEEEk","kFFGGGGFk","kFEEEEEFk","kEFFMFFEk","kEGGFFFEk",".kEEEEEk","..kkkkk"})
  p.layer("Collar")
  p.stamp(x-10,y+19,{"keee...qqq...cddek","kfeebkrrrrqkdfdedk",".kdeebksskdeedbk",
   "..kdeffkNfeebak","...kabcMMcdabk",".....kbcNkak"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy)
  p.line("a",sx-2,sy+3,sx+2,sy+2,1)
  p.line("G",sx-2,sy+2,sx+2,sy+1)
  m.cuff(p,hx,hy,"g","M")
end
d.emotions={
  checklid={{"down","quiet",1},{"front","round",1,-1},{"search","say",0,-2},{"lift","short",-1,-1,2},{"front","still"}},
  countdays={{"open","still"},{"down","short",1},{"lift","round",-1,-1,1},{"front","say",0,-1,2},{"open","quiet"}},
  paid={{"down","still"},{"open","say",1,-1,2},{"front","round",0,-2,3},{"search","short",0,-2,2},{"open","quiet"}},
  supper={{"front","still"},{"open","short",1,0,1},{"pleased","say",0,-1,2},{"pleased","grin",1,-1,3},{"front","soft",0,0,1}},
  glance={{"down","still"},{"search","quiet",1},{"blink","still"},{"lift","quiet",-1,-1},{"front","still",-1}},
  note={{"lift","quiet"},{"open","still",1},{"blink","quiet",1},{"search","still",0,-2},{"front","quiet",0,-1}},
  stillhere={{"search","still"},{"front","quiet",-1},{"blink","still"},{"front","soft",1,-1},{"pleased","quiet"}},
  doubt={{"open","quiet"},{"search","still",0,1},{"blink","still",1},{"back","short",0,1},{"front","still",1}}
}
local function carrier(p,x,y)
  p.layer("Carriers")
  p.stamp(x-8,y,{".....kkkkkkk","....kNMMMMMNk","....kMkkkkkMk","....kMk...kMk",
    ".kkkkkkkkkkkkkkk","kHHHHHHHHHHHHHHHk","kGGEGGGGGGGGGEGGk","kFFEFFFGFFFFFEFFk","kFFEEEEEEEEEEEFFk",
    "kFFEFFFFFFFFFEFFk","kFFEFFFFFFFFFEFFk",".kEkkkkkkkkkEEEk","kHHHHHHHHHHHHHHHk","kGGEGGGGGGGGGEGGk",
    "kFFEGFFFFFFFFEFFk","kFFEEEEEEEEEEEFFk","kFFEFFFFFFFFFEFFk",".kEEEEEEEEEEEEEk","..kkkkkkkkkkkkk"})
end
function d.cue(act,i)
  if act=="collect" or act=="promise" or act=="carrytalk" or act=="loadwait" then
    local lift=act=="collect"
    local x=lift and ({-27,-27,-27,-27,-26,-24,-21,-18,-15,-13,-12,-11})[i] or -11
    local y=lift and ({31,31,31,31,30,29,30,33,36,39,41,42})[i] or 42
    local z=lift and ({0,0,0,0,1,1,2,2,2,2,1,1})[i] or 1
    local q=lift and math.min(1,(i-1)/3) or 1
    local a=math.floor(-13+(x+13)*q)
    local b=math.floor(47+(y-47)*q)
    local t=math.floor(12+(x+7)*q)
    local g=math.floor(48+(y+z-48)*q)
    local talk=act=="promise" or act=="carrytalk"
    local up=not lift and i
    return {far={a,b,a<-15 and -16 or -12,36},near={t,g,13,36},lean=lift and (i<=7 and -2 or -1) or ({0,1,1,0,-1,0})[i],
      turn=up and i>1,nod=lift and (i<8 and 2 or 0) or ({0,0,1,2,1,-1})[i],
      eyes=lift and (i<=6 and "down" or i<10 and "front" or "search") or ({"down","front","blink","lift","search","open"})[i],
      mouth=act=="carrytalk" and ({"still","round","still","short","say","quiet"})[i] or
        talk and ({"quiet","short","say","round","short","soft"})[i] or i==5 and "short" or "still",
      finish=function(p) carrier(p,x,y);carrier(p,x+19,y+z);m.grasp(p,a,b);m.grasp(p,t,g) end}
  elseif act=="slip" then
    local x=({-14,-15,-17,-19,-21,-22,-22,-23,-22,-20,-19})[i]
    local y=({42,36,29,24,23,27,33,34,34,33,32})[i]
    return {near={12,48},far={x,y,-15,35},eyes=i<4 and "down" or i<7 and "lift" or "front",
      lean=i>=6 and -2 or -1,nod=i==8 and 2 or 0,mouth=i==7 and "short" or "quiet",
      finish=function(p)
        p.layer("Receipt")
        local u,v=i>7 and -23 or x,i>7 and 35 or y+1
        p.box("E",u-9,v-1,14,4);p.box("H",u-9,v-1,13,3);p.box("y",u-8,v,3,2)
        p.line("F",u-4,v,u+2,v)
        m.grasp(p,x,y)
      end}
  elseif act=="clockwise" then
    local a={{12,48},{10,43},{8,37},{3,32},{0,30},{-2,31},{-1,32},{2,35},{8,40},{12,47}}
    return {far={-12,46},near=a[i],eyes=i<4 and "search" or i<8 and "down" or "lift",
      mouth=i==6 and "short" or i==8 and "say" or "quiet",nod=i>=4 and i<8 and 2 or 0}
  elseif act=="nohurry" then
    return {turn=i>=4 and i<=6,lean=({0,1,2,1,-1,-2,0,1})[i],nod=i<4 and 1 or 0,eyes=i==3 and "blink" or i<6 and "back" or "front",mouth=i>6 and "soft" or "quiet"}
  end
end
return dofile("diners/acting.lua")(d)
