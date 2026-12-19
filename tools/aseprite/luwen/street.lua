-- Native 16x20 sprites. Coordinates include the one-pixel transparent margin.
local art={layers={"Legs","Shirt","Apron","Arms","Face","Hair","Hardware"},order={"idle","walk"}}
function art.draw(p,action,dir,n)
  local walk=action=="walk"
  local back=dir=="up"
  local side=dir=="left" or dir=="right"
  local rise=walk and (n==2 or n==4) and -1 or 0
  local top=1
  local phase=walk and ({1,0,-1,0})[n] or 0
  local pass=walk and ({0,1,0,-1})[n] or 0
  p.layer("Legs")
  for _,leg in ipairs({-1,1}) do
    local step=leg*phase
    local x=side and (6-step*2) or (leg==-1 and 4 or 8)
    local lift=(walk and ((side and leg*pass>0) or (not side and step<0))) and -2 or 0
    p.box("k",x,14+rise,4,5-rise+lift)
    p.box(leg==1 and "S" or "T",x+1,14+rise,2,3-rise+lift)
    p.stamp(x-(side and 1 or 0),17+lift,{side and "kMLAk" or "kLAk",side and "kkkkk" or "kkkk"})
    if not side and pass*leg==1 then p.box("J",x+1,16,2,1) end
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
    local a=phase*2
    p.stamp(6+a,10+rise,{"kVVN","kVBN","kHFN","ktsq","ksrk",".kk."})
    if not p.right then p.stamp(6+a,14+rise,{"kEkk"}) end
  else
    for _,leg in ipairs({-1,1}) do
      local x=leg<0 and 2 or 11
      local y=10+rise
      p.stamp(x,y,leg<0 and {".kV","kFV","kVB","kHF"} or {"Bk.","BVk","BBk","VFk"})
      local dy=(leg*phase==1 and -1 or 0)
      p.stamp(x,y+4+dy,{"ksk","krk",".k."})
      if leg==(back and -1 or 1) then p.stamp(x,y+4+dy,{"kEk"}) end
      if pass*leg<0 then p.dot("u",x+1,y+5+dy) end
    end
  end
  p.layer("Face")
  if side then
    p.stamp(3,4+rise,{"kssstttqk","ktttsssrk","kttsstsrk","kutksssqk",".rttsqqk.",".krrrNk.."})
  elseif not back then
    p.stamp(3,4+rise,{"ksssssssrk","kttssttsrk","ksttsttsrk","ktktttktqk",".kstttsrk.","..krrrqk.."})
  end
  p.layer("Hair")
  if back then
    p.stamp(2,top,{"....kkk.kk..","..kkaabkk...","..kbcbbabkk.",".kbcbbbbaak.",".kbbbaaabakk",".kaaaaabaaak","..kaaaaaakk.","..kkkaaakk..","....kkrk...."})
  elseif side then
    p.stamp(2,top,{"..kk.kkk....","..kakbakkk..",".kbbcbbaakk.","kbbcbbababak",".kbakaaaabak",".k.k..atsak.",".......rakk.","........kk.."})
  else
    p.stamp(2,top,{"...k.kkkk...","..kkbaabak..",".kbbccbbbak.","kabbabbaabkk",".kaaakskaak.",".ka..k...ak.","..k......k.."})
    if rise<0 then p.stamp(5,6,{"ktttk"}) end
  end
  p.layer("Hardware")
  if back then p.stamp(4,8+rise,{"r.",".C"})
  elseif not p.right then p.dot("C",side and 9 or 10,9+rise) end
end
return art
