return {
  haulage={{"front","quiet"},{"down","say",1},{"open","short",2,-1,2},{"back","say",0,1,1},{"open","still"}},
  appointment={{"search","quiet"},{"front","short",0,1},{"lift","say",-1,1},{"down","round",1,0,1},{"open","still",1}},
  later={{"down","quiet",1},{"front","round",1,-1},{"search","say",0,-2},{"lift","short",-1,-1,2},{"front","still"}},
  fare={{"open","quiet"},{"search","round",-1},{"front","short",1,-2,1},{"lift","say",-1,0,2},{"pleased","soft"}},
  hope={{"open","quiet"},{"search","still",0,1},{"blink","still",1},{"back","short",0,1},{"front","still",1}},
  tired={{"front","still"},{"open","quiet",1},{"blink","still",1},{"down","quiet",2,-1},{"open","still",0,-1}},
  patience={{"search","still"},{"front","quiet",-1},{"blink","still"},{"front","soft",1,-1},{"pleased","quiet"}},
  leaving={{"front","quiet"},{"open","short",1},{"blink","quiet",1},{"search","quiet",0,-1},{"open","still",1,-1}}
}
