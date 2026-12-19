-- Side-view human at the bar. Coordinates are relative to the actor origin,
-- x grows away from the forward foot. This file contains no art or prop IDs.
-- Reference landmarks: floor 79, seat 51, rail 70, standing crown 1.
-- Return a fresh pose so each actor can change reach, clothing, gesture and
-- timing without modifying another actor's keys.
-- The last full stride ends with the near toe in the air and the other
-- shoe bearing the weight. Keep that support until the palm reaches the
-- stool. Joint coordinates are authored in pixels, not tweened silhouettes.
-- torso x/y, head x, bracing hand x/y, other hand x/y, near knee x/y,
-- near ankle x/y, far knee x/y, far ankle x/y, near sole shape.
local sit={
  {-2,1,-2, -5,46, -6,47,   0,61, 8,73,  -6,61,-4,79,"toe"},
  {-2,1,-2, -2,46, -8,47,   0,61, 7,75,  -6,61,-4,79,"toe"},
  {-1,1,-2,  1,46,-10,47,   0,61, 6,77,  -6,61,-4,79,"roll"},
  {-1,1,-2,  4,47,-11,47,   0,61, 6,79,  -7,61,-4,79},
  {-1,1,-3,  7,47,-12,46,   0,61, 6,79,  -8,61,-4,79},
  {-2,2,-4, 10,48,-13,46,  -1,61, 6,79,  -9,61,-4,79},
  {-2,2,-5, 12,48,-14,45,  -2,60, 6,79, -10,61,-4,79},
  {-3,3,-6, 12,49,-15,44,  -3,60, 6,79, -11,60,-4,79},
  {-3,4,-6, 12,49,-15,43,  -4,59, 6,79, -12,59,-4,79},
  {-3,5,-6, 12,49,-15,43,  -5,58, 6,79, -13,58,-4,79},
  {-2,5,-5, 12,49,-15,43,  -5,57, 6,79, -14,57,-5,78},
  {-2,6,-5, 12,49,-15,43,  -5,56, 6,79, -14,55,-7,76},
  {-1,6,-4, 12,49,-14,43,  -5,56, 6,79, -15,53,-9,74},
  {-1,5,-3, 12,49,-13,43,  -5,56, 6,79, -15,51,-11,72},
  { 0,5,-2, 11,48,-13,43,  -5,55, 6,79, -15,49,-12,71},
  { 0,4,-1, 10,47,-12,43,  -5,55, 6,79, -14,48,-13,70},
  { 0,4, 0,  8,46,-11,43,  -5,54, 5,78, -14,48,-13,70},
  { 0,3, 0,  7,45,-11,43,  -5,53, 4,76, -14,48,-13,70},
  { 0,3, 0,  6,44,-10,43,  -5,52, 2,74, -14,48,-13,70},
  { 0,3, 0,  5,44,-10,43,  -5,51, 0,72, -14,48,-13,70},
  { 0,3, 0,  5,44,-10,43,  -5,50,-1,71, -14,48,-13,70},
  { 0,3, 0,  5,44,-10,43,  -5,50,-2,70, -14,48,-13,70}
}

-- Stand in a different rhythm. Set down the near foot first, lean over
-- the shoes, push from the seat and let the gaze lead the turn to the door.
local rise={
  { 0,3, 0,  5,44,-10,43,  -5,50,-2,70, -14,48,-13,70},
  { 0,3,-1,  7,45,-11,43,  -5,50,-1,71, -14,48,-13,70},
  {-1,4,-2,  9,47,-12,43,  -5,51, 1,73, -14,48,-13,70},
  {-1,4,-3, 11,48,-13,43,  -5,52, 3,75, -14,48,-13,70},
  {-2,5,-4, 12,49,-14,43,  -5,54, 4,77, -14,48,-13,70},
  {-2,5,-5, 12,49,-15,43,  -5,55, 5,79, -14,48,-13,70},
  {-3,6,-6, 12,49,-15,43,  -5,56, 5,79, -14,50,-12,72},
  {-3,6,-6, 12,49,-15,44,  -5,57, 5,79, -13,53,-10,74},
  {-3,5,-6, 12,49,-15,45,  -5,58, 5,79, -12,56, -8,76},
  {-3,4,-5, 12,49,-15,45,  -4,59, 5,79, -11,58, -7,78},
  {-2,3,-4, 12,49,-15,46,  -2,60, 5,79, -10,59, -7,79},
  {-1,2,-2, 12,48,-14,47,   0,60, 5,79,  -9,60, -7,79},
  { 0,1, 0, 11,48,-14,47,   2,60, 5,79,  -8,60, -7,79},
  { 0,0, 1, 10,48,-13,47,   4,60, 5,79,  -7,60, -7,79},
  { 0,0, 1,  9,48,-13,47,   5,60, 5,79,  -6,60, -7,79}
}

local paths={sit=sit,rise=rise}
return function(action,i)
  local f=assert(paths[action][i],"No stool key "..action.." "..i)
  local entering=action=="sit"
  local bend=entering and i or 19-i
  local hip=math.min(49,46+math.max(0,(bend-4)//2))
  local shoulder=math.min(9,bend+5)
  local elbow=math.min(13,(f[4]+f[1]+9)//2+3+math.max(0,bend-15))
  if not entering and i<4 then elbow=13+f[1] end
  return {
    x=f[1], y=f[2], head=f[3], hip=hip, shoulder=shoulder,
    near={hand=f[4],height=f[5],elbow=elbow,knee=f[8],bend=f[9],ankle=f[10],sole=f[11],shoe=f[16]},
    far={hand=f[6],height=f[7],elbow=math.max(f[1]-13,-6-2*bend),knee=f[12],bend=f[13],ankle=f[14],sole=f[15]},
    seated=bend>=11, behind=entering and i<=3, pivot=not entering and i>=14,
    fold=math.min(34,35-f[2]-math.max(0,bend-4)), lean=bend
  }
end
