local m=dofile("diners/ledger.lua")
-- A fan-shaped knot, linen travel coat, a sleeve loop with two small
-- green stones. Use the same tip for the water trail and the utensil.
local d={width=10,waist=10,height=0,hem=49,thigh=3,arm=3,neck=23,reach=0,arc=.87,
  lean=0,forward=0,hands={-15,38,2,40},relax=true,special="warm",layers={"Voucher","Trace","Writing stick","Grip"}}
function d.head(p,x,y,e,b,f)
  m.jaw(p,x,y,{{-4,5},{-7,6},{-8,7},{-8,8},{-8,8},{-9,9},{-9,9},{-9,9},{-9,9},
   {-9,8},{-9,8},{-9,8},{-9,7},{-9,7},{-8,6},{-7,6},{-6,5},{-5,3},{-4,1}})
  p.layer("Hair")
  p.stamp(x+5,y+2,{".....kkkkkk","...kkBCCBCBk","..kBCCBBBCBBk",".kBCCABBBABAk","kCBBABBCCBAAk",
    "kBBABCCCCBAk","kABAABBBBBAk","kAAAAAAABAk",".kkABAAkk","..kAAkk","...kk"})
  p.stamp(x-11,y-2,{".........kkkkkk","......kkkCCCCBDkk","....kkDDCCBBCBCBBkk","..kkCCBBBBBABBBBBBCk",
    ".kCCBBBAAABABBBCCBBk","kCBBBAAAA..ABBCCCCBBk","kBBAAA.....kABBBCCCBk","kAAk........kABABBCBk",
    ".Ak..........kAABBBBk",".k............kAABBAk","...............kABAkk","...............kAABk","...............kAABk",
    "...............k.AAk",".................kAk",".................kAk","................kABk","...............kABAkk","..............kAkkAAk"})
  m.ear(p,x+5,y+10)
  f(p,x-7,y+8,e,b,6,2)
  m.nose(p,x-10,y+11)
  p.line("r",x-1,y+12,x+1,y+12)
  p.dot("q",x-7,y+13)
  p.layer("Cap")
  p.stamp(x+8,y+9,{"kMEMk",".kHNk","..kk"})
  p.box("F",x+6,y+14,2,3)
  p.dot("M",x+6,y+15)
end
function d.front(p,x,y,z)
  m.shirt(p,x,y,10,z)
  p.line("a",x+2,y+24,x-6,z-3,1)
  p.line("f",x+2,y+24,x-5,z-3)
  p.line("a",x+6,y+28,x+4,z-4)
  for j=0,2 do p.box("M",x+1-j*2,y+29+j*5,2,1) end
  p.box("a",x-8,z-8,15,3)
  p.box("c",x-7,z-7,13,1)
  p.layer("Collar")
  p.stamp(x-9,y+19,{"............kFk",".kka.......kFGFk","kfGk..rrr.kFHHFk",".kGHFkksskGHHFk",
    "..kFGGHGGHGGFk","...kEGHHGGFFk","....kMGGFEkk",".....kFMk","......kk"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy)
  m.cuff(p,hx,hy,"b","d")
  if near then p.box("F",hx,hy,3,1);p.dot("M",hx+2,hy-1) end
end
local trace={{-10,34},{-15,30},{-19,28},{-21,31},{-21,34},{-21,29},{-24,32},{-26,36},
 {-27,39},{-28,36},{-30,38},{-32,36},{-32,39},{-30,35},{-27,34},{-25,34},{-26,37},
 {-29,38},{-33,38},{-34,34},{-31,33},{-28,34},{-29,37},{-31,38},{-33,36},{-34,39},
 {-28,32},{-21,34},{-21,34},{-21,34}}
function d.cue(act,i)
  if act=="voucher" then
    local a={{-4,43},{-6,41},{-8,39},{-10,35},{-13,31},{-15,30},{-16,29},{-17,30},{-18,31},{-20,32},{-20,33}}
    return {near=a[i],far={-12,45},lean=i>5 and -2 or 0,eyes=i>7 and "front" or "down",mouth=i==8 and "short" or "still",
      finish=function(p,_,_,x,y)
        p.layer("Voucher")
        p.box("k",x-12,y-4,13,8)
        p.box("N",x-11,y-3,11,6)
        p.box("b",x-10,y-2,5,1)
        p.box("F",x-5,y-2,2,4)
        p.box("G",x-10,y+1,4,1)
        m.grasp(p,x,y)
      end}
  end
  if act=="boundary" then
    local a={{3,39},{1,37},{-1,35},{-3,34},{-5,33},{-6,32},{-6,34},{-5,36},{-3,37}}
    return {near=a[i],far={-13,38},eyes=i==4 and "blink" or i<5 and "front" or "down",nod=i>5 and 2 or 0,mouth="quiet"}
  end
  local u,v=table.unpack(trace[i])
  local a,b=u+10,v-9
  -- Set the stick against the rim, then let the hand return on its own.
  if i==27 then a,b=-20,23 end
  if i>=28 then a,b=-16,24 end
  local hx,hy=a,b
  if i>28 then hx,hy=i==29 and -14 or -11,i==29 and 29 or 36 end
  return {far={hx,hy,-14,36},near={2,37},nod=i>=7 and i<27 and 2 or 1,
    lean=i<=4 and -1 or i<14 and -2 or i<=20 and -1 or i<27 and -3 or -1,
    eyes=i==15 and "blink" or i==21 and "front" or "down",mouth=i>=17 and i<=21 and "quiet" or "still",
    finish=function(p,x,y)
      p.layer("Trace")
      for j=8,math.min(i,26) do
        if (j<=13 or j>=17 and j<=19 or j>=23) then
          local x1,y1=table.unpack(trace[j])
          p.dot("M",x1,y1)
          if j~=8 and j~=17 and j~=23 then
            local x2,y2=table.unpack(trace[j-1])
            p.line(j>=17 and j<=19 and "G" or "N",x2,y2,x1,y1)
          end
        end
      end
      p.layer("Writing stick")
      local end_x=a+(i>=28 and 2 or 4)
      p.line("k",end_x,b-3,u,v,1)
      p.line("Q",end_x,b-3,u,v)
      p.line("V",end_x-1,b-4,u,v-1)
      p.dot("N",u,v)
      if i<=28 then m.grasp(p,a,b) end
    end}
end
d.emotions=dofile("advance_guest/emotions.lua")
return dofile("diners/acting.lua")(d)
