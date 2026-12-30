-- Short apprentice. Round cheeks, a navy crop, a patched canvas jacket
-- over a red hoodie. The fish is only held while he steals the tail.
local d={height=4,width=12,waist=10,arm=4,thigh=4,hem=47,neck=21,reach=0,arc=.88,lean=-1,
  hands={-12,39,1,41},forward=-1,layers={"Fish"}}
function d.head(p,x,y,eyes,mouth,face)
  p.layer("Face")
  p.stamp(x-10,y+3,{"....kkkkkkkkkkkk","..kksttttttttssrqkk",".kttuttuuuttttssrrqk",
    ".ktttuttuuuttttssrqk",".ktstttttttttttssrqk",".kttsssttttssssssrqk",
    ".kttuuutttuttstssrqk",".kttuuuttuutttssrrqk","ktttsstssstttttssrqk",
    "ktttrstttssrrsssrqk","ktttssstttssstssrqk","kstttttttttttsssrqk",
    ".ktttttttttttssrqk",".kssssttttttssrrqk","..krssttttsssrrqk","...kqrrrssrrqqkk",".....kkkkkkk"})
  p.layer("Hair")
  p.stamp(x-11,y-2,{".......kkk..kkk",".....kkCBCkkCCCkk","...kkCDCCCCBBCCCBkk",
    ".kkBCCBCDBBBCBDCBCCk","kBBBCCAABBCCBBBCCBBkk","kBCCBBBBBBBBAABBBCCBBk",
    "kABBBAAABBBAABBBAABABk",".kABAk.kABAk.AABBCBABk",".kAk....kAk..kABCCCAAk",
    "..k......k....kBBBCBAk","...............kABBAAk","...............kABAAk","................kAAkk"})
  p.stamp(x+5,y+9,{"krssrq","rtuusrk","rsrrsrk","rrsrqk","qqrqk",".kkk"})
  face(p,x-7,y+8,eyes,mouth,6,3)
  p.stamp(x-9,y+11,{"ktu","kutrr",".krq"})
  p.stamp(x+1,y+12,{"r.q.r",".q.r"})
end
function d.front(p,x,y,bottom)
  p.layer("Seams")
  p.line("a",x-2,y+24,x-2,bottom-1)
  p.line("e",x-3,y+24,x-3,bottom-4)
  p.stamp(x,y+27,{"aaaMaMa","afdMada","aeeeeeak","aacccack","aecccack","accccack","aaaaaak"})
  p.layer("Collar")
  p.stamp(x-10,y+16,{"..kk.........kkEEEkk",".kGHk.....kkkFGHHHGFk","kGGGFkqqkkFGHHGGGGFFEk",
   "kFFGGEEEEFGGGGFFFFEEEk","kEFGGGGGGGGFFFEFGGFFEk",".kEFFGGGFFFEkEEEFGGFEk",
   "..kEEEFFEEEkk..kEFFEk","....kkkkkk......kEEk",".................kk"})
  p.line("f",x-6,y+22,x-6,y+27)
  p.line("f",x-1,y+22,x,y+25)
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy,back,layer)
  p.stamp(sx-3,sy+1,{"accdcca","acedeaa","acddcca","abcccca","aabbbaa"})
  p.line("a",hx-3,hy-1,hx+3,hy-2,1)
  p.line("G",hx-3,hy-1,hx+3,hy-2)
end
function d.boot(p,x,y,near,shape)
  if near and (not shape or shape=="flat") then p.stamp(x-4,y-7,{"giiihh","gNNNNg","gllllg"}) end
end
local react=dofile("diners/reactions.lua")({
  retort={{"back","short"},{"front","say",1,-1},{"search","round",0,-2},{"lift","say",-1},{"open","short"}},
  delight={{"lift","short",-1},{"pleased","grin",0,-1},{"front","round",1},{"pleased","say",0,-1},{"pleased","soft",1}},
  puzzled={{"front","quiet"},{"lift","round",-1,1},{"blink","still"},{"back","short",1},{"search","still",0,-1}},
  sulk={{"search","still"},{"back","quiet",0,1},{"blink","quiet",1},{"down","chew",2},{"down","still",1}}})
function d.cue(act,i)
  if act=="fish" then
    local t=({{-10,40},{-12,37},{-15,34},{-17,31},{-19,28},{-20,26},{-20,27},{-19,30},{-17,32},{-15,35},{-13,37},{-11,39}})[i]
    return {far=t,near={1,40},eyes=i<6 and "down" or i==6 and "taste" or i<10 and "front" or "back",
      mouth=i==6 and "bite" or (i==8 or i==10) and "chew" or i==5 and "short" or "still",
      lean=i>=5 and i<=8 and -1 or 0,nod=i==6 and 1 or 0,
      finish=function(p,x,y)
        p.layer("Fish")
        p.stamp(x-4,y-6,{"....kkk",".kkkMMNkkk","kNMHMMNNNMkkk","kMkMNMMNNNNNkk","kNNNMNNNNkkkk",".kkkNNkkk","....kk"})
        if i<=6 then p.stamp(x+8,y-6,{"..kNk",".kNNk","kNNk",".kNNk","..kNk"}) end
        p.stamp(x-3,y-2,{".krrk","ktttsk","krsrrqk",".kqqk"})
      end}
  elseif act=="peer" then
    local j=math.min(i,10-i)-1
    return {near={10-j,46-j},far={-15-j*2,45-j*3},lean=-j,shift=-j,nod=i>5 and j-1 or j,
      eyes=j<2 and "front" or "down",mouth=i==5 and "short" or i==6 and "say" or "quiet"}
  elseif act=="reach" then
    local t=({{-12,39},{-15,36},{-19,33},{-23,30},{-26,28},{-27,28},{-22,32},{-17,35},{-13,38}})[i]
    return {far=t,eyes=i<4 and "front" or "down",lean=-1,nod=i>3 and i<7 and 2 or 0,
      shift=math.max(-4,1-math.min(i,10-i)),mouth=i==6 and "say" or i==7 and "short" or "still",
      finish=function(p,x,y)
        if i>=4 and i<=7 then p.layer("Fingers");p.stamp(x-8,y-2,{"..krrrk","ksttttsk",".krrrss"}) end
      end}
  end
  return react(act,i)
end
return dofile("diners/rig.lua")(d)
