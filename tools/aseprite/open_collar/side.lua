local m=dofile("diners/supper.lua")
local d={width=11,waist=9,height=-1,hem=45,thigh=3,arm=3,neck=22,reach=0,
  hands={-13,38,3,39},lean=-1,arc=1.12,forward=0,special="warm",layers={"Freight tag","Grip"}}
-- A high wave, a dimple and freckles on a long angular cheek.
function d.head(p,x,y,eyes,mouth,face)
  p.layer("Face")
  p.stamp(x-9,y+2,{"....kkkkkkkk","..kttttttsssssk",".ktutttttttssssrk",".kutttttttttsssrk",
   "ktttuuutttttsssrqk","kttttttttttsssssrk","kttssttttttssrrrk","kttttttttttssrssrk",
   "ktttttttttttsstsrk","ktttutttttttssssrk","kuttttttttssstsrrk","kttsttttsttstssrrk",
   "kttttttttttsssrqk",".kttttttttsssrrk",".ktttttttssrrrk","..kttttttssrrk","..kstttssrrqk","...krrssrqk","....kkkkkk"})
  p.layer("Hair")
  p.stamp(x-11,y-2,{".......kk...kkk","...kkkkBCkkkBCCkkk","..kBCCDCCCDDCBBCCBkk","kABDDDCBCDCCBCBBABBk",
    "kABBCBCBCCCBBBBABCBBk",".kkABBABBBBBBAABBBBBAk","...kkkAAkkkAAACBBCCBAk","....kAk....kkAABCCBBAk",
    "....kk.......kAABBBBAk","..............kAABCBAk","...............kABAAk","...............kAA.Bk","................k..Ak","...................kk"})
  m.ear(p,x+6,y+9)
  face(p,x-7,y+8,eyes,mouth,6,1)
  p.stamp(x-10,y+11,{".kt","kutrr",".krq"})
  for _,u in ipairs({-7,-5,0,2,3}) do p.dot("r",x+u,y+12+u%2) end
  p.dot("q",x+2,y+15)
end
function d.front(p,x,y,b)
  m.shirt(p,x,y,9,b,"f")
  p.box("E",x-6,y+24,8,b-y-25)
  p.box("G",x-5,y+24,6,b-y-25)
  p.box("H",x-5,y+26,4,b-y-31)
  p.line("F",x-5,y+34,x,y+33)
  p.line("F",x-3,b-4,x+1,b-4)
  p.box("a",x+2,y+26,1,b-y-28)
  for j=30,41,5 do p.dot("N",x+3,y+j) end
  p.stamp(x-10,y+29,{"bffeb","beedb","bcNcb","bcdcb","abbba"})
  p.layer("Collar")
  p.stamp(x-10,y+18,{".kk...qqqq....kk","kefekrsssrq.kkfeek","kefdeksttsrkeffedk","kddddekssrkeeedddk",
    ".kabdekrrkefdcbbk","..k.dekFFkfeck","....kekGGkecbk",".....akHHkcbk","......aHHaak","......aHHa"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy)
  p.line("a",ex-3,ey,ex+3,ey-1,1)
  p.line("f",ex-3,ey-1,ex+2,ey-2)
  p.line("r",ex,ey+1,hx,hy,2)
  p.line("s",ex-1,ey+1,hx-1,hy,1)
  p.line("t",ex-2,ey+1,hx-2,hy)
end
d.emotions={
  order={{"open","quiet"},{"search","round",-1},{"front","short",1,-2,1},{"lift","say",-1,0,2},{"pleased","soft"}},
  tease={{"pleased","quiet"},{"front","short",-1},{"lift","round",-1,0,2},{"pleased","say",0,-1,3},{"pleased","soft",1}},
  askhalf={{"front","still"},{"open","short",1,0,1},{"pleased","say",0,-1,2},{"pleased","grin",1,-1,3},{"front","soft",0,0,1}},
  cover={{"down","quiet",1},{"front","round",1,-1},{"search","say",0,-2},{"lift","short",-1,-1,2},{"front","still"}},
  play={{"search","still"},{"front","quiet",-1},{"blink","still"},{"front","soft",1,-1},{"pleased","quiet"}},
  doubt={{"open","quiet"},{"search","still",0,1},{"blink","still",1},{"back","short",0,1},{"front","still",1}},
  signal={{"down","still"},{"search","quiet",1},{"blink","still"},{"lift","quiet",-1,-1},{"front","still",-1}},
  understood={{"lift","still"},{"front","short",1},{"blink","quiet",1},{"pleased","soft",1,-1},{"front","quiet"}}
}
function d.cue(act,i)
  if act=="catchrim" or act=="sharehalf" then
    local catch=act=="catchrim"
    local a=catch and {{-14,37},{-16,34},{-18,30},{-20,26},{-22,23},{-23,22},{-24,22},{-23,23},{-22,26},{-20,31},{-17,35},{-14,38}}
      or {{-14,38},{-16,35},{-19,32},{-22,28},{-24,26},{-25,25},{-26,26},{-24,27},{-22,31},{-19,34},{-15,36},{-13,37}}
    local t=math.min(3,i//2,(13-i)//2)
    return {far=a[i],lean=-t,shift=-(t//2),nod=catch and t//2 or 0,
      eyes=i<4 and "down" or i<8 and (catch and "search" or "front") or "lift",
      near={3-t*2,39-t*2},mouth=i==6 and "round" or i==8 and "say" or catch and "still" or "soft",
      finish=function(p,x,y) if i>3 and i<10 then m.palm(p,x,y) end end}
  elseif act=="me" then
    local a={{3,39},{0,36},{-2,33},{-3,30},{-4,28},{-3,27},{-2,28},{-2,31},{1,34},{3,38}}
    return {near=a[i],lean=i<5 and 1 or i<8 and 2 or 0,eyes=i<3 and "down" or i<=6 and "lift" or "front",
      mouth=i==5 and "round" or i==6 and "say" or i==7 and "short" or "still",
      finish=function(p,_,_,x,y) if i>=3 and i<=7 then
        p.layer("Fingers");p.stamp(x-4,y-4,{"kkk","ktsk",".ktsk","..ksttk"}) end end}
  elseif act=="leavepass" or act=="clipback" then
    local out=act=="leavepass"
    local j=i
    local path={{-6,40},{-8,38},{-11,36},{-15,34},{-18,33},{-21,32},{-24,31},{-25,31},{-22,35},{-17,40},{-13,46}}
    local t=path[j]
    if not out then
      local fasten={{-13,46},{-16,41},{-19,36},{-22,33},{-24,30},{-26,29},{-26,26},{-25,25},{-23,30},{-18,37},{-13,45}}
      return {far=fasten[i],near={12,47},lean=i>3 and i<9 and -2 or 0,
        eyes=i<9 and "down" or "lift",nod=i<=5 and 1 or 0,mouth=i==7 and "short" or "quiet"}
    end
    return {far=t,near={12,47},eyes=j<=3 and "down" or j>8 and "lift" or "front",nod=j<5 and 1 or 0,
      lean=j>5 and -1 or 0,mouth=i==5 and "short" or i==10 and "soft" or "still",
      finish=function(p,x,y) if j<=8 then m.tag(p,x-4,y-2);m.grasp(p,x,y) end end}
  end
end
return dofile("diners/acting.lua")(d)
