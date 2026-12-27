-- One stride, in left-facing coordinates. The other side follows eight poses later.
-- Ankle x, ankle clearance, knee x/y and the drawn shoe. During the support
-- interval the foot moves back by the same 4 pixels the actor advances.
local leg={
  {-15,0,-9,61,"heel"}, {-11,0,-9,61,"flat"},
  { -7,0,-7,61,"flat"}, { -3,0,-5,60,"flat"},
  {  1,0,-2,60,"flat"}, {  5,0, 0,60,"flat"},
  {  9,0, 3,60,"flat"}, { 13,2, 5,60,"roll"},
  { 16,4, 6,61,"toe" }, { 15,6, 5,61,"toe" },
  { 12,7, 2,61,"toe" }, {  8,7,-2,60,"toe" },
  {  2,6,-7,60,"roll"}, { -4,4,-9,59,"roll"},
  {-10,3,-10,59,"flat"}, {-14,1,-10,60,"heel"}
}
-- Relative to the shoulder, measured at the elbow and palm. The forearm
-- flexes slightly on the way forward. The wrist trails shoulder reversal.
local swing={
  { 5,10,  6,21}, { 5,10,  6,21}, { 4,10,  5,21}, { 3,11,  3,22},
  { 2,11,  1,22}, { 1,11, -2,22}, { 0,11, -5,21}, {-2,11, -8,20},
  {-3,10, -9,20}, {-3,10,-10,19}, {-3,10, -9,20}, {-2,11, -7,21},
  {-1,11, -4,21}, { 1,11, -1,22}, { 3,11,  2,22}, { 4,10,  4,21}
}

-- The baseline moves from the heel to the toe. The loose trouser cuff
-- overlaps the shoe in every pose, including the lifted heel.
local shoes={
  heel={
    "....kDDDDAk",
    ".kkkALMLLLk",
    "kRRMLLLMADk",
    "kLMAAAAADDk",
    "kRRMMMLLLDk",
    ".kkkkRMMLLk",
    ".....kkkkkk"
  },
  flat={
    "...kDDDDAAk",
    "..kALMLLLDk",
    ".kDMLLRMADk",
    "kALRLLLAADk",
    "kLMAAAADDkk",
    "kRRMMMMLLDk",
    "kkkkkkkkkkk"
  },
  roll={
    "....kDDDAAk",
    "...kALMMLDk",
    "...kMLRMADk",
    "..kLRMLAADk",
    ".kRMLLAALLk",
    "kMLLAAMLLLk",
    "kRLAAAMkkkk",
    "kRMMMLk....",
    "kkkkkk....."
  },
  toe={
    "....kDDAAk.",
    "....kAMLLAk",
    "....kMLLADk",
    "...kRLLAADk",
    "...kMLAALMk",
    "..kLLAAMLLk",
    "..kMLAMMkk.",
    ".kRLAAMk...",
    ".kMLAMk....",
    ".kRMMk.....",
    ".kkkk......"
  }
}
local soles={
  -- Leather in the kitchen, cloth slippers at home. Subdue the far foot.
  {D="a",A="D",L="A",M="L",R="M"},
  {D="T",A="v",L="E",M="m",R="g"},
  {D="S",A="w",L="m",M="g",R="h"}
}

local function draw_leg(p,near,i,bob)
  local step=leg[i]
  local x,y,kx,ky=step[1],75-step[2],step[3],step[4]
  local hip=near and 1 or -1
  local cloth,crease=near and "T" or "P",near and "S" or "T"
  p.layer(near and "Near leg" or "Far leg")
  local function seam(ink,r)
    p.line(ink,hip,46+bob,kx,ky,r+1)
    p.line(ink,kx,ky,x,y-2,r)
  end
  seam("k",4)
  seam(cloth,3)
  p.line(crease,hip-2,50+bob,kx-2,ky-1,1)
  p.line(crease,kx-2,ky+1,x-2,y-3,1)
  p.line("a",kx-2,ky,kx+2,ky-1)
  p.line("P",kx+2,ky+1,x+2,y-2)
  p.line("k",x-4,y-2,x+4,y-2,1)
  p.line(crease,x-3,y-3,x+2,y-3)
  p.line(cloth,x-3,y-2,x+3,y-2)
  local tint=soles[p.casual and (near and 3 or 2) or (near and 0 or 1)]
  if p.past then tint={D="P",A="T",L="S",M="T",R="P"} end
  local rows=shoes[step[5]]
  for j,row in ipairs(rows) do
    p.stamp(x-7,y+j-3,{tint and row:gsub("[DALMR]",tint) or row})
  end
end

