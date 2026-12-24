-- Cropped at the counter. Palms keep contact with the lip at y=18.
local art={layers={"Jacket","Apron","Face","Hair","Headband","Eyes","Forearms","Parcel","Hands"},
           order={"idle","greet","pack"}}
function art.draw(p,act,dir,i)
  local idle=act=="idle"
  local nod=act=="greet" and i or 0
  local sale=act=="pack" and i or 0
  local y=(nod==2 or sale==1 or sale==2) and 2 or 1
  local look=idle and i==2 or sale==1 or nod==1
  p.layer("Jacket")
  p.stamp(2,10,{"..kkPPPPPPPPkk..",".kSSSTTTTTTSSSk.","kSSSSTTTTTTSSSTk","kSTTTPTTTTPPTTTk","kTTTTPPPPPPPPTTk",".kTTPPPPPPPPPTk.","..kkPPPPPPPPkk.."})
  p.layer("Apron")
  p.stamp(5,11,{"kFbbbbbbVk","kVwwwwwwVk","kFVVVVVVBk","kVFHVVVBBk","kVBwwwwBBk","kVBNBBBBBk","kBBBBBBBNk"})
  p.layer("Face")
  p.stamp(3,y+4,{"krrrrrrrrrrrrk","kqsjjssttjjsqk","krsttutttttsrk","krssttutttssrk",".kjstsssstsrk.",".kaasjttjsbak.","..kbaaaaabck..","...kkbbbbkk..."})
  p.stamp(9,y+9,{nod==4 and "qa" or "jr"})
  p.layer("Hair")
  p.stamp(3,y,{"...kkk.kkkk...","..kbbckcbabk..",".kacbcbbbbaak.","kbbbbaaaaabaak","kcbaaaaaaabbdk","kd..........ck",".c..........b."})
  p.layer("Headband")
  p.stamp(3,y+3,{"kwwWWWWWWwwvvk","kvwwwwwvvvvvwk"})
  p.stamp(15,y+2,{"..k","kWk","vwk",".vk"})
  p.layer("Eyes")
  if idle and i==3 then p.stamp(6,y+6,{"qq....qq"})
  else
    local x=look and 6 or 7
    p.dot("e",x,y+6); p.dot("e",x+5,y+6)
  end
  local reach=({0,0,1,1,0,1})[sale] or (idle and i==4 and 1 or 0)
  local lift=nod>=3 and nod<=6
  p.layer("Forearms")
  p.stamp(2,13,{"kSSk","kwwv","ktsr",".ksr","..kr"})
  if lift then
    p.stamp(13,12,{"....kk","..kSSk","..kwwk",".krtuk",".krrk."})
  else
    p.stamp(14,13,{"kTSk","vwwk","rsuk","rsk.","rk.."})
  end
  if sale>0 then
    -- Move one parcel from beside the scales to the ledge, then withdraw.
    p.line("r",4,16,5+reach,17,1)
    p.line("r",15,16,14-reach,17,1)
    p.layer("Parcel")
    if sale>=2 and sale<=5 then
      local x=({0,8,7,6,6})[sale]
      local top=({0,11,12,13,13})[sale]
      p.stamp(x,top,{".kwWWwk.","kWWWHwwk","kwwVFVvk","kGMMBMMk","kMMMBMDk",".kkkkkk."})
    end
  end
  p.layer("Hands")
  p.stamp(3+reach,16,{"ksuuk","kttsr",".kkk."})
  if lift then
    local h=({[3]=12,[4]=8,[5]=10,[6]=13})[nod]
    if h<12 then p.stamp(15,11,{".ksk","krtk","krsk"}) end
    p.stamp(15,h,{".kk.","kttk","kusk","ksrk"})
  else
    p.stamp(12-reach,16,{"ksttk","rstsk",".kkk."})
  end
end
return art
