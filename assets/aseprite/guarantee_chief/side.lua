local m=dofile("diners/supper.lua")
-- Pale side part, thin half rims, slate herringbone suit and a narrow tie.
local d={width=10,waist=9,height=-1,hem=49,thigh=3,arm=3,neck=22,reach=1,lean=0,
  arc=.88,hands={-13,37,1,39},forward=0,visitor=true,layers={"Stylus","Grip"}}
function d.head(p,x,y,eyes,mouth,face)
  p.layer("Face")
  p.stamp(x-9,y+1,{".....kkkkkkkk","...kttttttttssk","..kutttttttttssrk",".kuttuuuttttsssrk",
   ".kutttttttttssssrk",".ktttssssttttsssrk","ktttttttttttssssrk","kttsttttttstsssrqk",
   "kttttsssstttssssqk","kttttttttttttssrqk","ktttttuttttsrssrqk","ktttttttttsstssrqk",
   "ktssttttsttssrsrqk","kttstttttttsrsrrk","ksttttttttssrsrrk",".ksttttttssrrrqk",".kssstttsssrrqk","..krrssssrrqk","...kkkkkkkkk"})
  p.layer("Hair")
  p.stamp(x-10,y-1,{".......kkkkkkkk","....kkkBCCDCCBBkk","...kBCCDDCCBBCDCCkk","..kBCDCBBCBAAADCCCBk",
    ".kABCBBBAAk...kBCDCBk",".kBBAAkk......kABCCBk","..kk...........kBCDBk","...............kBCCBk",
    "...............kADCBk","................kDCAk","................kDBAk","................kABAk","..................kAk","..................kk"})
  m.ear(p,x+6,y+9)
  face(p,x-7,y+8,eyes,mouth,6,2)
  p.stamp(x-10,y+11,{".kt","kutt","krssq",".qrq"})
  p.dot("r",x+2,y+14)
  p.line("s",x-6,y+4,x-2,y+4)
  p.layer("Glasses")
  local v=y+(eyes=="down" and 9 or 8)
  p.stamp(x-9,v,{"M....M.....MNNN","M....M.....M",".MM.M.NN..M","..NN...MMN"})
end
function d.front(p,x,y,b)
  m.shirt(p,x,y,9,b)
  p.layer("Seams")
  p.line("b",x-3,y+30,x-3,b-2)
  p.line("a",x+2,y+40,x+6,y+40)
  p.line("f",x+1,y+29,x+5,y+29)
  p.box("E",x+2,y+28,3,1)
  for u=36,44,5 do p.stamp(x-2,y+u,{"kM","ka"}) end
  p.layer("Collar")
  p.stamp(x-10,y+19,{"..kfekrrrrqkkefdk",".kfeGHkrrrkHHGFek",".kefGHHkqkHHGGedk","..keFGGEEEGGGedk",
   "...kceGFEFGGecbk","..keddGFFFGGdck","...kcdeGFEGdcbk","....kcdGFEGdck","....kcdGFEGck",".....kcdFEGk",
   ".....kcdFEfk","......kcEdk","......kcek",".......kk"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy)
  m.cuff(p,hx,hy,"F","H")
  p.dot("N",hx+2,hy-2)
end
d.emotions={
  review={{"open","still"},{"down","short",1},{"lift","round",-1,-1,1},{"front","say",0,-1,2},{"open","quiet"}},
  accident={{"down","quiet",1},{"front","round",1,-1},{"search","say",0,-2},{"lift","short",-1,-1,2},{"front","still"}},
  windy={{"front","quiet"},{"down","say",1},{"open","short",2,-1,2},{"back","say",0,1,1},{"open","still"}},
  tomorrow={{"search","quiet"},{"front","short",0,1},{"lift","say",-1,1},{"down","round",1,0,1},{"open","still",1}},
  read={{"front","still"},{"open","quiet",1},{"blink","still",1},{"down","quiet",2,-1},{"open","still",0,-1}},
  consider={{"search","quiet"},{"open","still",1},{"blink","quiet",2},{"front","still",1,-1},{"open","quiet"}},
  holdback={{"down","still"},{"search","quiet",1},{"blink","still"},{"lift","quiet",-1,-1},{"front","still",-1}},
  finish={{"lift","quiet"},{"open","still",1},{"blink","quiet",1},{"search","still",0,-2},{"front","quiet",0,-1}}
}
function d.cue(act,i)
  if act=="range" then
    local t={{-12,46},{-14,41},{-16,36},{-19,31},{-22,27},{-25,24},{-27,23},{-28,24},{-26,28},{-21,35},{-17,42},{-13,47}}
    return {near={12,48},far=t[i],lean=i>=4 and i<=9 and -2 or 0,nod=i<=5 and 1 or 0,
      eyes=i<8 and "down" or i<10 and "front" or "lift",mouth=i==4 and "say" or i==7 and "short" or "still",
      finish=function(p,x,y)
        if i>=4 and i<=9 then p.layer("Fingers");p.stamp(x-6,y-3,{".krrrkk","kttttsrr",".kkrsstt","...krrrq"}) end
      end}
  elseif act=="endorse" then
    local t={{-13,45},{-17,42},{-21,39},{-24,38},{-25,39},{-24,40},{-22,38},{-20,40},{-18,39},{-16,40},{-14,39},{-13,40},{-12,35},{-11,36},{-12,38}}
    return {far=t[i],near={10,46},lean=i>3 and i<13 and -3 or -1,nod=i<13 and 2 or 0,
      eyes=i<=13 and "down" or "front",mouth=i>6 and i<10 and "quiet" or "still",finish=function(p,x,y)
        p.layer("Stylus")
        p.line("k",x-6,y+7,x+5,y-6,1)
        p.line("N",x-5,y+6,x+4,y-5)
        p.dot("G",x-6,y+7)
        m.grasp(p,x,y)
      end}
  elseif act=="adjust" then
    local a={{12,48},{11,41},{9,32},{8,25},{6,19},{5,14},{5,13},{6,14},{8,19},{9,27},{11,37},{12,47}}
    return {near=a[i],far={-12,47},eyes=i==7 and "blink" or i<7 and "down" or "front",
      nod=i<=5 and 1 or 0,lean=i>=6 and i<9 and -1 or 0,mouth=i==4 and "short" or i==9 and "still" or "quiet"}
  end
end
return dofile("diners/acting.lua")(d)
