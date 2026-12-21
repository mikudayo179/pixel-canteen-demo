-- Straight ear-length cut, slim rectangular lenses, one passive hinge module.
local d={height=2,width=10,waist=8,arm=3,thigh=3,hem=46,neck=22,reach=0,arc=.78,slope=1,
  hands={-12,43,3,44},lean=-1,relax=true}
function d.head(p,x,y,eyes,mouth,face)
  p.layer("Face")
  p.stamp(x-8,y+3,{
    "...kkkkkkkkkkk","..kstttttttssrrk",".kutuuutttttssrk",".kttttttttttssrk",
    ".kstttttttttssrk",".kstssstsssstsrk",".ktttttttttsssrk","kttttttttttsssrrk",
    "ktttuttuuttsssrqk","kssstttttttsssrqk","kttsttttttsssrqk",".ksssttttsssrrk",
    ".ksssttssssrrqk",".kssstssssrrqk","..krrrssrrrqqk","...kqqqqqqk"})
  p.layer("Hair")
  p.stamp(x-9,y,{
    ".....kkkkkkkkk","...kkBCCCCCCCBkk","..kBCCDDDDCCCBBkk",".kBCCDDDCDDCCCBBAk",
    ".kBCCBBCCCBBCCBBAAk","kBCCBBBBCBAABCCBBAk","kCBBBAAABBAkABCBBBAk",
    "kBBkk...kAk..kBCBBAk","kAk......k...kBCBBAk","kk...........kBCBBAk",
    ".............kBCCBAk",".............kBCCBAk",".............kCCBBAk",
    ".............kBCBBAk",".............kBBBBAk",".............kAAAAk",
    "..............kkkkk"})
  face(p,x-6,y+8,eyes,mouth,5,1)
  p.stamp(x-8,y+11,{"ksu","krq"})
  p.layer("Glasses")
  local v=(eyes=="down" or eyes=="taste") and 1 or 0
  p.stamp(x-7,y+8+v,{
    "EEEEE.EEEEEE","E...EaE....akMME","E...E.E....aNHME",
    ".HEE...HEEE.aEEa"})
  if not p.right then p.stamp(x+6,y+9+v,{"EMMHE","aHHMa",".aaa"}) end
end
function d.front(p,x,y,hem)
  p.layer("Seams")
  p.box("b",x-4,y+26,2,hem-y-26)
  p.box("e",x-4,y+26,1,hem-y-27)
  for n=28,41,5 do p.dot("H",x-3,y+n) end
  p.stamp(x,y+29,{"bbbbbb","feeefd","cccdcd","cddddb","cddccb",".ccccb","..ccb"})
  p.layer("Collar")
  p.stamp(x-8,y+17,{
    "...........kkk","...k......keefk","..keak..akefedck",".kfeckqakefedcbk",
    "keedckakeeedcbk","bddccaaeedccbk","bddcbHaceddbk","bbcbaHaacecbk",
    ".bbaHeHbacb","...bEHHb..b","....aHb","....ab"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy,back,layer)
  p.layer(layer)
  p.stamp(hx-3,hy-3,{"eeeeee","dcdcdd","bcHccb","aaaaaa"})
end
return dofile("diners/rig.lua")(d)
