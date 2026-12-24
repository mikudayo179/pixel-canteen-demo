-- Wei's repaired RIGHT hand stays on the same side of her body when
-- turning. The newer blue shell stops at the two old bronze fingertips.
local d={height=0,width=10,waist=8,arm=3,thigh=3,hem=45,neck=22,reach=1,arc=1.04,lean=-1,
  hands={-14,37,1,39},forward=-2,layers={"Right hand"},special="warm"}
function d.head(p,x,y,eyes,mouth,face)
  p.layer("Face")
  p.stamp(x-8,y+3,{"...kkkkkkkkkkk","..ktttttttsssrqk",".kttuuttttsssrqk",
    ".ktutttttttsssrqk",".kttsttrssstssrqk",".kssstttttssrrrqk",
    ".ksttttuutttssrqk",".ktuutttutttssrqk","kttssssssstssrrqk","kttsuursttrsrrqk",
    "kssstttssstssrqk",".kttttttttsssrqk",".ksttttttssrrqk","..kssstsssrrqk",
    "..ksrrrssrrqk","...kqrrrqqk","....kqqkk"})
  p.layer("Hair")
  p.stamp(x-9,y-2,{"..........kkkkk..kkk","......kkkkCCBBkkkBCCkk","....kkBCCDCBBABkCDBCCBk",
    "..kkCCDDCBBBAAAkBBCBABk",".kBCCCCCBBBAABBkBAABBAk",".kBCDCCBBBAABBCBBkkAkk",
    "kBCCBBBAAABCCDCCABkkk","kBBBAkkkAkBBBCCCBAk","kAAk......kABCCBBAk",
    ".kk........kABBBBBAk","...........kACBBBBAk","............kACAABAk",
    "............kB..kBAk",".................kAk","................kka"})
  p.stamp(x+3,y+9,{"qrssq","rtusqk","rssrqk","rsrqk","qMMk",".kk"})
  p.stamp(x+6,y+1,{".....kM","....kMk","...kMk","..kfk",".kek","kdk"})
  face(p,x-6,y+8,eyes,mouth,5,2)
  p.stamp(x-8,y+11,{"ktu","ktsq",".krr"})
  p.stamp(x+2,y+11,{"rs","sr"})
  p.dot("q",x-1,y+16)
end
function d.front(p,x,y,bottom)
  p.layer("Seams")
  p.box("g",x-7,y+25,10,bottom-y-26)
  p.box("i",x-6,y+26,8,bottom-y-28)
  p.box("h",x-5,y+26,6,bottom-y-28)
  p.stamp(x-6,y+29,{"gllggllg","gihihihg","gggggggg","gihhhhhg","gihhhhhg","gihhhihg","giiiiihg","gggggggg"})
  p.line("g",x+1,y+29,x+4,y+21,1)
  p.line("i",x+1,y+29,x+4,y+21)
  p.layer("Collar")
  p.stamp(x-8,y+18,{".ka....qq...ak",".kedgqqqqgkdek","kafedgiihkefdk",
    ".kadfdghkedcak","..kadedkfdcak","...kackdecak","....kkacak"})
  p.layer("Fastener")
  p.stamp(x-1,y+24,{"gFFg","FHGF","FggF","gFFg"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy,back,layer)
  p.layer(layer)
  p.stamp(sx-2,sy-1,{"accda","aeeea","accda","addda","abcca"})
  p.line("a",hx-3,hy-1,hx+3,hy-1,1)
  p.line("d",hx-2,hy-1,hx+2,hy-2)
  if near==p.right then p.line("M",hx-2,hy,hx+2,hy) end
end
function d.hand(p,near,x,y,back,layer,meal)
  if near~=p.right then return false end
  p.layer(meal and "Fingers" or back and layer or "Right hand")
  p.stamp(x-4,y-3,{meal and ".kEEEEEk" or ".kEEEEEkk","kFGHHGGFk","kEGGHGFFk","kNEGFFEEk","kNkNkkEk",".kNkNkk","..kkkk"})
  if not meal then
    p.stamp(x-2,y+(y<33 and 2 or -4),{"kMMMMMk","kddMMdk"})
  end
  return true
end
local react=dofile("diners/reactions.lua")({
  bargain={{"lift","short",0,0,{0,38}},{"front","say",-1,-1,{-2,35}},{"open","round",0,-1,{-5,33}},{"search","say",1,0,{-4,34}},{"front","still",0,0,{-1,37}}},
  tease={{"back","quiet"},{"lift","short",-1},{"pleased","grin",0,-1},{"front","say",1},{"pleased","soft"}},
  measure={{"search","still"},{"down","quiet",1},{"blink","still"},{"back","quiet",0,-1},{"front","still",-1}},
  soften={{"back","quiet",0,1},{"front","quiet"},{"blink","still",1},{"down","soft",1,-1},{"pleased","quiet",0,-1}}})
function d.cue(act,i)
  if act=="seal" then
    return {near=({{1,39},{-2,35},{-5,31},{-10,29},{-14,26},{-17,25},{-14,27},{-9,30},{-4,34},{0,38}})[i],
      eyes=i<4 and "down" or i<7 and "lift" or "front",lean=i>3 and i<8 and -1 or 0,
      mouth=i==4 and "say" or i==6 and "grin" or i==7 and "short" or "still"}
  elseif act=="two" then
    return {near=({{1,39},{-3,33},{-8,27},{-13,23},{-15,20},{-14,22},{-9,28},{-4,34},{0,38}})[i],
      eyes=i<4 and "front" or i<7 and "lift" or "search",
      mouth=i==4 and "short" or i==5 and "say" or i==7 and "soft" or "quiet",
      finish=function(p,fx,fy,x,y)
        if i>=3 and i<=7 then
          p.layer("Right hand")
          p.stamp(x-4,y-10,{"kNk","kNk..kNk","klk..kNk","kNk.kNk",".klkkik",".kNkNk","..kNNkk","..kEFEk"})
        end
      end}
  elseif act=="press" then
    return {far=({{-14,37},{-17,33},{-21,28},{-26,25},{-28,29},{-23,32},{-18,34},{-14,36}})[i],
      eyes=i<4 and "front" or i<=6 and "down" or "pleased",lean=-1,shift=math.max(-3,1-math.min(i,9-i)),
      mouth=i==5 and "short" or i==7 and "soft" or "quiet"}
  end
  return react(act,i)
end
return dofile("diners/rig.lua")(d)
