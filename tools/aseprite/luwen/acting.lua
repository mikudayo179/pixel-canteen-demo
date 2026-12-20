-- Acting keys for both outfits. Screen positions below are in the left-facing
-- local frame. The shared body still draws the anatomical left wrist and cheek.
local acting={}

-- The brow (y=9) is separated from the iris by a lit skin row. At play
-- scale the pupil needs two rows and a patch of sclera even when looking
-- down. Keep the darkest rim off the lower lid except during a real blink.
local eyes={
  open   ={"Dq...qDDqs","st...tuuts","rkj..Dkkjq","rki..kkiis","rs...rssst"},
  up     ={"qq...qDDqr","sW...WkWWs","rkj..kkiji","rss..qssrs","ss...tttss"},
  blink  ={"qq...qDqqs","ss...tttts","ss...stsss","rDq..DDqqr","rs...srrss"},
  soft   ={"rq...rqqrs","ts...ttuts","rkj..qkkjr","rki..Dkiis","ss...srsss"},
  bright ={"Dq...qDDss","tu...tuuts","rkj..Dkkij","rki..kiiir","st...sstts"},
  happy  ={"sr...rqqss","tt...uttus","sr...srrss","rDq..DqqDr","st...sttts"},
  warm   ={"rq...qqrrs","st...uutts","rkj..qDkjr","rki..kiijs","ss...strss"},
  wry    ={"sq..sDDqrs","qr...ttuts","sjk..rjkDa","sik..ikkjs","rs...srssr"},
  tender ={"sD..qDqssr","qr...ssuqr","rkj..qDkir","rki..kDiis","rs...rrsst"},
  kind   ={"sD..sqqtrr","qt...tttqr","rkj..rDkjq","rki..kkijs","rs...srrst"},
  down   ={"qq...qDDqr","ts...sttss","rDk..rkDjr","skj..kkijr","rs...rDrrs"},
  shut   ={"rq...qqrrs","ss...tsrss","st...rttts","rDq..Dqqqr","rr...rrsss"},
  regret ={"sD...Dqssr","qt...tsrqr","rDk..qDkjs","skj..rkkir","rr...srqrs"},
  raised ={"qq...rttqs","tu...ttutu","rkj..Dkkir","rki..kiijs","ss...rtsss"},
  arch   ={"rs...uurss","qD...tuttq","sjk..qDkkD","sik..ikkis","rs...rrrss"},
  doubt  ={"st...tqDDs","qD...Dttus","rkj..qkkjD","rki..kkjiq","qs...rrsrs"},
  focus  ={"q....stDqr","sD..sDqtus","rkj..rkkjD","rki..kkiiq","rs...qrrss"},
  reason ={"Dq...DDqrs","ts...tutts","rkj..Dkkjr","rki..kDiis","rt...sttss"},
  unsure ={"sr..sDqssr","qD...ttqqs","sjk..DjkDr","sik..ikkjs","rs...rrsss"},
  away   ={"qr...Dqqss","ss...sttss","sjk..qjDkk","sik..iikkr","rs...srrss"},
  rue    ={".q..qDr..r","qt...tsqqs","sjk..qDkjs","sik..ikijs","ss...srrss"},
  flat   ={"qq...Dqqqr","ss...sttts","rkj..DkkDq","rki..kkiir","rs...rrsst"},
  steady ={"qq...tsDqr","sD...Dqtus","rkj..Dkkjs","rki..kkiis","rs...rssrr"},
  steel  ={"q....tsDDs","tD...Dquts","rkj..kkkDq","rki..kDiis","ss...rrsst"},
  hard   ={"D....uttDq","sD..aDDqts","rkj..rkDDq","rki..kkiiq","qr...qrrss"},
  fierce ={"D....ttuDq","ta...ttDDs","rkj..kDqjr","rki..kiiiD","qr...qqrrs"},
  low    ={"tD...Dqssr","qs...urqqs","rDk..rkDur","skj..qkkir","qr...rrrss"},
  listen ={"qq...qDqrs","ts...sutts","rkj..qkkjD","rki..kDiit","rs...rrsst"},
  watch  ={"qr...qDqss","ss...tuttu","rkj..akkij","rki..kiiis","rs...srrrs"},
  narrow ={"qt...tqDDs","sD...Dqsts","rkj..qkkDr","rki..kkijq","rq...rqrqs"},
  study  ={"qr...sqqDs","sD...Dqtts","rDk..rDkDq","skj..Dkkis","qD...qDrrs"},
  deep   ={"q....tqDqr","sD...DDsts","rDk..qDkDr","skj..jkkir","Dr...rDqrs"},
  catch  ={"sq..sDqtss","qt...sttqs","rkj..Dkkir","rki..kiiit","rs...srsss"},
  grin   ={"rr...qDqrs","st...tutts","rkj..qDkjr","rki..kiits","ss...sttss"},
  laugh  ={"qr...rqqrs","ts...sutts","sD...rDDss","rDq..DttDr","rs...stsss"},
  ease   ={"rr...rqqss","tu...tuttt","rkj..qDkjq","rki..kiijs","ss...tttss"},
  wide   ={"ru...ttuqr","tu...uuuut","rkj..jkkij","rki..jkjis","rs...rqqss"},
  blank  ={"qq...qqqrs","tt...ttutu","sjk..Djkkr","sik..jkiis","ss...rrrss"},
  sidelong={"sD..rDqrrs","qt...uttqs","sjk..qjDka","sik..jikkq","sr...srrrs"},
  sharp  ={"qr...stDDs","tD...Dqtus","rkj..Dkkjq","rki..kiitq","qr...rrsss"},
  hurt   ={".D..tDqtss","qr...ssqrs","sjk..qDkDr","sik..ikkjq","qr...qrqrs"},
  tense  ={"D....tsqDq","sD...sDqst","rkj..rDkDq","rki..kkiiq","qq...rrqss"},
  sorrow ={"sD..tDqsrr","qs...urqqs","rDk..skDqr","skj..Dkkjr","qD...qrrDs"},
  spent  ={"rr...rqqss","st...sttss","rDk..qDkDr","skj..qkkjr","qq...qqrrs"},
  close  ={"q....tqqDs","rD..sDrsss","rs...rrsss","rDq..DDqqr","qr...qrrss"}
}
-- Start one row above the line of the lips. Separate vowels, lip press,
-- corners, and a small breath caught before speaking.
local lips={
  rest  ={".....","qrrq."}, shut={".....","Dqqq."}, thin={".....","rqqrr"},
  part  ={".....",".DDq.",".rs.."}, say={".....","qDDq.",".qr.."},
  round ={".qq..",".aDq.",".qr.."}, open={".qq..","qaaD.",".Drr."},
  light ={"....q","rDDq.",".rs.."}, grin={"....D","qwwD.",".qq.."},
  smile ={"....q","rqqr."}, joy={"q...q",".DDq."}, wry={"....D","qDqr."},
  frown ={".qqq.","q...r"}, sigh={".qq..",".Dqr.",".ss.."},
  tight ={".....","DqqDD"}, hush={".....",".qq.."}, ache={".rq..","qr.rq"},
  tense ={".qqq.","qWWD.",".qq.."}, teeth={"rqqq.","DwwD.",".rr.."},
  breath={".....",".Dq..",".qr.."}, cough={".qDr.",".aDq.",".r..."},
  flat  ={".....","Dqqqr"}, dry={"...q.",".qr.."}, faint={".....","rrr.."}
}

