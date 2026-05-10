extends Control

const CARD_IMAGE_FOLDER := "res://assets/images/卡图"
const CARD_CSV_PATH := "res://assets/csv/CardData.csv"
const SLOT_COUNT := 4

@onready var pageLabel: Label = $Margin/Root/TopBar/PageLabel
@onready var cardRow: HBoxContainer = $Margin/Root/CardRow

var cardRows: Array[Dictionary] = []
var pageIndex: int = 0
var slots: Array[CardEntry] = []


func _ready() -> void:
	for child in cardRow.get_children():
		slots.append(child as CardEntry)
	cardRows = loadCardRowsOrdered(CARD_CSV_PATH)
	refreshPage()


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_A:
			turnPageBy(-1)
		KEY_D:
			turnPageBy(1)


func turnPageBy(delta: int) -> void:
	pageIndex += delta
	refreshPage()
	get_viewport().set_input_as_handled()


func refreshPage() -> void:
	var pageCount: int = maxi(1, int(ceil(cardRows.size() / float(SLOT_COUNT))))
	pageIndex = clampi(pageIndex, 0, pageCount - 1)
	var startIndex: int = pageIndex * SLOT_COUNT
	for slotIndex in SLOT_COUNT:
		var cardIndex: int = startIndex + slotIndex
		if cardIndex < cardRows.size():
			slots[slotIndex].set_card_row(cardRows[cardIndex])
		else:
			slots[slotIndex].set_card_row({} as Dictionary)
	pageLabel.text = "第 %d / %d 页" % [pageIndex + 1, pageCount]


func loadCardRowsOrdered(csvPath: String) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var file := FileAccess.open(csvPath, FileAccess.READ)
	if file == null:
		return rows
	var _header := file.get_line()
	while not file.eof_reached():
		var line: String = file.get_line().strip_edges()
		if line.is_empty():
			continue
		var row := parseCardCsvLine(line)
		if row.is_empty():
			continue
		row["imagePath"] = resolveCardImagePath(str(row["name"]))
		rows.append(row)
	return rows


func resolveCardImagePath(cardName: String) -> String:
	for ext in ["png", "jpg", "jpeg", "webp"]:
		var path := "%s/%s.%s" % [CARD_IMAGE_FOLDER, cardName, ext]
		if FileAccess.file_exists(path):
			return path
	return ""


func parseCardCsvLine(line: String) -> Dictionary:
	var cells: PackedStringArray = line.split(",", true)
	if cells.size() < 8:
		return {}
	var cardName := String(cells[0])
	var quality := String(cells[1])
	var cost := String(cells[2])
	var description: String
	if cells.size() == 8:
		description = String(cells[3])
	else:
		description = ""
		for j in range(3, cells.size() - 4):
			if j > 3:
				description += ","
			description += String(cells[j])
	return {"name": cardName, "quality": quality, "cost": cost, "description": description}
