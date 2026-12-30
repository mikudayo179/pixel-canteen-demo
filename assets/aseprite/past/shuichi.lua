-- Before the silver hair. Outdoors at the harbour, button the coat over a stand collar.
local d={inks={A=0x272333,B=0x383446,C=0x49495b,D=0x606374,E=0x797f8f,F=0xb5b4ae,
  b=0x27334a,c=0x324863,d=0x46617d,e=0x70869e}}
function d.use(a,c) return a=="idle" or a=="walk" or a=="speak" or (c.acting and c.pose~="book_") end
function d.hair(p,x,y)
  p.stamp(x-10,y,{".....kkkkkkkkkk","...kkBCCCCBBBCCkk","..kBCCDDDCBBBDDCBkk",
    ".kCDDCCCBBBBBCBBBBBk","kBCBBBBAAABBCCCBBAAAk","kBAAAAk...kABCCCBBAAk",".kk........kABBCCCBAk",
    "............kACCDCCBk",".............kBCEDCBk",".............kBDEDCBk","..............kEECCA"})
end
function d.coat(p,x,y,belt,hem)
  p.layer("Shirt")
  p.stamp(x-8,y+19,{"....rtsrr....kk","..akqrrrqkkkcdk",".adbKKJJJkccecbk",
    ".adcILLKJkcddcbk","kbddHKKKIkcdccb","kbdckJIJkcdccbb","kbccckIkcdcccbb",
    "kbcccakcdcccbbb","kbcccakccccbbbb"})
  for j=28,51 do
    local dx=x+(j>41 and hem or 0)
    p.box("b",dx-10,y+j,20,1)
    p.box("c",dx-9,y+j,15,1)
    p.box("d",dx-9,y+j,2,1)
    p.box("a",dx-4,y+j,1,1)
    if j%6==0 then p.dot("J",dx-3,y+j) end
  end
  p.stamp(x,y+30,{"ddddeed","aaaaaaa","bcccccb"})
  p.line("a",x-1,y+43,x+6,y+42)
  p.line("d",x-1,y+44,x+6,y+43)
  p.line("a",x-10+hem,y+52,x+9+hem,y+52)
end
return d
