-- Keep the adult's forked fringe. Short hood, orange toggles, rolled-up trousers.
local d={w=7,h=21}
d.order={"signal","hook","bench","suggest","ask","shake","watching"}
d.emotions={
  suggest={{"down","still",1},{"front","short"},{"open","round",-1},{"lift","say",0,-1},{"search","quiet"}},
  ask={{"open","quiet"},{"down","round"},{"front","say",1},{"search","short",0,-1},{"front","still"}},
  shake={{"search","still",1},{"back","quiet",0,1},{"blink","quiet",0,-1},{"front","still",0,-2},{"open","quiet",1}},
  watching={{"front","quiet"},{"down","still",1},{"blink","still",1},{"open","quiet",0,-1},{"search","still",0,-1}}
}
function d.head(p,x,y,eyes,mouth,face)
  p.layer("Face")
  p.stamp(x-8,y+2,{"..kkkkkkkkkkkk",".ktttttttttssrrk","kttuuutttttssrrqk",
    "ktttttttttsssrrqk","ktttttttttsssrrqk","ktttttttttsssrrqk","kttttttttttssrrqk",
    "kstttttttttssrrqk","kstttututttsssrqk","kuttsssttttsrrrqk","ktttttssssssrrqk",
    "ksttttttttssrrqk","kstttttttssrrqk",".ksssttttssrqk","..ksssssssrqk","...krrrrrrqk","....kkkkkk"})
  p.layer("Hair")
  p.stamp(x-10,y-3,{"......k....kk",".....kBkkkkCBkkk","...kkCCBCDDCCBABkk","..kBDDCCCBBBCBBCCBk",
    ".kCCBBBBABAABBCBBBAk","kBBABBBBAkkkABBBBBAk","kBAkABBAk...kABBCBBAk",
    ".kkkABAkk....kABBBCBk","...kAAk.......kABCBBAk","...kAk........kABBBAk","....k.........kABBAAk",
    "...............kABAAk","................kAAk",".................kk"})
  p.stamp(x+4,y+8,{"qssrq","rttsrk","ssrsrk","rsrsqk","qrrqk",".kk"})
  face(p,x-6,y+7,eyes,mouth,5,1)
  p.stamp(x-9,y+10,{".kt","kutq",".krq"})
  p.line("r",x-2,y+5,x-2,y+6)
end
function d.trim(p,t,b)
  p.box("a",-4,t+21,3,15)
  p.line("e",-2,t+24,-2,56+b)
  p.stamp(-8,t+16,{"..........kGGFk","kEFk....kGHHGFk","kFGGkkkGGGGFEk",".kFFGGGGGFEk","..kkFFGFFkk","....kFEFk"})
  p.stamp(-4,t+23,{"aHHHHa",".kFFk"})
  p.stamp(-4,t+29,{"aGGGGa",".kFFk"})
  p.line("a",-6,57+b,6,57+b,1)
  p.line("d",-6,56+b,6,56+b)
end
return dofile("diners/children.lua")(d)
