-- Front street view. The hand on screen left is her right hand.
local art={layers={"Boots","Coat","Scarf","Face","Hair","Knit cap","Eyes","Sleeves","Rice","Hands"},
           order={"idle","wave","talk","receive"}}
function art.draw(p,act,dir,i)
  local idle,talk=act=="idle",act=="talk"
  local wave=act=="wave" and i
  local take=act=="receive" and i
  local up=idle and i==2 or wave==3 or talk and i==2
  local nod=take==4 or take==5 or talk and i==3
  local y=nod and 2 or 1
  p.layer("Boots")
  p.stamp(5,14,{"kTTTkkPPPk","kSTPk.kTPk","kTPPk.kTPk","kLLak.kLak","kkkkk.kkkk"})
  p.layer("Coat")
  p.stamp(5,10,{".kRDDDDk.","kRMMMMMAAk","kRMGMAMADk","kMMAMMMADk","kAMGMAMAAk","kDAAAAADDk",".kkkkkkkk."})
  p.layer("Scarf")
  p.stamp(6,10,{ "kWWwwwvD","..vwwWw.",".wWwv..."})
  -- The diagonal canvas strap ends at the left hip.
  p.stamp(6,11,{"T.......","ST......",".ST.....","..TTkffk","...kSTTk","....kkk."})
  if up then p.stamp(6,12,{"HG","..","RG"}) end
  p.layer("Face")
  p.stamp(5,y+4,{"krssssssrk","ksttttttsk","kttuttttsk","krssttssrk",".krsttsrk."})
  if talk and i<=2 then p.stamp(9,y+8,{i==1 and "ab" or "br"})
  else p.stamp(9,y+8,{nod and "rr" or "sr"}) end
  p.layer("Hair")
  p.stamp(4,y+4,{"kbbbaaaabbak","kba......aak","ka........ak","ka........ak",".ak......ka.",".ka......ak."})
  p.layer("Knit cap")
  p.stamp(4,y,{"...kkkkkk...","..kFFFVVBk..",".kFVVVVBVBk.",".kVFFVFFVVk.","kBHHHFFVGVBk","kbasstttsbak"} )
  p.layer("Eyes")
  local blink=idle and i==3
  local x=idle and i==4 and 8 or 7
  if blink then p.stamp(7,y+6,{"br...rb"})
  else p.dot("e",x,y+6); p.dot("e",x+5,y+6) end

  p.layer("Sleeves")
  if wave then
    local x=({3,2,1,2,1,3})[i]
    local h=({12,9,7,7,8,11})[i]
    p.line("k",5,12,x+1,h+1,1)
    p.line("M",5,12,x+1,h+1)
    p.stamp(3,11,{"kRM","kMA",".kD"})
    p.stamp(x,h,{"kRk","kAk",".k."})
    p.layer("Hands")
    p.stamp(x,h-2,{".k.","ktk","ksr"})
  else
    p.stamp(3,11,{".kR","kRM","kMA",take and "kDA" or "kBD"})
  end
  p.layer("Sleeves")
  p.stamp(14,11,{"Mk.","AMk","DMk",take and "AAk" or "DBk"})
  if take then
    local x=({4,5,6,6,6,5})[i]
    local dy=({1,1,0,0,1,1})[i]
    if i>=2 and i<=5 then
      p.layer("Rice")
      p.stamp(6,12+dy,{".kNiijk.","kijiijjk","kiiVVijk","kijjjjlk",".kllllk.","..kkkk.."})
    end
    p.layer("Hands")
    p.stamp(4,14,{ "AMMk","kDDk"})
    p.stamp(12,14,{"kMMa","kDDk"})
    p.stamp(x-1,14+dy,{"kts","krs",".k."})
    p.stamp(18-x,14+dy,{"stk","srk",".k."})
  else
    p.layer("Hands")
    if not wave then p.stamp(3,14,{"kts","ksr",".k."}) end
    p.stamp(14,14,{"tsk","srk",".k."})
  end
end
return art
