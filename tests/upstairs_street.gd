extends "res://assets/maps/diner/entrance_street.gd"

# Wider reverse for the art sheet only. The live camera stays at the counter.
func _draw() -> void:
	rng.seed = 209
	for i in 40:
		box(0,i*3,384,3,Color("191a38").lerp(Color("b87775"),i/40.0).to_html(false))
	box(0,97,384,119,"28273c")
	for i in 22:
		_tower(i*18,rng.randi_range(26,68),19,"34324a",true)
	for x in range(384):
		box(x,102+sin(x*0.024)*6,1,10,"1a1b31")
		box(x,102+sin(x*0.024)*6,1,1,"9b6259")
		if x%13==0:box(x,99+sin(x*0.024)*6,2,6,"19182b")
	for x in [10,54,88,240,274,316]:
		var y: int = 30 if x in [88,240] else 58+x%21
		var wide := 54 if x==88 else 42
		box(x,y,wide,196-y,"413044")
		box(x,y,wide,3,"1e1d31")
		box(x,y,wide,1,"94605d")
		for j in range(y+7,179,29):
			box(x+2,j,wide-5,23,"211f34")
			for k in range(x+5,x+wide-9,10):
				box(k,j+2,8,16,"394456")
				if rng.randf()<0.25:
					box(k,j+2,8,12,"ad6958")
					box(k,j+3,8,2,"e09b66")
				box(k,j+7,8,2,"252135")
				box(k+2,j+2,1,16,"252135")
			box(x,j+22,wide,1,"916057")
			for k in range(x+3,x+wide-3,5):box(k,j+16,1,6,"171829")
			box(x,j+15,wide,1,"13162a")
		pipe(x-2,y+1,4,193-y)
	for x in range(384):
		for y in [8,12]:box(x,y+sin(x*0.012)*15,1,1,"171426")
	box(138,22,102,174,"2a2337")
	box(135,19,108,6,"1b192a")
	box(135,19,108,1,"a77563")
	pipe(138,24,5,169)
	pipe(234,24,5,169)
	glow(187,51,90,64,"f5a15244")
	box(0,194,384,22,"202032")
	for i in 100:
		box(rng.randi_range(1,371),rng.randi_range(195,215),rng.randi_range(2,15),1,"76617155")
	for x in [0,350]:
		box(x,0,34,216,"181627")
		box(x+7,0,10,216,"432937")
		box(x+8,0,1,216,"8d4f44")
	for x in range(0,384,24):
		box(x,0,23,12,"512639")
		box(x,11,23,2,"a75742")
		box(x+2,0,2,11,"7c3a43")
