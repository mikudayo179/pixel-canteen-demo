-- Former duty-room staff. A pressed collar and short clip-on ID stay clear of the hands.
local d={inks={E=0x243143,m=0x394960,g=0x516784,h=0x8298ac,l=0xc7d7d8,
  T=0x292e40,S=0x394158,b=0x29293a,c=0x444259}}
function d.prepare(art)
  art.layers={"Back swing","Far leg","Near leg","Knit","Staff ID","Face","Expression","Hair","Implant","Far arm","Near arm","Terminal"}
end
function d.use(a,c) return c.acting or a=="idle" or a=="walk" or a=="talk" or a=="listen" end
function d.hair(p,x,y)
  p.stamp(x-8,y+2,{"...kaabbbbbbbbakk","..kbbccdcbbbbbbaak",".kbbcbbbbaabbbaak","kbbbbaaaabbbaaaaak","aaakaak..kaaaabbaa","kk.k......kaaaak"})
  p.stamp(x+4,y+8,{"baaak","aak","ak"})
end
function d.shirt(p,x,y,hem)
  p.layer("Knit")
  p.stamp(x-9,y+19,{"..kghqsstsrqmgk","..ghllqrsrqlhhmgk",".mhlillqqllilggmm",
    "mghElillililhEmgmm","mggEhlillilhgEggmm","mggmEhllilhgmEggmm",
    "mggmgEhllhgEmgggmm","mgggmEhllgEmmgggmm","mgggmEglgEmmggggmm","mggggEghEmmmggggmm"})
  p.line("E",x-3,y+28,hem-3,y+47)
  p.line("m",x-2,y+29,hem-2,y+47)
  for j=0,3 do p.dot("h",x-3,y+30+j*5) end
  p.line("E",x+1,y+40,x+6,y+39)
  p.line("h",x+1,y+41,x+6,y+40)
  p.box("E",hem-9,y+46,18,4)
  p.box("m",hem-8,y+46,15,2)
  p.layer("Staff ID")
  p.stamp(x+1,y+24,{"..EE...","..jh...","kEhhEEk","klllllk","kllmmlk","klllllk","kCCmmmk","kkkkkkk"})
end
function d.cuff(p,ex,ey,hx,hy)
  local x,y=(ex+hx*3)//4,(ey+hy*3)//4
  p.line("m",ex,ey,x,y,2)
  p.line("g",ex-1,ey,x-1,y,1)
  p.line("l",x-2,y,x+2,y)
end
return d
