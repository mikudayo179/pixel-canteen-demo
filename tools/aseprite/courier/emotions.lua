return {
  door={{"front","quiet"},{"down","say",1},{"open","short",2,-1,2},{"back","say",0,1,1},{"open","still"}},
  checkpan={{"down","still"},{"open","say",1,-1,2},{"front","round",0,-2,3},{"search","short",0,-2,2},{"open","quiet"}},
  kitchen={{"open","quiet"},{"search","round",-1},{"front","short",1,-2,1},{"lift","say",-1,0,2},{"pleased","soft"}},
  laugh={{"front","still"},{"open","short",1,0,1},{"pleased","say",0,-1,2},{"pleased","grin",1,-1,3},{"front","soft",0,0,1}},
  road={{"search","still"},{"front","quiet",-1},{"blink","still"},{"front","soft",1,-1},{"pleased","quiet"}},
  puzzled={{"search","quiet"},{"open","still",1},{"blink","quiet",2},{"front","still",1,-1},{"open","quiet"}},
  spots={{"lift","quiet"},{"open","still",1},{"blink","quiet",1},{"search","still",0,-2},{"front","quiet",0,-1}},
  over={{"open","quiet"},{"search","still",0,1},{"blink","still",1},{"back","short",0,1},{"front","still",1}}
}
