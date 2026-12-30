-- The bridge of the nose is left of centre. x,y is the crown.
local brows={
  calm={0,0,0,0},read={1,1,1,0},lift={-1,-1,-1,-1},watch={0,0,-1,-1},
  side={0,-1,0,0},firm={0,1,1,0},warm={0,0,0,1},blink={1,1,1,1},
  far={-1,0,-1,0},query={-1,0,0,-1},soft={0,-1,0,1},
  check={0,0,1,0},tired={1,0,0,1},down={1,0,1,1},near={0,-1,-1,0}
}
local lips={
  still={"qqqqqr","stuutr"},flat={"qqqqqq",".ttut"},endline={"rqqqr",".tut"},
  thin={"..rr","rqqqqq"},hint={".r..qr","rqqqq",".uvt"},aside={"...rqq","rqqq","..ut"},
  pinch={".rqqr","..tu"},hold={"rqqqr","srwrr",".tut"},breathe={".rqqr",".rkqr","..tu"},
  part={"rqqqqr",".wxxr"},say={"rqqqqr","qkkkqr",".sxxr"},low={"rqqqq","qkkqr",".swr"},
  short={".rqqr",".qkqr",".rwr"},air={"rqqqqr",".qkkq",".rwr"},
  dry={"rqqqqq","qKKqq",".rxr"},kind={"rqqqqr",".rxqr","..u"},round={".rqqq",".qkkq",".qxr"}
}
return function(p,x,y,eye,mouth)
  p.layer("Face")
  p.stamp(x-9,y+3,{
    "...kkkkkkkkkkkkk", "..krsttttttssrrqk", ".ktttuuuuvuttsrrqk",
    ".ktsttsuttuuuttsrk", ".ktuuuuuvuuuuttsrk", ".kusssuuusstsstsrk",
    ".kuuvvvuuuuutttsrk", ".ktuuuuuutttttssqk", ".ktuuuttuuuutssrqrk",
    ".kstuttuuuvutttrtuqk", ".kuuutuuvvuuttsusrrk", "ktuutttuuutttssurtqk",
    "kvvvsstttuttssrrsrk", ".rsrtttuuttsrsrqqk", ".ktsuttstttsssqqk",
    ".krtuttstttssrqk", "..qsttttsssrqqk", "..qsuuutsrrqqk",
    "...krsstsrqqk", "....kqqqqkk"
  })
  p.stamp(x-1,y+15,{"sttutts","tsrtsst","uttrsst","tttsrr","sssrq"})
  p.layer("Hair")
  p.stamp(x-10,y,{
    "......kkkkkkkkk","...kkkCDEEEEDDCkk","..kDEFFEDDDDEEDCDk",".kEEDDEEEEDCCCDDCCk",
    ".kDDCCCCCDEEDCCCBBCk","kECCBBBBBCCCDEDCBCBk","kDBrsssssstsBDCCCBBk","kBrtttttttttACDDCBABk",
    ".k.........tACCCDCAk","............rBCCBCCk","............sACCBBBk",
    ".............BDCBBAk",".............BDBrrBk",".............AC...kk",
    "..............B...Ak","..................Ak",".................Ak"
  })
  if p.past then p.past.hair(p,x,y) end
  p.layer("Expression")
  local b=assert(brows[eye],eye)
  local l,r=x-7,x-1
  p.box("B",l,y+9+b[1],2,1)
  p.box("A",l+2,y+9+b[2],2,1)
  p.box("C",r,y+9+b[3],2,1)
  p.box("B",r+2,y+9+b[4],3,1)
  p.dot("r",r+5,y+10+b[4])
  p.box("r",l-1,y+12,1,2)
  if eye=="blink" then
    p.box("q",l,y+13,3,1)
    p.box("q",r,y+13,5,1)
    p.dot("s",r+5,y+12)
  else
    local shift=(eye=="side" or eye=="near") and 1 or 0
    local low=eye=="read" or eye=="down" or eye=="check"
    for _,xx in ipairs({l,r}) do
      local n=xx==l and 3 or 5
      local pupil=xx+shift+(xx==r and 1 or 0)
      p.box("q",xx,y+11,n,1)
      p.box("z",xx,y+12,n,2)
      p.box("y",xx,y+12,n,1)
      if low then p.box("r",xx,y+12,n,1) end
      p.box("k",pupil,y+12,2,2)
      p.dot(low and "q" or "I",pupil,y+12)
      if eye=="lift" or eye=="query" or eye=="far" then
        p.box("z",xx,y+11,n,1)
        p.box("k",pupil,y+11,2,1)
      end
      p.box("r",xx+1,y+14,n-2,1)
    end
  end
  p.dot("s",x+4,y+14)
  p.dot("r",x+5,y+15)
  p.dot("v",x-4,y+14)
  p.box("r",x-5,y+15,3,1)
  p.dot("r",x-1,y+16)
  if not p.past then p.dot("r",x,y+17) end
  p.box("s",x+1,y+18,1,2)
  p.dot("r",x+5,y+11)
  p.dot("s",x+4,y+10)
  if not p.past then
    p.box("r",x-5,y+8,3,1)
    p.box("s",x-1,y+8,2,1)
  end
  p.stamp(x-6,y+17,assert(lips[mouth],mouth))
end
