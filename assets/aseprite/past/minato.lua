-- A light hood and a canvas cross-body strap before the freight harness.
local d={inks={a=0x343042,b=0x59403a,c=0x855037,d=0xad6840,e=0xd69153,f=0xf8c17b,C=0x464358,D=0x6c6376}}
function d.use(a) return a:match("^stand_") or a=="point" or a=="idle" or a=="walk" end
function d.hair(p,x,y)
  p.stamp(x-9,y+2,{"..kBBCBBAABA","kBBBBBAAkk","ABBAABAk","AAkk.BAk","k....Ak",".....k"})
  p.stamp(x+6,y+11,{"..kABk","..kBAk",".kBBk","kAAk",".kk"})
end
function d.front(p,x,y,bottom)
  p.layer("Seams")
  p.box("b",x-6,y+24,8,bottom-y-25)
  p.line("g",x-3,y+24,x-3,bottom-2)
  p.line("e",x-2,y+25,x-2,bottom-4)
  p.box("a",x-8,bottom-4,16,3)
  p.layer("Collar")
  p.stamp(x-9,y+18,{"...........kaabk","..kbk....kbdedcbk",".kcecqrrqkceddcbk",
   "kdedbkMMkbcddcbak","kdcdbkNNkceccbakk",".kcbbkghkedcbak","..kkakgkecbak","....kkgkbak"})
  p.layer("Fastener")
  p.line("a",x+6,y+21,x-8,bottom-4,2)
  p.line("N",x+6,y+21,x-8,bottom-4,1)
  p.line("M",x+5,y+21,x-9,bottom-4)
  p.stamp(x-3,y+28,{"aaMMMk","aMNNa","MNNak","MMMkk"})
end
return d