function acting.face(p,x,y,key)
  p.layer("Expression")
  local look,lip=key[1],key[2]
  p.stamp(x-7,y+9,assert(eyes[look],look))
  if look=="raised" or look=="wide" or look=="arch" then
    p.stamp(x-2,y+8,{look=="arch" and "qDD" or "DDq"})
  end
  p.stamp(x-6,y+12,{"..s",".rs","..t"})
  p.stamp(x-5,y+14,assert(lips[lip],lip))
end

-- [eyes, mouth, head dx, head dy, arm key]. The terminal follows the wrist.
-- A lowered head follows the gaze. Shoulders only follow the larger movements.
local keys={
  greet={
    {"open","rest"},{"bright","part",0,-1},{"bright","light",-1,-1},
    {"soft","say",-1,0},{"blink","smile",-1,1},{"soft","rest"}},
  smile={
    {"open","rest"},{"soft","part"},{"warm","light",0,-1},
    {"happy","grin",0,-1},{"warm","joy"},{"warm","smile"}},
  tease={
    {"down","thin",-1,1},{"wry","hush",-1,0},{"wry","say"},
    {"wry","wry",0,-1},{"grin","light",0,-1},{"soft","part"},{"grin","smile"}},
  care={
    {"open","rest"},{"down","thin",-1,1},{"study","part",-2,1},
    {"tender","round",-2,0},{"tender","part",-2,-1},{"kind","say",-1,0},{"kind","hush",-1,0}},
  comfort={
    {"listen","rest"},{"soft","hush",-1,0,1},{"kind","say",-1,0,2},
    {"kind","part",-1,1,3},{"soft","light",-1,1,4},{"blink","smile",-1,1,3},
    {"warm","part",0,0,2},{"soft","smile",0,0,1}},
  sorry={
    {"unsure","part"},{"down","hush",-1,1},{"low","say",-1,2,1},
    {"regret","sigh",-2,2,2},{"shut","hush",-2,2,2},{"tender","part",-1,1,1},{"tender","thin",0,1}},
  ask={
    {"open","rest"},{"blink","hush",0,1},{"raised","part"},
    {"raised","round",-1,-1},{"catch","say",-1,-1},{"raised","rest",-1,0}},
  retort={
    {"flat","thin"},{"arch","part",0,-1},{"arch","say",1,-1},
    {"arch","part",1,0},{"wry","hush",1,0},{"arch","thin"}},
  press={
    {"listen","rest"},{"doubt","hush",-1,0},{"focus","part",-2,0},
    {"focus","open",-2,1},{"narrow","say",-2,1},{"focus","part",-1,0},{"doubt","shut",-1,0}},
  explain={
    {"open","part"},{"reason","say",0,0,1},{"reason","part",0,0,2},
    {"steady","say",0,0,3},{"reason","open",0,-1,4},{"down","hush",0,0,4},
    {"listen","part",0,0,3},{"soft","say",0,1,2},{"open","rest",0,0,1}},
  hesitate={
    {"open","rest"},{"away","part",1,0},{"down","hush",1,1},{"blink","part",0,1},
    {"unsure","sigh"},{"unsure","part",-1,0},{"raised","say",-1,-1},{"unsure","hush"}},
  deflect={
    {"watch","thin"},{"sidelong","hush",1,0},{"shut","thin",1,1},
    {"away","say",1,1},{"away","part",1,0},{"flat","part"},{"sidelong","thin"}},
  resigned={
    {"flat","rest"},{"shut","part",0,1},{"shut","sigh",0,2},
    {"rue","sigh",1,1},{"rue","part",1,0},{"soft","say",0,0},{"rue","dry",0,1}},
  serious={
    {"down","rest",-1,1},{"steady","thin",-1,0},{"steady","part",-1,0},
    {"steady","say",-1,1},{"focus","part",-1,0},{"steady","say"},{"steady","shut"}},
  resolve={
    {"shut","thin",0,1},{"steel","shut"},{"steel","part",-1,-1},
    {"steel","say",-1,0},{"steady","part",-1,1},{"steel","tight",-1,0}},
  warn={
    {"watch","shut"},{"sharp","hush",-1,0,1},{"hard","part",-1,0,2},
    {"hard","say",-1,0,3},{"hard","open",-1,1,4},{"focus","part",-1,1,3},
    {"hard","say",-1,0,2},{"hard","shut",0,0,1}},
  angry={
    {"steady","thin"},{"tense","tight",-1,0,1},{"fierce","teeth",-1,-1,2},
    {"fierce","open",-2,0,3},{"fierce","say",-2,1,4},{"close","tense",-2,1,4},
    {"tense","part",-1,1,3},{"fierce","tight",-1,0,2},{"tense","tight",0,0,1}},
  sad={
    {"down","rest"},{"low","part",0,1},{"shut","thin",0,1},{"low","sigh",-1,1},
    {"low","say",-1,2},{"sorrow","part",-1,2},{"shut","frown",0,2},{"low","ache",0,1}},

  -- Silent reactions. Loops end near the initial attitude and never articulate.
  heed={
    {"open","rest"},{"listen","thin",-1,0},{"blink","thin",-1,0},
    {"soft","thin",-1,1},{"listen","rest"}},
  nod={
    {"listen","rest"},{"soft","thin",-1,1},{"blink","shut",-1,2},
    {"down","thin",-1,1},{"soft","rest"}},
  notice={
    {"open","thin"},{"watch","hush",-1,0},{"watch","thin",-2,-1},
    {"blink","thin",-2,-1},{"narrow","thin",-1,0},{"watch","rest"}},
  examine={
    {"open","rest"},{"down","thin",-1,1},{"study","hush",-2,1},
    {"study","tight",-2,2},{"close","shut",-2,2},{"deep","thin",-1,1},{"down","rest",0,1}},
  ponder={
    {"down","rest"},{"study","thin",0,1,1},{"down","hush",0,1,2},{"shut","thin",0,1,3},
    {"deep","thin",0,1,4},{"study","shut",-1,1,5},{"deep","shut",-1,2,6},
    {"close","thin",-1,2,6},{"narrow","thin",-1,1,6},{"narrow","thin",-1,1,5},
    {"study","thin",-1,1,4},{"down","thin",-1,1,3},{"deep","hush",-1,1,2},
    {"deep","thin",0,1,1},{"study","shut",0,1}},
  unsaid={
    {"open","rest"},{"catch","hush",-1,0},{"catch","part",-1,-1},
    {"catch","breath",-1,0},{"blink","part",0,1},{"down","shut",0,1},{"kind","thin"}},
  amused={
    {"flat","thin"},{"soft","dry",1,0},{"grin","smile",1,-1},
    {"grin","joy",0,-1},{"happy","smile",0,0},{"blink","wry",0,1},{"soft","dry"}},
  cough={
    {"open","thin"},{"bright","smile"},{"grin","joy",0,-1},
    {"laugh","grin",0,-1},{"happy","smile",0,0,1},{"shut","smile",0,0,2},
    {"grin","part",-1,0,3},{"shut","part",-1,1,4},{"close","breath",-1,1,5},
    {"close","cough",-1,2,6},{"shut","part",-1,1,6},{"spent","sigh",0,2,6},
    {"shut","thin",-1,1,5},{"down","thin",0,1,4},{"rue","dry",0,1,3},
    {"away","shut",0,0,2},{"away","thin",1,0,1},{"sidelong","hush"}},
  relief={
    {"unsure","thin"},{"soft","part",0,-1},{"blink","part",0,0},
    {"shut","sigh",0,1},{"ease","smile",0,1},{"warm","dry",0,0},{"soft","hush"}},
  surprise={
    {"open","rest"},{"bright","hush",1,-1},{"wide","round",2,-1},
    {"wide","part",1,-1},{"blink","part",1,0},{"raised","hush",1,0}},
  freeze={
    {"open","rest"},{"watch","shut"},{"blank","hush",1,0},
    {"blink","hush",1,0},{"blank","thin",1,0},{"flat","shut"}},
  awkward={
    {"bright","hush"},{"away","thin",1,0},{"blink","thin",1,1},
    {"sidelong","dry",1,1},{"sidelong","wry",1,0},{"shut","dry",0,1},{"away","hush"}},
  alert={
    {"down","thin",0,1},{"watch","hush"},{"sharp","tight",0,-1},
    {"narrow","shut",-1,-1},{"sharp","shut",-1,0}},
  avert={
    {"steady","thin"},{"blink","thin"},{"sidelong","thin",1,0},
    {"away","tight",1,1},{"down","shut",1,1},{"study","thin",0,1}},
  worry={
    {"soft","rest"},{"down","hush",-1,1},{"tender","thin",-1,1},
    {"hurt","frown",-2,0},{"shut","frown",-1,1},{"hurt","shut",-1,0}},
  simmer={
    {"flat","rest"},{"focus","thin",0,0,1},{"tense","shut",0,1,2},
    {"close","tight",0,1,3},{"tense","tense",-1,1,4},{"hard","thin",-1,0,4},
    {"tense","tight",-1,0,3},{"tense","tight",-1,0,2},{"hard","tight",0,0,1}},
  grief={
    {"kind","thin"},{"hurt","thin",0,1},{"down","ache",0,1},
    {"regret","frown",0,2},{"sorrow","ache",-1,2},{"shut","ache",-1,2},{"sorrow","thin",-1,1}},
  weary={
    {"spent","hush"},{"down","thin",0,1,1},{"blink","part",0,1,2},{"spent","part",0,1,3},
    {"shut","sigh",0,1,4},{"close","thin",0,2,5},{"spent","sigh",0,2,6},
    {"shut","thin",0,2,6},{"close","sigh",0,2,5},{"down","thin",0,1,4},
    {"spent","thin",0,1,3},{"shut","hush",0,1,2},{"flat","rest",0,0,1},{"spent","thin",0,1}}
}

