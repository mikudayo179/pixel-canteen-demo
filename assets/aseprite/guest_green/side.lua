-- Boxy upper body, tightly cropped hair, repaired shoulders, left cargo cuff.
local d={height=0,width=13,waist=10,arm=4,thigh=4,hem=47,neck=22,reach=0,arc=1,lean=-1,
  hands={-14,39,1,43},forward=-2}
function d.head(p,x,y,eyes,mouth,face)
  p.layer("Face")
  p.stamp(x-9,y+3,{
    "...kkkkkkkkkkkk","..ktttttttsssssrrk",".kttuuuuttssssrrrk",
    ".ktttuttttttssrrqk",".ksttttttttsssrrqk",".ktsssssssstsssrrk",
    ".ktttsssttttssrrqk","kttttttttuttsrrrqqk","kssuttuttuuuutsrrqk",
    "ktttssutttttssrrrqk","ksttssrttttssrrrqqk","ksttstttttsssrqqqk",
    "krsssssstsssrqqqk","krsssttssssrqqqqk","kqsstttssrrqqqqk","kqrssrrsrrqqqkk","..kqqqqqqqqkk"})
  p.layer("Hair")
  p.stamp(x-9,y,{
    "....k.kk.kk.k.kk","..kkBBCCCBCCBBBAkk",".kBCBBDCCCCCBBBAAk",
    "kBBCCBBBBBBAABBBAAk","kBAAABAAAAAAABCCBAk","kAkkk.kk....ABCBCAk",
    "kk..........kBCCCBk","............kCBCCBk","............kBCCBAk",
    "............kBBCBAk","............kCACBAk",".............kCCBAk",
    "...............kCBk","................kk"})
  p.stamp(x+4,y+9,{"krrrq","rstsrk","srqsrk","sstsrq","qrssqk",".qqq"})
  face(p,x-7,y+8,eyes,mouth,6,3)
  p.stamp(x-9,y+11,{"kstu","ktsq","ksrr"})
  p.stamp(x-7,y+16,{"srssssrrqs","rsrrsrsrqq","qqqqqqqq"})
  p.dot("r",x+3,y+13)
end
function d.front(p,x,y,bottom)
  p.layer("Seams")
  p.box("a",x-5,y+20,3,bottom-21-y)
  p.box("c",x-4,y+21,1,bottom-22-y)
  p.stamp(x+1,y+26,{"aaaaaaaa","feeeeddc","bbcbbMbc",".aaddcbb",".bdcccbb",".bcccccb",".bbbbbaa"})
  p.line("a",x+1,bottom-4,x+7,bottom-7,1)
  p.line("d",x+1,bottom-5,x+7,bottom-8)
  p.layer("Collar")
  p.stamp(x-10,y+17,{
    "............aaabbba","..aa.......acddddecc","..bea....qacdeffedcba",
    ".acdeaaaaaceedccba","abcdaEGGFcddbba","bdebkFEFecbbaa","aceakFEcdbbad",
    "acbakabbbaaed","aaaacbaacdd","..baabcc"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy,back,layer)
  p.layer("Patch")
  if not back then
    p.stamp(sx-4,sy-2,{"..EEEFE","kEGGHGGF","EGGGFGGF","FGEFGGFE","EGGGGGFE","FGGGGFFE","EFFFFEE",".EEEEE"})
    if near then p.stamp(sx-2,sy,{"FHHF","EHGF","FEHF"}) end
  end
  if near~=p.right then
    p.layer(back and layer or "Fastener")
    p.stamp(hx-4,hy-3,{"..aaaaaa","aaEEEFEEk","kFMMGEGGk","kEHEEFEEk",".aaaaaaa"})
  end
end
function d.boot(p,x,y,near,shape)
  if not shape and near then p.stamp(x-4,y-6,{"aEEEFEEk",".EFEEFk",".aaaaa"}) end
end
return dofile("diners/rig.lua")(d)
