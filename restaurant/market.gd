extends Node2D

const Art = preload("res://assets/maps/district/market_layer.gd")
const LAYERS := ["Hall","Mat","Rice","Tofu","Greens","Fish","Pork","Eggs","Stairs","Stall","Awning","Front"]

var actor := preload("res://restaurant/street_actor.gd").new("seller",preload("res://assets/characters/seller/street.png"))
var _purchased := false

func _ready() -> void:
	actor.scale = Vector2(2,2)
	$Seller.add_child(actor)
	# The empty ledge behind the seller leaves the package visible down to y=218.
	for id in LAYERS:
		if id=="Front":move_child($Seller,-1)
		add_child(Art.new(id))
	add_child(Art.new("Captions"))
	visibility_changed.connect(_on_visibility_changed)

func _on_visibility_changed() -> void:
	_purchased = false
	if is_visible_in_tree():
		actor.play("greet")

# The full-screen panel hides the stall. Group successful purchases into one
# handoff when the last panel closes, including a shortcut from shop to bag.
func record_purchase() -> void:
	_purchased = is_visible_in_tree()

func finish_shopping() -> void:
	if _purchased:
		actor.play("pack")
		_purchased = false
