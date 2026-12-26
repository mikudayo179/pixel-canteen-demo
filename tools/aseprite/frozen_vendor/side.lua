local m=dofile("diners/supper.lua")
-- Quilted cold-store coat, wool at the lapels and salt on a box beard.
local d={width=13,waist=12,height=1,hem=47,thigh=4,arm=4,neck=23,reach=0,lean=-1,forward=-1,
  hands={-14,39,5,40},arc=.87,visitor=true,layers={"Tape","Grip"}}
function d.head(p,x,y,eyes,mouth,face)
  p.layer("Face")
  p.stamp(x-10,y,{"....kkkkkkkkkk","..ktttttttsssssrkk",".kttttttttttttsssrk",".kttttttttttttsssrqk",
   "ktttttttttttttssssrk","kttsttttststttssssrrk","kttttttttttttssssrrrk","ktssttttttsssssssrrrk",
   "ktsttssssssttsssssrrk","kttttttttttttssstsrqk","ktttttttttutttsttrrqk","kutttttttttttsssstsrk",
   "kttsssttttstssssrsrqk","ksytttttttstyyssrrrqk","krrrtssttssrrrssrqk","krrstttttttsssrrrqk",
   ".krrsttttttssrsrrqk",".kAqrrssssrrrqqqAAk","..kABABAABBABAAAk","...kBABCCBABAAkk","....kkkkkkkkkk"})
  p.layer("Hair")
  p.stamp(x+4,y+2,{"BAABCAB","ABCCBBAk","BABABCAk","AACBBBAk","ABACBAAk","AABCABAk","BBABBBAk","BCAABBAk","ABAABAAk",
   "AA..kAAk","AB...kBAk","ACB..kAAk","BCC...kk","BAACCAk","ABABAk","AAkkk"})
  m.ear(p,x+6,y+10)
  face(p,x-7,y+8,eyes,mouth,6,3)
  p.stamp(x-11,y+11,{".ktt","kuttu","kssyyq",".qqrq"})
  p.stamp(x-9,y+14,{"srqBB...ABAArBA","ABr.......qBAB","BBq......qrCAB","ABBqrrqrrBAAB",".ABCABBABCBBA"} )
  p.layer("Cap")
  p.stamp(x-13,y-3,{"..........kkkkkkkk",".......kkkGHHHHHGGkk",".....kkGHHHGGGGGGFFkk","....kGHHHGGGGGGGGFFFEk",
   "....kGGFFFGGGGGFFFFEEEk","...kMMMMMMMMMMMMMMMMMMMk",".kkNNNMMMNMMkkkkkkkkkkk","kMMMMMMkkkk","kkkkkkk"})
end
function d.front(p,x,y,b)
  m.shirt(p,x,y,12,b)
  for r=29,43,6 do
    p.line("a",x-11,y+r,x+8,y+r)
    p.line("e",x-10,y+r+1,x+7,y+r+1)
  end
  p.line("a",x-4,y+23,x-4,b-1,1)
  p.line("f",x-4,y+23,x-4,b-2)
  p.stamp(x-11,y+31,{"kkkkkk","kMMNMk","kMMMkk","kkkkk"})
  p.layer("Collar")
  p.stamp(x-13,y+19,{"..kGHGk......rr...kHHGk",".kGHHGFFkqqsssskGGHHGGk","kFGHHGGGFkrrrEkGHHGGFk",
    "kFGGGHGGFkEEEkGGGGFFk",".kEEFGGGGFEMkHHGGFEEk","...kkFGGGFkMFGGFFFk",".....kEFGHFMFGFEEk",".......kEFFMFEEk",".........kMMk"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy)
  p.line("a",sx-3,sy+3,sx+3,sy+3)
  p.line("e",sx-3,sy+4,sx+3,sy+4)
  p.line("a",ex-3,ey-1,ex+3,ey)
  m.cuff(p,hx,hy,"a","c")
end
d.emotions={
  delivery={{"front","quiet"},{"down","say",1},{"open","short",2,-1,2},{"back","say",0,1,1},{"open","still"}},
  bargain={{"front","still"},{"open","short",1,0,1},{"pleased","say",0,-1,2},{"pleased","grin",1,-1,3},{"front","soft",0,0,1}},
  south={{"open","quiet"},{"search","round",-1},{"front","short",1,-2,1},{"lift","say",-1,0,2},{"pleased","soft"}},
  wall={{"open","still"},{"down","short",1},{"lift","round",-1,-1,1},{"front","say",0,-1,2},{"open","quiet"}},
  appraise={{"front","still"},{"open","quiet",1},{"blink","still",1},{"down","quiet",2,-1},{"open","still",0,-1}},
  reckon={{"back","quiet",-1},{"open","still",1},{"blink","quiet",2},{"front","still",1,-1},{"open","quiet"}},
  listening={{"front","quiet"},{"open","short",1},{"blink","quiet",1},{"search","quiet",0,-1},{"open","still",1,-1}},
  plan={{"down","still"},{"search","quiet",1},{"blink","still"},{"lift","quiet",-1,-1},{"front","still",-1}}
}
function d.cue(act,i)
  if act=="measure" then
    local dip=({0,0,1,2,4,6,9,12,15,17,18,19,19,19,19,19,19,19,19,19})[i]
    local f=({-14,-13,-12,-11,-10,-9,-8,-8,-8,-8,-9,-10,-12,-15,-18,-20,-22,-23,-24,-24})[i]
    local h=({14,11,9,6,4,1,-2,-3,-3,-3,-3,-2,0,3,6,9,12,15,17,18})[i]
    local y=({46,45,44,43,42,43,45,48,52,56,59,61,63,64,65,66,67,67,68,68})[i]
    local q=math.floor(dip*.67)
    local bend=61-math.floor(dip*.22)
    return {drop=dip,bob=dip,shift=-math.floor(dip*.18),lean=-math.floor(dip*.16),nod=i<4 and 1 or 2,
      legs={{-3,45+dip,-5-q,bend,-6,79},{3,45+dip,5-q,bend+1,6,79}},
      far={f,y,i<10 and -14 or -18,y-8},near={h,y,12+math.max(0,(h-10)//2),y-8},
      eyes=i<2 and "front" or i==10 and "blink" or i<17 and "down" or "search",mouth=i==12 and "short" or "still",
      finish=function(p,fx,fy,hx,hy)
        if i>=7 then m.tape(p,hx-3,hy,fx-2);m.grasp(p,hx,hy);m.grasp(p,fx,fy)
        else m.tape(p,fx,fy,fx-4);m.grasp(p,fx,fy) end
      end}
  elseif act=="estimate" then
    local v={{-14,46},{-16,40},{-17,34},{-19,28},{-21,25},{-22,24},{-23,27},{-21,32},{-19,38},{-15,45}}
    return {far=v[i],near={13,46},nod=i<4 and 1 or -1,eyes=i<6 and "lift" or i<=8 and "back" or "front",
      mouth=i==4 and "short" or i==5 and "say" or i==6 and "round" or "quiet",
      finish=function(p,x,y) if i>=3 and i<=7 then m.palm(p,x,y) end end}
  elseif act=="span" then
    local v=({13,15,16,18,21,22,23,20,16,14,13})[i]
    local y=({46,41,36,32,31,30,31,33,37,42,47})[i]
    return {far={-v,y},near={v-2,y+1},eyes=i<5 and "down" or i<=8 and "lift" or "front",mouth=i==5 and "say" or i==7 and "round" or "still"}
  end
end
return dofile("diners/acting.lua")(d)
