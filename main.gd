extends Node2D

var score: int = 0
var lives: int = 3
var game_over: bool = false

var player_pos: Vector2 = Vector2(400, 540)
var player_size: Vector2 = Vector2(110, 24)
var player_speed: float = 550.0

var items: Array = []
var spawn_timer: float = 0.0
var spawn_interval: float = 0.75

func _ready() -> void:
	randomize()

func _process(delta: float) -> void:
	if game_over:
		if Input.is_action_just_pressed("ui_accept"):
			reset_game()
		queue_redraw()
		return

	# Управление игроком (Стрелки или A/D)
	var dir := 0.0
	if Input.is_action_pressed("ui_left") or Input.is_key_pressed(KEY_A):
		dir -= 1.0
	if Input.is_action_pressed("ui_right") or Input.is_key_pressed(KEY_D):
		dir += 1.0

	player_pos.x += dir * player_speed * delta
	player_pos.x = clamp(player_pos.x, player_size.x / 2.0, 800.0 - player_size.x / 2.0)

	# Спавн падающих объектов
	spawn_timer += delta
	if spawn_timer >= spawn_interval:
		spawn_timer = 0.0
		spawn_item()
		spawn_interval = max(0.3, spawn_interval - 0.005)

	# Движение объектов и проверка столкновений
	var player_rect := Rect2(player_pos - player_size / 2.0, player_size)

	for i in range(items.size() - 1, -1, -1):
		var item: Dictionary = items[i]
		item["pos"].y += item["speed"] * delta

		var item_rect := Rect2(item["pos"] - Vector2(16, 16), Vector2(32, 32))

		if player_rect.intersects(item_rect):
			if item["type"] == "python":
				score += 10
			else:
				lives -= 1
				if lives <= 0:
					game_over = true
			items.remove_at(i)
		elif item["pos"].y > 620.0:
			items.remove_at(i)

	queue_redraw()

func spawn_item() -> void:
	var is_bug := randf() < 0.32
	items.append({
		"pos": Vector2(randf_range(30.0, 770.0), -20.0),
		"speed": randf_range(240.0, 420.0),
		"type": "bug" if is_bug else "python"
	})

func reset_game() -> void:
	score = 0
	lives = 3
	game_over = false
	items.clear()
	spawn_interval = 0.75
	player_pos = Vector2(400, 540)

func _draw() -> void:
	# Фон
	draw_rect(Rect2(0, 0, 800, 600), Color(0.11, 0.13, 0.17))

	# Платформа игрока
	var p_rect := Rect2(player_pos - player_size / 2.0, player_size)
	draw_rect(p_rect, Color(0.22, 0.56, 0.88))

	# Падающие объекты (Зеленый круг = Python, Красный квадрат = Баг)
	for item in items:
		if item["type"] == "python":
			draw_circle(item["pos"], 16.0, Color(0.25, 0.82, 0.45))
			draw_circle(item["pos"] + Vector2(-4, -4), 4.0, Color(1.0, 0.85, 0.2))
		else:
			var b_rect := Rect2(item["pos"] - Vector2(15, 15), Vector2(30, 30))
			draw_rect(b_rect, Color(0.92, 0.25, 0.25))

	# Интерфейс (Счет и жизни)
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(20, 36), "Score: " + str(score), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color.WHITE)
	draw_string(font, Vector2(660, 36), "Lives: " + str(lives), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(1.0, 0.4, 0.4))

	# Экран Game Over
	if game_over:
		draw_rect(Rect2(0, 0, 800, 600), Color(0, 0, 0, 0.65))
		draw_string(font, Vector2(280, 270), "GAME OVER", HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color(1.0, 0.3, 0.3))
		draw_string(font, Vector2(230, 320), "Press SPACE or ENTER to restart", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)
