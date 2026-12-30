-- A high tied tuft, asymmetric knot and worn clip on a transit strap.
local d={height=0,width=9,waist=7,arm=3,thigh=3,hem=43,neck=21,reach=-1,arc=1.1,
  lean=0,hands={-13,42,8,44},special="glance"}
function d.head(p,x,y,eyes,mouth,face,i)
  p.layer("Face")
  p.stamp(x-8,y+2,{
    "...kkkkkkkkkk",".ktttuuutttssrqk",".kttuuuuutttsrqk",".kttuuuuttttsrqk",
    ".kuttttttttssrqk",".kttssssttsssrqk",".kttttttttsssrqk",".ktttutttttssrrk",
    "ktuttuuutttssrrk","ktttutttttsssrqk","kssutuuttssssrqk",".ktttttttsssrqk",
    ".kssstttssrrqk","..kttssssrrqk","..ksssssrrqk","...kqqqqqk"})
  p.layer("Hair")
  local shift=({0,0,1,1,0,0,-1,-1})[(i-1)%8+1]
  p.stamp(x+6,y-3,{
    "...kkkkkk",".kkCDDDCBkk","kBCCCBBBCBAk","kBBBAAABBBBAk","kAAAkkkABBCBAk",
    ".kkk....kABBBAk",".........kABBAk"})
  p.stamp(x+15+shift,y+4,{"kABCBBAk",".kABBBAk","..kACBAk","..kBBAk",".kABAk",".kAk","..k"})
  p.stamp(x-9,y,{
    "......kkkkkkkkk","....kkBBCCCCCBBkkGGk","..kkBCCDDDCBBBAkkHEk",
    ".kBCCCBCBBBBBAAkGFEk","kBBCCBBBBAABBBBAkEkk","kBBBBBAkk.kABBBBAAk",
    "kABBAk.....kABBCBAk",".kAk........kABBCBk","..k..........kABCBk",
    ".............kBBBBAk",".............kABBAk","..............kAAk",
    "..............kAk","..............kk"})
  p.stamp(x+4,y+9,{"rqrrk","sttrqk","srsrqk","trrqk","rqk"})
  face(p,x-6,y+8,eyes,mouth,5,2)
  p.stamp(x-8,y+11,{"ktu","ksqr"})
  p.stamp(x+3,y+8,{"AB","AB","kA","k"})
  p.dot("H",x+5,y+13)
end
function d.front(p,x,y,hem)
  p.layer("Seams")
  p.box("a",x-4,y+25,2,hem-y-25)
  p.box("d",x-4,y+25,1,hem-y-26)
  p.line("a",x+6,y+22,x-7,hem-3,2)
  p.line("E",x+6,y+22,x-7,hem-3,1)
  p.line("F",x+7,y+22,x-6,hem-3)
  p.layer("Fastener")
  p.stamp(x-3,y+30,{"...aa","..aNMa",".aNMia","aMidi","aMia",".aa"})
  p.layer("Collar")
  p.stamp(x-9,y+16,{
    "..............kkk","..kk.......kkkGGGkk",".kGGkkkkkkkGGGHHHGFk",
    "kGHGGGGGGGGHHGGGGFFk","kFGHHHHHHGGGGGFFEFFk","kFGGGGGGGGGFFEEFGGk",
    ".kFFGGGGFFEEEFFHHFGk","..kEEFFFFEEFGFGGGFFk","....kkkkkkkEEEkFEkk",
    "............kGGFFk","............kGHGFk",".............kFGGFk",
    ".............kFGHFk",".............kEEEFk","..............kkkk"})
end
return dofile("diners/rig.lua")(d)
