-- The same adult is addressed as Xu Ping, Minato and Master Xu.
-- A narrow jaw, a dividing line at the inner eyebrow and a two-pronged forelock.
local d={height=-1,width=10,waist=8,arm=3,thigh=3,hem=46,neck=22,reach=1,arc=.96,lean=-1,
  forward=-1,hands={-13,38,3,40},layers={"Harness","Dish","Egg"},special="warm"}
function d.head(p,x,y,eyes,mouth,face)
  p.layer("Face")
  p.stamp(x-8,y+3,{"...kkkkkkkkkk","..kttttttsssrrk",".ktuuutttttssrqk",
    ".ktuuttttttssrrqk",".kststtrsstsrrrqk",".kttttssrrtssrrqk",".ktsttttuuttsrrqk",
    ".kstttttttttsrrqk","kttusssssttssrrqk","kutssstttsstsrrqk","krtuutssssssrrqk",
    ".ktstttttsssrqqk",".ksttttutssrrqk","..ktstsssssrrqk","..ksrtttssrrqk",
    "...ksssssrrqk","....krrrrqqk",".....kkkkk"})
  p.layer("Hair")
  p.stamp(x-10,y-2,{"........kk....kk","......kkCBkkkkCBkk","....kkCDBBCDDCBBCBkk",
    "..kkBCDCBBCCBBBBCCBBk",".kBCCBCBBBAAABBCCCBAk","kCBBBBCBAk.kkABBBCBBk","kBBABBAAk....kABBCBBk",
    "kAAkABAk.....kAABBBBAk",".k.kABk......kABCBBAk","...kAk........kBCBAAk","....k.........kABBAAk",
    "..............kABAAkk","...............kAAk","................kAk"})
  if p.past then p.past.hair(p,x,y) end
  p.stamp(x+4,y+9,{"qrssq","rttsrk","ssrsrk","rsrsqk","qrrqk",".kk"})
  face(p,x-6,y+8,eyes,mouth,5,1)
  p.stamp(x-8,y+11,{"ktu","kutq",".krr"})
  p.line("r",x-2,y+5,x-2,y+7)
  if not p.past then p.dot("r",x+1,y+13) end