local gait={}
function gait.legs(p,n,carry)
  local half=(n-1)%8+1
  local bob=({0,1,1,0,0,-1,-1,0})[half]
  local hem=({1,1,0,0,-1,-1,-1,0})[half]
  draw_leg(p,false,(n+7)%16+1,bob)
  draw_leg(p,true,n,bob)
  -- Pelvis and shoulders rotate in opposition. Keep the hands steady under a tray.
  local turn=({1,1,1,0,0,0,-1,-1,-1,-1,-1,0,0,0,1,1})[n]
  return -1+(carry and 0 or turn),carry and math.max(0,bob) or bob,hem
end

function gait.arms(p,arm,x,y,n)
  local function draw(near,i)
    local a=swing[i]
    local turn=a[1]>=4 and 1 or (a[1]<=-2 and -1 or 0)
    local sx=near and (x+5) or (-7+turn)
    local sy=y+25
    arm(p,near,sx-(near and 10 or -10),y,{sx+a[1],sy+a[2]},{sx+a[3],sy+a[4]},not near)
  end
  draw(false,(n+7)%16+1)
  draw(true,n)
end

-- A narrower three-quarter torso, with the point of the collar and the
-- apron pocket wrapping towards the leading edge instead of facing camera.
function gait.torso(p,x,y,hem)
  local home=p.casual
  p.layer(home and "Knit" or "Shirt")
  p.stamp(-7,y+16,{"..kqqqqqqk","..kqrrssrk","..kqsstsrk","..ksttsrqk"})
  local dark,mid,light=home and "E" or "N",home and "m" or "B",home and "g" or "V"
  for j=0,30 do
    local cx=x+math.floor((hem-x)*j/30+0.5)
    local a=cx-9+math.max(0,3-j)-(j>=24 and 1 or 0)
    local b=cx+8-math.max(0,3-j)+(j>=20 and 1 or 0)
    local row=y+20+j
    p.box("k",a,row,b-a+1,1)
    p.box(dark,a+1,row,b-a-1,1)
    p.box(mid,a+1,row,b-a-4,1)
    p.box(light,a+1,row,math.min(9,b-a-6),1)
  end
  if home then
    p.stamp(x-7,y+19,{"..Eqssrrrkmm",".hgEstsrEmgm","hgggEEEEgggg","ggghhhgggggm","ggggggggggmm"})
    p.line("h",x-8,y+24,x-8,y+33)
    p.line("m",x-8,y+35,x-5,y+37)
    p.line("h",hem-8,y+46,hem-5,y+46)
    p.line("m",hem-7,y+45,hem-2,y+43)
    p.line("E",hem+6,y+42,hem+2,y+45)
    p.box("E",hem-9,y+48,19,3)
    p.box("m",hem-8,y+48,13,2)
    p.box("k",hem-9,y+51,18,1)
    p.box("v",hem+4,y+47,2,3)
    if p.past then p.past.shirt(p,x,y,hem) end
    return
  end
  p.stamp(x-7,y+19,{"..NqssrrkBNN",".VBFrssrNBVB","VFFVNrqBVFVF","VBBBVNVBFVVV","VBBVBNVBVBBB"})
  p.layer("Apron")
  p.line("D",x-7,y+21,x-8,y+29,1)
  p.line("R",x-7,y+21,x-8,y+29)
  p.line("D",x+3,y+21,x+1,y+30,1)
  p.line("M",x+3,y+21,x+1,y+30)
  p.stamp(x-9,y+27,{"kRDDDDDDRMD","kMGLLLLLGMD","kRMMMMMMLMD","kMLLLLLLLAD","kMLLLLLLLAD","kLLMLLLLLAD","kLLMLLLLAAA","kLLMLLLLAAA","kMLLLLLLLAA","kMLLLLLLLAA"})
  for j=0,19 do
    local cx=x+math.floor((hem-x)*j/19+0.5)
    local l=cx-9-j//9
    local r=cx+8+j//13
    p.box("k",l,y+37+j,r-l+1,1)
    p.box("A",l+1,y+37+j,r-l-1,1)
    p.box("L",l+1,y+37+j,11+j//10,1)
    p.box("M",l+2,y+37+j,1,1)
  end
  p.box("D",x-9,y+37,18,2)
  p.box("M",x-8,y+37,10,1)
  p.box("R",x-8,y+37,4,1)
  p.box("A",x-8,y+42,11,9)
  p.box("D",x-8,y+42,11,2)
  p.box("M",x-7,y+44,9,1)
  p.box("L",x-7,y+45,8,5)
  p.box("D",hem-10,y+55,19,2)
  p.box("M",hem-9,y+55,10,1)
  p.box("k",hem-9,y+57,17,1)
  p.layer("Linen and spoon")
  p.stamp(x+(p.right and -7 or -3),y+41,{"vvww","wWWW","vWwW","vwwW","vWww","vwWw","vwWw","vBBV","vwwW","vvww","..vv"})
  p.stamp(x+(p.right and -2 or -8),y+34,{"DRRD","RGMMD","RMLMD","DMLRD",".DMD","..MR","..DM","..DR","..DR"})
end
return gait
