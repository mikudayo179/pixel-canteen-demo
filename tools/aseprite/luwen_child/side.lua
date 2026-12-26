-- Home jumper silhouette, navy shoulder yoke, many short flyaway locks.
local d={w=8,h=22}
d.order={"wave","hook","bench","taro","hesitate","answer","worry","lookback"}
d.emotions={
  hesitate={{"down","quiet",1},{"open","short"},{"front","round",1},{"back","say"},{"front","quiet"}},
  answer={{"front","still"},{"search","short",1},{"front","say",0,-1},{"pleased","soft",0,-1},{"open","quiet"}},
  worry={{"search","quiet"},{"down","still",1},{"blink","still",1},{"lift","short",-1,-1},{"down","quiet",1}},
  lookback={{"open","quiet"},{"front","quiet"},{"blink","still"},{"back","still",1,1},{"back","quiet",0,1}}
}
function d.head(p,x,y,eyes,mouth,face)
  p.layer("Face")
  p.stamp(x-9,y+2,{"...kkkkkkkkkkk","..kttttttttsssrk",".ktttttttttsrrrqk",
    ".ktttttttttssrrqk",".ktutttttttssrrqk",".ktttttttttssrrrqk",".kttttttttttssrrqk",
    ".kstttttttttssrrqk",".kstttttttttsssrqk","ktutssstttttssrqk","krtstttssssssrrqk",
    ".ktstttttttssrrqk",".ktsttttttsssrrk",".kssttttstssrrk","..ksssssssrqkk","...krrrrrrqk","....kkkkkk"})
  p.layer("Hair")
  p.stamp(x-11,y-4,{"........k...kk","......kkCkkkCBkk..kk","...kkkBCCBBCBBBCkkBk","..kBBBDCBBDCCBBABBAk",
    "..kBCBCBCBCCCBBBAABAk","kkBBCBBBAABBBBBBAABAk","kBCBBABAkABBABABBBBBAk",
    ".kBBAAAk.kBAAkAABBAAAk","kBAkAAk..kAAk.kAABBAkk","kk.kAk...kAk...kABBAAk",
    "...k......k....kABBAAAk","................kABCBAk","................kAABAk",".................kAAkk",".................kAk"})
  p.stamp(x+4,y+8,{"qssrq","rttsrk","ssrsrk","rsrsqk","qrrqk",".kk"})
  face(p,x-6,y+7,eyes,mouth,5,1)
  p.stamp(x-9,y+10,{".kt","kutq",".krq"})
end
function d.trim(p,t,b)
  p.box("F",-7,t+19,14,5)
  p.line("G",-7,t+23,7,t+23)
  p.stamp(-7,t+16,{"kdak.....kdek","kdcakqqqkadebk",".kcdcaacdecbk","..kbcdddcbak","...kaaaaaak"})
  p.stamp(-5,50+b,{"..bbbbbb","acddddddca","bcddddddcb","bccccccccb","baaaaaaaab"})
  p.box("F",-7,56+b,15,3)
  p.box("G",-6,56+b,13,1)
end
function d.cue(act,i)
  local x=({-3,-5,-8,-10,-11,-10,-8,-5})[i]
  local y=({56,54,52,49,47,47,49,53})[i]
  return {sit=true,near={x,y,5,56},eyes=i<6 and "down" or "lift",nod=i%2,finish=function(p)
    p.layer("Prop")
    for j=0,1 do p.line("P",x+3,y-3+j*2,x-10,y+3+j*2) end
    if i<=4 then p.stamp(x-13,y+2,{"kMMMk","kHNNk",".kNk"}) end
    p.stamp(x-2,y-1,{"kttsk","kssrk",".kqk"})
  end}
end
return dofile("diners/children.lua")(d)
