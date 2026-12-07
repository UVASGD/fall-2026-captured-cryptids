extends Node2D

const FIRST_PAGE := 0
const LAST_PAGE := 9

# Which creature unlocks the image on each page (by page index).
# Add entries here as you add more creatures/artifacts.
const PAGE_CREATURES := {
	0: "deer",
	1: "owl",
	2: "palemoth",
	3: "blackwalnut",
	4: "flytrap",
}

# Which collected artifact unlocks the image on each page (by page index).
const PAGE_ARTIFACTS := {
	5: "AudioRecorder",
	6: "Lighter",
	7: "BearCan",
	8: "Polaroid",
	9: "Map",
}

var current_page := -1
var pages: Array[Control] = []

@onready var journal_background: Sprite2D = $JournalBackground
@onready var table_of_contents: Control = $TableOfContents
@onready var page_traversal: Control = $PageTraversal
@onready var right_box: Sprite2D = $PageTraversal/GreyBackground2
@onready var right_border: Sprite2D = $PageTraversal/WideJournalBorder
@onready var previous_button: BaseButton = $PageTraversal/Before
@onready var next_button: BaseButton = $PageTraversal/Next

func _ready() -> void:
	pages.assign([
		$AnimalPage1, $AnimalPage2, $AnimalPage3,
		$AnimalPage4, $AnimalPage5,
		$ArtifactPage1, $ArtifactPage2, $ArtifactPage3,
		$ArtifactPage4, $ArtifactPage5,
	])
	journal_background.show()
	show_table_of_contents()

func show_table_of_contents() -> void:
	_hide_all_pages()
	table_of_contents.show()
	page_traversal.hide()
	$NoInfo.hide()

func show_page(page_index: int) -> void:
	_hide_all_pages()
	current_page = page_index
	var page := pages[current_page]
	page.show()
	for label: RichTextLabel in page.find_children("*Text", "RichTextLabel"):
		label.scroll_to_line(0) # start each page at the top

	var image := page.get_node_or_null("ShowImage" + str(page_index + 1))
	if image:
		var unlocked := _is_page_unlocked(page_index)
		image.visible = true
		for child in image.get_children():
			# Animal descriptions are readable before capture; pictures and artifact lore are not.
			child.visible = unlocked or (PAGE_CREATURES.has(page_index) and child is RichTextLabel)

	# Artifact pages only use the left box.
	var is_artifact := PAGE_ARTIFACTS.has(page_index)
	right_box.visible = not is_artifact
	right_border.visible = not is_artifact

	table_of_contents.hide()
	page_traversal.show()

func _is_page_unlocked(page_index: int) -> bool:
	if PAGE_ARTIFACTS.has(page_index):
		return GameManager.recorded_artifacts.has(PAGE_ARTIFACTS[page_index])
	if not PAGE_CREATURES.has(page_index):
		return false
	return GameManager.recorded_cryptids.has(PAGE_CREATURES[page_index])

func _hide_all_pages() -> void:
	for page in pages:
		page.hide()

func _on_back_button_pressed() -> void:
	show_table_of_contents()

func _on_before_pressed() -> void:
	if current_page > FIRST_PAGE:
		show_page(current_page - 1)
		Sfx.play(self, Sfx.PAGE_TURN)

func _on_next_pressed() -> void:
	if current_page < LAST_PAGE:
		show_page(current_page + 1)
		Sfx.play(self, Sfx.PAGE_TURN)

# Table of contents buttons
func _on_animal_1_pressed() -> void: show_page(0)
func _on_animal_2_pressed() -> void: show_page(1)
func _on_animal_3_pressed() -> void: show_page(2)
func _on_animal_4_pressed() -> void: show_page(3)
func _on_animal_5_pressed() -> void: show_page(4)
func _on_artifacts_1_pressed() -> void: show_page(5)
func _on_artifacts_2_pressed() -> void: show_page(6)
func _on_artifacts_3_pressed() -> void: show_page(7)
func _on_artifacts_4_pressed() -> void: show_page(8)
func _on_artifacts_5_pressed() -> void: show_page(9)

# Tabs
func _on_artifacts_tab_pressed() -> void:
	show_page(5)
	Sfx.play(self, Sfx.PAGE_TURN)

func _on_animal_tab_pressed() -> void:
	show_page(0)
	Sfx.play(self, Sfx.PAGE_TURN)
