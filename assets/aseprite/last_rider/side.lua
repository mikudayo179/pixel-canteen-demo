local m=dofile("diners/supper.lua")
-- An uneven fringe and a mended scarf, light against the last bus window.
local d={width=10,waist=9,height=0,hem=48,arm=3,thigh=3,neck=22,lean=0,reach=1,
  arc=.96,hands={-13,38,2,39},forward=-1,relax=true,special="warm",layers={"Chopsticks","Grip"}}
function d.head(p,x,y,eyes,mouth,face)
  p.layer("Face")
  p.stamp(x-9,y+1,{"....kkkkkkkkk","..ktttttttttssrk",".ktttttuttstssrrk",".ktttuuuuttsttsrqk",
   "kttttttttttttsssrk","ktttttssttttsssrqk","ktttsttttttttssrqk","ktttttttttsstssrrk",
   "ktsstttsttttttssrk","ktttttttttttsstsrk","ktttutttttsstssrqk","ktuuttttttttsrsrrk",
   "kttttsttttsssssrrk","ksttttttttssrsrqk",".ktttttttsssrrqk",".ksttttttssrrqk",
   "..ksstttssrrk","...kqrrsrqk","....kkkkkk"})
  p.layer("Hair")
  p.stamp(x-11,y-2,{".....kk..kkk","....kABkkBBAkkkkk","..kkBCBDCCCBBBCBBkk","..kBCBCCBCBBBDCBCBBk",
    ".kBCCCBBBABBBBCBBBAkk","kABBCBABAAABBAABAABCBk","kBBAABAk..kBCCABAAABAk",".kABABk....kABAACBCBAk",
    "..kAAk.....kAk.ABABBk","..kkk.......k..kBBACBk","...k...........kAABCBk",
    "...............kAABBAk","...............kAkkBBk","...............kAk.AAk","................k..kABk","..................kBBAk","..................kAAk",".................kABk","..................kk"})
  m.ear(p,x+6,y+10)
  face(p,x-7,y+8,eyes,mouth,6,2)
  p.stamp(x-10,y+11,{".kt","ktu",".ktrq"})
  p.line("r",x-1,y+11,x+1,y+11)
  p.stamp(x+3,y+13,{"r.s",".rr"})
