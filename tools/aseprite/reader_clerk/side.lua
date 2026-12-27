local m=dofile("diners/ledger.lua")
-- A municipal reader, close sides and one stubborn lock. The two
-- yellow stitch bars mark the pocket where the reader belongs.
local d={width=10,waist=8,height=-1,hem=46,thigh=3,arm=3,neck=23,reach=1,arc=1.05,lean=0,
  forward=-1,hands={-15,38,2,39},visitor=true,layers={"Reader","Case","Grip"}}
function d.head(p,x,y,e,b,f)
  m.jaw(p,x,y,{{-6,6},{-7,7},{-8,8},{-8,8},{-8,9},{-9,9},{-9,9},{-9,9},{-9,9},
    {-9,8},{-9,8},{-9,8},{-9,8},{-8,7},{-8,6},{-8,5},{-7,4},{-6,2},{-6,1}})
  p.layer("Hair")
  p.stamp(x-10,y-3,{"..............kk..k","......kkkkk..kBBkkBk","...kkkBBBCCkkBCCBBk",
    "..kCCBDDDCCCBBBBCAk",".kCDCCCCBBBBBBCCBBBk","kBBCCBBBBBAAABBBBBBk","kAABBAAABA...kAAABAk",
    ".kABAk..A.....kABBAk","..kAk.........kCCCBk","..............kBBBCk","..............kBBABk",
    "...............kAABk","...............kAkAk","................kkAk"})
  m.ear(p,x+5,y+9)
  f(p,x-7,y+8,e,b,6,1)
  m.nose(p,x-10,y+10)
  p.layer("Glasses")
  p.stamp(x+6,y+9,{"..kk","kHHGk","kGEFk","kMGk",".kk"})
  p.line("r",x-3,y+12,x-2,y+12)
end
function d.front(p,x,y,z)
  m.shirt(p,x,y,9,z)
  p.line("a",x-2,y+23,x-2,z-3,1)
  p.line("e",x-3,y+23,x-3,z-3)
  p.box("a",x-7,y+26,7,8)
  p.box("c",x-6,y+27,5,6)
  p.box("M",x-7,y+27,6,1)
  p.box("M",x-6,y+29,3,1)
  m.peek(p,x+1,y+34,6)
  p.box("a",x-7,z-6,12,3)
  p.box("G",x-4,z-6,4,3)
  p.layer("Collar")
  p.stamp(x-9,y+19,{"kddkk....kkdddk",".kcefkkkkfeecdk","..kccfaafeccbk","..kaabcfcbbak",".....kackk"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy)
  p.line("a",sx-2,sy+4,sx+2,sy+3,1)
  p.line("e",sx-2,sy+3,sx+2,sy+2)
  p.box("M",sx-1,sy+5,3,1)
  m.cuff(p,hx,hy,"a","e")
end
function d.cue(act,i)
  local stow=act=="stow"
  local inspect=act=="probe"
  local path=stow and {{-17,35},{-18,32},{-17,29},{-15,27},{-12,25},{-9,23},{-7,22},{-6,21},{-5,22},
     {-5,23},{-5,24},{-5,25},{-4,27},{-2,30},{2,35},{7,41},{10,46}}
    or inspect and {{0,38},{-6,35},{-10,28},{-11,26},{-12,25},{-14,27},{-17,30},{-19,31},{-20,32},{-18,34},{-15,34},{-14,36}}
    or {{10,46},{7,41},{3,37},{-1,34},{-5,32},{-8,31},{-9,30},{-8,32},{-3,35},{5,42}}
  local a,b=table.unpack(path[i])
  local dip=(i>2 and i<9) and 1 or 0
  local glance=stow and i>13 and "back" or i==6 and "blink" or i<3 and "front" or i>9 and "lift" or "down"
  return {near={a,b,math.min(a+15,12),math.max(34,b-7)},far={-14,46+dip,-13,36},lean=-dip,
    nod=i==5 and 2 or dip,eyes=glance,mouth=inspect and i==7 and "short" or "quiet",finish=function(p,x,y)
      m.folder(p,x,y)
      if (stow and i<=12) or inspect then
        p.layer("Reader")
        local len=stow and math.min(11,27-b+6) or 11
        if stow and i<=8 then len=11 end
        if stow and i>=9 then len=({9,7,6,4})[i-8] end
        p.box("k",a-2,b-6,5,len)
        p.box("G",a-1,b-5,3,len-2)
        p.box("N",a-1,b-5,2,1)
        p.dot("M",a+1,b-5)
        m.grasp(p,a,b)
      elseif not stow then
        p.stamp(a+2,b+1,{"kEEEk","kGNHk",".kFFk"})
      end
    end}
end
d.emotions=dofile("reader_clerk/emotions.lua")
return dofile("diners/acting.lua")(d)
