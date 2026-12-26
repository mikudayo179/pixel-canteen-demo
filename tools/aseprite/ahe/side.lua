-- A sunburst of untidy curls. A striped shell loudspeaker belongs only to the train.
local d={w=8,h=23}
d.order={"call","count","horn","announce","offer","share","snatch","bench","cheer","retort","freeze","counting"}
d.emotions={
  cheer={{"front","soft"},{"open","short",1},{"lift","round",-1},{"pleased","say",0,-1},{"front","grin",1}},
  retort={{"down","still"},{"open","round",1},{"front","short"},{"search","say",0,1},{"back","quiet"}},
  freeze={{"pleased","soft"},{"open","quiet"},{"blink","still"},{"lift","round",-1,-1},{"front","short",1}},
  counting={{"back","quiet"},{"search","still",1},{"blink","quiet"},{"front","soft",0,-1},{"open","soft"}}
}
function d.head(p,x,y,eyes,mouth,face)
  p.layer("Face")
  p.stamp(x-9,y+2,{"...kkkkkkkkkkkk","..ktttttttttsssrrk",".kttttttttttssrrqk",
    ".kttttttttttssrrqk",".ktttttttttsssrrqk",".ktttttttttsssrrqk",".kttttttttttssrrqk",
    ".kstttttttttssrrqk",".kstttttttttsssrqk","ktutssstttttssrrqk","krtstttssssssrrqk",
    ".ktstttttttssrrqk",".ktsttttttsssrrqk","..ksstttstssrrqk","...ksssstssrrqk","....kssrrrqkk",".....kkkkkk"})
  p.layer("Hair")
  p.stamp(x-11,y-5,{"...........kk..kk",".....kk..kkCBkkCBkk","...kkCCkkCDBBCCBBCBkk","..kCDBCCCBBBCBBACCBBAk",
    ".kBBCCBBBAABBAABBBBCBk","kBCBABBBAkkBABBBBBBCCBk","kBAkABAAk..kABAkBBCCBAk",
    ".k.kAAkk....kk.kABAABk","..kABAk.........kBBABAk","..kAAk.........kABBBBAk",
    "...kk...........kBBBAk","................kABABAk","................kBBBBAk",".................kAABk","..................kkk"})
  p.stamp(x+4,y+8,{"qssrq","rttsrk","ssrsrk","rsrsqk","qrrqk",".kk"})
  face(p,x-6,y+7,eyes,mouth,5,1)
  p.stamp(x-9,y+10,{"kt","ktuq",".krq"})
  p.stamp(x+1,y+11,{"r.r",".r"})
  p.layer("Hair")
  p.stamp(x+4,y+1,{"kEk","kGGk",".kHGk","..kFk"})
end
function d.trim(p,t,b)
  p.box("d",-5,t+19,10,15)
  p.stamp(-8,t+16,{"...........kFGGk","kEFk......kFGHGk","kGFFkqqqkkFGGFk",
    "kFGGFFFFGGGFFk",".kFFGGGGGFFEk","..kEEFFFFEEk","...kkEEEEkk"})
  p.stamp(-6,t+24,{"beeefeeddeeb","bfccccecccdb","bfeeeeeeeeeb"})
  p.box("a",-7,54+b,15,5)
  p.box("b",-6,54+b,13,3)
  p.line("f",-6,55+b,6,55+b)
end
local function grip(p,x,y)
  p.stamp(x-2,y-1,{".krrk","ktttsk","kssrqk",".kqkk"})
end
function d.cue(act,i)
  if act=="call" or act=="share" or act=="snatch" then
    local call=act=="call"
    local j=act=="snatch" and 9-i or i
    local x=(call and {-10,-12,-14,-15,-16,-17,-16,-14,-11} or {-11,-12,-14,-16,-18,-19,-18,-16})[j]
    local y=(call and {55,51,47,44,43,42,43,46,51} or {56,53,51,49,48,49,51,53})[j]
    return {sit=not call,far={x,y,-12,52},nod=i%2,eyes=call and (i==7 and "front" or "lift") or "down",
      mouth=call and ({"quiet","round","short","round","say","short","say","grin","soft"})[i] or "soft",finish=function(p)
        p.layer("Prop")
        for n=0,1 do
          p.line("E",x+2,y+2*n,x-10,y+(call and -4 or 3)+n*2,1)
          p.line("M",x+2,y+2*n,x-10,y+(call and -4 or 3)+n*2)
        end
        if not call and j<=(act=="snatch" and 4 or 6) then p.stamp(x-13,y+2,{"kMMMk","kMNNk",".kNk"}) end
        grip(p,x,y)
      end}
  elseif act=="count" then
    local y=({56,51,47,45,44,45,49})[i]
    return {far={-14,y},eyes=i<5 and "search" or "front",mouth=i%2==0 and "short" or "still",
      finish=function(p)
        p.layer("Far arm")
        if i>=3 then p.stamp(-16,y-5,{"krk","ktk","ktk","ksk","ktsr"}) end
        if i>=5 then p.stamp(-19,y-4,{"krk","ktk",".ktk","..kr"}) end
      end}
  else
    local x=act=="offer" and -11-i or -12
    local y=act=="horn" and (58-i*2) or act=="offer" and 44-math.floor(i/2) or 44
    return {far={x,y,-12,50},lean=act=="offer" and -2 or 0,nod=i%2,eyes=i<=3 and "front" or "lift",
      mouth=act=="announce" and ({"short","round","say","round","still"})[i] or "quiet",finish=function(p)
        p.layer("Prop")
        p.box("k",x-2,y-8,5,10);p.box("F",x-1,y-7,3,9)
        for j=0,11 do
          local a=2+math.floor(j/3)
          p.box("k",x+2-j,y-8-a,1,2*a+3)
          p.box(j%4==0 and "F" or "M",x+2-j,y-7-a,1,2*a+1)
        end
        p.box("k",x-13,y-14,4,15);p.box("G",x-12,y-13,2,13)
        p.box("E",x-12,y-11,1,9)
        grip(p,x,y)
      end}
  end
end
return dofile("diners/children.lua")(d)
