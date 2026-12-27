extends Control

# Rain belongs to the street side of the title art. Keep the menu in the shadow.
var time := 0.0
var step := -1

func _process(delta: float) -> void:
	time += delta
	var frame := floori(time * 24)
	if frame != step:
		step = frame
		queue_redraw()

func _draw() -> void:
	for i in 128:
		var x := 435 + (i * 193) % 717
		var speed := 8 + (i * 7) % 11
		var y := (i * 137 + step * speed) % 684 - 22
		var alpha := 0.22 if x < 647 else 0.09
		draw_rect(Rect2(x, y, 1 + i % 2, speed - 2), Color(0.74, 0.87, 1, alpha))
	for i in 18:
		var phase := (step + 13 * i) % 47
		if phase >= 8:
			continue
		var x := 464 + (i * 239) % 531
		var y := 523 + (i * 71) % 123
		var light := Color(1, 0.78, 0.48) if x > 650 else Color(0.5, 0.92, 1)
		light.a = 0.54 - phase * 0.06
		draw_rect(Rect2(x - phase, y, phase * 2 + 2, 1), light)
		draw_rect(Rect2(x - phase * 2, y + 2, 3, 2), light)
		draw_rect(Rect2(x + phase * 2, y + 2, 3, 2), light)
