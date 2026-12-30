-- Tall apprentice. Long jaw, swept copper crop, goggles above the brow,
-- a faded canvas jacket and two orange suspenders over it.
local d={height=-2,width=10,waist=7,arm=3,thigh=3,hem=45,neck=22,reach=2,arc=1.13,lean=-1,
  hands={-13,38,4,40},forward=-1,layers={"Menu","Parcel","Screen"}}
function d.head(p,x,y,eyes,mouth,face)
  p.layer("Face")
  p.stamp(x-8,y+3,{"...kkkkkkkkkk","..kstttttttsrqk",".ksttutttttssrqk",
    ".kttuttttttssrqk",".kttsssttssrsrqk",".kttstsrrtsssrqk",".ktttuuttttssrqk",
    ".ksttttttttsrrqk","ktttsttssstssrqk","kuttsttttttssrqk","kqstsstttttsrqk",
    ".kttttuttstsrqk",".ktttttttssrqk",".kttssstsssrqk","..ktttttssrqk",
    "..ksttttsrrqk","..ksssssrrqk","...krrrrqqk","....kkkkk"})
  p.layer("Hair")
  p.stamp(x-10,y-2,{".....kk..kkkk..kk","...kkCBkkDDCCkkCBkk",".kkCDCBCDDCCCBCBBABk",
    "kBDCCCCCCBBCBBBBBBk","kBCBCCBBBBBBBBBCBBAk",".kABBBAABBAAABBBBAAk",
    ".kABk...kk...kACBBBAk","..kk..........kBCBAk","..............kABBBk",
    "..............kACBAk","..............kABBAk","...............kBAAk","................kAk"})
  p.stamp(x+4,y+9,{"qssq","rttrk","ssrqk","rrrqk","qqqk",".kk"})
  p.layer("Cap")
  p.stamp(x-9,y+2,{".kkkkk..kkkkkk","kgilihkkiillihkk","kiMMihghiMMiihigkkk",
    "khihhgkghihhhggggggk",".kkkkk..kkkkkkggggk"})
  face(p,x-6,y+8,eyes,mouth,6,1)
  p.stamp(x-8,y+10,{"kt","ktu","kuur",".kqr"})
  p.dot("q",x+2,y+13)
  p.line("r",x-5,y+18,x-3,y+18)
end
function d.front(p,x,y,bottom)
  p.layer("Seams")
  for _,a in ipairs({-7,4}) do
    local b=x+a
    p.line("E",b,y+23,b-1,bottom-5,2)
    p.line("G",b,y+23,b-1,bottom-5,1)
    p.line("H",b-1,y+23,b-2,bottom-5)
    p.stamp(b-2,y+29,{"ggggg","gfihg","ggggg","gGFFg"})
  end
  p.line("g",x-2,y+23,x-2,bottom-2)
  p.line("e",x-1,y+23,x-1,bottom-4)
  p.box("g",x-7,bottom-5,15,4)
  p.stamp(x-5,bottom-5,{"kiiiik","kiggik","kiiiik"})
  p.layer("Collar")
  p.stamp(x-8,y+19,{"..k......kcck",".kek....kdddk","kddckqqkedaak","kecakihkdack",
    ".kcakghdcak","..kakgdack","...kkcak"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy,back,layer)
  p.stamp(sx-2,sy,{"aaaba","bdddb","bhihb","baaab"})
  p.line("a",hx-3,hy-2,hx+3,hy-3,1)
  p.line("c",hx-3,hy-2,hx+2,hy-3)
  if near==p.right then p.stamp(hx-3,hy-1,{"kgiiigk","ggMMihg","kgghggk"}) end
end
local react=dofile("diners/reactions.lua")({
  explain={{"open","quiet"},{"front","short",1},{"search","say",0,-1},{"front","round",-1},{"open","still"}},
  rush={{"back","short"},{"lift","say",-1},{"front","round",1,-2},{"search","say",1,-1},{"open","quiet"}},
  duck={{"front","still"},{"back","still",1},{"blink","quiet",2},{"down","quiet",2,1},{"down","soft",1}},
  uneasy={{"back","quiet"},{"lift","still",-1},{"blink","still"},{"front","short",0,-1},{"search","quiet",1}}})
function d.cue(act,i)
  if act=="menu" then
    local t=({{-11,38},{-11,35},{-12,31},{-12,28},{-13,25},{-14,24},{-14,27},{-13,32},{-12,35},{-12,38}})[i]
    return {far={t[1]-6,t[2]},near={t[1]+5,t[2]+2},eyes=i<=4 and "down" or i<=7 and "back" or "front",
      nod=i==6 and 2 or 1,finish=function(p,fx,fy,x,y)
        p.layer("Menu")
        p.stamp(fx-1,fy-10,{"..kkkkk...kkkkk",".kHfffHkkkHfffHk","kHfffHeeHeffffek",
          "kfeFFfefHefffGek","kfefffefHefFGGek","kfebbfefHefffFek","kfefffefHefccfek",
          "kfeccfefHefbbfek","kfefffefHeffffek","kfefffefHefccfek","kHefffefHeffffek",
          "kFHeeeefHeeeHHFk",".kkFFHHHHHFFkkk","...kkkkkkkkk"})
        p.stamp(fx-2,fy-2,{"ktsk","kusk","krrk",".kk"})
        p.stamp(x-1,y-3,{".krk","krtsk","kutsrk","kstrqk",".krqk"})
      end}
  elseif act=="wrist" then
    local t=({{6,44},{3,40},{0,36},{-4,32},{-8,30},{-9,29},{-7,31},{-3,35},{2,39},{6,43}})[i]
    return {near=t,far={-13,i>=3 and i<9 and 38 or 42},eyes=i>2 and i<9 and "down" or "front",
      mouth=i==5 and "short" or i==6 and "say" or "quiet",nod=i>=4 and i<=8 and 2 or 0,
      finish=function(p,fx,fy,x,y)
        p.layer("Screen")
        p.stamp(x-1,y-4,{"kgggggk","giMMMig","ghhhihg","giMMhhg","kgggggk"})
      end}
  elseif act=="box" then
    local y=({43,40,37,35,34,36,39,42})[i]
    return {near={-2,y},far={-18,y},eyes=i<=3 and "down" or i<6 and "front" or "back",
      nod=i==3 and 1 or 0,finish=function(p)
        p.layer("Parcel")
        p.stamp(-20,y-9,{"........kkkkk",".......kfHHHfk","..kkkkkkffHffkkkkkk",".kfHfffffHHfffffHHHk",
          "kffffeeeefGfeeefffffk","kfeeefffffGffffeeeefk","kdddeeeeeHGHeeeeedddk",".kHffffeeHGHeeeeffHk",
          ".kHeeeeeefGfeeeeeeHk",".kHHeeeeeHGHeeeeeHHk","..kkkkkkkkkkkkkkkkk"})
        p.stamp(-5,y-1,{"..krrk","ktttsrk",".ksssrk","..kkk"})
      end}
  end
  return react(act,i)
end
return dofile("diners/rig.lua")(d)