-- Elbow then knuckles. Bring the forearm forward before bending up, with
-- separate arcs to the chin, mouth and temple. Keep the cuff below the eyes.
local arcs={
  ponder={{12,35,7,45},{12,35,2,41},{11,35,-1,36},{10,34,-2,30},{9,33,-3,25},{7,32,-5,22}},
  cough={{12,35,7,45},{11,35,3,42},{10,35,-1,37},{9,34,-3,31},{7,32,-5,25},{5,29,-6,19}},
  weary={{13,35,10,43},{14,34,6,39},{15,32,4,33},{16,30,5,25},{16,27,6,20},{15,24,5,15}},
  sorry={{12,35,6,45},{12,35,2,42}},
  angry={{12,35,8,45},{13,35,5,44},{14,35,4,42},{14,34,3,40}},
  simmer={{12,35,8,45},{12,35,5,44},{12,35,3,42},{13,35,2,40}}
}
local reach={
  comfort={{-14,35,-16,46},{-14,35,-18,44},{-14,34,-21,42},{-15,34,-23,41}},
  explain={{-14,35,-16,45},{-14,35,-19,42},{-15,34,-22,38},{-15,33,-24,34}},
  warn={{-14,35,-17,45},{-15,35,-19,42},{-15,34,-21,38},{-15,33,-22,34}}
}
local function hand(p,action,far)
  local x,y=far[3],far[4]
  p.layer("Far arm")
  if action=="warn" then
    p.stamp(x-4,y-6,{"..kkk",".kttuk",".ksstkk",".ktttsk","kktstsk","kttttsk","ksstsrk",".krssk","..krrk"})
  elseif action=="explain" then
    p.stamp(x-6,y-3,{"kk....kk","ktukkktk",".ksttttk","..ksssrk","...krqqk","....kkk"})
  else
    p.stamp(x-6,y-2,{"...kkkk","kkkttttk","kstssssk",".kkrrrk","...kkk"})
  end
end
function acting.draw(p,action,n,spec,head,torso,arm)
  local sequence=assert(keys[action],action)
  assert(#spec.ms==#sequence,action.." timing")
  local key=sequence[n]
  local dx,dy,k=key[3] or 0,key[4] or 0,key[5]
  local x,y=dx//2,math.floor(dy/2)
  if action=="cough" and n>=3 and n<=5 then y=-1 end
  torso(p,x,y,0)
  head(p,-1+dx,dy,nil,nil,key)
  local far=reach[action] and reach[action][k] or {x-13,35+y,-14,47}
  local near=arcs[action] and arcs[action][k] or {x+12,35+y,11,46}
  arm(p,false,x,y,{far[1],far[2]},{far[3],far[4]})
  if k and reach[action] and k>=3 then hand(p,action,far) end
  arm(p,true,x,y,{near[1],near[2]},{near[3],near[4]})
end
return acting
