class_name CardEntry
extends Control

const FRAME_FOLDER := "res://assets/images/卡框"
const FRAME_TOP := "res://assets/images/卡框/top.png"
const FRAME_TOP_LEFT := "res://assets/images/卡框/topleft.png"
const DIGIT_FOLDER := "res://assets/images/数字"

@onready var frameBody: TextureRect = $FrameBody
@onready var frameTop: TextureRect = $FrameTop
@onready var frameTopLeft: TextureRect = $FrameTopLeft
@onready var imageRect: TextureRect = $Image
@onready var costBox: Control = $CostBox
@onready var costRow: HBoxContainer = $CostBox/CostRow
@onready var nameLabel: Label = $NameLabel
@onready var descriptionLabel: Label = $DescriptionLabel


func _ready() -> void:
	_sync_cost_box_from_rect()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and is_node_ready():
		_sync_cost_box_from_rect()


func _sync_cost_box_from_rect() -> void:
	var r := costBox.get_rect().size
	if r.x >= 1.0 and r.y >= 1.0:
		costBox.custom_minimum_size = r


func set_card_row(row: Dictionary) -> void:
	if row.is_empty():
		clear()
		return
	var imagePath: String = str(row.get("imagePath", ""))
	if imagePath.is_empty():
		imageRect.texture = null
	else:
		var art: Texture2D = load(imagePath) as Texture2D
		imageRect.texture = art
	nameLabel.text = str(row.get("name", ""))
	descriptionLabel.text = str(row.get("description", "")).replace("/", "\n")
	call_deferred("setCostDigits", str(row.get("cost", "")))
	var quality := str(row.get("quality", "a")).to_lower()
	frameBody.texture = load("%s/%s.png" % [FRAME_FOLDER, quality]) as Texture2D
	frameTop.texture = load(FRAME_TOP) as Texture2D
	frameTopLeft.texture = load(FRAME_TOP_LEFT) as Texture2D
	show()


func clearCostDigits() -> void:
	var oldDigits := costRow.get_children()
	for child in oldDigits:
		costRow.remove_child(child)
		child.free()


func setCostDigits(costText: String) -> void:
	_sync_cost_box_from_rect()
	clearCostDigits()
	var digits := _cost_digit_chars(costText)
	var box := _cost_grid_size()
	if box.y < 1.0:
		box.y = 1.0
	var sep: float = float(costRow.get_theme_constant("separation"))
	var n: int = digits.size()
	if n < 1:
		return
	var inner_w: float = box.x - sep * float(maxi(n - 1, 0))
	var cell_w: float = inner_w / float(n)
	if cell_w < 1.0:
		cell_w = 1.0
	for i in range(n):
		var digitRect := TextureRect.new()
		digitRect.texture = load("%s/%s.png" % [DIGIT_FOLDER, digits[i]]) as Texture2D
		digitRect.custom_minimum_size = Vector2(cell_w, box.y)
		digitRect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		digitRect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		digitRect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		costRow.add_child(digitRect)


func _cost_grid_size() -> Vector2:
	var ms := costBox.custom_minimum_size
	if ms.x >= 1.0 and ms.y >= 1.0:
		return ms
	var sz := costBox.size
	if sz.x >= 1.0 and sz.y >= 1.0:
		return sz
	var r := costBox.get_rect().size
	if r.x >= 1.0 and r.y >= 1.0:
		return r
	return Vector2(73, 36)


func _cost_digit_chars(costText: String) -> PackedStringArray:
	var out := PackedStringArray()
	for ch in str(costText):
		if ch >= "0" and ch <= "9":
			out.append(ch)
	if out.is_empty():
		out.append("0")
	return out


func clear() -> void:
	frameBody.texture = null
	frameTop.texture = null
	frameTopLeft.texture = null
	imageRect.texture = null
	clearCostDigits()
	nameLabel.text = ""
	descriptionLabel.text = ""
	hide()
