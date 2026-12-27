local m=dofile("diners/ledger.lua")
local d={visitor=true,thigh=3,arm=3,neck=23,hem=48,reach=0,lean=0,forward=0,hands={-14,38,2,39},width=9,waist=8,height=1,arc=1.05}
function d.head(p,x,y,e,b,f)
  m.jaw(p,x,y,{{-6,5},{-7,7},{-8,7},{-8,8},{-8,9},{-9,9},{-9,9},{-9,9},{-9,9},
    {-9,8},{-9,8},{-9,8},{-8,7},{-8,7},{-7,6},{-7,5},{-6,4},{-5,2}})
  p.layer("Hair")
  p.stamp(x+4,y-4,{"...kkkkkk","..kBBCCCBk",".kBCDBABBBk","kBCBAABBCCAk","kCBAAABAABAk","kBBACCBABBAk","kBABBABBAAk",".kAAABBBAk","..kBBBBBk","...kkkkk"})
  p.stamp(x-10,y-3,{"......kkkkkkkk","....kkDCCBBCCBkk","..kkCCBBBAAABBBCCkk",".kCBBAAABBBCCBBBCCAk",
    "kCBBABBBCCCBBABBBBAk","kBBBCCBBBAAABBBBAAAk","kABBAAAk...kABBBCCAk","kAAk........kABBBAAk",".kk..........kABBBAk","..............kABBAk","...............kBAAk","...............kAAAk","................kAAk",".................kAk"})
  p.stamp(x+5,y+1,{"....HHHHHHHG","..GGGGG","..H"})
  m.ear(p,x+5,y+9)
  f(p,x-7,y+8,e,b,6,2)
  m.nose(p,x-10,y+10)
  p.layer("Glasses");p.stamp(x+6,y+12,{"kHk","kGk",".k."})
  p.dot("q",x+2,y+12)
end
function d.front(p,x,y,z)
  m.shirt(p,x,y,d.waist,z)
  p.line("M",x-6,y+22,x-3,y+31,2)
  p.line("N",x,y+23,x-4,y+32,2)
  p.line("b",x+1,y+23,x-6,y+36,1)
  p.line("f",x+2,y+22,x-5,y+36)
  p.box("a",x-7,z-6,13,3);p.box("G",x-4,z-6,3,2)
  p.box("F",x+2,y+28,5,3);p.box("H",x+3,y+28,3,1)
  p.layer("Collar")
  p.stamp(x-8,y+18,{"..kkk......kk","kNNMMkkkkkNNMk","kGGHNNNNNGGMMk",".kFHHGFFGGkk","..kEEHHGk",".....kFGk"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy) m.cuff(p,hx,hy,"b","N") end
function d.cue(act,i)
  local point=act=="doubletap"
  local path=point and {{-14,39},{-18,35},{-21,31},{-22,30},{-19,29},{-20,27},{-21,26},{-22,25},{-21,27},{-19,30},{-17,32},{-15,33}}
    or {{-15,33},{-14,34},{-13,35},{-12,37},{-11,39},{-11,41},{-11,43},{-11,45},{-12,46}}
  local x,y=table.unpack(path[i])
  return {far={x,y,-14,35},near={7,37+i//4},lean=point and i>=3 and i<=10 and -2 or 0,
    eyes=i==2 and "blink" or i>7 and "front" or "down",mouth=point and i>2 and i<8 and "short" or "quiet",
    finish=function(p)
      if point and i>1 and i<10 then
        p.layer("Fingers")
        p.stamp(x-6,y-2,{"kkkkkk","kuttssr","krrrqqr",".kkkk"})
      end
    end}
end
d.emotions=dofile("port_guide/emotions.lua")
return dofile("diners/acting.lua")(d)
