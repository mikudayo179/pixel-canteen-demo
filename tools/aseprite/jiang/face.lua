-- Authored looking left. Leave a band of skin below the brow and keep the
-- darkest part of the hair clear of the eyes even on lowered poses.
local looks={
  calm   ={"Dqq..qDDqq","stt..tutut","kjr..kkkiq","kir..kkiis","srs..rssst"},
  blink  ={"rqq..rqqqr","stt..tutut","str..sttts","Dqr..Dqqqr","srs..rssst"},
  curious={"Dqr..rqqtt","stt..tuttu","kjr..Dkkij","kir..kkjis","srs..rssst"},
  up     ={"qrt..rqqqs","kji..kkiir","kit..kkjit","srs..rssst","sts..stttt"},
  down   ={"qDr..rDqqq","stt..tuttu","Dkr..Dkkjr","kjr..Dkijt","srr..rrsst"},
  scan   ={"qDr..qDDrr","stt..tuttu","Dkr..qDkkq","kjr..Dkjis","srr..rrsst"},
  soften ={"rqq..rqqrr","stu..ttutt","kjr..qkkjr","kir..Dkiit","srs..rssst"},
  keen   ={"qrq..qDDqq","stt..tuttu","kjr..Dkkij","kir..kkiit","str..rssss"},
  arch   ={"Dqr..ttttr","stt..tuttu","kjr..Dkkij","kir..kkiit","srs..rssst"},
  aside  ={"qrq..rqqDq","stt..ttutu","jkr..jjkkD","ikr..iikks","srs..rssst"},
  bright ={"rqr..rqqrr","stu..uuutu","kjr..kkkij","kir..kkiit","sts..sssrt"},
  tense  ={"qrs..sqqDD","stt..uttus","kjr..DkkDq","kir..kkiit","srr..rrsst"},
  rue    ={"rqD..Dqqrs","stt..ttuts","jkr..qjkkD","ikr..iikks","srs..srsss"},
  start  ={"qrr..ttutt","stu..ttutt","kjr..jkkij","kir..ikkii","srs..ssssr"},
  firm   ={"Dqr..rDqqD","stt..tuttt","kjr..Dkkkq","kir..kkiis","srr..rrsst"},
  worry  ={"rqD..Dqrrs","stt..ttuus","jkr..qkkjr","ikr..kkiit","rrs..rssss"},
  smile  ={"rq...rqqrr","stt..ttutu","str..stuts","Dqr..qDDqq","srs..ssrss"},
  focus  ={"qDr..qDDqr","stt..tuutt","kjr..DkkDq","kir..Dkiis","srs..rrsst"},
  low    ={"sDq..qDqrs","stt..tuttu","Dkr..DqkDq","kjr..qkjis","rrs..rqrrs"},
  side   ={"qqr..rqDDq","stt..ttuttu","jkr..jkkDq","ikr..ikkis","srs..rsrrs"}
}
local mouth={
  rest={".....","rLLq."}, thin={".....","qLLqq"}, part={".....",".DqL.",".rr.."},
  say={".....","qDDLr",".rr.."}, round={".qr..",".DDr.",".rr.."}, ask={".qq..","qDDq.",".rLr."},
  smile={"....L","rLLL."}, tender={"....r","rLLq."}, warm={"....D","qwwL.",".rr.."},
  laugh={"q...D","rIWL.",".qL.."}, small={"...r.",".qL.."}, sip={".qr..",".qD.."},
  rue={"...rL","qLL.."}, press={".....","qDDqq"}, sigh={".....",".qDr.",".rrr."},
  ache={".qLr.","r...r"}, breath={".qr..","qDDq.",".LL.."}, hush={".....",".qLq."}
}
return function(p,x,y,look,lip,sway,bob)
  if look=="pivot" then
    -- The ponytail disappears behind the collar at the midpoint of the turn.
    p.layer("Face")
    p.stamp(x-9,y+4,{
      "..kqrrrrrrrrrrqk","..qrsttttttttsrq","..rsttttuuttttsr",".qrsttttuuttttsrq",
      ".qsttttttttttttsq","qrsttttttttttttsrq","qrtttuttttttutttsq","qrttttttutttttttsq",
      "qrtttttttuttttttsq",".qsrrssttttssrrsq",".kqsttttstttttsqk","..kqsttttttttsqk",
      "...kqssttttssqk",".....qrrssrrq","......kkkkkk"})
    p.layer("Expression")
    p.stamp(x-6,y+8,{"qqqqr...rqqqq","stttt...tttts","rjikD...jikDr","sjikt...jiktq"})
    p.stamp(x-2,y+12,{"..t","..ru",".ssts","rLLLr"})
    p.layer("Hair")
    p.stamp(x-10,y,{
      "......kkkkkkkk","....kkabbbbbbbkk","...kabbcccbbbbbak","..kabbcbcccbbaaaak",
      ".kabbbbaabbccbbabak",".kbbakrsskaabbbbaak","kabaqttstttkaaabbbak","kabqtttttttttkaaabak",
      "kaa..........tttkaak","kaq..............qak","kk................kk","k..................k",
      "k..................k",".k................k",".N................N",".I................I"})
    return
  end
  local dx=x+(sway or 0)
  p.layer("Ponytail")
  p.stamp(dx+6,y+12+(bob or 0),{
    "..kkkkk", ".kabbak", ".kacbbak", "kabcbbak", "kabccbaak",
    "kaabcbabakk","kaabcbabaakk","kaabbabaababk","kabbbaaababak",".kaabaabaabbak",
    ".kaabaabaabbak","..kaabaababbbk","..kaaaabaabbak","...kaaaaaabbak","....kaaababaak",
    ".....kaaabbbak",".......kabbak",".......kaabkk","......kaabkk","......kakk",".....kkk"
  })
  p.layer("Face")
  p.stamp(x-8,y+4,{
    "..kqrrssssrrqkk","..qrstttttssrrqk",".qrsttuuttsssrqk",".qsttuuuutttssrq",
    "krtuuuutttttssrq","kstuuutttttttsrq","kstttttttttttsrq","kstttttutttttsrq",
    "qsttuuttuuuttssq","qrsttttttttttsrq",".qrttttttttssrqk",".krsttttttssrqk",
    "..qrsttttssrqk","...qrsstssrqk","....kqrrrqk",".....kkkkk"
  })
  p.stamp(x+4,y+10,{"..rqq",".qttsq",".qtsrq",".qtrs","..rr","..N","..R"})
  p.layer("Expression")
  p.stamp(x-7,y+8,assert(looks[look],look))
  if look=="arch" or look=="start" then p.stamp(x-2,y+7,{look=="arch" and "qDDq" or "rqqr"}) end
  p.stamp(x-5,y+11,{"..s","s.t","r.s",".su"})
  p.stamp(x-5,y+14,assert(mouth[lip],lip))
  p.layer("Hair")
  p.stamp(x-9,y,{
    "......kkkkkkkk", "....kkabbbbbbbkk","...kabbcccbbbbbak","..kabbcbcccbbaaaak",
    ".kabbbbaabbccbbabak",".kbbakrsskaabbbbaak","kabaqtttttkaaabbbakk","kabrtttttttkaaabbakk",
    "kaq.........kaabaakk","ka...........kaaabkk","kk............ka.akk",
    ".k............ka..kk","..............k...kk","..............k..akk",
    "................kaak","...............kaak","..............kak"
  })
  -- A clean side part, a small stud and a brushed clasp at the nape.
  if p.right then p.stamp(x-4,y+3,{"abbc","kar","r"}) else p.stamp(x+1,y+3,{"ccbb","baa","ka"}) end
  p.stamp(x+9,y+12,{"aMkk","kNRM",".NMq","..ak"})
  p.stamp(x+6,y+15,{"M","I"})
end
