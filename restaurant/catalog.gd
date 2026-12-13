extends RefCounted

const DATA_PATH := "res://restaurant/catalog.json"
const STATION_NAMES := {"wok": "炒锅", "grill": "烤炉 / 冷盘台", "pot": "汤锅", "prep": "冷拌台"}

var ingredients: Dictionary = {}
var recipes: Dictionary = {}
var _icons: Dictionary = {}

func _init() -> void:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
	if not raw is Dictionary:
		push_error("食材与食谱配置无法读取：" + DATA_PATH)
		return
	for entry: Dictionary in raw.get("ingredients", []):
		ingredients[str(entry["id"])] = entry
	for entry: Dictionary in raw.get("recipes", []):
		recipes[str(entry["id"])] = entry

func cost(id: String, extra: String = "") -> Dictionary:
	if not recipes.has(id) or (not extra.is_empty() and not ingredients.has(extra)):
		return {}
	var required: Dictionary = recipes[id]["ingredients"].duplicate()
	if not extra.is_empty():
		required[extra] = int(required.get(extra, 0)) + 1
	return required

func meal(id: String, extra: String, quality: int) -> Dictionary:
	if not recipes.has(id) or (not extra.is_empty() and not ingredients.has(extra)):
		return {}
	var recipe: Dictionary = recipes[id]
	var tags: Array = recipe["tags"].duplicate()
	if not extra.is_empty():
		for tag: String in ingredients[extra]["tags"]:
			if not tags.has(tag):
				tags.append(tag)
	# 荤食和辛辣食材会改变原菜的素食或清淡口味。
	if tags.has("荤食"):
		tags.erase("素食")
	if tags.has("辛辣"):
		tags.erase("清淡")
	var display_name: String = str(recipe["name"])
	if not extra.is_empty():
		display_name += "＋" + str(ingredients[extra]["name"])
	return {"id": id, "name": display_name, "tags": tags, "price": int(recipe["price"]),
			"quality": clampi(quality, 0, 100), "extra": extra}

func icon(id: String) -> Texture2D:
	if _icons.has(id):
		return _icons[id]
	var info: Dictionary = ingredients.get(id, recipes.get(id, {}))
	if info.is_empty():
		return null
	var image := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	var base := Color.from_string("#" + str(info["color"]), Color.WHITE)
	var ink := Color("#302631")
	var shine := base.lightened(0.30)
	var shade := base.darkened(0.29)
	# Grids preserve crisp silhouettes as the same icon is scaled in shop and recipe UI.
	var masks := {
		"grain": ["  xxxx  "," xxxxxx ","xxxxxxxx","xxxxxxxx"," xxxxxx ","  xxxx  "],
		"egg": ["   xx   ","  xxxx  "," xxxxxx "," xxxxxx ","xxxxxxxx","xxxxxxxx"," xxxxxx "],
		"meat": ["   xxxx "," xxxxxxx","xxxxxxxx","xxxxxxxx","xxxxxx  "," xxxx   "],
		"fish": [" xxxxx  ","xxxxxxx ","xxxxxxxx","xxxxxxxx","xxxxxxx "," xxxxx  "],
		"leaf": ["     xxx","   xxxxx"," xxxxxxx","xxxxxxxx","xxxxxx  ","xxxxx   ","xx      "],
		"mushroom": ["  xxxx  "," xxxxxx ","xxxxxxxx","xxxxxxxx","  xxxx  ","   xx   ","   xx   "],
		"cube": [" xxxxxx ","xxxxxxxx","xxxxxxxx","xxxxxxxx","xxxxxxxx","xxxxxxxx"," xxxxxx "],
		"chili": ["     xx ","    xxx ","   xxxx ","  xxxx  "," xxxxx  ","xxxxx   ","xxx     "],
		"bottle": ["  xxxx  ","   xx   ","  xxxx  "," xxxxxx "," xxxxxx "," xxxxxx "," xxxxxx "],
		"bowl": ["xxxxxxxx","xxxxxxxx","xxxxxxxx"," xxxxxx ","  xxxx  "],
		"plate": ["  xxxx  ","xxxxxxxx","xxxxxxxx","xxxxxxxx","  xxxx  "],
		"rice_dish": ["  xxxx  "," xxxxxx ","xxxxxxxx","xxxxxxxx"," xxxxxx "]
	}
	var mask: Array = masks.get(str(info["shape"]), masks["cube"])
	for y in range(mask.size()):
		var row: String = mask[y]
		for x in range(row.length()):
			if row[x] != "x":
				continue
			var edge: bool = x == 0 or x == row.length() - 1 or y == 0 or y == mask.size() - 1
			if not edge:
				edge = row[x - 1] != "x" or row[x + 1] != "x" or mask[y - 1][x] != "x" or mask[y + 1][x] != "x"
			var pixel: Color = ink if edge else (shine if y < 3 else (shade if y > 4 else base))
			image.fill_rect(Rect2i(x * 2, 8 - mask.size() + y * 2, 2, 2), pixel)
	var texture := ImageTexture.create_from_image(image)
	_icons[id] = texture
	return texture
