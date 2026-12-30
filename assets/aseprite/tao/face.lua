-- Authored to the left. The earpiece is on his anatomical left.
local eyes={
  open ={"aabb...baabbb","ttuu...utuvut","qkws...kkkwjr","skjt...jkkwus","rrst...strrss"},
  grin ={"qabb...bbaabq","tuut...utuuut","qkws...kkkwwr","rkjs...jkkwus","rssr...srrsst"},
  down ={"baab...baaaqr","uttt...ttuuut","rkjr...rkkkbr","qkjt...qkkjjr","rrrs...rrssst"},
  blink={"aabb...baabbb","ttuu...utuvut","stts...rtttus","qqqr...qlllqr","rssr...srrsst"},
  squint={"bbbb...aaaaab","ttuu...ttuutr","rllr...rqllqr","qsrs...qsttsr","srrr...srrsst"},
  brow ={"rbba...tuuutt","tttu...uuvuut","qkwr...kkkwjr","rkjr...jkkwus","rrss...strrss"},
  side ={"aabr...baaaqr","tttu...ttuutu","rjka...jkkkbr","sjkr...wjkktr","rrss...ssrsrs"},
  tease={"sqaa...aabqqr","tuuu...ttuuut","qkjs...qkkkjr","rkjr...rkkjts","rssr...srrstr"},
  up   ={"bqqq...brraab","tkjt...rkkjjt","rkwt...kkkwjr","sttt...jtttus","srst...ssrsts"},
  alert={"rqrb...baaqqr","ttut...uuuuvt","wkjt...jkkjwr","jkwt...jkkwwr","rrss...srrsst"},
  low  ={"bbaq...qaabbr","tstt...ttuuut","rkjs...qakkqr","qkjr...rjkkjr","rsrs...rrrsst"},
  kind ={"sqab...baaqqr","utuu...ttuutu","qkwr...qkkkjr","skjr...rkkjts","rsss...srrsts"},
  tired={"baaq...raabbq","tutt...tttutt","qkjr...bakkqr","skjs...rkkjjs","qrsr...rrqrss"},
  wary ={"baaq...qbbaaa","ttst...utuuut","qjkr...rjkkkr","sjkr...sjkkjr","rqqr...ssrrrs"},
  focus={"qaab...baabqr","ttst...tttuut","qkjt...akkjqr","rkjs...rkkjst","rrrr...rssrst"},
  rue  ={"rqbr...bqqqrr","tstu...uuuttu","qjkr...jkkqsr","sjkr...jkkrrt","rqqs...ssrsss"},
  sharp={"aabq...raabab","tttu...sttutt","qkjs...kkkbqr","rkjr...jkkjrs","rrqr...rsssrs"},
  soft ={"rqbq...bqqrrs","ttut...tttutt","qkjt...qkkjsr","skjs...rkkjut","ssrs...srrsst"}
}
local lips={
  rest={"..rrr..","rlllllr","..ssr.."}, smile={"..s..lq","qllllq.","rstut.."},
  open={"qlllllq",".lqssl.","..rrr.."}, grin={"lIIIIIq","qllllq.","..ssr.."},
  talk={".qlllq.","qlllllq",".rsrr.."}, chuckle={"lIIIIIl","qlllllq",".qssl.."},
  part={"..qllq.","rllllr.","..rr..."}, ask={".qlll..",".lllll.","..rlq.."},
  pout={"..qll..",".qlllq.","..ssr.."}, firm={"...qq..","qlllllq",".rrsr.."},
  sip={"..llq..",".qlqr..","..rr..."}, wry={"l...qll","qlllqr.","..ssr.."},
  warm={"q...rlq","rllllr.","..ssr.."}, puff={".rllq..","rllslq.","..rsr.."},
  pause={"..lr...","rllllrq","...rr.."}, sad={".rllll.","rlrrrq.","..ssr.."}
}
return function(p,x,y,look,mouth,lit)
  p.layer("Face")
  p.stamp(x-10,y+3,{
    "...kaqqrrrrrqqqqkk","..krsstttttttssrrqk",".krstuttuuuuutttsrqk",
    ".qrtuuutttttuttssrqk","ksrtuuttuvvuuuttsrqk","krtstttuttuuutttsrqk",
    "krtsttutuuttuttstrrqk","kqsttttuttuutttssqqsrk","qrssttuuttutttsstrsrtk",
    "qrrstuvuttttuttsstrstk","qssrttuuusstttssssrrqk","krsssrrrrsttssssrrqk",
    "kqssrqqqqqrrrtsrrqqk",".qqrsstsstssrtrqqbqk",".kqrssttttsrrrqbbak",
    "..kbqqrrsrqrqqbbak","...kbbqbbbbcbbbak",".....kaababbakk",".......kkkkkk"})
  p.layer("Stubble")
  p.stamp(x-9,y+14,{
    ".bqqbqbbqbqr..q.b.a","q..q...q..qq.r.b.q","..qr.....r..b.q.ba","ab..s...r..q.bqba",
    ".bcqbbqbrqcbqbca","..abbabcbaabbba","....aqabaaba"})
  p.layer("Expression")
  p.stamp(x-9,y+8,assert(eyes[look],look))
  if look=="brow" or look=="alert" then p.stamp(x-2,y+7,{"baabb"}) end
  -- Smile creases, nose and broad upper lip.
  p.stamp(x-7,y+10,{"..sut","..tvu","suvvu","rrssrq.","..qq."})
  p.stamp(x+4,y+10,{"rsq",".qrs","rs",".r."})
  p.stamp(x-7,y+15,assert(lips[mouth],mouth))
  p.layer("Hair")
  p.stamp(x-10,y,{
    ".....kkkk.kkk.kk","...kkcbbbkcbakabkk","..kabebbadbbbbcbabk",
    ".kabccbbabbacbbccabkk","kacbbabbbbadbbabbbabk","kabbaabbabbabbcbaaabk",
    "kbaqrrsttsrrqbacdedcbk","ka..sttuuutt..kabcdbak","kq............qacdebak",
    "k..............qacebck","................qbbcqk","................qaacqk",
    "................qabq.k","................qab..k",".................q..ak"})
  p.stamp(x+6,y+10,{"..qqq",".qstsq","qtuusq","qtrsrq",".rsrrq","..rqq","..qq"})
  if not p.right then
    p.layer("Receiver")
    p.stamp(x+9,y+8,{"..kkk",".kZMZk","kYXYXk","kXMZXk",".kZXXk",".kgok","..kkk","..kk"})
    if lit then p.layer("Signal") p.stamp(x+11,y+10,{lit==1 and "JJ" or "KKK",lit==1 and ".J" or "JKJ"}) end
  end
end
