extends CanvasLayer

@onready var lose_panel: Control = $LosePanel
@onready var win_panel: Control  = $WinPanel

func _ready() -> void:
	add_to_group("game_ui")
	lose_panel.hide()
	win_panel.hide()

	# Buttons and panels must keep responding while the tree is paused
	lose_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	win_panel.process_mode  = Node.PROCESS_MODE_ALWAYS

	# Safely find the buttons in each panel and connect them
	var lose_restart = lose_panel.find_child("RestartButton", true, false)
	var lose_quit    = lose_panel.find_child("QuitButton", true, false)
	var win_restart  = win_panel.find_child("RestartButton", true, false)
	var win_quit     = win_panel.find_child("QuitButton", true, false)

	# Only connect if the button actually exists
	if lose_restart: lose_restart.pressed.connect(_restart)
	if lose_quit:    lose_quit.pressed.connect(_quit)
	if win_restart:  win_restart.pressed.connect(_restart)
	if win_quit:     win_quit.pressed.connect(_quit)

func show_lose() -> void:
	if win_panel.visible:
		return
	lose_panel.show()
	get_tree().paused = true

func show_win() -> void:
	if lose_panel.visible:
		return
	win_panel.show()
	get_tree().paused = true

func _restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _quit() -> void:
	get_tree().quit()
