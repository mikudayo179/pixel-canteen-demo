local night=dofile("diners/night.lua")
-- Copper vest, ash-blue work shirt, milky green enamel tin. The frames are
-- drawn around the whites of his eyes so his gaze stays readable on a pause.
local d={height=-1,width=10,waist=9,arm=3,thigh=3,hem=46,neck=22,reach=1,
  arc=1.08,lean=0,forward=-1,hands={-12,38,4,40},special="warm",layers={"Sticks","Tin","Chip","Grip"}}
function d.head(p,x,y,eyes,mouth,face)
  p.layer("Face")
  p.stamp(x-8,y+2,{"...kkkkkkkkkk","..ksttttttttssrk",".kstuuuuttttssrrk","kstttttttttttssrrk",
    "kttuttuutttttssrrk","ktttttttttsssssrqk","ktttttttssssssrrqk","kutttuttssssssrrqk",
    "kuttttttssttssrrqk","ktttuttttttsssrrqk","krsttsssssssssrrqk","ktttttttttssssrrk",
    "ksttttttttsssrrqk","ksttttttsssrsrrk",".kssttttsssrrrqk",".kssssttssrrrqk",".kssstssssrrk","..krrrssrrqk","...kkkkkkk"})
  p.layer("Hair")
  p.stamp(x-10,y-2,{"......kkk...kkk","..kkkkCCCkkkCCBkk","..kCDBBBCCCCCBBBkk","kkCCBBBBBBAAACCCBBk",
    "kBBBAAkkkkkkAABBCBBk",".kBAk.......kAABBBBAk",".kkk.........kACCCBAk","..............kBCBBAk",
    "..............kABCBAk","...............kABBAk","...............kABBAk","...............kABAk",
    "................kAAk","................kAAk","................kAk","................kk"})
  night.ear(p,x+5,y+9)
  face(p,x-7,y+8,eyes,mouth,6,1)
  p.stamp(x-9,y+11,{"kt","kutq","krsq"})
  p.stamp(x+1,y+13,{"r.r",".r"})
  p.layer("Glasses")
  p.stamp(x-9,y+7,{"kEEEEkkEEEEEEk","k....kk.....Ekkkk","a....aa.....FEEEGG","a....aE.....F","k....kE.....a",".aaaa..aaaaa"})
end
function d.front(p,x,y,bottom)
  p.layer("Seams")
  p.box("a",x-6,y+23,8,bottom-y-24)
  p.box("E",x-5,y+24,6,bottom-y-25)
  p.box("F",x-5,y+26,4,bottom-y-27)
  p.line("f",x-7,y+28,x-7,bottom-4)
  p.line("e",x+2,y+25,x+2,bottom-3)
  p.stamp(x+2,y+30,{"abbbbbba","feeeeedb","bcccccca","bddddcba","bdddccba","bbbbbbaa"})
  p.stamp(x-4,bottom-4,{"kGGGGGk","kMNNkHk","kMFFkGk","kkkkkkk"})
  p.layer("Collar")
  p.stamp(x-8,y+19,{"kdk..qqqq....kck","kedkEEEEEEEEkdek",".kcdkGGGGGGkedk","..kcdkFFFFkedk","...kdkEFFkcck","....kbkEEkbk"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy,back)
  p.line("E",sx,sy,ex,ey,3)
  p.line("F",sx-1,sy,ex-1,ey,2)
  p.line("G",sx-2,sy,ex-2,ey)
  p.line("E",ex,ey,hx,hy,2)
  p.line("G",ex-1,ey,hx-1,hy,1)
  p.line("F",ex+1,ey,hx+1,hy)
  p.line("H",sx-2,sy+2,sx+1,sy+1)
  night.cuff(p,hx,hy,"E","H")
end
d.emotions={
  minutes={{"open","still"},{"down","short",1},{"lift","round",-1,-1,1},{"front","say",0,-1,2},{"open","quiet"}},
  togethernow={{"down","still"},{"open","say",1,-1,2},{"front","round",0,-2,3},{"search","short",0,-2,2},{"open","quiet"}},
  beg={{"pleased","quiet"},{"front","short",-1},{"lift","round",-1,0,2},{"pleased","say",0,-1,3},{"pleased","soft",1}},
  askblue={{"search","quiet"},{"front","short",0,1},{"lift","say",-1,1},{"down","round",1,0,1},{"open","still",1}},
  glance={{"lift","quiet"},{"open","still",1},{"blink","quiet",1},{"search","still",0,-2},{"front","quiet",0,-1}},
  pretend={{"lift","still"},{"front","short",1},{"blink","quiet",1},{"pleased","soft",1,-1},{"front","quiet"}},
  clocks={{"open","quiet"},{"search","still",0,1},{"blink","still",1},{"back","short",0,1},{"front","still",1}},
  quieted={{"search","quiet"},{"open","still",1},{"blink","quiet",2},{"front","still",1,-1},{"open","quiet"}}
}
function d.cue(act,i)
  if act=="follow" then return night.follow(d,i,"quiet") end
  if act=="steal" then return night.reach(d,i,false)
  elseif act=="knock" then
    local v=({37,33,29,25,24,22,24,21,24,28,33})[i]
    local u=({-15,-17,-19,-21,-24,-21,-24,-20,-23,-20,-16})[i]
    local h=42+(i==4 and -1 or i==9 and 1 or 0)
    return {far={u,v,-15,35},near={6,h},eyes=i<=4 and "search" or i<7 and "lift" or "front",
      lean=i>=4 and i<=9 and -2 or 0,mouth=i==10 and "short" or "quiet",finish=function(p)
        p.layer("Tin")
        p.stamp(-3,h+1,{".....kkkkkkkkk","....kNkkkkkkkNk","....kMk.....kMk","....kMk.....kMk",
         ".kkkkkkkkkkkkkkkkk","kNNNNNNNNNNNNNNNNMk","kMMMMMMMMMMMMMMMMMk","kkkggagggggggagggkk",
         ".kHNNFNNNNNNNFNNMk",".kHNNHNNMMNNNHNMMk",".kMMMEMMMMMMMEMMMk",".kGGGGGGFFFFFEEEEk","..kkkkkkkkkkkkkkk"})
        night.grasp(p,6,h)
      end}
  elseif act=="upstairs" then
    local x=({-12,-14,-16,-18,-20,-21,-20,-19,-17,-15,-12})[i]
    local y=({36,31,26,22,18,15,14,19,25,32,38})[i]
    return {far={x,y,-15,math.min(36,y+11)},eyes=i<3 and "front" or i<8 and "lift" or "open",
      nod=i>3 and i<8 and -1 or 0,mouth=i>=4 and i<8 and "say" or "quiet",finish=function(p)
        if i>=4 and i<=9 then
          p.layer("Fingers")
          p.stamp(x-4,y-8,{"krk","ktk",".ktk",".ktk","..ktk","..ktkk","..kttsk","..ktsrrk","...krrk"})
        end
      end}
  elseif act=="chip" then
    local x=({-8,-10,-12,-15,-18,-20,-22,-23})[i]
    local y=({42,38,35,31,28,26,27,28})[i]
    return {near={12,47},far={x,y,-14,36},eyes=i<4 and "down" or "front",nod=i<=4 and 1 or 0,
      mouth=i==6 and "short" or "quiet",finish=function(p)
        p.layer("Chip")
        p.stamp(x-6,y-5,{"kkkkkkk","kMNNMNk","kEGFGNk","kEMMMNk","kHGHGkk",".kkkk"})
        night.grasp(p,x,y)
      end}
  end
end
return dofile("diners/acting.lua")(d)
