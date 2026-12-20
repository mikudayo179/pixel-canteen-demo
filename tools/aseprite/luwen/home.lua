local base=dofile(app.params.character.."/side.lua")
return {
  layers={"Back swing","Far leg","Near leg","Knit","Face","Expression","Hair","Implant","Far arm","Near arm","Terminal"},
  order={"idle","walk","inspect","inspect_photo","use_pc"},
  draw=function(p,...)
    p.casual=true
    base.draw(p,...)
  end
}
