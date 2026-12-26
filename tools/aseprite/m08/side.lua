-- M-08 has a display instead of a face and split grippers instead of hands.
-- The hinges share stool/ground contacts with the human cast. No food track.
local d={visitor=true,height=3,width=10,reach=0,arc=.82,lean=0,forward=-1,
  hands={-14,38,3,40},layers={"Slip"},parts={"Back swing","Far leg","Near leg",
    "Coat","Shirt","Seams","Far arm","Near arm","Shell","Expression"}}

local function hinge(p,x,y,near)
  p.stamp(x-3,y-3,near and {".kkkkk.","kCDCCBk","kDABAAk","kCBlBAk","kCABAAk","kBAAAAk",".kkkkk"} or
    {".kkkkk.","kssrrqk","kstggqk","krgsgqk","krgggqk","kqqqqqk",".kkkkk"})
end

local pads={
  flat={"..ksssqk","kkhrrqqqkk","kdccccbbbk","kakkgggggk","kkkkkkkkkk"},
  heel={"..ksssqk",".khrrqqqkk","kdccccbbbk","kkakgggggk","...kkkkkkk"},
  roll={"...ksssqk","..khrrqqk",".kdccccbk","kdccbbkk","kakgggk","kkkkk"},
  toe={"....kssqk","...khrrqk","...kdccbk","..kdccbk",".kdcbkk","kccbk","kakk","kkk"}
}
function d.leg(p,near,hx,hy,kx,ky,x,y,shape)
  p.layer(near and "Near leg" or "Far leg")
  -- A short steel piston between the thigh housing and each rubber pad.
  p.line("k",hx,hy,kx,ky,4)
  p.line(near and "b" or "a",hx,hy,kx,ky,3)
  p.line(near and "d" or "c",hx-1,hy,kx-1,ky,1)
  p.line("k",kx,ky,x,y-4,3)
  p.line(near and "s" or "r",kx,ky,x,y-4,2)
  p.line(near and "u" or "s",kx-1,ky,x-1,y-4)
  p.stamp(x-3,y-9,{".kkkkk","kccbbak","keddcbk","kabbbak","kqqqqqk","ktsrrqk"})
  hinge(p,kx,ky,near)
  local pad=pads[shape or "flat"]
  for n,row in ipairs(pad) do
    p.stamp(x-6,y-#pad+n,{near and row or row:gsub("[dcb]",{d="c",c="b",b="a"})})
  end
end

function d.torso(p,x,y,sit)
  p.layer("Coat")
  local top=y+20
  local base=sit and 49 or y+43
  p.box("k",x-8,base-7,16,9)
  p.box("q",x-7,base-6,14,7)
  p.box("s",x-5,base-5,10,2)
  p.line("r",x-6,base-2,x+4,base-2)
  p.box("k",x-10,top,21,18)
  p.box("a",x-9,top+1,19,16)
  p.box("c",x-9,top+1,15,15)
  p.box("d",x-8,top+1,12,14)
  p.box("B",x-10,top+1,17,10)
  p.box("C",x-9,top+1,14,9)
  p.box("D",x-9,top+1,12,2)
  p.box("D",x-9,top+2,2,7)
  p.layer("Seams")
  p.stamp(x-8,top+3,{"aaaaaabbbba","kgggggggggk","khhhhhhhhhk","kAAFHHFFAAk","ACCCCCCBBBA"})
  -- Keep the service number legible on both walking directions.
  local middle=p.right and "bDDDaDaDbab" or "bDaDaDDDbab"
  p.stamp(x-8,top+11,{"bDDDaDDDbab","bDaDaDaDbab",middle,"bDaDaDaDbab","bDDDaDDDbab"})
  p.line("H",x-9,top+9,x+4,top+9)
  p.line("F",x-9,top+10,x+5,top+10)
  p.stamp(x-7,base-1,{"abbbbbbbbba","cddcccccbbba","kbbbbbabbbk",".kkkkkkkkk"})
end
function d.armature(p,near,sx,sy,ex,ey,hx,hy,back)
  p.layer(back and "Back swing" or near and "Near arm" or "Far arm")
  p.line("k",sx,sy,ex,ey,3)
  p.line(near and "c" or "b",sx,sy,ex,ey,2)
  p.line(near and "e" or "c",sx-1,sy,ex-1,ey)
  p.line("k",ex,ey,hx,hy,3)
  p.line(near and "C" or "B",ex,ey,hx,hy,2)
  p.line(near and "D" or "C",ex-1,ey,hx-1,hy)
  hinge(p,ex,ey,near)
  p.stamp(sx-4,sy-4,{"..kkkkk",".kDCCCBAk","kDCCCBBAk","kCDCCBBAk","kGGGGFFEk","kFEEEEEak",".kccbbak","..kkkkk"})
  p.stamp(hx-3,hy-2,{".kkkkk","ksstsrk","khrqqgk","kGkkkFk","kFk.kEk",".kk.kk"})
end

function d.head(p,x,y,eyes,mouth)
  p.layer("Shell")
  p.stamp(x+6,y-3,{".kFFk","kGHGFk","kGFEEk","kkkkkk"})
  p.stamp(x-14,y,{
    "....kkkkkkkkkkkkkkkkkkk","..kkDDDDDDDDDDDDDDDDCCCkk",".kDDCCCCCCDDCCCCCCCCCCCCBk",
    "kDCCCCCCCCCCCCCCCCCBBBBBBAk","kDCBBBBBBBBBBBBBBBCBBBAAAAk","kCAkkkkkkkkkkkkkkkkABAcccbk",
    "kBkbbbbbbbbbbbbbbbbkABbdecbk","kAkaaaaaaaaaaaaaaaakABcdedak","kAkggggggggggggggggkABcdcdak",
    "kAkggggggggggggggggkABcccbbk","kAkggggggggggggggggkABbcbbak","kAkggggggggggggggggkABabbak",
    "kAkggggggggggggggggkABBAAAk","kAkggggggggggggggggkACBBBBk","kAkggggggggggggggggkACCCBBk",
    "kBAkkkkkkkkkkkkkkkkADCCCBAk",".kDBAAAAAAAAAAAAAABCCBBBAk","..kDDCCCCCCCCCCCCCCBBBAAk",
    "...kCCCCCBCCCCCCCCBBAAAk","....kkkkkkkkkkkkkkkkkkk"})
  p.stamp(x+7,y+7,{"kbdddbk","kdeddck","kdcabck","kdcabck","kdcbbbk","kbccbak",".kkkkk"})
  p.layer("Expression")
  local u=x-9+(({front=2,search=3,lift=1,split=2})[eyes] or 0)
  local v=y+8+(eyes=="down" and 2 or eyes=="lift" and -1 or 0)
  for n=0,1 do
    local a=u+n*7
    if eyes=="blink" then p.box("d",a,v+2,3,1)
    elseif eyes=="narrow" then p.stamp(a,v+1,{"NNN","MMM"})
    elseif eyes=="split" and n==1 then p.stamp(a,v+1,{"MMN","NNM","MM."})
    else p.stamp(a,v,{".N.","MNM","MMM",".M."}) end
  end
  local levels=({short="FHHG.",round="GHHHG",say="HFGHF",quiet=".FG..",still="..F.."})[mouth] or "..F.."
  p.stamp(x-6,y+14,{levels})
end

d.emotions={
  report={{"open","still"},{"down","short",1},{"lift","round",-1},{"search","say",0,-1},{"front","quiet"}},
  confirm={{"front","quiet"},{"down","say",1,0,1},{"open","short",2,0,2},{"front","round",1,0,1},{"open","still"}},
  deadpan={{"search","still"},{"front","short",0,1},{"narrow","say",0,1},{"front","quiet"},{"lift","still",-1}},
  retry={{"down","quiet",1},{"open","round",1,-1},{"split","short",0,-1,1},{"lift","say",-1,-2,2},{"front","still"}},
  listenin={{"front","still"},{"open","quiet",1},{"blink","still",1},{"search","quiet",0,-1},{"open","still"}},
  busy={{"open","quiet"},{"down","round",1},{"blink","quiet",1},{"narrow","still",2},{"down","quiet",1}},
  expect={{"down","still"},{"front","quiet"},{"blink","still"},{"lift","still",-1,1},{"search","still",0,1}},
  puzzle={{"search","quiet"},{"front","still"},{"blink","still"},{"split","quiet",0,-2},{"lift","quiet",-1,-1}}
}

function d.cue(act,i)
  if act=="ticket" then
    local y=({38,35,32,30,29,28,29,31,32,35,39})[i]
    local x=({1,-2,-4,-6,-7,-7,-6,-5,-4,-1,2})[i]
    return {far={x-11,y+3},near={x,y},nod=i<5 and 1 or i<8 and 2 or 0,
      eyes=i<3 and "open" or i<=8 and "down" or "front",mouth=i==6 and "quiet" or "still",
      finish=function(p)
        if i>1 and i<=10 then
          p.layer("Slip")
          p.stamp(x-9,y-3,{"kwwwwwwk","kwCCCCCk","kwrwrwwk","kwDDDDDk","kwttttwk","kwDDDDDk","kwrrwwwk","kDwDwDDk",".kkkkkk"})
        end
      end}
  elseif act=="scan" then
    return {eyes=({"down","front","search","front","open","lift","search","front","lift","open"})[i],
      lean=({0,1,2,3,4,4,3,2,1,0})[i],turn=i>=4 and i<=7,nod=i==5 and 1 or 0,
      mouth=i==10 and "quiet" or "still"}
  elseif act=="bow" then
    local n=({0,1,2,3,4,3,2,1,0})[i]
    return {near={12-n*3,47-n*2},far={-12+n*2,47-n*2},nod=n,lean=-n,bob=n//2,
      eyes=i<3 and "open" or i<6 and "down" or i<9 and "front" or "lift",mouth=i==5 and "quiet" or "still"}
  elseif act=="invite" then
    local n=({0,1,2,3,4,4,3,2,1,0})[i]
    return {near={12,47},far={-12-n*3,47-n*5,-13-n,36+n//2},
      eyes=i<4 and "down" or i<6 and "front" or i<9 and "lift" or "open",
      mouth=i==6 and "say" or "quiet",lean=-n//2}
  end
end
return dofile("diners/acting.lua")(d)
