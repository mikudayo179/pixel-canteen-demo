-- Sturdy canvas vest, padded sleeves, low soft cap and curls.
local d={height=6,width=12,waist=12,arm=4,thigh=4,hem=48,neck=21,reach=1,arc=.87,lean=-1,
  hands={-11,42,5,44},special="brim"}
function d.head(p,x,y,eyes,mouth,face,i)
  p.layer("Face")
  p.stamp(x-9,y+4,{
    "...kkkkkkkkkkk","..kssssssssssrrk",".ksttttttssssrrrk",
    ".kstuutttttssrrrqk",".kttutsstttssrrrqk",".ksttttttuttssrrqk",
    ".ktttttuttuttssrqk",".ktttuttuuuttsrrqk","ksttutstuutttssrqk",
    "ksrrrttsrrssstsrqk","kttstuttuussstrqqk",".ktsttutttttssrqk",
    ".kstttttttsssrqqk","..krsttuttsrrrqqk","...krssssrrrqqk",".....kqqqqqk"})
  p.layer("Hair")
  p.stamp(x+2,y+4,{
    "AAABBAkk","CBCCBBBAk","ABBBDCCBAk",".AABBBABAk","..ABACCBBk",
    "..AABBAAAk","...kBAABBAk","...kABCCBBk","...kACBBBAk","..kABBAAAk",
    "..kBBABCCBAk",".kACBABBDCAk",".kABBAABBBAk","kACBBCCAAAk",
    "kBBAABBCBBAk",".AAk.BBBAAk",".....kAAk"})
  p.stamp(x+4,y+10,{"krrrq","rttsrk","srrtsq","ssrssq","qssrqk",".qqq"})
  face(p,x-7,y+8,eyes,mouth,6,1)
  p.stamp(x-8,y+12,{"ssu","ruu","ssr"})
  p.stamp(x,y+13,{"ysyt","ssrt"})
  p.dot("r",x+2,y+15)
  p.layer("Cap")
  local lift=i==7 and -1 or 0
  p.stamp(x-10,y-2,{
    ".......kkkkkkkk","....kkkdeeeeddckk","...kdedfeddddcbbck",
    "..kdeeedcdddcbbcbak",".kdeeedcdddcbbbcbbak",".kddddcdddcbbbcbbbak",
    "kcccbbcddddcbbcbbaaak","kaaaaacccccccbbbaaak","..kkkkaaaaaaabbak"})
  p.stamp(x-14,y+4+lift,{
    "....aacccddddccba","..kceddddeeddccba",".kdeeeeddcccccbaa",
    "kccbaaaaakkkkkk","kkkkkk"})
  p.stamp(x+1,y+1,{"..bbba","bMMHHb","bMHNMb","bHMMGb",".bba"})
end
function d.front(p,x,y,bottom,sit)
  p.layer("Seams")
  p.box("a",x-3,y+21,3,bottom-y-22)
  p.box("f",x,y+22,1,bottom-y-23)
  p.stamp(x+2,y+27,{"aaaaaaa","feeeedd","ccGcccb","aabbbaa","eeeeddc","edddddc","edddddc","dcccccb","baaaaaa"})
  p.stamp(x-10,y+28,{"aabbb","eeeed","ccMcb","aaabb","ddddd","ddcdd","cccdd","bbaaa"})
  p.layer("Collar")
  p.stamp(x-10,y+16,{
    "............EFFFF","...k.......kGGHGGFk","..kGF.....kGHHGGFFk",
    ".kHGFq...qHHGGFFFEE","kFFHGEqqEGHGFFFEE","kcFGHEAEGGFFEEaa",
    "kdcFHEAEGFEEaedd","kcdbGAAFFaaedd","kdcbaaaEaadc","kcdcaEaacc"})
  p.layer("Fastener")
  p.stamp(x-2,y+25,{"aa","MM","MG","Ga"})
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy,back)
  p.line("E",sx,sy,ex,ey,4)
  p.line(back and "F" or "G",sx,sy,ex,ey,3)
  p.line(back and "G" or "H",sx-2,sy-2,ex-2,ey-1)
  p.line("F",ex-3,ey-2,ex+3,ey-3)
  p.line("E",ex,ey,hx,hy,3)
  p.line("F",ex,ey,hx,hy,2)
  p.line("G",ex-1,ey,hx-1,hy)
  p.line("a",hx-3,hy,hx+3,hy)
end
return dofile("diners/rig.lua")(d)
