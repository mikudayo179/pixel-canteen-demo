-- Native 16x20 sprites. Coordinates include the one-pixel transparent margin.
local art={layers={"Legs","Shirt","Apron","Arms","Face","Hair","Hardware"},order={"idle","walk"}}
function art.draw(p,action,dir,n)
  local walk=action=="walk"
  local back=dir=="up"
  local side=dir=="left" or dir=="right"
  local phase=walk and ({1,0,-1,0})[n] or 0
  local pass=walk and ({0,1,0,-1})[n] or 0
  -- Settle the whole head on contact. Only the hem rises over a passing leg.
  local top=phase~=0 and 2 or 1
  local rise=pass~=0 and -1 or 0
  p.layer("Legs")
  for _,leg in ipairs({-1,1}) do
    local step=leg*phase
    local swinging=leg*pass<0
    local x=side and (6-step*3+(swinging and 2 or 0)) or (leg==-1 and 4 or 8)
    local lift=swinging and -2 or ((not side and step==(back and 1 or -1)) and -1 or 0)
    if side and walk then
      p.line("k",7,14,x+1,16+lift,1)
    end
    p.box("k",x,14+rise,4,5-rise+lift)
    p.box(leg==1 and "S" or "T",x+1,14+rise,2,3-rise+lift)
    local shoe=side and (walk and leg==-1 and "kLADk" or "kMLAk") or "kLAk"
    p.stamp(x-(side and 1 or 0),17+lift,{shoe,side and "kkkkk" or "kkkk"})
  end
  p.layer("Shirt")
  p.stamp(4,8+rise,{"..kkkk..",".NBBBBNk","kVVBBVNk","kVBBBBNk","kBBBBBNk","kNBBBBNk","kNNNNNNk",".kkkkkk."})
  p.layer("Apron")
  if back then
    p.stamp(5,10+rise,{"R....L",".L..M.","..LM..","..MA..","MMRGLL",".MA.L."})
  elseif side then
    p.stamp(4,10+rise,{"kR...","kLL..","kMLA.","kMLA.","kWLA.","kLA.."})
  else
    p.stamp(5,10+rise,{"R....M","MLLLLA","MRMLLA","MWMRAA","LvMLAA","AALLAA"})
  end
  p.layer("Arms")
  if side then
    if phase==1 then
      p.stamp(1,12,{"..k",".kF","ksq",".kk"})
    end
    p.stamp(6,10,{"kVVN","kVBN"})
    p.stamp(6+phase,12,{"kHFN"})
    p.stamp(6+phase*2,13,{"ktsq","ksrk",".kk."})
    if not p.right then p.stamp(6+phase*2,14,{"kEkk"}) end
  else
    for _,leg in ipairs({-1,1}) do
      local x=leg<0 and 2 or 11
      local y=10
      p.stamp(x,y,leg<0 and {".kV","kFV","kVB","kHF"} or {"Bk.","BVk","BBk","VFk"})
      local dy=leg*phase==1 and -1 or 0
      p.stamp(x,y+4+dy,{"ksk","krk",".k."})
      if leg==(back and -1 or 1) then p.stamp(x,y+4+dy,{"kEk"}) end
    end
  end
  p.layer("Face")
  if side then
    p.stamp(3,top+3,{"kssstttqk","ktttsssrk","kttsstsrk","kutksssqk",".rttsqqk.",".krrrNk.."})
  elseif not back then
    p.stamp(3,top+3,{"ksssssssrk","kttssttsrk","ksttsttsrk","ktktttktqk",".kstttsrk.","..krrrqk.."})
  end
  p.layer("Hair")
  if back then
    p.stamp(2,top,{"....kkk.kk..","..kkaabkk...","..kbcbbabkk.",".kbcbbbbaak.",".kbbbaaabakk",".kaaaaabaaak","..kaaaaaakk.","..kkkaaakk..","....kkrk...."})
  elseif side then
    p.stamp(2,top,{"..kk.kkk....","..kakbakkk..",".kbbcbbaakk.","kbbcbbababak",".kbakaaaabak",".k.k..atsak.",".......rakk.","........kk.."})
  else
    p.stamp(2,top,{"...k.kkkk...","..kkbaabak..",".kbbccbbbak.","kabbabbaabkk",".kaaakskaak.",".ka..k...ak.","..k......k.."})
  end
  p.layer("Hardware")
  if back then p.stamp(4,top+7,{"r.",".C"})
  elseif not p.right then p.dot("C",side and 9 or 10,top+8) end
end
return art
