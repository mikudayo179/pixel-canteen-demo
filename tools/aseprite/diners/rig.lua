-- Side-view diners use the same seat, but different silhouettes, reach and timing.
-- Author in left-facing coordinates. A facing change affects the head only.
local stool=dofile("stool.lua")
local function round(x) return math.floor(x+.5) end
local function opposite(p)
  local q={right=not p.right,layer=p.layer}
  function q.dot(c,x,y) p.dot(c,-x,y) end
  function q.box(c,x,y,w,h) p.box(c,1-x-w,y,w,h) end
  function q.line(c,x,y,u,v,w) p.line(c,-x,y,-u,v,w) end
  function q.stamp(x,y,lines)
    for j,row in ipairs(lines) do
      for i=1,#row do q.dot(row:sub(i,i),x+i-1,y+j-1) end
    end
  end
  return q
end
local lips={still={"qjjq",".su"},quiet={"rqqq",".tt"},say={"qjjjq","ryyz",".sr"},
  bite={"qjjjq","jzzyq","rytr"},short={"qjjq","rzzr"},chew={"rsrr","qzzq"},
  grin={"r...r","qzzjq",".suu"},soft={"....r","rzzjr",".stt"},round={".qjq",".jzq",".rsr"}}
local function features(p,x,y,eyes,mouth,spacing,style)
  p.layer("Expression")
  local low=eyes=="down" or eyes=="taste"
  for side=0,1 do
    local u=x+side*spacing
    local w=side==0 and 3 or 4
    local high=eyes=="lift" or eyes=="pleased"
    local brow=y-(high and 2 or 1)+(low and 1 or 0)
    p.line(style==2 and "B" or "A",u,brow,u+w-1,brow-(side==1 and (style==3 or eyes=="search") and 1 or 0))
    if style==3 then p.line("A",u,y-2,u+w-1,y-2) end
    local v=y+1+(low and 1 or 0)
    p.box("j",u-1,v-1,w+1,1)
    if eyes=="blink" then
      p.box("q",u,v+1,w,1)
    else
      p.box("w",u,v,w,1)
      p.box("v",u,v+1,w,1)
      local iris=eyes=="back" and w-2 or eyes=="front" and 1 or 0
      p.box("k",u+iris,v,2,2)
      p.dot(eyes=="pleased" and "r" or "j",u+iris+1,v+1)
      if eyes=="pleased" then p.dot("t",u+w-1,v+1) end
    end
  end
  p.stamp(x+1,y+6,lips[mouth])
