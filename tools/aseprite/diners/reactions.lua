-- Each actor chooses the gaze, mouth and posture for five acting beats.
-- A reaction can be reused from a different scene without copying dialogue.
return function(rows)
  return function(act,i)
    local r=assert(rows[act],act)[i]
    return {eyes=r[1],mouth=r[2],nod=r[3],lean=r[4],near=r[5],shift=r[6],turn=r[7]}
  end
end
