local m=dofile("diners/ledger.lua")
-- A scuffed short-visor shell and a heat bag with two compression ties.
local d={width=9,waist=8,height=1,hem=49,thigh=3,arm=3,neck=22,reach=0,arc=1.09,lean=-1,
  forward=0,hands={-14,38,2,39},visitor=true,layers={"Carrier","Grip"}}
function d.head(p,x,y,e,b,f)
  m.jaw(p,x,y,{{-6,6},{-7,7},{-8,8},{-8,8},{-8,9},{-9,9},{-9,9},{-9,9},{-9,9},{-9,9},
    {-9,8},{-9,8},{-8,8},{-8,7},{-7,7},{-7,6},{-6,5},{-5,3}})
  p.layer("Hair")
  p.stamp(x-10,y-4,{".....kkkkkkkkkk","..kkkfffeekebddkkk",
    ".kfeeekebddddccaaabk","kfeeedddddccaaabbccck","keedddccaaaabccddccbk","kddcaaaabccddccccbbbk",
    "kbbbccccddccbbbbbbaak","kkkkkkkaaabBBBBBBBAak","..kBAk.CB..kACBBBAAAk","..kAk...k....kBBBBAAk",
    "..............kABBAk","...............kBAAk","................kAAk","................kABk",
    ".................kBBk","................kBCCk",".................kBak"})
  p.stamp(x-15,y+2,{"....kkkkkkkkkkkkk","..kkfffedddcccbak","kddccbbbbbaaaaak",".kkkkkkkkkkk"})
  m.ear(p,x+5,y+9)
  f(p,x-7,y+8,e,b,6,1)
  m.nose(p,x-10,y+10)
  p.layer("Glasses")
  p.line("E",x+4,y+6,x+4,y+14,1)
  p.line("F",x+4,y+13,x-1,y+18,1)
  p.line("G",x+3,y+6,x+3,y+14)
  p.box("H",x+2,y+12,3,2)
  p.dot("q",x-2,y+13);p.dot("r",x-4,y+12)
end
function d.front(p,x,y,z)
  m.shirt(p,x,y,8,z)
  p.layer("Seams")
  p.box("a",x-7,y+30,14,4)
  p.box("N",x-7,y+30,14,2)
  p.line("a",x-5,y+23,x-4,z-2,1)
  p.line("e",x-6,y+24,x-5,z-3)
  p.line("E",x+6,y+22,x-6,z-6,2)
  p.line("G",x+5,y+22,x-7,z-6)
  p.box("H",x-2,y+35,4,2)
  p.layer("Collar")
  p.stamp(x-9,y+18,{"..kkk.......kkk","kGGHFkkkkkkFHHGk","kEFFFHHHHHHGFFEk",".kEEFFGGGFFFEk","..kkEEEFFFEEk",".....kkkkkk"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy)
  p.line("N",sx-2,sy+4,sx+2,sy+3,1)
  p.line("b",sx-2,sy+6,sx+2,sy+5)
  m.cuff(p,hx,hy,"E","G")
end
local function carrier(p,x,y)
  p.layer("Carrier")
  for _,side in ipairs({-1,1}) do
    p.line("k",x,y,x+side*7,y+8,1)
    p.line("G",x,y,x+side*7,y+8)
  end
  p.box("k",x-12,y+7,24,17)
  p.box("E",x-11,y+8,22,15)
  p.box("F",x-10,y+9,15,13)
  p.box("G",x-11,y+8,16,4)
  p.box("H",x-10,y+8,14,1)
  p.box("k",x-11,y+12,22,1)
  p.box("d",x-10,y+19,20,1)
  for _,dx in ipairs({-8,1}) do
    p.box("E",x+dx,y+8,2,14)
    p.box("H",x+dx,y+11,2,3)
  end
  p.box("N",x-5,y+10,4,1)
  p.line("G",x+6,y+14,x+9,y+18)
  m.grasp(p,x,y)
end
function d.cue(act,i)
  local stop,ask=act=="brake",act=="pans"
  local xy=stop and {{4,45},{2,44},{-2,43},{-4,42},{-5,43},{-4,44},{-2,45},{1,46},{3,45},{2,45},{1,45}}
    or ask and {{1,45},{2,45},{2,46},{3,46},{4,46},{4,45},{3,45},{2,45},{1,45},{0,46},{0,45},{1,46},{2,46},{2,45},{1,45}}
    or {{1,45},{-1,43},{-3,41},{-6,39},{-8,37},{-11,36},{-13,37},{-14,38},{-15,38}}
  local a,b=table.unpack(xy[i])
  local hand=stop and {-13,43+math.min(i,3)} or ask and ({{-13,46},{-14,44},{-15,39},{-16,35},{-18,32},
    {-20,30},{-22,29},{-23,28},{-22,29},{-21,30},{-22,29},{-20,31},{-18,35},{-15,40},{-13,44}})[i] or {-14,45-i}
  return {near={a,b,math.min(a+12,11),b-8},far=hand,
    lean=stop and math.min(1,i-4) or (ask and i<9 and 1 or -1),
    nod=stop and (i<6 and 1 or 0) or ask and (i>11 and 0 or -1) or 1,
    eyes=stop and (i<5 and "down" or i==6 and "blink" or i<10 and "search" or "lift")
      or ask and (i<=4 and "front" or i<10 and "lift" or "open") or "down",
    mouth=ask and ({"quiet","short","say","round","still","short","round","say","short","still","say","round","short","soft","quiet"})[i]
      or (stop and i>8 and "short" or "still"),
    finish=function(p,fx,fy,x,y)
      carrier(p,x,y)
      if ask and i>=5 and i<=12 then
        p.layer("Grip")
        p.stamp(fx-6,fy-2,{"kkkkkk","kutttts","krrrqqr",".kkkk"})
      end
    end}
end
d.emotions=dofile("courier/emotions.lua")
return dofile("diners/acting.lua")(d)
