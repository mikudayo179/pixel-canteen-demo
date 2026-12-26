-- Close-cropped silver temples. His cuffs and tie pin stay meticulously aligned.
local d={height=0,width=12,waist=12,arm=3,thigh=4,hem=48,neck=22,reach=0,arc=.92,lean=0,
  forward=-1,hands={-14,38,3,39},layers={"Stack","Chart","Seeds"},special="warm"}
function d.head(p,x,y,eyes,mouth,face)
  p.layer("Face")
  p.stamp(x-9,y+2,{"....kkkkkkkkkkk","..kksssssssssrrkk",".ktttuuttttssssrrk",".ktuutttttttsssrrqk",
    ".kttttttttssssssrqk",".kssstsssstssssrrqk",".kttttttttssssssrqk",".ktttttttussstssrqk",".ksttttttsssrsssrqk",
    ".kstttttttssrrssrrk","ktuuttssssssrrsrrrk","ktrrsttttttsssrrrqk","krttttssssssssrrrqk","kstsrrsssssrssrrqk",
    "ktttttttttsssssrrk",".ksssttttssssrrqk",".krsrssssssrrrqk","..krssssrrrrrqk","...krrsrrrrqqk","....kkkkkkkk"})
  p.layer("Hair")
  p.stamp(x-10,y-2,{".....kkkkkkkkkk","..kkkCBBCBCBBCCkk",".kCDCDCCBBAABCBCAkk","kCCBBBBCBBAABCBBABAk",
    "kBBAAAkkkkkkkBBBBBAAk",".kkk.........kBAABBAk","..............kCBBAAk","...............kCBAAk",
    "...............kDCCBk","...............kCDCBk","...............kCCCBk","...............kCBBk","...............kBBk"})
  p.stamp(x+6,y+9,{"krsrq","rtssrq","ssrsqk","rsrrqk","qrrqk",".kk"})
  face(p,x-6,y+8,eyes,mouth,6,3)
  p.stamp(x-8,y+11,{"kuu","kutqr","krrq"})
  p.stamp(x-6,y+13,{"BBBrBBBC","Ar...rBA"})
  p.line("r",x+2,y+12,x+4,y+11)
  p.line("q",x-4,y+17,x,y+17)
end
function d.front(p,x,y,bottom)
  p.layer("Seams")
  p.box("b",x-9,y+25,15,bottom-y-25)
  p.box("c",x-8,y+26,11,bottom-y-27)
  p.line("a",x-4,y+32,x-4,bottom-2)
  p.line("d",x-5,y+32,x-5,bottom-2)
  p.line("b",x-9,bottom-3,x+6,bottom-3)
  p.layer("Collar")
  p.stamp(x-10,y+19,{"..kk.........kk",".kcckqqqqqqkdddk","kdeeGHHHHHHGeddk",
    "kccdGHFEFHHGdcbk",".kbdcGEEGGedcbk",".kaccGEFGedcbk","..kccGFEecbbk","..kabdFFdcbk","...kbcFecbk",
    "....kcdcbk",".....kcbk","......bk"})
  p.layer("Fastener")
  p.stamp(x-5,y+25,{"NMN","GMN"})
  p.stamp(x+1,y+29,{"bHHGGb","aabbaa"})
  for i=0,2 do p.stamp(x-4,y+33+i*5,{"aN","aa"}) end
end
function d.sleeve(p,near,sx,sy,ex,ey,hx,hy,back,layer)
  p.line("E",hx-2,hy-2,hx+2,hy-2,1)
  p.line("G",hx-2,hy-1,hx+2,hy-1)
  p.dot("f",hx+2,hy-3)
end
d.emotions={
  quote={{"front","still"},{"lift","short"},{"open","round",1},{"search","say",0,-1},{"front","quiet",1}},
  bargain={{"search","still",1},{"down","say",1},{"front","round"},{"back","short",-1},{"search","quiet"}},
  amuse={{"open","quiet"},{"pleased","round",1},{"front","say",-1},{"pleased","grin",0,-1},{"front","soft",1}},
  consider={{"front","quiet"},{"down","short",1},{"blink","quiet",1},{"down","still",1,-2},{"back","still"}},
  test={{"back","still"},{"front","short"},{"blink","quiet",-1},{"lift","quiet",0,-1},{"search","still",0,-2}},
  reserve={{"pleased","quiet"},{"down","quiet",1},{"blink","still"},{"front","still",1,1},{"open","still"}}
}
function d.cue(act,i)
  if act=="square" or act=="slide" then
    local turn=act=="square"
    local x=(turn and {-14,-17,-20,-22,-22,-19,-16,-14} or {-14,-16,-18,-20,-23,-18,-14})[i]
    local h=(turn and {45,39,34,30,29,34,39,45} or {45,41,39,37,35,39,44})[i]
    return {near={13,46},far={x,h},eyes=i==1 and "front" or i>6 and "search" or "down",
      nod=i%2,lean=math.max(-3,math.min(0,x+16)),finish=function(p)
        if turn then
          p.layer("Stack")
          for j=0,2 do
            local a,b=-33+(j==2 and (i<=3 and 3 or i==4 and 2 or 0) or 0),41-j*5
            p.stamp(a,b,{"kMMMMMMMMMMMMMMMMMk","kNNNNNNNNNNNNNNNNNk",".kHHHHHHHHGGGGGGGk",".kGMMMMMMMGGGGGGNk","..kNNNNNNNNNNNNNk"})
          end
        else
          p.layer("Chart")
          local a=-27-math.max(0,math.min(7,(i-2)*2))
          p.box("k",a,38,18,8);p.box("H",a+1,39,16,6)
          p.line("N",a+2,43,a+10,40);p.line("N",a+10,40,a+15,42)
          for j=0,2 do p.box("c",a+3+j*5,42-j%2*2,2,2) end
        end
        p.stamp(x-3,h-2,{".krrrk","kstttsk","kssrsrq","krrqkk",".kk"})
      end}
  elseif act=="split" or act=="gather" then
    local j=act=="split" and i or 10-i
    local dx=({0,0,0,2,4,5,7,7,7})[j]
    local x=({-5,-7,-10,-12,-14,-15,-17,-14,-10})[j]
    local y=({35,33,32,32,32,32,32,30,33})[j]
    return {near={x,y},far={-17,42},eyes=i==1 and "front" or i>=8 and "search" or "down",
      nod=i%3,lean=-2,finish=function(p)
        p.layer("Seeds")
        for _,s in ipairs({-1,1}) do
          local u=-21+s*3-(s<0 and dx or 0)
          p.stamp(u-2,39,{"..kHk","kHkAk",".kHkHk","..kkk"})
        end
        for k=0,1 do
          -- Both tips stay together. Push one pile across the table.
          local tip=x-11+k*2
          local endy=math.min(40,y+8)
          p.line("a",x+4+k*2,y-4,tip,endy,1)
          p.line("H",x+4+k*2,y-4,tip,endy)
        end
        p.stamp(x-3,y-2,{".krrrk","kstttrk","krsssqk",".krrqk"})
      end}
  end
end
return dofile("diners/acting.lua")(d)
