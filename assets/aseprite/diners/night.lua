-- Counter props are positioned in the same left-facing space as the hands.
-- Keep tools on their own cels, and draw only the thumb over the handle.
local M={}
function M.grasp(p,x,y)
  p.layer("Grip")
  p.stamp(x-3,y-2,{".krrkk","kstttrk","krstsrk",".krrrqk","..kkk"})
end

function M.sticks(p,x,y,u,v)
  p.layer("Sticks")
  local a,b=x+(x-u)//2,y+(y-v)//2
  p.line("k",a,b+2,u,v+1)
  p.line("Q",a,b+1,u,v+1)
  p.line("V",a,b-1,u,v)
  M.grasp(p,x,y)
end

-- Two different shoulders and timings share the same destination.
-- The other diner's bowl is 33 px along the table, 30 px below the origin.
function M.reach(d,i,turn)
  local x=({-12,-14,-16,-18,-20,-22,-23,-22,-20,-17,-15,-13})[i]
  local y=({36,33,30,27,25,24,25,24,25,27,31,35})[i]
  local u=({-20,-23,-25,-28,-30,-32,-33,-32,-30,-27,-24,-21})[i]
  local v=({39,36,33,30,28,28,30,27,26,26,31,36})[i]
  local n=math.min(3,(i-1)//2,(12-i)//2)
  return {far={x,y,-14-n,36},near={d.hands[3]-n,d.hands[4]-n},
    lean=-n,shift=-(n//2),eyes=turn and i>=6 and "lift" or i<4 and "front" or i<9 and "down" or "back",
    nod=i==7 and 1 or 0,mouth=i>=9 and "soft" or "quiet",
    finish=function(p) M.sticks(p,x,y,u,v) end}
end

-- The other three fans face in from both ends of the bench. Turn from
-- the room to the raised chopsticks, with a different delay per actor.
function M.follow(d,i,mouth)
  local lean=({2,1,0,-1,-2,-1,0})[i]
  local nod=({0,1,1,0,-1,0,1})[i]
  local gaze=({"lift","back","blink","front","lift","search","open"})[i]
  return {turn=i<3,lean=lean,nod=nod,eyes=gaze,mouth=i>=5 and mouth or "still",
    near={d.hands[3]+lean,d.hands[4]+nod}}
end

function M.cuff(p,x,y,c,h)
  p.box("a",x-3,y-1,7,3)
  p.box(c,x-2,y-1,5,2)
  p.line(h,x-2,y-1,x+1,y-1)
end
function M.ear(p,x,y)
  p.stamp(x,y,{"qssrq","rtssrk","srtrrq","rsrrqk","qrrqk",".kk"})
end
function M.wave(n,i,high)
  local x=({-12,-14,-16,-18,-19,-17,-15,-18,-20,-18,-15,-13})[i]
  local y=({46,39,32,25,19,15,13,15,19,26,35,45})[i]-(high and 3 or 0)
  return {near={n,47},far={x,y,-16,math.min(36,y+10)},eyes=i<6 and "front" or i<10 and "pleased" or "open",
    mouth=i>4 and i<=8 and "say" or "soft",lean=i>2 and i<10 and -1 or 0,
    finish=function(p)
      if i>=4 and i<=10 then
        p.layer("Fingers")
        p.stamp(x-4,y-6,{"..k.k.k","..ktktk","k.ktktk","ktstttk",".kstttsk",".ksssrk","..krrqk"})
      end
    end}
end
return M
