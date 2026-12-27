local m=dofile("diners/ledger.lua")
-- Sun-faded roll neck below an old rust vest, ink-stained sleeve
-- guards. Round wire readers leave the face only in the recognition beat.
local d={width=11,waist=11,height=1,hem=46,thigh=3,arm=3,neck=22,reach=0,arc=.88,lean=-1,
  forward=1,relax=true,hands={-14,39,3,40},special="warm",layers={"Spectacles","Grip"}}
local function glasses(p,x,y)
  for _,dx in ipairs({0,6}) do
    p.stamp(x+dx,y,{".MMMM.","E....E","E....E","M....E",".EEEE."})
    p.dot("N",x+dx+1,y)
  end
end
local bare=false
function d.head(p,x,y,e,b,f)
  m.jaw(p,x,y,{{-5,6},{-7,7},{-8,9},{-9,9},{-9,10},{-9,10},{-9,10},{-9,10},
    {-9,10},{-10,9},{-10,9},{-10,9},{-10,9},{-10,8},{-9,8},{-9,7},{-8,6},{-8,5},{-7,4},{-6,2}})
  p.layer("Hair")
  p.stamp(x-10,y-1,{"......kkkkkkkkkk","....kkDDCCBBBCCCkk","...kDDDCCBBBBBBBBBk",
    "..kDCBBk....kBCCBBBk","..kCk.......kkBCBCCBk","..kk.........kCBCDCCk","..............kDCCCBk",
    "..............kDDCBBCk","..............kCCCBBBk","..............kDCBBCCk","...............kCBCCBk",
    "...............kBBCBCk","................kBCCBk","................kCCCBk",".................kDBk",
    ".................kCBk","..................kk"})
  m.ear(p,x+6,y+10)
  f(p,x-8,y+8,e,b,6,3)
  p.line("r",x-6,y+5,x-2,y+5)
  p.line("r",x-4,y+3,x,y+3)
  m.nose(p,x-11,y+11)
  p.stamp(x-9,y+13,{".BBAABBBBC","BCBB..CBCC","A.......B","........C"})
  p.line("q",x+2,y+13,x+3,y+16)
  if not bare then
    p.layer("Glasses")
    glasses(p,x-10,y+8)
    p.line("E",x+2,y+9,x+6,y+8)
  end
  bare=false
end
function d.front(p,x,y,z)
  m.shirt(p,x,y,10,z)
  p.box("G",x-7,y+21,9,16)
  p.box("F",x-4,y+21,2,19)
  for j=0,4 do
    for _,dx in ipairs({-6,0}) do p.line("H",x+dx,y+24+j*3,x+dx+1,y+24+j*3) end
  end
  p.layer("Collar")
  p.line("a",x+6,y+20,x-3,y+39,2)
  p.line("e",x+6,y+20,x-3,y+39,1)
  p.line("b",x-9,y+21,x-5,y+37,2)
  p.line("c",x-9,y+21,x-5,y+37)
  p.layer("Seams")
  m.peek(p,x+1,y+34,6)
  for j=0,2 do p.box("M",x-4,z-4-j*3,2,1) end
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy)
  p.line("F",sx,sy,ex,ey,3)
  p.line("G",sx,sy,ex,ey,2)
  p.line("H",sx-1,sy,ex-1,ey)
  p.line("E",ex,ey,hx,hy,2)
  p.line("g",ex+1,ey,hx+1,hy)
  m.cuff(p,hx,hy,"F","G")
end
function d.cue(act,i)
  if act=="unframe" then
    local a={{9,43},{6,41},{4,37},{2,32},{2,25},{4,21},{5,17},{5,15},{4,14},{3,15},{2,18},{1,21},{0,25},{-2,29},{-3,31}}
    local x,y=table.unpack(a[i])
    bare=i>=10
    return {near={x,y,i>=6 and 13 or 11,i>=6 and 29 or 36},far={-17,40},
      nod=i<=2 and 0 or i<10 and 2 or 1,lean=i>3 and i<10 and -2 or -1,
      eyes=i==9 and "blink" or i<14 and "down" or "front",mouth=i==12 and "short" or "quiet",
      finish=function(p)
        if i>=10 then
          p.layer("Spectacles")
          glasses(p,x-14,y-2)
          p.line("M",x-3,y-1,x+1,y)
        end
        if i>6 then m.grasp(p,x,y) end
      end}
  end
  local turn=act=="reverse"
  local q=turn and {{-15,38},{-17,35},{-19,30},{-20,27},{-22,26},{-23,27},{-23,28},{-20,25},{-19,24},{-16,26},{-15,31},{-15,37}}
    or {{-14,44},{-16,38},{-21,33},{-22,28},{-22,23},{-21,22},{-19,24},{-20,23},{-18,28},{-16,36},{-15,41}}
  local talk=i>=3 and i<=9
  return {far=q[i],near={9,45},eyes=i<3 and "search" or i<6 and "front" or turn and "down" or "lift",
    lean=i>=4 and i<9 and -1 or 0,nod=i==7 and 2 or i<5 and -1 or 0,
    mouth=talk and (i%3==0 and "round" or i%3==1 and "say" or "short") or "still",
    finish=function(p,x,y)
      if i>2 and i<10 then
        if turn and i<=7 then p.layer("Fingers");p.stamp(x-7,y-2,{".kkk","kttsrrrk",".kkktts","...krrq"})
        else m.palm(p,x,y) end
      end
    end}
end
d.emotions=dofile("bookkeeper/emotions.lua")
return dofile("diners/acting.lua")(d)
