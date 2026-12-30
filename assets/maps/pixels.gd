extends Node2D

# One logical pixel spans three pixels at the reference window size.
const DARK := "191826"
static var haze: Texture2D

func box(x: float, y: float, w: float, h: float, ink: String) -> void:
	draw_rect(Rect2(roundf(x), roundf(y), roundf(w), roundf(h)), Color(ink))

func cut(x: int, y: int, w: int, h: int, ink: String, corner := 1) -> void:
	box(x, y + corner, w, h - corner * 2, ink)
	box(x + corner, y, w - corner * 2, corner, ink)
	box(x + corner, y + h - corner, w - corner * 2, corner, ink)

func pipe(x: int, y: int, w: int, h: int) -> void:
	box(x, y, w, h, DARK)
	box(x + 1, y + 1, w - 2, h - 2, "4a4351")
	if h > w:
		box(x + 1, y + 1, 1, h - 2, "8f7880")
		for a in range(y + 8, y + h, 23):
			box(x - 1, a, w + 2, 4, "231f30")
			box(x - 1, a, w + 2, 1, "ae8176")
	else:
		box(x + 1, y + 1, w - 2, 1, "927670")
		for a in range(x + 5, x + w, 35):
			box(a, y - 1, 4, h + 2, "251e2b")
			box(a, y - 1, 1, h + 2, "9e7362")

func glow(x: float, y: float, w: float, h: float, color: String) -> void:
	if not haze:
		var gradient := Gradient.new()
		gradient.offsets = PackedFloat32Array([0.0, 0.36, 1.0])
		gradient.colors = PackedColorArray([Color.WHITE, Color(1,1,1,0.4), Color(1,1,1,0)])
		var texture := GradientTexture2D.new()
		texture.width = 128
		texture.height = 128
		texture.fill = GradientTexture2D.FILL_RADIAL
		texture.fill_from = Vector2(0.5,0.5)
		texture.fill_to = Vector2(1,0.5)
		texture.gradient = gradient
		haze = texture
	draw_texture_rect(haze, Rect2(x - w, y - h, w * 2, h * 2), false, Color(color))
