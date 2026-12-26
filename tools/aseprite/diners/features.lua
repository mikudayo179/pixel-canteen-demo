-- Shared palette and eye shapes. Each painter sets their own brow, spacing and jaw.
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
return features
