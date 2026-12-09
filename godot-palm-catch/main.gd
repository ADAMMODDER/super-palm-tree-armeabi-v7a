extends Node2D

# Palm Catch: catch the falling coconuts with the basket.
# Controls: Left / Right arrows to move, Enter to restart after game over.

const SCREEN_W := 800.0
const SCREEN_H := 600.0
const SAND_H := 40.0
const BASKET_W := 110.0
const BASKET_H := 20.0
const BASKET_Y := SCREEN_H - 60.0
const PLAYER_SPEED := 420.0
const COCONUT_R := 12.0
const START_SPEED := 160.0
const MAX_LIVES := 3

var player_x := SCREEN_W / 2.0
var coconuts := []  # each entry is a Vector2 position
var fall_speed := START_SPEED
var spawn_timer := 0.0
var score := 0
var lives := MAX_LIVES
var game_over := false
var label: Label


func _ready() -> void:
	randomize()
	label = Label.new()
	label.rect_position = Vector2(12, 10)
	add_child(label)
	_update_label()


func _process(delta: float) -> void:
	if game_over:
		if Input.is_action_just_pressed("ui_accept"):
			_restart()
		update()
		return

	_move_basket(delta)
	_spawn_coconuts(delta)
	_move_coconuts(delta)
	_update_label()
	update()


func _move_basket(delta: float) -> void:
	var dir := 0.0
	if Input.is_action_pressed("ui_left"):
		dir -= 1.0
	if Input.is_action_pressed("ui_right"):
		dir += 1.0
	player_x = clamp(player_x + dir * PLAYER_SPEED * delta, BASKET_W / 2.0, SCREEN_W - BASKET_W / 2.0)


func _spawn_coconuts(delta: float) -> void:
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		coconuts.append(Vector2(rand_range(COCONUT_R, SCREEN_W - COCONUT_R), -COCONUT_R))
		spawn_timer = rand_range(0.5, 1.2)


func _move_coconuts(delta: float) -> void:
	var i := coconuts.size() - 1
	while i >= 0:
		var c: Vector2 = coconuts[i]
		c.y += fall_speed * delta
		coconuts[i] = c

		var caught := c.y >= BASKET_Y - COCONUT_R and c.y <= BASKET_Y + BASKET_H \
			and abs(c.x - player_x) <= BASKET_W / 2.0 + COCONUT_R
		if caught:
			coconuts.remove(i)
			score += 1
			fall_speed = START_SPEED + (score / 5) * 12.0
		elif c.y >= SCREEN_H - SAND_H:
			coconuts.remove(i)
			lives -= 1
			if lives <= 0:
				lives = 0
				game_over = true
				break
		i -= 1


func _restart() -> void:
	coconuts.clear()
	fall_speed = START_SPEED
	spawn_timer = 0.0
	score = 0
	lives = MAX_LIVES
	player_x = SCREEN_W / 2.0
	game_over = false


func _update_label() -> void:
	label.text = "Puntos: %d    Vidas: %d" % [score, lives]
	if game_over:
		label.text += "\n\nJUEGO TERMINADO - pulsa Enter para reiniciar"


func _draw() -> void:
	# Sky, sand and a palm tree
	draw_rect(Rect2(0, 0, SCREEN_W, SCREEN_H), Color("#8fd3f4"))
	draw_rect(Rect2(0, SCREEN_H - SAND_H, SCREEN_W, SAND_H), Color("#e0c27a"))
	draw_rect(Rect2(40, 300, 16, SCREEN_H - SAND_H - 300), Color("#6d4c2a"))
	draw_circle(Vector2(48, 290), 46, Color("#2e7d32"))
	draw_circle(Vector2(20, 280), 30, Color("#388e3c"))
	draw_circle(Vector2(76, 280), 30, Color("#388e3c"))

	# Basket
	draw_rect(Rect2(player_x - BASKET_W / 2.0, BASKET_Y, BASKET_W, BASKET_H), Color("#8d5a2b"))
	draw_rect(Rect2(player_x - BASKET_W / 2.0, BASKET_Y - 6, BASKET_W, 6), Color("#a9743f"))

	# Coconuts
	for c in coconuts:
		draw_circle(c, COCONUT_R, Color("#5d4037"))
		draw_circle(c + Vector2(-4, -4), 3, Color("#8d6e63"))

	if game_over:
		draw_rect(Rect2(0, 0, SCREEN_W, SCREEN_H), Color(0, 0, 0, 0.35))
