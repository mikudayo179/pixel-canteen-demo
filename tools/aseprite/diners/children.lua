-- Three short strides to a shoe length. Floor is shared with the adult actors.
local features=dofile("diners/features.lua")
local function leg(p,near,x,y,knee,bob,sit)
  p.layer(near and "Near leg" or "Far leg")
  local hip=near and 3 or -3
  local bend=sit and 63 or 67-math.floor((79-y)/2)
  local function stroke(c,r)
    p.line(c,hip,56+bob,knee,bend,r)
    p.line(c,knee,bend,x,y-4,r)
  end
  stroke("k",4)
  stroke(near and "h" or "g",3)
  p.line(near and "i" or "h",hip-1,58+bob,knee-2,bend,1)
  p.line("h",knee,bend,x,y-4,1)
  p.box("N",x-2,y-6,5,2)
  p.stamp(x-6,y-4,{"...kklllk","..killlhhk",".killlhggk","kMMMMNNNNk","kkkkkkkkkk"})
end
local function arm(p,d,near,bob,x,y,u,v,back)
  local sx=near and d.w-1 or -d.w+1
  local sy=d.h+21+bob
  local ex=u or sx+(near and 2 or -2)
  local ey=v or sy+7
  p.layer(back and "Back swing" or near and "Near arm" or "Far arm")
  for r=3,1,-1 do
    local c=r==3 and "k" or r==2 and (near and "b" or "a") or (near and "d" or "c")
    local offset=r==1 and 1 or 0
    p.line(c,sx-offset,sy,ex-offset,ey,r)
    p.line(c,ex-offset,ey,x-offset,y-2,r)
  end
  p.box("E",x-2,y-4,5,3)
  p.box("G",x-2,y-3,5,1)
  p.stamp(x-2,y-1,{".krrk","ksttsk","krsrqk",".kqqk"})
end
local fork={-9,-6,-3,0,3,6,9,6,3,0,-3,-6}
local lift={0,0,0,0,0,0,0,2,4,5,4,2}
local swing={5,6,5,3,0,-3,-5,-6,-5,-3,0,3}
local function beats(d,act,i)
  if d.emotions[act] then
    local t=d.emotions[act][i]
    return {eyes=t[1],mouth=t[2],nod=t[3],lean=t[4]}
  elseif act=="idle" then
    return {eyes=({"open","blink","front","search"})[i],bob=i==3 and 1 or 0}
  elseif act=="walk" then
    return {bob=({1,1,0,-1,-1,0})[(i-1)%6+1],lean=-1}
  elseif act=="speak" then
    return {eyes=i==4 and "lift" or "open",mouth=({"quiet","short","round","say","soft","still"})[i],
      nod=({0,1,0,-1,1,0})[i]}
  elseif act=="hook" then
    return {far={-18,54,-14,52},eyes=({"front","blink","down","pleased"})[i],nod=i==3 and 1 or 0,
      finish=function(p) p.layer("Near arm");p.stamp(-22,54,{".krr","ktss",".krq"}) end}
  elseif act=="wave" or act=="signal" then
    local x=({-10,-13,-16,-18,-19,-18,-16,-19,-17,-15,-12,-10})[i]
    local y=({55,51,46,41,36,32,30,31,33,39,45,51})[i]+d.h-21
    return {far={x,y,-14,math.max(40,math.min(y+5,49))},eyes=i>7 and "search" or "lift",
      mouth=act=="wave" and (i>=4 and i<=9) and "say" or "quiet",bob=i>=5 and i<=9 and -1 or 0,
      finish=function(p)
        if i>=4 and i<=10 then
          p.layer("Far arm");p.stamp(x-3,y-5,{".k.kk","ksktk","ktstsk","ktttsrk",".kssrk",".krrk"})
        end
      end}
  elseif act=="bench" then
    return {sit=true,eyes=({"down","blink","front","pleased"})[i],nod=i==4 and -1 or 0}
  end
  return d.cue(act,i)
end
return function(d)
  local art={layers={"Bench","Back swing","Far leg","Near leg","Coat","Trim","Far arm","Near arm","Face","Hair","Expression","Prop"},
    order={"idle","walk","speak"}}
  for _,key in ipairs(d.order) do table.insert(art.order,key) end
  function art.draw(p,act,dir,i)
    local beat=assert(beats(d,act,i))
    local sit,moving=beat.sit,act=="walk"
    local bob=sit and 5 or beat.bob or 0
    if sit then
      p.layer("Bench")
      p.box("k",-9,64,21,4);p.box("l",-8,65,19,2)
      p.box("k",4,68,6,12);p.box("i",5,68,3,11)
    end
    for _,s in ipairs({-1,1}) do
      local near=s==1
      local j=near and i or (i+5)%12+1
      local x=moving and fork[j] or sit and (-10+4*s) or s*4
      local y=moving and 79-lift[j] or 79
      local knee=moving and math.floor(x*.55)-2-math.floor(lift[j]/2) or sit and x-2 or x
      leg(p,near,x,y,knee,bob,sit)
    end
    local t=d.h+bob
    p.layer("Coat")
    for y=t+18,58+bob do
      local w=math.min(d.w,4+2*(y-t-18))
      p.box("k",-w-1,y,w*2+3,1)
      p.box("b",-w,y,w*2+1,1)
      p.box("c",-w+1,y,w+3,1)
      p.box("d",-w+1,y,2,1)
    end
    p.box("k",-d.w,59+bob,d.w*2+1,1)
    p.layer("Trim")
    d.trim(p,t,bob)
    for _,s in ipairs({-1,1}) do
      local near=s==1
      local j=near and i or (i+5)%12+1
      local a=near and beat.near or not near and beat.far
      if moving then
        local x=(d.w-3)*s
        a={x+swing[j],t+34-math.floor(math.abs(swing[j])/4),x+math.floor(swing[j]*.4),t+28}
      elseif not a and sit then a=near and {-3,58,7,56} or {-14,57,-10,55} end
      a=a or {s*(d.w+1),t+35}
      arm(p,d,near,bob,a[1],a[2],a[3],a[4],moving and not near)
    end
    local x=-1+(beat.lean or 0)
    local y=t+(beat.nod or 0)
    d.head(p,x,y,beat.eyes or "open",beat.mouth or "still",features)
    if beat.finish then beat.finish(p) end
  end
  return art
end
