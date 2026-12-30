-- Author in left-facing coordinates. Chin profiles are rows of
-- (left edge, right edge). The expression origin belongs to the painter.
local m=dofile("diners/supper.lua")
function m.jaw(p,x,y,outline)
  p.layer("Face")
  for j,r in ipairs(outline) do
    local a,b=x+r[1],x+r[2]
    local h=y+j
    p.line("k",a,h,b,h)
    if j<#outline then
      p.line("q",a+1,h,b-1,h)
      if j<#outline-1 then
        p.line("r",a+1,h,b-2,h)
        p.line("s",a+1,h,b-4,h)
        if j<#outline-3 then p.line("t",a+1,h,b-7,h) end
      end
    end
  end
  p.line("u",x-7,y+6,x-4,y+6)
  p.line("u",x-6,y+12,x-5,y+12)
end
function m.nose(p,x,y)
  p.stamp(x,y,{".ut","ktu","ktsr",".qr"})
end
function m.peek(p,x,y,w)
  p.layer("Seams")
  p.box("a",x,y,w,7)
  p.box("b",x+1,y+1,w-2,5)
  p.box("e",x,y,w,1)
  p.box("M",x+2,y+1,2,1)
end
function m.folder(p,x,y)
  p.layer("Case")
  p.stamp(x-5,y,{"..kkkkkkkk",".kGGGGGGGGk","kFFkkkkkkFFk","kFFk....kFFk"})
  p.box("k",x-10,y+3,21,15)
  p.box("E",x-9,y+4,19,12)
  p.box("F",x-9,y+5,17,9)
  p.box("G",x-9,y+4,19,1)
  p.box("k",x-9,y+8,19,1)
  for _,dx in ipairs({-7,4}) do
    p.box("a",x+dx,y+6,3,6);p.box("H",x+dx,y+7,2,3);p.dot("w",x+dx,y+7)
  end
  p.box("M",x-2,y+11,4,2)
  m.grasp(p,x,y)
end
return m
