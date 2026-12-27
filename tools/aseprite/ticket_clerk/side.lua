local m=dofile("diners/ledger.lua")
local d={visitor=true,thigh=3,arm=3,neck=23,hem=48,reach=0,lean=0,forward=0,hands={-14,38,2,39},width=9,waist=8,height=1,arc=1.04}
function d.head(p,x,y,e,b,f)
  m.jaw(p,x,y,{{-7,6},{-8,7},{-8,8},{-8,8},{-9,9},{-9,9},{-9,9},{-9,9},{-9,9},
    {-9,8},{-9,8},{-9,8},{-8,8},{-8,7},{-8,7},{-7,5},{-6,4},{-4,1}})
  p.layer("Hair")
  p.stamp(x-11,y-3,{".......kkkkkkkk","....kkkCCBBBBBBkk","..kkCCBBBBBCCCBBBk",".kBCCBBBCCCCCCBBBBk",
  ".kCBCBCDDCCCCBBBBBBk","kCCCBCBBCCBBBBAABBBBk","kBBABBBABBBBBAABBCCBk","kAAABBAABBAABAAACCCBk",
  "kBAkBB..BAk..kABBBBBk","kAk.k....A....kBBBBBk",".Ak...........kABCCBk",".Ak...........kABBBCk",
  ".Ak...........kABBBBBk","..............kABBBCBk","..............kABBBCCBk","..............kABBCCBBAk",
  "..............kABBBAAAk","..............kABBAkkk",".............kAAkk"})
  m.ear(p,x+5,y+9)
  f(p,x-7,y+8,e,b,6,2)
  m.nose(p,x-10,y+10)
  p.layer("Cap")
  p.stamp(x+3,y+3,{"..kk..kk","..kMkkNk","...kMNk","..kNkkMk","..kk..kk"})
  p.box("M",x+6,y+13,2,2)
  p.line("r",x+1,y+12,x+3,y+12)
end
function d.front(p,x,y,z)
  m.shirt(p,x,y,d.waist,z)
  p.box("b",x-5,y+24,4,z-y-24)
  for j=1,3 do p.box("M",x-4,y+25+j*5,2,2) end
  p.box("a",x+1,y+27,6,4);p.box("N",x+2,y+28,4,2)
  p.layer("Collar")
  p.stamp(x-9,y+18,{"kNNNk......kNNNk",".kNNNNkkkkNNNNk","..kNNNEEENNNNk","...kNEHHHENN","....kEFGFEk","....kHEEHk","....kGk.Gk"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy) m.cuff(p,hx,hy,"a","M") end
function d.cue(act,i)
  local turn=act=="flipboard"
  local path=turn and {{-17,22},{-19,16},{-21,11},{-23,9},{-22,12},{-20,18},{-18,25},{-16,30},{-14,32},{-12,33},{-11,32},{-12,30},{-13,29},{-14,30}}
    or {{-16,32},{-14,31},{-12,30},{-11,29},{-10,30},{-13,30},{-16,31},{-17,31},{-16,30},{-15,29}}
  local x,y=table.unpack(path[i])
  return {far={x,y,math.min(-13,x+2),math.min(33,y+10)},near={turn and 3-i or 3-math.min(i,6),30+i%3},
    lean=turn and i<7 and -2 or 0,nod=i<4 and -1 or 0,
    eyes=turn and i<6 and "lift" or i==7 and "blink" or i>11 and "front" or "down",
    mouth=i==10 and "short" or "soft",finish=function(p)
      if turn and i<6 then p.layer("Fingers");p.stamp(x-4,y-4,{"kkk","ktsk","kttsk",".krssr"}) end
    end}
end
d.emotions=dofile("ticket_clerk/emotions.lua")
return dofile("diners/acting.lua")(d)
