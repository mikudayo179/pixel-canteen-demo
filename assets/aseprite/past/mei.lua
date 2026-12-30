-- Earlier shift. Tied hair, short quilted vest, long sleeves without work gauntlets.
local d={inks={a=0x382237,b=0x572e46,c=0x813950,d=0x9f455a,e=0xd57577,f=0xf7ab84,
  B=0x382637,C=0x584057,D=0x805d66}}
function d.use(a) return a:match("^stand_") or a=="idle" or a=="walk" end
function d.hair(p,x,y)
  p.stamp(x+8,y+6,{"...kAAABk","..kBBABAk",".kBBACBAk",".kBCBBBAk","kABBBBAk",
    "kABBBBAk","kABBBAk","kABBAk","kABAAk",".kAAAk","..kAAAk","...kkAk",".....kk"})
  p.stamp(x+9,y+5,{"..kGGGFk",".kGHGFFk","kGFEEkk"})
end
function d.front(p,x,y,bottom)
  p.layer("Seams")
  p.box("a",x-6,y+23,12,bottom-y-24)
  p.box("c",x-5,y+23,10,bottom-y-25)
  for j=28,43,5 do p.line("b",x-8,y+j,x+7,y+j) end
  p.line("a",x-4,y+24,x-4,bottom-2)
  p.line("e",x-3,y+24,x-3,bottom-3)
  p.stamp(x,y+31,{"aaaaaaa","beeeedb","bdddccb","bcccbba"})
  p.layer("Collar")
  p.stamp(x-9,y+18,{"..kk.......kkk","kccbk.....kbddbk","kdecbrssrqbdedcb",
    "kcecdkHHHkdedcbk",".kcdckGGkdedcbk","..kcbkGFkcbcbk","...kkbGkbdak",".....kaabk"})
  p.layer("Fastener")
  p.box("G",x-4,y+26,2,3)
end
function d.cuff(p,ex,ey,hx,hy)
  p.line("b",ex,ey,hx,hy-2,2)
  p.line("d",ex-1,ey,hx-1,hy-2,1)
  p.box("a",hx-2,hy-3,5,2)
  p.box("G",hx-2,hy-2,5,1)
end
return d