end
function d.front(p,x,y,bottom)
  if p.past then return p.past.front(p,x,y,bottom) end
  p.layer("Seams")
  p.box("a",x-6,y+25,9,bottom-y-25)
  p.box("b",x-5,y+25,6,bottom-y-27)
  p.line("e",x-1,y+26,x-1,bottom-5)
  p.box("g",x-7,bottom-4,15,3)
  p.stamp(x-5,bottom-4,{"kNNNk","kMMNk","kNNNk"})
  p.stamp(x+1,y+28,{"abbbbba","cdeeddc","abbbbba","cddcdda","bbccbaa"})
  p.layer("Collar")
  p.stamp(x-8,y+18,{"...........kddk",".ak......kdefdk","kddbkqqkkdfedbk",
   "kcedbkNhkfedbak",".kcdckihkdcak","..kcbkgkdcak","...kkgkdbak",".....gkak"})
  p.layer("Fastener")
  p.stamp(x-3,y+27,{"kMk","kNk","kMk"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy,back,layer)
  p.line("b",ex-3,ey-1,ex+3,ey-2,1)
  p.line("e",ex-2,ey-1,ex+2,ey-2)
  p.line("a",hx-3,hy-2,hx+3,hy-2)
  p.line("c",hx-2,hy-1,hx+2,hy-1)
  if near~=p.right then p.stamp(hx-2,hy-1,{"gNNNg","gMMNg","ggggg"}) end
end
d.emotions={
  probe={{"down","quiet",1},{"open","short",0},{"lift","round",-1},{"search","say",0,-1},{"front","short",1}},
  dry={{"back","still"},{"front","short",0,-1},{"pleased","round",1},{"pleased","grin",0,-1},{"down","soft",1}},
  firm={{"open","quiet"},{"search","short",0,-1},{"front","say",1},{"open","round",1,-1},{"search","still",0,-1}},
  ease={{"search","quiet"},{"down","short",1},{"front","say",1,-1},{"pleased","soft",1},{"open","quiet"}},
  recognise={{"down","still",1},{"front","quiet",1},{"blink","quiet"},{"lift","short",-1,-1},{"front","still",0,-1}},
  withhold={{"front","short"},{"open","still",1},{"blink","quiet",1},{"back","quiet",0,1},{"down","still",1}},
  decline={{"down","quiet",1},{"back","still",0,1},{"blink","still",0,-1},{"front","still",0,-2},{"open","still",1}},
  waitword={{"open","quiet",1},{"down","still",1,-1},{"blink","still",0,-1},{"search","quiet",0,-1},{"lift","still",-1}}
}
local function shoulder(p,t,rock,bob)
  rock,bob=rock or 0,bob or 0
  p.layer("Harness")
  for _,s in ipairs({-1,1}) do
    local a=s*7-1+rock
    local b=a+math.floor(t/2)*s
    local h=21+t*2+bob
    p.line("k",a,h,b,43+bob,3)
    p.line("E",a,h,b,43+bob,2)
    p.line("F",a-1,h,b-1,42+bob,1)
    p.line("G",a-1,h,b-1,42+bob)
    p.stamp(a-3,h,{"kGGGGGk","kFHHHFk","kFGGGFk","kEGFGFk","kFFFFEk"})
    p.stamp(b-3,37+bob,{"kNNNNNk","kMgggMk","kNMMMNk","kgggggk"})
  end
end
function d.garment(p,pose,rock,bob)
  assert(pose=="haul")
  shoulder(p,0,rock,bob)
end
function d.cue(act,i)
  if act=="haul" then
    return {near={11,46},far={-12,45},eyes=({"open","blink","front","down"})[i],
      nod=i==4 and 1 or 0,finish=function(p) shoulder(p,0) end}
  elseif act=="release" or act=="fasten" then
    local j=act=="release" and i or 10-i
    local t=({0,0,0,1,2,4,6,8,10})[j]
    return {eyes=j==8 and "front" or "down",nod=j<5 and j-1 or 2,
      near=({{11,46},{10,40},{9,34},{8,28},{8,25},{10,29},{11,33},{12,38},{12,45}})[j],
      far=({{-13,45},{-12,39},{-11,32},{-10,27},{-9,26},{-11,30},{-12,34},{-14,39},{-13,45}})[j],
      finish=function(p,a,b,x,y)
        if j<9 then shoulder(p,t) end
        if j>=3 and j<=8 then
          for _,pt in ipairs({{a,b},{x,y}}) do
            p.stamp(pt[1]-3,pt[2]-3,{".krrrk","kttusk","krtsrqk","ksstsrk",".krrqk"})
          end
        end
      end}
  elseif act=="rinse" or act=="carry" then
    local give=act=="carry"
    local h=(give and {36,34,32,31,30,32,34} or {36,34,33,32,33,32,33,34,35,37})[i]
    local u=(give and {-10,-12,-14,-16,-18,-15,-11} or {-12,-13,-14,-15,-14,-13,-12,-13,-14,-12})[i]
    return {far={u-9,h},near={u+7,h},lean=-2,shift=-2,nod=i%3,
      eyes=give and i>=4 and "front" or "down",mouth=i==5 and "short" or "still",
      finish=function(p)
        p.layer("Dish")
        p.stamp(u-12,h-3,{"kMMMMMMMMMMMMMMMMMMMMMMk",".kfffffeeeeeeeeeefffffk",
          "..keeeeeeeGfGeeeeeeeeNk","...kNNMMMMMMMMMMMMNNNk",".....kkNNNNNNNNNNkk",".......kkkkkkkkkk"})
        p.stamp(u-12,h-1,{"krttsk","krrsqk",".kqqk"})
        p.stamp(u+4,h-1,{"krssr","kttttssk",".krrrrqk","..kkkk"})
        if not give and i>2 and i<9 then
          local a=u-6+(i*3)%10
          p.stamp(a,h-5,{"kMMNk","kMNNMk","kNNMMNk"})
        end
      end}
  elseif act=="point" then
    return {near={11,46},far=({{-14,44},{-17,39},{-20,34},{-23,29},{-25,26},{-21,31},{-17,38},{-13,44}})[i],
      lean=i>=3 and i<=6 and -2 or 0,eyes=i<4 and "down" or "front",
      finish=function(p,x,y)
        if i>=3 and i<=6 then p.layer("Fingers");p.stamp(x-7,y-3,{"..krrrk","ksttttsk",".krrsrs"}) end
      end}
  elseif act=="laugh" then
    return {near=({{1,39},{-2,36},{-5,32},{-8,29},{-11,26},{-13,25},{-11,27},{-8,30},{-4,35},{0,38}})[i],
      nod=({0,0,1,2,3,4,3,2,1,0})[i],lean=-math.min(i,11-i),
      eyes=i==5 and "blink" or i==6 and "down" or "pleased",mouth=i==6 and "say" or "grin"}
  elseif act=="pass" then
    return {far=({{-14,38},{-17,35},{-20,31},{-23,28},{-25,27},{-22,29},{-18,33},{-14,37}})[i],
      lean=-2,eyes=i<=5 and "down" or "back",mouth=i==6 and "short" or "quiet"}
  elseif act=="peel" then
    local h=({36,33,31,30,29,30,32,35})[i]
    return {far={-14,h},near={-6,h-2},eyes=i==6 and "back" or "down",nod=i%2,lean=-2,
      finish=function(p)
        p.layer("Egg");p.stamp(-15,h-8,{"..kNNk",".kMMMfk","kMfMMffk","kffffffk","kefffefk","keefeeek",".kNNeNk","..kkk"})
        p.stamp(-10,h-6,{"krrkk","ktttsk",".kssrqk","..krrk"})
      end}
  end
end
return dofile("diners/acting.lua")(d)
