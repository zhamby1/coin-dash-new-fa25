extends Node
@export var coin_scene : PackedScene
@export var powerup_scene : PackedScene
@export var playtime = 30
var level = 1
var score = 0
var time_left = 0
var screensize = Vector2.ZERO
var playing = false

#_ready function loads once and then is done..
func _ready():
	screensize = get_viewport().get_visible_rect().size
	$Player.screensize = screensize
	$Player.hide()
	
	
#we are going to have a menu, thus we need a function that says what to do when we start a new game
func new_game():
	playing = true
	level = 1
	score = 0
	time_left = playtime
	$Player.start()
	$Player.show()
	$GameTimer.start()
	spawn_coins()

func spawn_coins():
	$LevelSound.play()
	#spawn coins is going to have as many coins on screen that equal level + 4
	for i in level + 4:
		#instantiate in this case basically means to spawn on screen
		var c = coin_scene.instantiate()
		#add coin as a child to the main scene
		add_child(c)
		c.screensize = screensize
		c.position = Vector2(randi_range(0,screensize.x),randi_range(0,screensize.y))
		
#we can transition levels without having to make new scenes by checking when all the coins have been picked up and increase the value of levels and timeleft
func _process(_delta):
	if playing and get_tree().get_nodes_in_group("coins").size() == 0:
		level += 1
		time_left += 5
		spawn_coins()
		$PowerupTimer.wait_time = randf_range(5, 10)
		$PowerupTimer.start()
	
	
	
	


func _on_game_timer_timeout():
	time_left -= 1
	$HUD.update_timer(time_left)
	if time_left <= 0:
		game_over()
		

	


func _on_player_hurt():
	game_over()
	

func _on_player_pickup(type):
	match type:
		"coin":
			$CoinSound.play()
			score += 1
			$HUD.update_score(score)
		"powerup":
			$PowerUpSound.play()
			time_left += 5
			$HUD.update_timer(time_left)
	
func game_over():
	$EndSound.play()
	playing = false
	$GameTimer.stop()
	get_tree().call_group("coins", "queue_free")
	$HUD.show_game_over()
	$Player.die()


func _on_hud_start_game():
	new_game()
	$HUD.update_score(score)
	$HUD.update_timer(time_left)


func _on_powerup_timer_timeout():
	var p = powerup_scene.instantiate()
	add_child(p)
	p.screensize = screensize
	p.position = Vector2(randi_range(0,screensize.x),randi_range(0,screensize.y))