end
local soles={
  flat={"..kggghhgk",".khiiihhgk","khlihhgggk","khgggggggk","kllllhiihk","kkkkkkkkkk"},
  heel={"..kggghhgk",".khiiihhgk","khlihhgggk","khgggggggk",".kllliiihk","....kkkkkk"},
  roll={"...kghhgk","..khiiihk",".khlihhgk",".khhhgggk","khggglhk","klllhk","kkkk"},
  toe={"....kghhk","...khiihk","..khihhgk","..khhgggk",".khgglhk",".khglhk","khglhk","kllk","kkk"}
}
local function leg(p,d,near,hx,hy,kx,ky,x,y,shape)
  p.layer(near and "Near leg" or "Far leg")
  local c,light=near and "h" or "g",near and "i" or "h"
  local r=d.thigh
  local function tube(ink,width)
    p.line(ink,hx,hy,kx,ky,width+1)
    p.line(ink,kx,ky,x,y-5,width)
  end
  tube("k",r+1)
  tube(c,r)
  p.line(light,hx-2,hy,kx-r+1,ky,1)
  p.line(light,kx-r+1,ky,x-r+1,y-7)
  p.line("g",kx+r-1,ky,x+r-1,y-5,1)
  p.line("g",kx-2,ky+2,kx+2,ky+1)
  p.line(light,kx-2,ky,kx+2,ky)
  local heel=soles[shape or "flat"]
  p.stamp(x-4,y-8,{"kghhhgggk","khiiihggk",".khhgggk"})
  for i,row in ipairs(heel) do
    p.stamp(x-6,y-#heel+i,{near and row or row:gsub("[ilh]",{i="h",l="i",h="g"})})
  end
  if d.boot then d.boot(p,x,y,near,shape) end
end
local function torso(p,d,x,y,sit,tilt)
  local shoulder=y+d.neck
  local hem=sit and 49 or d.hem+math.min(3,y-d.height)
  local bottom=math.min(51,hem)
  p.layer("Coat")
  for v=shoulder-4,bottom do
    local n=v-shoulder
    local w=round(d.width+(d.waist-d.width)*math.max(0,n-4)/(bottom-shoulder-4))
    w=math.min(w,5+math.max(0,n+4)*(d.slope or 2))
    local a=x-w+round((tilt or 0)*math.max(0,n)/22)
    if v==bottom then a=a+1;w=w-1 end
    p.box("k",a,v,2*w+1,1)
    if v<bottom then
      p.box("b",a+1,v,2*w-1,1)
      p.box("c",a+1,v,w+2,1)
      p.box("d",a+2,v,math.max(2,w-3),1)
      p.box("e",a+2,v,1,1)
      if v==bottom-1 or v==bottom-3 then p.box("a",a+1,v,w*2-1,1) end
    end
  end
  p.layer("Shirt")
  p.stamp(x-6,shoulder-7,{"..kkqqqqqkk","..krrrsssrqk","..krrtsstrqk","..krrsstrqk",
    ".kAqrrsrqAk","kBAAqqqqAABk","kABAACCAABAk","kBAAAABBAAAk","kABAAAAAABAk"})
  d.front(p,x,y,bottom,sit)
end
local function arm(p,d,near,sx,sy,ex,ey,hx,hy,back,hold)
  local layer=back and "Back swing" or near and "Near arm" or "Far arm"
  p.layer(layer)
  local r=d.arm
  local hand=hy+(hy<ey and 3 or -3)
  local function tube(ink,w)
    p.line(ink,sx,sy,ex,ey,w)
    p.line(ink,ex,ey,hx,hand,w)
  end
  tube("k",r+1)
  tube(back and "a" or "b",r)
  tube(back and "b" or "c",r-1)
  p.line(back and "c" or "d",sx-1,sy-2,ex-2,ey,1)
  p.line(back and "b" or "d",ex-1,ey-1,hx-1,hand)
  p.line(back and "b" or "e",sx-2,sy-2,sx+1,sy-3)
  p.line("b",ex-2,ey,ex+1,ey+1)
  p.line("a",hx-r+1,hand,hx+r-1,hand)
  p.line("e",hx-2,hand-1,hx+1,hand-1)
  if d.sleeve then d.sleeve(p,near,sx,sy,ex,ey,hx,hand,back,layer) end
  p.layer(layer)
  if d.hand and d.hand(p,near,hx,hy,back,layer,false) then return end
  if hold then
    p.stamp(hx-3,hy-2,{"..krrkk",".kttusrk","ktssttrk","ksrtsrqk",".krrqqk","..kkk"})
  else
    p.stamp(hx-3,hy-2,{"..krrk",".kttssk","kutsrrk","krstsrk",".krrqqk","..kkk"})
  end
end
local function head(p,d,x,y,eyes,mouth,turn,i)
  p.layer("Shirt")
  p.line("k",x,y+15,0,y+21,4)
  p.line("q",x,y+15,0,y+21,3)
  d.head(turn and opposite(p) or p,turn and -x or x,y,eyes,mouth,features,i)
end
local stride={
  {-13,0,-9,61,"heel"},{-10,0,-8,61},{-6,0,-6,61},{-3,0,-4,60},
  {1,0,-2,60},{5,0,0,60},{8,0,3,60},{12,0,4,60,"roll"},
  {14,3,5,61,"toe"},{13,5,4,61,"toe"},{10,6,1,61,"toe"},{7,6,-2,60,"toe"},
  {2,5,-6,60,"roll"},{-4,4,-9,59,"roll"},{-9,3,-10,60},{-12,1,-10,60,"heel"}
}
local function upright(p,d,i,moving)
  local phase=(i-1)%8+1
  local bob=moving and ({0,1,1,0,0,-1,-1,0})[phase] or i==3 and 1 or 0
  local y=d.height+bob
  local rock=moving and ({1,1,1,0,0,0,-1,-1,-1,-1,-1,0,0,0,1,1})[i] or 0
  local x=rock-1
  for _,near in ipairs({false,true}) do
    local j=near and i or (i+7)%16+1
    local s=near and 1 or -1
    local t=moving and stride[j] or {s*6,0,s*5,61}
    leg(p,d,near,s*3,45+bob,t[3],t[4],t[1],79-t[2],t[5])
    local ax=s*(d.width-(moving and 4 or 1))+x
    local arc=moving and round(({7,7,6,4,1,-2,-5,-8,-9,-10,-9,-7,-4,-1,2,4})[j]*d.arc) or 3*s
    local wrist=47+bob+d.reach-math.floor(math.abs(arc)/4)
    arm(p,d,near,ax,y+25,ax+round(arc*.45)+s*2,36+bob,ax+arc,wrist,moving and not near)
  end
  torso(p,d,x,y,false,-rock)
  head(p,d,x+d.lean,y,not moving and i==2 and "blink" or "open","still",false,i)
end

-- The far leg and near leg have independent contact paths from stool.lua.
local function lower(p,d,t)
  local a,b=t.near,t.far
  leg(p,d,false,-4,math.max(46,t.hip-1),b.knee,b.bend,b.ankle,b.sole)
  leg(p,d,true,3,t.hip,a.knee,a.bend,a.ankle,a.sole,a.shoe)
end
local function blend(a,b,q)
  return round(a+(b-a)*q)
end
-- Keep the front forearm on the diner's side of the bowl. The far arm
-- reaches behind it, the nearer thumb wraps round the base. While sitting
-- the hips stay on the stool and the shoulders turn towards the counter.
local function meal(p,d,act,i,spec)
  local q=opposite(p)
  local hot=act=="warm"
  local tipx,tipy
  local bx,by=-27,14
  local ex,ey,hx,hy,fx,fy
  local lean,nod,gaze,mouth
  if hot then
    bx,by=table.unpack(spec.bowl[i])
    lean=({0,0,1,2,2,2,3,3,4,4,5,5,4,3,2,1,0,0})[i]
    nod=({0,0,1,1,2,1,1,0,0,0,0,1,1,2,1,0,1,0})[i]
    gaze=i==6 and "front" or i==12 and "taste" or i>=16 and "pleased" or "down"
    mouth=i>=10 and i<=12 and "round" or i==15 and "soft" or "still"
    local t=math.min(1,(i-1)/4,(18-i)/3)
    fx,fy=blend(-10,bx,t),blend(40,by+11,t)
    hx,hy=blend(1,bx+12,t),blend(39,by+12,t)
    ex,ey=blend(11,3,t)-lean,blend(37,38,t)-lean//2
  else
    -- Pick up from the real dish, bring the tips (not the fingers) to
    -- the lip, lower, chew. One hand rests beside the plate.
    local path={{-3,37,-13,31},{-7,32,-18,25},{-10,28,-20,20},{-11,27,-20,19},
      {-10,27,-17,19},{-8,26,-13,19},{-6,25,-9,20},{-7,25,-10,20},
      {-8,26,-14,20},{-9,29,-18,22},{-8,33,-17,26},{-6,36,-15,30},{-4,37,-13,31}}
    hx,hy,tipx,tipy=table.unpack(path[i])
    local t=math.min(1,(i-1)/4,(13-i)/4)
    lean=({0,1,1,2,3,3,3,2,2,1,1,0,0})[i]
    nod=({0,1,2,3,2,1,2,2,2,1,0,0,1})[i]
    gaze=i<6 and "down" or i<10 and "taste" or i==12 and "front" or "open"
    mouth=i==7 and "bite" or i==6 and "short" or (i==9 or i==11) and "chew" or "still"
    fx,fy=blend(-12,-23,t),blend(40,27,t)
    ex,ey=blend(10,6,t)-lean,38+math.min(0,d.height//2)
  end
  local x=-lean+(d.forward or 0)
  local y=d.height+3
  local cx=x+d.lean
  local cy=y+nod
  if hot then cx=cx-1 end
  if not hot and i>=6 and i<=8 then
    tipx=cx-4
    tipy=cy+15
    hx,hy=tipx+6,tipy+5
  end
  -- Keep the sleeve behind the fingers. The tips and thumb have their
  -- own layer so the real icon remains legible between both contacts.
  local function sleeve(near,sx,sy,elx,ely,px,py)
    local layer=near and "Near arm" or "Back swing"
    q.layer(layer)
    local r=math.max(3,d.arm-1)
    local function paint(c,w)
      q.line(c,sx,sy,elx,ely,w+1)
      q.line(c,elx,ely,px,py,w)
    end
    paint("k",r+1)
    paint(near and "b" or "a",r)
    paint(near and "c" or "b",r-1)
    q.line("d",sx-1,sy-2,elx-1,ely-2,1)
    q.line("d",elx-1,ely-3,px,py-1)
    q.line("e",sx-2,sy-2,sx+1,sy-3)
    q.line("a",px-2,py+1,px+2,py-2)
    if d.sleeve then d.sleeve(q,near,sx,sy,elx,ely,px,py,not near,layer) end
  end
  sleeve(false,x-d.width+2,y+25,math.min(-14,fx+6),36,fx+1,fy+4)
  torso(q,d,x,y,true)
  sleeve(true,x+d.width-2,y+24,ex,ey,hx+3,hy+3)
  head(q,d,cx,cy,gaze,mouth,false,0)
  p.layer("Fingers")
  if not (d.hand and d.hand(q,false,fx,fy,false,"Fingers",true)) then
    q.stamp(fx-3,fy-2,{"..krrk","kstsrrk","ksttssrk","krssrrqk",".krrqqk","..kkk"})
  end
  if hot then
    q.stamp(hx-4,hy-2,{"....krk","..krturk","ktttsstrk","krssrsrqk",".krrrqqk","...kkk"})
  else
    q.stamp(hx-3,hy-2,{".krrkk","kstttrqk","krsttsrk",".krrrqqk","..kkk"})
    p.layer("Utensils")
    q.line("Q",hx+4,hy+4,tipx,tipy+1)
    q.line("V",hx+4,hy+2,tipx,tipy)
  end
end
local function seated(p,d,act,i,spec)
  lower(p,d,stool("sit",22))
  if act=="warm" or act=="eat" then return meal(p,d,act,i,spec) end
  local h=d.hands
  local fx,fy,hx,hy=table.unpack(h)
  local x,y=0,d.height+3
  local gaze,mouth="open","still"
  local tilt,nod,turn=0,0,false
  local hold
  if act=="wait" then
    gaze=({"open","lift","blink","open","down","front"})[i]
    nod=({0,-1,0,1,1,0})[i]
    y=y+(i==2 and -1 or i==4 and 1 or 0)
    hy=hy+(i==5 and 1 or 0)
    if d.relax then y=y+({0,1,1,2,1,0})[i] end
  elseif act=="speak" then
    gaze=({"lift","open","front","down","open","front"})[i]
    mouth=({"short","say","still","round","short","quiet"})[i]
    nod=({0,-1,0,1,0,0})[i]*(d.relax and 2 or 1)
    tilt=({0,0,-1,-1,-1,0})[i]
    hx=hx-({0,1,3,2,1,0})[i]; hy=hy-({0,1,2,2,0,0})[i]
  elseif act=="watch" or act=="listen" then
    turn=act=="watch"
    nod=({0,1,1,0})[i]
    tilt=i==4 and 1 or 0
    gaze=({"open","front","blink","search"})[i]
  elseif act=="happy" or act=="calm" then
    local happy=act=="happy"
    nod=({1,0,-1,0,2,1,0})[i]
    gaze=({"down","front","lift","blink","down","front","pleased"})[i]
    if not happy and i==7 then gaze="open" end
    mouth=happy and ({"chew","quiet","soft","grin","grin","soft","soft"})[i] or
                    ({"chew","still","short","quiet","still","chew","quiet"})[i]
    if i==6 then tilt=-1 end
    if i==5 then hy=hy+1 end
  elseif act=="glance" then
    tilt=({0,1,2,3,2,1,0})[i]
    gaze=({"front","back","search","lift","open","back","front"})[i]
    turn=i>=3 and i<=5
    nod=({1,0,0,-1,0,1,0})[i]
  elseif act=="brim" then
    local path={{5,39},{12,32},{12,23},{7,17},{1,13},{-5,12},{-7,10},{-5,11},{6,18},{12,28},{6,39}}
    hx,hy=table.unpack(path[i])
    nod=({1,0,0,1,1,1,0,-1,-1,0,0})[i]
    gaze=i<7 and "down" or i<10 and "lift" or "open"
    hold=true
  end
  local lean=d.forward or 0
  x=x+lean+round(tilt*.45)
  y=y+math.min(2,nod//2)
  torso(p,d,x,y,true)
  local w=d.width-1
  local ey=y+34
  arm(p,d,false,x-w,y+25,-w-3,math.min(ey,fy+9),fx,fy,false,false)
  local ex=w+3
  if act=="brim" then ex=math.max(10,17-math.abs(5-i)) end
  arm(p,d,true,x+w,y+25,ex,math.min(ey,hy+10),hx,hy,false,hold)
  local cx=turn and (lean+tilt-d.lean) or x+tilt+d.lean
  head(p,d,cx,y+nod-math.min(2,nod//2),gaze,mouth,turn,act=="brim" and i or 0)
  if act=="brim" and i>=4 and i<=9 then
    p.layer("Fingers")
    p.stamp(hx-3,hy-3,{"...krrk","..kstutk",".ksttsrk","ktsstrqk","ktsrrqk",".kqqqk"})
  end
end
local function transition(p,d,action,i)
  if (action=="sit" and i==22) or (action=="rise" and i==1) then
    return seated(p,d,"wait",1)
  end
  local t=stool(action,i)
  local a,b=t.near,t.far
  local q=math.max(0,math.min(1,(t.lean-15)/7))
  if action=="rise" then q=math.max(0,1-(i-1)/5) end
  local x=t.x+round((d.forward or 0)*q)
  local y=d.height+t.y
  lower(p,d,t)
  torso(p,d,x,y,t.seated)
  local w=math.min(d.width-1,t.shoulder)
  arm(p,d,false,x-w,y+25,b.elbow,36+t.y,blend(b.hand,d.hands[1],q),blend(b.height,d.hands[2],q),t.behind)
  arm(p,d,true,x+w,y+25,a.elbow,math.min(39,36+t.y),blend(a.hand,d.hands[3],q),blend(a.height,d.hands[4],q))
  local turn=action=="rise" and i>=14
  local cx=t.head+d.lean+round((d.forward or 0)*q)
  if action=="rise" and i>=12 then cx=cx+(i-12) end
  local eyes=t.lean<4 and "open" or t.lean<14 and "down" or "front"
  if action=="sit" and i==13 then eyes="blink" end
  head(p,d,cx,y,eyes,"still",turn,0)
end

return function(d)
  local art={layers={"Back swing","Far leg","Near leg","Coat","Shirt","Seams","Far arm","Near arm","Patch",
    "Collar","Fastener","Face","Hair","Expression","Glasses","Cap","Fingers","Utensils"},
    order={"idle","walk","sit","wait","speak","listen","watch","eat","happy","calm","rise"}}
  if d.special then table.insert(art.order,d.special) end
  local perform
  if d.cue then
    perform=dofile("diners/gesture.lua")(leg,lower,torso,arm,head,stool)
    for _,name in ipairs(d.layers or {}) do table.insert(art.layers,name) end
  end
  function art.draw(p,act,dir,i,spec)
    if spec.pose then perform(p,d,act,i,spec.pose)
    elseif act=="idle" or act=="walk" then upright(p,d,i,act=="walk")
    elseif act=="sit" or act=="rise" then transition(p,d,act,i)
    else seated(p,d,act,i,spec) end
  end
  return art
end
