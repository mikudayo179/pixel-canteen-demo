-- Coordinates follow the actor, with the palm in front of small held objects.
local n=dofile("diners/night.lua")
local m={ear=n.ear,grasp=n.grasp,cuff=n.cuff}
function m.shirt(p,x,y,w,hem,bright)
  p.layer("Seams")
  p.box("a",x-w,y+24,w*2-2,hem-y-24)
  p.box("c",x-w+1,y+25,w*2-4,hem-y-27)
  p.box("d",x-w+1,y+25,w-1,hem-y-29)
  p.line("b",x-w+2,hem-4,x+w-3,hem-4)
  p.line(bright or "e",x-w+1,y+25,x-w+1,hem-6)
end
function m.palm(p,x,y)
  p.layer("Fingers")
  p.stamp(x-5,y-3,{"...rr.k","kststk","kttttsk",".ksssrk","..krrqk","...kkk"})
end
function m.tag(p,x,y)
  p.layer("Freight tag")
  p.stamp(x-7,y-1,{"..kkkkkkkkkkk",".kddddEEEEdddk","kddddeGHHGedddk","kdHHHHHHHHHHHdk","kdHHHHHHHHHHHdk","kdHHaaaHHaHHHdk",
    "kdHHaaaHHaHHHdk","kdHHHHHHHHHHHdk","kdHHHHHHHHHHHdk","kdddddddddddddk","kccccccccccccck",".kbbbbbbbbbbbk","..kkkkkkkkkkk"})
end
function m.tape(p,x,y,hook)
  p.layer("Tape")
  for u=hook,x-3 do
    p.box("Q",u,y,1,3)
    p.box((x-u)%5==0 and "G" or "V",u,y,1,1)
    p.dot("V",u,y+1)
  end
  p.box("k",hook-1,y-1,2,5)
  p.stamp(x-4,y-4,{".kkkkkk","kHHGGGGk","kGFFFFGk","kGFMNFGk","kGFMMFEk","kGFFFFEk",".kEEEEk","..kkkk"})
end
return m
