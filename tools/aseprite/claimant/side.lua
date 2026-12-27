local m=dofile("diners/ledger.lua")
-- A short blunt bob caught with two copper pins. Four soft corners
-- mark the photograph. A return stamp belongs only on the new receipt.
local d={width=9,waist=10,height=2,hem=50,thigh=3,arm=3,neck=23,reach=-1,arc=.91,lean=0,
  hands={-12,40,5,41},visitor=true,layers={"Claim photo","Slip","Grip"}}
function d.head(p,x,y,e,b,f)
  m.jaw(p,x,y,{{-5,6},{-7,7},{-8,8},{-8,8},{-9,8},{-9,9},{-9,9},{-9,9},{-9,9},{-9,9},
    {-9,8},{-9,8},{-9,8},{-9,7},{-8,6},{-7,5},{-6,4},{-5,3},{-4,1}})
  p.layer("Hair")
  p.stamp(x-11,y-2,{".......kkkkkkkk",".....kkBBCCCDCCkk","...kkBCCDDCCCCCCBkk",
    "..kBCDDCCCBBBBBCCCBk",".kBCCCBBAAABAABBCCCBk",".kCBBBAAk....kABBCCBk","kBBBBAk.......kAAABCCk",
    "kBBAAk........kBACBCBk","kAAk...........kBCCBBk","kAk............kABCCBk","kAk............kABBBCk",
    ".k.............kABBCBk",".k.............kABBCBk",".k.............kABBCCk",".k.............kABBCBk",
    ".k.............kABCCBk","...............kABBCBk","...............kABBCBk","...............kAABBABk",
    "...............kAABABAk","..............kAAABAAAk","..............kkAAkAAk","................kk.kk"})
  m.ear(p,x+5,y+10)
  f(p,x-7,y+8,e,b,6,2)
  p.dot("j",x-2,y+12)
  m.nose(p,x-10,y+11)
  p.line("y",x-4,y+15,x-2,y+15)
  p.layer("Cap")
  p.line("M",x+5,y+6,x+10,y+4)
  p.line("N",x+6,y+8,x+10,y+6)
  p.dot("N",x+7,y+15)
end
function d.front(p,x,y,z)
  m.shirt(p,x,y,9,z)
  p.line("b",x-4,y+25,x-7,z-3,1)
  p.line("e",x-5,y+25,x-8,z-4)
  p.box("b",x,z-15,6,9)
  p.box("d",x+1,z-14,4,6)
  p.line("f",x,z-15,x+6,z-16)
  for i=0,2 do p.box("M",x-3,y+31+4*i,2,1) end
  p.layer("Collar")
  p.line("E",x-6,y+20,x+6,y+25,4)
  p.line("F",x-6,y+20,x+6,y+25,3)
  p.line("H",x-7,y+20,x+5,y+25)
  p.line("E",x+7,y+20,x-7,y+29,3)
  p.line("F",x+7,y+20,x-7,y+29,2)
  p.line("G",x+6,y+20,x-7,y+28)
  p.box("M",x-6,y+27,3,2)
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy)
  p.line("b",sx-2,sy+4,sx+2,sy+3,1)
  p.line("e",sx-2,sy+3,sx+2,sy+2)
  m.cuff(p,hx,hy,"a","f")
end
function d.cue(act,i)
  local photo=act=="corners"
  local raise=act=="appeal"
  local a=photo and {{-12,37},{-11,36},{-11,35},{-10,34},{-10,33},{-11,32},{-10,32},{-9,33},{-10,34},{-11,34},{-11,33},{-12,34},{-13,36}}
    or raise and {{-14,36},{-16,33},{-17,29},{-18,27},{-19,24},{-20,21},{-21,22},{-22,21},{-21,23},{-19,24},{-20,23},{-19,26},{-18,28}}
    or {{-12,34},{-13,33},{-14,32},{-15,31},{-15,30},{-14,30},{-13,31},{-13,33},{-14,35},{-14,36}}
  local x,y=table.unpack(a[i])
  local together=not raise or i<4
  local hx=together and x+14 or (i<7 and 1 or i<10 and 5 or 2)
  local hy=together and y+(photo and i%2 or 0) or i<7 and 34 or i>=11 and 39 or 37
  local gaze=i==6 and "blink" or i<5 and "down" or raise and "front" or i<9 and "back" or "search"
  return {far={x,y,-14,35},near={hx,hy},eyes=gaze,nod=i<=3 and 1 or i>=9 and -1 or 0,
    mouth=raise and (i==4 and "round" or i==8 and "say" or i==10 and "short" or "quiet") or "still",
    finish=function(p)
      p.layer(photo and "Claim photo" or "Slip")
      local h=photo and 10 or 14
      p.box("E",x-1,y-6,17,h+2)
      p.box("N",x,y-5,15,h)
      if photo then
        p.box("b",x+3,y-4,8,7)
        p.stamp(x+4,y-4,{"..AAA",".AstA",".ttrr","..rr","..Fr","kGGGFF","bHHHGF"})
        p.box("G",x+10,y-2,4,1)
        p.dot("E",x+14,y+4)
        p.box("G",x,y-5,2,2)
        p.line("w",x+1,y-4,x+6,y+1)
      else
        p.box("F",x+2,y-4,9,2)
        for j=0,2 do p.box("q",x+2,y+j*2,8+j,1) end
        p.box("y",x+7,y+3,6,4);p.box("N",x+8,y+4,4,1)
        p.dot("E",x+14,y+8)
      end
      m.grasp(p,x,y)
      if together then m.grasp(p,hx,hy) end
    end}
end
d.emotions=dofile("claimant/emotions.lua")
return dofile("diners/acting.lua")(d)
