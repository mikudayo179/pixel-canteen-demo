local m=dofile("diners/ledger.lua")
local d={visitor=true,thigh=3,arm=3,neck=23,hem=48,reach=0,lean=0,forward=0,hands={-14,38,2,39},width=10,waist=9,height=0,arc=1.0,layers={"Cash","Cup","Grip"}}
function d.head(p,x,y,e,b,f)
  m.jaw(p,x,y,{{-6,6},{-7,7},{-8,8},{-8,8},{-8,9},{-9,9},{-9,9},{-9,9},{-9,9},
    {-9,8},{-9,8},{-9,8},{-9,8},{-8,7},{-8,6},{-7,5},{-6,4},{-6,3},{-5,1}})
  p.layer("Hair")
  p.stamp(x-11,y-4,{"........kkkkkkkk","....kkkkDDCCBBBAkk","..kkDDCCCBBBBCCBBAk","..kCCCCBBBCCCBAABBBAk",".kBCBBBBBBAAABBBBBAAk",
    "kBBBBBAAAABCBBBAAABAk","kBAAAAk....kBAABBBAAk",".kk.........kCCCBBBAk",".............kBBBAAAk","..............kABCCBk","..............kBBBBBk","...............kAAAk","...............kAAAk"})
  m.ear(p,x+5,y+10)
  f(p,x-7,y+8,e,b,6,1)
  m.nose(p,x-10,y+10)
  p.layer("Glasses")
  p.stamp(x-10,y+8,{"GGGGG.GGGGGGGGGG","E..uEEE....E","E...E.E....E",".EEE...EEEE"})
  p.dot("q",x+1,y+14)
end
function d.front(p,x,y,z)
  m.shirt(p,x,y,d.waist,z)
  p.box("g",x-5,y+23,6,z-y-24)
  p.line("e",x-2,y+26,x-2,z-1)
  for j=0,2 do p.box("F",x-7,y+30+j*5,13,1) end
  m.peek(p,x,y+31,6)
  p.layer("Collar")
  p.stamp(x-9,y+18,{"..kkk......kkk","kGHHGkkkkkkHHHGk","kFFGHHHHHHGGGFk",".kEFGGGHHHGGFk","..kEFFGGFFFEk","....kEEEEkk"})

end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy)
  p.box("G",sx-2,sy+4,5,2)
  m.cuff(p,hx,hy,"a","G")
end
function d.cue(act,i)
  local tap,take=act=="tapcash",act=="withdraw"
  local path=tap and {{-15,38},{-16,34},{-17,31},{-19,30},{-20,31},{-21,33},{-22,36},{-21,32},{-23,36},{-21,33},{-20,31},{-18,32},{-16,35},{-15,37}}
    or take and {{-15,37},{-16,34},{-18,32},{-20,33},{-22,35},{-22,37},{-20,36},{-18,35},{-16,33},{-14,32},{-12,31},{-11,30},{-10,32}}
    or {{-10,32},{-11,30},{-12,29},{-14,31},{-17,33},{-19,35},{-22,36},{-21,34},{-19,31},{-17,32},{-15,34},{-14,36}}
  local x,y=table.unpack(path[i])
  local held=(take and i>=6) or (not take and not tap and i<7)
  return {far={x,y,-14,34},near={1-i//4,38-(i//3)%2},nod=i>=5 and i<=9 and 2 or 0,
    eyes=i==4 and "blink" or i<3 and "front" or i>=11 and "search" or "down",
    lean=math.min(0,x+17)//2,mouth=i==10 and "short" or "quiet",
    finish=function(p)
      local function cash(u,v)
        p.layer("Cash");p.box("k",u-10,v,12,5);p.box("M",u-9,v+1,10,3);p.box("F",u-6,v+1,3,3);p.dot("N",u-8,v+1)
      end
      if not take or not held then cash(-22,37) end
      if held then cash(x,y-1) elseif not tap and not take then cash(-21,36) end
      p.layer("Cup")
      local slide=take and math.min(3,math.max(0,i-3)) or 0
      if slide>0 then
        p.box("E",-30,39,7,1);p.box("N",-29,40,5,1)
        p.dot("N",-24,38);p.dot("E",-23,39)
      end
      p.stamp(-34-slide,27,{"kkkkkkkkkk","kNNNNNNNNk","kFHHHHHHFk","kFEGHHGMFk","kFEGHHGMFk","kFEGHHGMFk","kFEGHHGMFk","kFEGHHGMFk",".kFGGGGFk",".kEEFFEEk","..kkkkkk"})
      m.grasp(p,x,y)
    end}
end
d.emotions=dofile("time_buyer/emotions.lua")
return dofile("diners/acting.lua")(d)
