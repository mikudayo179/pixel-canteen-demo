-- Old quilted parka. The thumb-sized thermostat sits on his right lapel.
local d={height=2,width=10,waist=9,arm=4,thigh=3,hem=48,neck=22,reach=0,arc=.74,lean=-2,
  hands={-6,39,0,38},hunch=1,special="warm"}
function d.head(p,x,y,eyes,mouth,face,i)
  p.layer("Face")
  p.stamp(x-8,y+3,{
    "...kkkkkkkkkk","..kttttsssssrrk",".ktttuttssssrrrk",
    ".ksssssssstsrrqk",".kttuuttuttssrqk",".kttsrrsttssrrqk",
    ".ktssttutttsrqqk",".ktttttttsssrqrk","ksttttutttssrsrqk",
    "ktuuusttsrsstrrqk","kssruttussrrsrrqk",".ktsttssrrsrrrqqk",
    ".kstsuttssrrrqqk",".kttssstssrrqqk","..krssstssrrqk",
    "..ksttussrrqk","...ksssrrrqk","....kqqqqkk"})
  p.layer("Hair")
  p.stamp(x-8,y,{
    ".....kkkkkkkk","...kkCCBBBBAAkk","..kBCDDCCCCBBBAk",
    ".kBCCBBAABBCCBAAk","kBCBAAAkkkABBBAAk","kAAk......kABBBAk",
    ".kk........kBBBAk","...........kCDCAk","...........kDCBAk",
    "...........kDDCBk","...........kCDBAk","...........kDCBAk",
    "............ABBAk","............kAAAk",".............kCAk",
    "..............kDk","...............k"})
  p.stamp(x+4,y+10,{"qsrr","rttrq","rsqrq","qtsrq","qsrq",".qq"})
  face(p,x-6,y+8,eyes,mouth,5,2)
  p.stamp(x-8,y+11,{".su","stt","qrq"})
  p.stamp(x,y+13,{"sr","rsq",".sr","..r"})
  p.stamp(x-4,y+17,{"rssr"})
end
function d.front(p,x,y,bottom)
  p.layer("Seams")
  for dy=29,45,7 do
    if y+dy+1<bottom then
      p.line("b",x-8,y+dy,x+6,y+dy+1)
      p.line("d",x-6,y+dy+1,x+4,y+dy+2)
    end
  end
  p.box("a",x-4,y+21,2,bottom-y-21)
  p.box("e",x-2,y+23,1,bottom-y-23)
  p.stamp(x+1,bottom-8,{"....ba","...bac","..bae",".bae","bae","ae"})
  p.layer("Collar")
  p.stamp(x-10,y+16,{
    "..........kkkEEkkk","...kk....kGHGHHHGGk","..kGGk..kGHHHGGGFEk",
    ".kGHGFkkGHGGGFFEEEk","kGHGFqaEGGGGFEbbbck","kGFEqqaGFFEEbccdddk",
    "kFEEqaEFFEbccdddeek","kbaaakEbbccddeecca","kdcaaabccdddecca",
    "kedcabcddeeecca",".kdcabceeddca","..kcabcddca","...kabbba"})
  p.layer("Fastener")
  if p.right then
    p.stamp(x-10,y+23,{"aaak","aMNk","aMMk","akak"})
  else
    p.stamp(x-1,y+22,{"aaaaa","aFMNk","aEkMk","abFMk",".aaa"})
  end
end
return dofile("diners/rig.lua")(d)