end
function d.front(p,x,y,b)
  m.shirt(p,x,y,9,b)
  p.line("a",x-3,y+26,x-3,b-2)
  p.line("e",x-2,y+26,x-2,b-3)
  for v=31,43,5 do p.stamp(x-1,y+v,{"aM","aa"}) end
  p.line("b",x+3,y+36,x+7,y+40,1)
  p.line("e",x+3,y+37,x+6,y+40)
  p.line("b",x-7,y+36,x-8,y+39,1)
  p.layer("Collar")
  p.stamp(x-10,y+18,{"..kFE.......kFFFGk","kEFFFGGrrrrkFGGHHGk","kGHHGGGFFFFGHHGFFEk","kFFFGGGGGGGGGGFFEk",
    ".kEEFFFGGGFFFEFEk","..kFFEEEFFFGGFFk","..kFGHHGGGGFFEk","...kEFFFGFEFEk","....kEEEFEEk"})
  p.stamp(x-8,y+25,{"kEGGGFk","kEFHHFk","kFFGGFk","kGFGGFk","kGGGFEk","kFGFFE","kFGFFEk","kEFFFEk",
    "kEFFFEk","kFHHGEk","kEFMFEk","kEFMGEk","kGFFGEk","kEGGFEk",".kEEEk","..F.F"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy)
  m.cuff(p,hx,hy,"b","e")
  p.line("b",sx-2,sy+6,sx+2,sy+4)
  p.line("d",sx-2,sy+5,sx+2,sy+3)
end
d.emotions={
  inside={{"search","quiet"},{"front","short",0,1},{"lift","say",-1,1},{"down","round",1,0,1},{"open","still",1}},
  door={{"open","still"},{"down","short",1},{"lift","round",-1,-1,1},{"front","say",0,-1,2},{"open","quiet"}},
  worry={{"down","quiet",1},{"front","round",1,-1},{"search","say",0,-2},{"lift","short",-1,-1,2},{"front","still"}},
  invite={{"pleased","quiet"},{"front","short",-1},{"lift","round",-1,0,2},{"pleased","say",0,-1,3},{"pleased","soft",1}},
  waitlight={{"open","quiet"},{"search","still",0,1},{"blink","still",1},{"back","short",0,1},{"front","still",1}},
  ease={{"search","still"},{"front","quiet",-1},{"blink","still"},{"front","soft",1,-1},{"pleased","quiet"}},
  across={{"down","still"},{"search","quiet",1},{"blink","still"},{"lift","quiet",-1,-1},{"front","still",-1}},
  decide={{"front","quiet"},{"open","short",1},{"blink","quiet",1},{"search","quiet",0,-1},{"open","still",1,-1}}
}
function d.cue(act,i)
  if act=="edge" then
    -- Knee brushes the bevel. Unweight the seat, step across, check the
    -- sight line, then come back. The camera and hips share the same keys.
    local k=({-14,-16,-18,-16,-14,-11,-10,-9,-11,-13,-14,-13,-12,-11,-10,-9,-11,-13,-14,-14})[i]
    local b=({0,1,1,-1,0,-1,-2,-3,-2,-1,0,1,0,-1,-2,-3,-2,-1,0,1})[i]
    local turn=i>=9 and i<=14
    local h=-13-math.min(6,math.max(0,-k-11))
    return {legs={{-4,48,k,48+(i==3 and -2 or 0),k+2,70},{3,49,-5-b,50,-2-b,70}},
      far={h,i<=5 and 40+i or 36+b},near={3+b,39+b},lean=i<=3 and -2 or turn and 2 or b//2,bob=b,
      turn=turn,eyes=i<=4 and "down" or i==7 and "blink" or turn and "search" or i>16 and "front" or "lift",
      nod=i==4 and -2 or i<=5 and 1 or i==12 and -1 or 0,mouth=i==4 and "round" or i>15 and "quiet" or "still"}
  elseif act=="watchbus" then
    local tilt=({0,1,1,0,-1,-2,-2,-1,0,1,0})[i]
    return {turn=i>2,lean=tilt,nod=i<=4 and 1 or i>=8 and -1 or 0,far={-14,35+tilt},near={2,({39,38,38,37,37,37,36,36,37,39,40})[i]},
      eyes=i==3 and "blink" or i<5 and "search" or i<9 and "lift" or "front",
      mouth=i>4 and i<8 and "short" or i>=9 and "quiet" or "still"}
  elseif act=="mouthful" then
    local t={{-13,36,-22,40},{-15,34,-25,39},{-18,33,-28,38},{-19,32,-29,38},
      {-18,30,-28,36},{-16,27,-24,31},{-11,25,-19,26},{-5,25,-13,23},{1,24,-8,20},
      {2,24,-8,19},{-2,25,-12,22},{-7,26,-17,24},{-13,28,-22,26},{-16,30,-25,30},
      {-18,32,-28,34},{-16,35,-28,36},{-14,36,-24,37},{-8,38,-21,37},{0,39,-18,38}}
    local a,b,u,v=table.unpack(t[i])
    local n=math.min(2,(i-1)//4,(19-i)//4)
    return {near={a,b,8-n,36},far={-15-n,38},lean=-n,nod=i==9 and 2 or i>=6 and i<=11 and 1 or 0,
      turn=i>16,eyes=i<8 and "down" or i<11 and "taste" or i<15 and "front" or "lift",
      mouth=i==9 and "bite" or (i==10 or i==12 or i==14) and "chew" or "still",finish=function(p)
        if i<=16 then
          p.layer("Chopsticks")
          p.line("k",a+5,b+3,u,v+1)
          p.line("Q",a+5,b+2,u,v+1)
          p.line("k",a+5,b,u,v+1)
          p.line("V",a+5,b-1,u,v)
          if i>=5 and i<9 then p.stamp(u-2,v,{"QVVV","QyyQ",".QQ"}) end
          m.grasp(p,a,b)
        end
      end}
  elseif act=="stay" then
    local a={{2,39},{0,37},{-2,33},{-4,31},{-6,29},{-8,28},{-9,28},{-7,30},{-4,32},{0,36},{2,38}}
    return {near=a[i],lean=i<6 and -1 or 0,nod=i<3 and 1 or i<8 and -1 or 0,
      eyes=i<3 and "down" or i==4 and "blink" or i<7 and "front" or "pleased",
      mouth=({"quiet","still","short","still","round","say","short","still","soft","soft","soft"})[i],
      finish=function(p,_,_,x,y) if i>=4 and i<=8 then m.palm(p,x,y) end end}
  end
end
return dofile("diners/acting.lua")(d)
