-- One motion vocabulary for the existing three stools. All positions in the
-- atlas use the actor origin. Scene dishes are screen-facing, never mirrored.
return function(s)
  local d=s.diner or s.visitor
  s.width,s.height,s.space=80,92,"origin"
  s.origin,s.foot,s.seat={40,6},{40,85},{40,57}
  s.dirs={"right","left"}
  s.eye_check=s.eye_check or {colors={"fff4db","ffe6c5"},span=4,max_closed_ms=145,open_end=true}
  s.stool={sit="sit_right",rise="rise_right",rest="wait_right",rail=70,
    head_step=1,foot_step=2,approach={action="walk",tag="walk_right",distances={106,164,222},speed=85}}
  s.preview={"walk_right","sit_right","wait_right","speak_right","eat_right",
             "happy_right","calm_right","rise_right","walk_left"}
  if s.visitor then
    -- A companion may sit and talk without having an order or a rating.
    assert(not s.diner and not d.soup)
    s.preview={"walk_right","sit_right","wait_right","speak_right","rise_right","walk_left"}
  end
  local clips={}
  s.clips=clips
  local function add(key,times,extra,scale)
    local c=extra or {}
    c.when=key
    c.ms={}
    for j,t in ipairs(times) do c.ms[j]=math.floor(t*(scale or 1)+.5) end
    if key~="walk" then c.dir="right" end
    clips[key]=c
  end
  add("idle",{1380,90,1540})
  -- Seats are 58 apart. The last stride reaches the same supporting foot
  -- at all three destinations. Frame 15 leads into rightward movement.
  add("walk",{43,43,43,43,43,43,43,43,43,43,43,43,43,43,43,43},
      {stride=58,entry=14,gait="walk"})
  add("sit",{38,38,38,42,40,44,40,40,43,50,42,42,48,44,40,44,39,38,38,36,40,55},
      {once=true,support={79,79,79,79,79,79,79,79,79,79,79,79,79,79,79,79,78,76,74,72,71,70}},d.settle)
  add("rise",{36,27,24,25,24,26,24,24,24,24,24,23,24,26,30},
      {once=true,support={70,71,73,75,77,79,79,79,79,79,79,79,79,79,79}},d.settle)
  add("wait",{1330,720,95,1040,730,560},{support=70},d.wait)
  add("speak",{95,95,150,120,130,210},{support=70},d.talk)
  add("listen",{850,400,95,1180},{support=70})
  add("watch",{760,520,95,1260},{support=70})
  if s.diner then
    add("eat",{190,165,120,140,100,120,150,160,145,145,230,310,260},
        {support=70,contact={-20,20}},d.bite)
    add("happy",{165,140,110,90,180,210,1350},{support=70,once=true})
    add("calm",{210,160,140,90,240,190,1250},{support=70,once=true})
  end
  if d.soup then
    s.sip_check={tag="warm_right",action="warm",first=5,last=15,sip=11,
      far="Fingers",near="Fingers",arm="Back swing"}
    add("warm",{210,170,155,145,150,465,335,195,135,170,340,275,190,170,170,205,230,500},
      {support=70,once=true,bowl={
        {-27,14},{-27,14},{-27,14},{-27,14},{-28,14},{-28,14},{-28,14},{-28,14},{-28,13},
        {-27,13},{-27,12},{-27,12},{-27,13},{-28,14},{-28,14},{-27,14},{-27,14},{-27,14}}})
    table.insert(s.preview,"warm_right")
  end
  if d.brim then
    add("brim",{85,75,75,90,120,105,125,100,90,95,130},{support=70,once=true})
    table.insert(s.preview,"brim_right")
  end
  if d.glance then
    add("glance",{145,105,95,290,145,115,165},{support=70,once=true})
    table.insert(s.preview,"glance_right")
  end
  -- Append story gestures after the locomotion clips. Existing atlas offsets
  -- and ordinary diners are unaffected. Only order and timing live here.
  if s.cues then
    s.extra={}
    for _,cue in ipairs(s.cues) do
      assert(not clips[cue.name],"Duplicate gesture "..cue.name)
      if cue.inherit then
        -- A garment follows the same head, elbows and stride. Keep the base
        -- timing and gait checks, including the starting foot.
        local src=assert(clips[cue.inherit],"Missing base "..cue.inherit)
        assert(src.gait=="walk" or src.pose=="stand","Only upright variants")
        add(cue.name,src.ms,{once=src.once,pose=cue.pose,support=79,inherit=cue.inherit,source=src,
            gait=src.gait,stride=src.stride,entry=src.entry})
      else
        local support=70
        if cue.pose=="desk" or cue.pose=="stand" then support=79 end
        if cue.release then
          assert(cue.release%1==0 and cue.release>0 and cue.release<#cue.ms,"Release outside "..cue.name)
        end
        add(cue.name,cue.ms,{once=not cue.loop,support=support,pose=cue.pose or "seat",release=cue.release})
      end
      table.insert(s.extra,cue.name)
      if cue.preview then table.insert(s.preview,cue.name.."_right") end
    end
  end
end
