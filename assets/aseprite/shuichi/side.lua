local art={
  layers={"Back swing","Far leg","Near leg","Jacket","Shirt","Stored","Apron",
    "Face","Hair","Expression","Near arm","Far hand","Towel","Book","Dishes","Work sleeve","Cloth","Fingers"},
  order={"idle","walk","speak","read","book_speak","settle","rise","page","close","pail","open","still","place","wipe","tuck","dishes","bring","return","serve","chin","glance","away"}
}
local face=dofile("shuichi/face.lua")
local function round(x) return math.floor(x+.5) end

local soles={
  flat={"...klllglk","..kmnnmmlk",".knoonnmmk","knnnmmmlkk","kmmlllllgk","kkkkkkkkkk"},
  heel={"..klllglk",".kmnnmmlk","knoonnmmk","knnmmmlkk",".kkllllgk","...kkkkkk"},
  flex={"...kglllk","..knnnmlk","..konnmlk",".konmmllk","knnmlkkk","kmllkk","kkkk"},
  toe={"..kglllk","..knnmlk","..konmlk",".konnmlk","knnmlkk","kmmkk","klk","kk"}
}
local function leg(p,near,hx,hy,kx,ky,x,y,shape)
  p.layer(near and "Near leg" or "Far leg")
  local shade,light=near and "g" or "l",near and "h" or "g"
  local function legline(c,w)
    p.line(c,hx,hy,kx,ky,w+1)
    p.line(c,kx,ky,x,y-6,w)
  end
  legline("k",5)
  legline(shade,4)
  p.line("l",kx+3,ky,x+3,y-6,1)
  p.line(light,kx-2,ky,x-3,y-8,1)
  p.line(light,hx-2,hy,kx-3,ky)
  p.stamp(kx-4,ky-2,near and {"hihhgggl","hhhgggl","ggghggl","ghgggll"} or {"gglllal","glllall","lllglll"})
  p.stamp(x-5,y-9,{"kgggggllglk","khhhhgllggk",".kgggggglk",".kkkkkkkkk"})
  local shoe=soles[shape or "flat"]
  for i,row in ipairs(shoe) do
    p.stamp(x-6,y-#shoe+i,{near and row or row:gsub("[on]",{o="n",n="m"})})
  end
end

-- A loose straight-front shop jacket, plain cotton shirt and worn half apron.
local function body(p,x,y,sit,hem,towel)
  local belt=math.min(y,8)+40
  p.layer("Jacket")
  for h=0,belt-y-10 do
    local a=x-math.min(10,5+h)-math.max(0,h-17)//6
    local b=x+math.min(10,5+h)-math.min(2,h//9)+math.max(0,h-16)//4
    local v=y+20+h
    p.box("k",a,v,b-a+1,1)
    if h<30 then
      p.box("b",a+1,v,b-a-1,1)
      p.box("c",a+2,v,b-a-6,1)
      p.box("d",a+2,v,2,1)
    end
  end
  p.layer("Shirt")
  p.stamp(x-8,y+17,{
    "....krrssrrqk","...kqssttsrqk","..kkrsstssrrkk","..kDkrsrrrraqdk",".keBkrrrqakdcdk",
    ".kdCKKIIKJkcecbk",".kdkJLKKIckdcbk",".kckKLJIcbdcck",".kckKJKIkbccck",
    ".kdkJLKKkdcbbk",".kbkKIIKkecbbk",".kckKJKKkdcbbk",".kckKLKKkdcbbk",
    ".kckKJKKkdccbk",".kckJKJIkccbbk",".kckKJKKkdcbbk",".kckJIKKkdcbbk",
    ".kbkJJKIkdcbbk",".kakJJKIkccbbk",".kakKJKIkccbbk",".kakJJJIkccbbk",
    ".kakJJJIkccbbk",".kakJJJIkccbbk"
  })
  p.stamp(x-1,y+18,{"....akk","...kccdk","..kceccck",".kcedccck","kcddbbb","cddbb","ddb"})
  if p.past then return p.past.coat(p,x,y,belt,hem) end
  p.layer("Apron")
  local depth=20-round(9*sit)
  for j=0,depth do
    local u=j/depth
    local a=x-11+round(hem*u)-round(7*sit*math.sin(2*u)+(1-sit)*(j//8))
    local b=x+7+round(hem*u)-round(8*u*sit)
    local v=belt+j
    p.box("a",a,v,b-a+1,1)
    if j<depth then
      p.box("I",a+1,v,b-a-1,1)
      p.box("J",a+1,v,b-a-4,1)
      p.box("K",a+1,v,3,1)
      p.line("I",a+6,v,a+6+round(u),v)
      p.box("K",a+9,v,3,1)
      if j==depth-2 then p.box("I",a+2,v,b-a-5,1) end
      if j==depth-1 then p.stamp(a+1,v,{"KKIJJKIJKJJIIH"}) end
    end
  end
  p.stamp(x-11,belt-2,{"kHHHHHHHHHHHHHHHHHHHHk","kKKKKJJJJIIJJJIIIIIHHk","kJJJJJJJJKJJJJJIIHHHGk","kHIIIIIIIIIIIIHHHGGGak"})
  if towel then
    p.layer(towel=="waist" and "Apron" or "Towel")
    local tx=x+(p.right and -10 or -4)
    p.stamp(tx,belt,{"..HGHHH",".HKKLLKG",".HLLMMKG",".HLKMLJG",".HLKMLJG",".HJKMLJG",".HJKLLJG",".HJKLLIG",".HKKLLIG",".HLLKKHG",".HKKJJHG",".HHHHHG"})
  end
end
local function arm(p,near,sx,sy,ex,ey,hx,hy)
  p.layer(near and "Near arm" or "Back swing")
  local shade,lit=near and "c" or "b",near and "d" or "c"
  local function sleeve(c,r)
    p.line(c,sx,sy,ex,ey,r+1)
    p.line(c,ex,ey,hx,hy-5,r)
  end
  sleeve("k",4)
  sleeve(shade,3)
  p.line(lit,sx-2,sy-2,ex-2,ey,1)
  p.line("b",sx+3,sy+1,ex+3,ey,1)
  p.line("a",ex+3,ey,hx+3,hy-5)
  p.line(lit,ex-2,ey,hx-2,hy-6)
  if near then
    p.stamp(sx-3,sy-4,{"..ddd",".eefdd","eedcccd","ddccccc","edcccbb"})
    p.stamp(ex-3,ey-2,{"ddeeccb","ddccbbb","cccbbbc","ecdbbbc","dccdccb"})
  end
  p.stamp(hx-4,hy-6,near and {"kdddcbbck","kedddccbk","kcccecbak",".kakkakk",".qtutsrq",".quvttrq","ksusttsq","kuqttsrq",".qsttrq","..qsrq","...qq"} or
    {"kdccbbabk","kccdcbbak","kbbbcbaak",".kkkkkk",".qsttsrq",".qtutsrq","ksttssrq","ktqssrrq",".qssrrq","..qrrq","...qq"})
end

local acting=dofile("shuichi/acting.lua")
-- Foot contacts use the same distance clock as the staff path (113 px/s).
local feet={
  {-10,0,-9,62,"heel"},{-7,0,-7,62},{-4,0,-5,62},{-1,0,-3,61},
  {2,0,0,61},{5,0,1,61},{8,0,3,62},{11,0,5,62,"flex"},
  {12,3,5,62,"toe"},{11,5,4,62,"toe"},{8,6,2,61,"toe"},{5,6,-2,61,"toe"},
  {1,5,-5,61,"flex"},{-3,4,-8,61,"flex"},{-7,3,-10,61},{-10,1,-10,61,"heel"}
}
local reach,cloth
local function walk(p,n,load)
  local phase=(n-1)%8+1
  local y=({0,1,1,0,0,-1,-1,0})[phase]
  for _,near in ipairs({false,true}) do
    local i=near and n or (n+7)%16+1
    local step=feet[i]
    leg(p,near,near and 3 or -3,47+y,step[3],step[4],step[1],83-step[2],step[5])
    local arc=({4,5,4,3,1,0,-2,-4,-5,-5,-4,-3,-2,-1,1,3})[i]
    if not load or near==(load=="serve") then
      arm(p,near,near and 7 or -10,28+y,(near and 9 or -13)+round(arc*.45),
        38+y,(near and 9 or -13)+arc,46+y-math.abs(arc)//3)
    end
  end
  body(p,-1,y,0,({1,1,0,0,-1,-1,0,1})[phase],not load and true or load=="serve" and "waist")
  face(p,p.past and -3 or -6,1+y,load and "check" or "calm","still")
  if load=="serve" then
    reach(p,false,-1,y,-15,38+y,-18,47,true)
  elseif load then
    local lift=load=="bring" and (n>=5 and n<=9) and 2*(9-n) or 0
    cloth(p,-12,46+lift,13,5)
    reach(p,true,-1,y,8,40+y,-6,45+lift,true)
  end
end

-- At the low stool the far foot moves first. One shoe always carries the
-- weight, and neither planted sole slides while the pelvis rolls back.
local settle={
  {0,0,-5,1},{-1,0,-6,2},{-2,1,-7,3},{-2,2,-8,4},
  {-2,3,-8,5},{-1,4,-7,6},{-1,5,-7,7},{0,6,-7,8},
  {1,7,-6,9},{2,8,-6,10},{2,8,-5,10},{2,8,-5,9}
}
local footwork={
  {-6,0,6,0},{-6,1,6,0},{-8,2,6,0},{-11,2,6,0},{-14,1,6,0},{-15,0,6,0},
  {-15,0,6,1},{-15,0,4,2},{-15,0,1,2},{-15,0,-1,1},{-15,0,-1,0},{-15,0,-1,0}
}
local function foundation(p,x,y,t,hem,towel)
  local k=math.min(y,8)
  local a,b,c,d=table.unpack(footwork[1+round(t*(#footwork-1))])
  leg(p,false,x-4,47+k,-5-round(t*13),61-round(6*t),a,83-b)
  leg(p,true,x+4,47+k,5-round(t*12),61-round(4*t),c,83-d)
  body(p,x,y,t,hem,towel)
end

local rhythms={
  still={{0,0},{0,0},{0,1},{-1,0},{0,0},{0,0}},
  incline={{0,0},{-1,0},{-2,1},{-2,1},{-1,1},{0,0}},
  nod={{0,0},{0,1},{-1,2},{-1,3},{0,1},{0,0}},
  back={{0,0},{1,0},{2,-1},{2,0},{1,0},{0,0}},
  ease={{0,0},{1,0},{1,1},{0,1},{0,0},{0,0}},
  lift={{0,0},{0,-1},{-1,-1},{-1,-1},{0,-1},{0,0}},
  shake={{0,0},{1,0},{2,0},{0,0},{-1,0},{0,0}}
}
-- Keep the nape joined to the shirt as he tips his chin towards the door.
local function collar(p,x,y,hx,hy)
  p.layer("Shirt")
  p.line("k",x-2,y+18,hx+3,hy+16,3)
  p.line("q",x-2,y+18,hx+3,hy+16,2)
  p.line("r",x-1,y+18,hx+4,hy+16,1)
  p.line("s",x-1,y+17,hx+4,hy+15)
end
local function at_rest(p,action,i,spec)
  local seated=action=="chin" or action=="glance" or spec.pose=="book_" or action=="read" or action=="book_speak"
  local t=seated and 1 or 0
  local x,y=2*t,8*t
  local a,b,elbow,hand=0,0,0,0
  local eye,mouth=seated and "read" or "calm","still"
  if spec.acting then
    local e=assert(acting[spec.expression])
    local tilt=rhythms[e[1]][i]
    a,b=tilt[1],tilt[2]
    eye,mouth=table.unpack(e[i+1])
    elbow=({0,0,-1,-1,0,1})[i]
    hand=({0,-1,-1,-2,0,1})[i]
  elseif action=="settle" or action=="rise" then
    if (action=="settle" and i==#settle) or (action=="rise" and i==1) then
      return at_rest(p,"read",1,{})
    end
    local j=action=="settle" and i or #settle+1-i
    t=(j-1)/(#settle-1)
    local pose=settle[j]
    x,y,a,b=table.unpack(pose)
    a,b=a+5,b-y-1
    eye=j>5 and "down" or "calm"
    hand=-round(3*math.sin(math.pi*t))
  elseif action=="chin" then
    a=({0,-1,-1,-2,-2,-2,-1,0})[i]
    b=({0,0,-1,-2,-3,-2,-1,0})[i]
    eye=i<4 and "watch" or i<7 and "far" or "calm"
    mouth=i>=3 and i<=5 and "pinch" or "still"
  elseif action=="glance" then
    a=({0,0,-1,-1,-2,-1,0,0})[i]
    b=({1,0,-1,-2,-2,-1,0,1})[i]
    eye=({"read","check","watch","lift","calm","near","down","read"})[i]
    mouth=i==8 and "flat" or "still"
  elseif action=="speak" or action=="book_speak" then
    mouth=({"part","low","say","still"})[i]
    eye=i==2 and "watch" or "calm"
    b=i==3 and 1 or 0
  else
    if i==2 then eye="blink" end
    b=i==3 and 1 or 0
    elbow=b
  end
  foundation(p,x,y,t,0,true)
  arm(p,false,x-9,y+28,x-12,y+38,x-13-round(t*4),y+46-round(t*5))
  local ex=x+10-round(t*4)
  arm(p,true,x+8,y+28,ex+elbow,y+38,x+9-round(9*t)+hand,y+46-round(t*5))
  if p.past then a=a+3; b=b-1 end
  collar(p,x,y,-5+a,y+1+b)
  face(p,-5+a,y+1+b,eye,mouth)
end

-- Bent elbows, turned cuffs and the hand on the camera side of the bar.
reach=function(p,near,x,y,ex,ey,hx,hy,front)
  p.layer(near and (front and "Work sleeve" or "Near arm") or "Far hand")
  local sx,sy=x+(near and 8 or -9),y+28
  local function sleeve(c,r)
    p.line(c,sx,sy,ex,ey,r+1)
    p.line(c,ex,ey,hx,hy-3,r)
  end
  sleeve("k",4)
  sleeve(near and "c" or "b",3)
  p.line(near and "d" or "c",sx-2,sy-2,ex-2,ey-1,1)
  p.line("d",ex-2,ey-1,hx-2,hy-4,1)
  p.line("b",sx+3,sy+1,ex+3,ey)
  p.stamp(sx-3,sy-4,{"..ddd",".eefdd","eedcccd","ddccccc","edcccbb"})
  p.stamp(ex-3,ey-2,{"dddecbb","dcbccbb","cdcbbbc","cddcbba"})
  p.stamp(hx-4,hy-5,{"kdddcccbk","keedddcbk","kcccebbak",".kaaaakk"})
  p.layer(front and "Fingers" or (near and "Near arm" or "Far hand"))
  p.stamp(hx-4,hy-2,near and {"..qrssrq","qstutttrq","rutsustsq","rusutssq",".qsrqrq"}
    or {".qrrssq","qrstttsqq","qrststttr",".qrsssstq","..qrqrq"})
end

cloth=function(p,u,v,w,h)
  p.layer("Cloth")
  p.box("G",u,v,w,h)
  p.box("J",u+1,v,w-2,h-1)
  p.box("L",u+1,v,w-3,h-2)
  p.box("M",u+2,v,w-5,1)
  p.box("K",u+3,v+1,1,h-2)
  p.box("K",u+w-4,v+1,2,h-3)
  p.box("I",u+1,v+h-2,w-3,1)
end

-- Ledger spine aligns with x=100. The book lies on the counter except
-- during the turn of a page and the closing gesture.
local function book(p,cx,v,left,height,closed,stored)
  p.layer(stored and "Stored" or "Book")
  local u=cx-10
  if not closed then
    p.box("m",u,v,21,6)
    p.box("o",u,v+4,21,1)
    p.box("K",u+1,v,19,4)
    p.box("L",u+1,v,19,3)
    p.box("I",cx,v,1,4)
    p.box("M",cx-8,v,6,1)
    p.box("M",cx+2,v,6,1)
    if height>0 then
      for j=0,3 do
        p.line(j==3 and "J" or "M",cx,v+j,cx+left,v+j-height)
      end
      p.line("K",cx+left,v-height,cx+left,v+3-height)
    end
  else
    p.box("m",u,v,12,6)
    p.box("n",u+1,v,10,4)
    p.box("K",u+1,v+4,10,1)
    p.box("o",u+2,v+1,5,1)
  end
end

local function ledger(p,i,closing)
  local page=({9,8,7,5,3,0,-3,-5,-7,-8,-9})[i]
  local height=({0,1,3,5,7,8,7,6,4,2,0})[i]
  local shut=closing and i>=11
  local v=48+(shut and ({0,1,3,6,10,14,18})[i-10] or 0)
  local y=closing and math.min(9,math.max(i-8,0)) or 8
  local x=closing and 0 or 2
  foundation(p,x,y,closing and 0 or 1,0,"waist")
  collar(p,x,y,-5-(height or 0)//4,2+y)
  face(p,-5-(height or 0)//4,2+y,i==3 and "check" or "read","flat")
  reach(p,false,x,y,-13,y+38,-16,v,false)
  if i<17 then book(p,-6,v,page,height,shut,i>12) end
  local hx,hy=-6+(page or 0),v-(height or 0)
  if shut then hx=-10 end
  if closing and i>12 then
    -- As the book passes below the lip, the hands go behind the bar.
    reach(p,true,x,y,6,42+y,hx+1,hy,false)
  else
    reach(p,true,x,y,7,41+y//2,hx+1,hy,true)
  end
end

local function bucket(p,i,spec)
  local x=0
  local y=({0,2,5,7,8,6,3,1,0,1,4,7,11,14,17,18,17,14,10,6,3,1,0})[i]
  local a=({-4,-5,-6,-7,-7,-6,-6,-6,-6,-6,-7,-7,-8,-8,-9,-9,-8,-7,-6,-5,-5,-5,-5})[i]
  local pt=spec.grip[i]
  local hx,hy=pt[1],pt[2]
  foundation(p,x,y,0,0,"waist")
  collar(p,x,y,a,y+1)
  face(p,a,y+1,i>=22 and "calm" or "down","still")
  reach(p,false,x,y,-12,38+y,-15,46+y,false)
  reach(p,true,x,y,9,(28+y+hy)//2,hx,hy,i>=6 and i<=19)
end

-- Fold at the creak, freeze the exact same grip, then set the square down.
local folds={
  open={{-9,42,0,0},{-8,41,7,9},{-8,39,9,10},{-8,37,12,10},{-9,35,15,9},
        {-10,34,18,8},{-10,34,17,8},{-9,35,16,8},{-8,35,15,8},{-7,36,14,8}},
  still={{-7,36,14,8},{-7,36,14,8},{-7,36,14,8}},
  place={{-7,36,14,8},{-6,37,13,7},{-5,38,11,6},{-6,39,11,5},{-7,41,12,5},
         {-8,43,13,5},{-9,46,13,5},{-10,49,13,5},{-11,52,13,5},{-11,54,13,5},
         {-11,54,13,5},{-11,54,13,5},{-11,54,13,5}},
  tuck={{-12,47,13,5},{-11,45,13,5},{-10,43,13,5},{-9,41,13,6},{-8,39,13,7},
        {-8,37,12,8},{-7,36,10,9},{-7,35,8,10},{-8,36,7,10},{-9,37,7,10},
        {-10,38,7,11},{-10,39,7,11},{-10,40,7,11},{-10,40,7,11},{-10,40,7,11}}
}
local function folding(p,action,i)
  local u,v,w,h=table.unpack(folds[action][i])
  local park=action=="place"
  local stop=action=="still"
  local endmove=action=="tuck"
  local d=math.max(0,i-(park and 10 or 12))
  local y=park and math.max(0,math.min(3,(i-4)//2)-d) or 0
  local hx,hy=u+w-1+d*3,v+1-d*(park and 3 or 1)
  if endmove then hy=hy+2*d end
  foundation(p,0,y,0,0,(w==0 or endmove and i>=13) and "waist")
  local eye="read"
  if stop then eye=({"read","near","down"})[i]
  elseif park then eye=i<7 and "down" or "check"
  elseif endmove then eye=i>=14 and "calm" or "read"
  elseif i>=9 then eye="check" end
  face(p,-5-(park and 1 or 0),1+y+(stop and (i==1 and 1 or 0) or 1),eye,"still")
  reach(p,false,0,y,-14,36+y,u-d,v+1-d*(park and 3 or 1),true)
  if w>0 and not (park and i>10 or endmove and i>=13) then cloth(p,u,v,w,h) end
  reach(p,true,0,y,8,39+y,hx,hy,true)
end

-- One pass across the worn seat, then a shorter return along the wood.
-- The rag is 13 px wide, with its bottom row at seat y=139 or bar y=112.
local wipe_path={
  {-6,46,0},{-4,49,1},{-2,52,3},{1,56,6},{4,61,10},{6,66,14},{8,70,18},{10,74,21},
  {11,77,24},{10,77,24},{8,77,24},{5,77,23},{2,77,23},{-1,77,23},{-4,77,23},
  {-7,77,23},{-9,77,24},{-10,77,24},{-9,76,23},{-8,74,21},{-7,70,18},{-6,65,14},
  {-5,60,10},{-5,56,7},{-6,53,5},{-8,51,4},{-10,50,3},{-9,50,3},{-7,50,3},
  {-4,50,3},{-1,50,2},{2,50,2},{5,50,2},{8,50,2},{10,50,2},{11,50,2},
  {10,49,1},{8,47,1},{6,46,0}
}
local function wipe(p,i)
  local hx,v,y=table.unpack(wipe_path[i])
  local x=round(hx*.32)
  -- Keep the shoulder above the counter and the support hand clear of
  -- the parcel. The elbow straightens for the lower of the two passes.
  y=round(y*2/3)
  foundation(p,x,y,0,0,false)
  face(p,x-5+round(y*.12),1+y,y>10 and "down" or "read","flat")
  local lift=math.min(9,math.max(0,i-18)*2)
  reach(p,false,x,y,-12,39+y//2,-10,53-lift,true)
  cloth(p,hx-6,v,13,5)
  reach(p,true,x,y,x+9+round(hx*.25),round((v+29+y)/2),hx,v-1,true)
end

local function dishes(p,i)
  local hx=({-14,-15,-16,-15,-13,-10,-7,-4,-1,0,1,3,4,5})[i]
  local hy=({48,49,49,48,47,45,43,42,42,44,46,49,53,56})[i]
  local y=i>10 and i-10 or 0
  foundation(p,0,y,0,0,"waist")
  face(p,-5+(i//7),y+2,"down","still")
  reach(p,false,0,y,-13,38+y,hx-6,hy,false)
  if i<14 then
    p.layer("Dishes")
    p.stamp(hx-7,hy-3,{"kKKKKKKKKKKKKKk",".GJJJJJJJJJJJG","..HHIIIIIIIHH",".kKKKKKKKKKKKk","..BIIIIIIIIB","...GGGGGGGG"})
  end
  reach(p,true,0,y,9,39+y,hx+5,hy+1,i<13)
end

-- At the end of the staff path he turns back to the wall. The apron
-- ends in narrow ties here. The folded cloth stays at the front.
local function away(p,i)
  local y=i==2 and 1 or 0
  local x=i==3 and -1 or 0
  leg(p,false,-4,47,-5,61,-6,83)
  leg(p,true,4,47,5,61,6,83)
  arm(p,false,-9,28+y,-13,38+y,-13,46+y)
  p.layer("Jacket")
  for j=0,31 do
    local w=math.min(11,6+j)-math.min(2,j//10)+math.max(0,j-20)//4
    p.box("k",-w,20+j+y,2*w+1,1)
    if j<31 then
      p.box("b",-w+1,20+j+y,2*w-1,1)
      p.box("c",-w+2,20+j+y,2*w-4,1)
    end
  end
  p.line("d",-6,23+y,-10,26+y,1)
  p.line("d",-8,25+y,-4,29+y)
  p.line("b",-2,25+y,-1,38+y)
  p.line("d",-1,25+y,0,36+y)
  p.stamp(-7,18+y,{"..ksrssssrqk",".kdrsttsrqcck","kdcakrrqacecbk","kcdcckkceecbbk",".kbeeeeedccbk","..kbbbbbbbak"})
  p.layer("Apron")
  p.stamp(-9,38+y,{"kHHHHHHHHHHHHHHHHHk","kIJKJJJIIKJIIIIIIHk","kJJJIIKJKLJKJJJIIHk","kHIIIHIKHJHHIIIIHGk",
    ".....GKG..HJG","....GJG....GIG","....GKG....GJG","...GKG......GIG","...GJG......GHG","...GG"})
  p.stamp(-11,46+y,{"kHH","kIJ","kJJ","kIJ","kJK","kJJ","kII","kJJ","kJJ","kIJ","kJK","kJJ","kII",".G"})
  arm(p,true,9,28+y,12,38+y,12,46+y)
  p.layer("Hair")
  p.stamp(x-11,1+y,{
    "......kkkkkkkk", "...kkkCDEEEEDCkk","..kDEFEEDDDDEEDCk",".kEEDDEEEEDCCCDDCCk",
    ".kDDCCCCCDEEDCCCBDCk","kECCCDDEEDCCDEEEDCCk","kDDCBCDDDEEDCCDEDCBBk","kDBBDDCBCCDDECCDCBCBk",
    ".kBCCDDCCCBDDBBCBCCBk",".kCCBCCDDDCCCDCBBBCBk",".kDCBCBCBCCCCBCCCBBk",
    ".kBBCCCBCCCCBCCCBCBk",".kBBBBCBBBBCCCCBBBqk",".ksrBBBBCBBBCBBBrtrqk",
    "..qrABBBCBBCBBBAtusrk","..qsqAABBBBBBBArsrrk","...krqABABBBAArqrqk",
    "....kqqAABBAAqrrqk",".....kqqAAAAqqrqk","......krqqqqrrqk",".......kssrrrqk"
  })
end

function art.draw(p,action,dir,i,spec)
  if action=="walk" then walk(p,i)
  elseif action=="away" then away(p,i)
  elseif action=="bring" or action=="return" or action=="serve" then walk(p,i,action)
  elseif action=="page" or action=="close" then ledger(p,i,action=="close")
  elseif action=="pail" then bucket(p,i,spec)
  elseif folds[action] then folding(p,action,i)
  elseif action=="wipe" then wipe(p,i)
  elseif action=="dishes" then dishes(p,i)
  else at_rest(p,action,i,spec) end
end
return art
