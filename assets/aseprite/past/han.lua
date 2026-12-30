-- The same brass frames, with a loose collar and an earlier desk badge.
local d={inks={a=0x213143,b=0x304357,c=0x405a6a,d=0x698498,e=0x95b5bd,f=0xc4dada,
  C=0x473d46,D=0x73616a}}
function d.use(a) return not ({eat=true,happy=true,calm=true,walk=true,sit=true,rise=true})[a] end
function d.hair(p,x,y)
  p.stamp(x-9,y+2,{"..BBCBCCCBBBBB","kCCBBBBBAAAkk","BBBBAAAk","ABAkkAAk","kk..kBAk",".....kAk","......k"})
end
function d.front(p,x,y,bottom)
  p.layer("Seams")
  p.box("d",x-8,y+23,14,bottom-y-23)
  p.box("e",x-6,y+23,9,bottom-y-24)
  p.line("b",x-3,y+24,x-3,bottom-2)
  p.layer("Collar")
  p.stamp(x-8,y+18,{"...b......kk","..beqrrrqbefk",".befbrrqbeffek",".befebqbeffedk",
    ".beefbbbffeedk","..ebfbefbdeek","...dbcebdde","....dbbed"})
  p.layer("Fastener")
  p.stamp(x,y+27,{"..gg...","aggggga","afffffa","afebbfa","afffffa","aNNNNNa","aaaaaaa"})
end
return d
