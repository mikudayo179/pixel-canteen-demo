local m=dofile("diners/ledger.lua")
local d={visitor=true,thigh=3,arm=3,neck=23,hem=48,reach=0,lean=0,forward=0,hands={-14,38,2,39},width=12,waist=11,height=1,arc=.92}
function d.head(p,x,y,e,b,f)
  m.jaw(p,x,y,{{-7,7},{-8,8},{-9,8},{-9,9},{-9,10},{-9,10},{-9,10},{-9,10},{-10,10},
   {-10,9},{-10,9},{-10,9},{-10,9},{-10,8},{-10,8},{-9,8},{-9,7},{-8,6},{-7,5},{-6,4}})
  p.layer("Hair")
  p.stamp(x-11,y-4,{".....kk..kkk..kk","...kkCBkkBCCkkBCkk","..kCCCBBCCCCCBCCCBAk",".kCAABBBAABBBAABBBBAk",
    ".kBBBGHHGGGGGGGGGFFFBk","kGGHHHHGGGFFFFEEFFFFEk","kHGGGFFFFFEEEEEFFFGGGk","kGFFEEEEEAAABBBBBBBAAk",
    ".kABBA..........kBCBBk","..kAk...........kBBBBk","................kBAABk","................kABAkk","................kBAk"})
  p.stamp(x+9,y-1,{"....kkk","..kkGGk",".kFGGk","kGHGk","kEGFk",".kEFFk","..kEGFk","...kFFk","....kk"})
  m.ear(p,x+6,y+10)
  f(p,x-7,y+8,e,b,7,2)
  m.nose(p,x-11,y+10)
  p.layer("Glasses")
  p.stamp(x-9,y+13,{".CCCCCBB","kBBAAABBC","r.....rBC","r......rC","..r.r.rr",".BCBBBBB","..AABBA"})
  p.line("q",x+2,y+11,x+4,y+10)
end
function d.front(p,x,y,z)
  m.shirt(p,x,y,d.waist,z)
  p.box("M",x-9,y+23,16,7)
  for _,a in ipairs({-8,4}) do p.box("a",x+a,y+21,3,12);p.box("e",x+a,y+22,1,10);p.dot("H",x+a+1,y+29) end
  p.box("a",x-9,y+30,17,z-y-30)
  p.box("b",x-8,y+31,15,z-y-32)
  p.box("d",x-8,y+31,14,1)
  p.stamp(x-7,y+35,{".NNNNNN..","..MMMMNM.","...MMM...","..NNMNN.."})
  p.box("G",x+1,y+34,2,5)
  m.peek(p,x-7,y+37,11)
  p.layer("Collar")
  p.stamp(x-8,y+20,{"kMMNk.....kNNMk",".kMNNkkkkNNMMk","..kMMNNNNMMkk","....kkkkkkk"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy)
  p.line("M",sx-2,sy+5,sx+2,sy+4,2)
  p.line("N",sx-2,sy+4,sx+2,sy+3)
  m.cuff(p,hx,hy,"a","e")
end
function d.cue(act,i)
  if act=="scrub" then
    local a={{4,36},{1,34},{-3,30},{-6,25},{-8,22},{-9,20},{-12,19},{-8,20},{-11,20},{-8,19},{-5,24},{0,31},{4,36}}
    return {near=a[i],far={-15,38},lean=i>4 and i<11 and 1 or 0,nod=i==7 and 1 or 0,
      eyes=i==4 and "blink" or i>6 and "pleased" or "front",mouth=i>5 and i<11 and "grin" or "short"}
  end
  local n=({0,1,2,3,4,5,6,7,7,8,7,7,8,7,6,5,4})[i]
  local call=({"still","quiet","still","short","quiet","still","short","round","say","round","say","still","round","say","short","soft","soft"})[i]
  return {near={4-n,37-n//2},far={-14-i//4,35-i%3},shift=-n//3,lean=-(n//2),nod=n,
    eyes=i<=3 and "down" or i==5 and "blink" or i==12 and "lift" or i<15 and "front" or "pleased",mouth=call}
end
d.emotions=dofile("east_fish/emotions.lua")
return dofile("diners/acting.lua")(d)
