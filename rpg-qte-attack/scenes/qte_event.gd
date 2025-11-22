extends Control


var can_qte := true
var searching_reaction_input = false
var bar_tween : Tween

var warrior_tweens := {"0":null,"1":null,"2":null,"3":null,"4":null,"5":null}
var count := 0
var max_count := 5
var searching_warrior_input = false
var bars := []

var tank_count := 0
var required_tank_count := 100000
var active_tank_qte := false

## a bar_travel_time of one would mean the bar takes 1 second to travel the whole bar
func start_reaction_qte(bar_travel_time,block_difficulty,dodge_difficulty):
	if can_qte:
		$reactionContainer.show()
		can_qte = false
		searching_reaction_input = true
		%BlockZone.size.x = block_difficulty
		%DodgeZone.size.x = dodge_difficulty
		%BlockZone.position.x = min(randi_range(100,$reactionContainer.size.x),$reactionContainer.size.x-block_difficulty-dodge_difficulty)
		%DodgeZone.position.x = %BlockZone.position.x + %BlockZone.size.x /2 - %DodgeZone.size.x /2
		if bar_tween: 
			bar_tween.kill()
			bar_tween = null
		var tween = create_tween()
		tween.set_ease(Tween.EASE_OUT)
		tween.tween_property(%Bar,"position:x",%Bar.position.x + $reactionContainer.size.x,bar_travel_time)
		tween.tween_callback(reaction_freeze)
		tween.tween_callback(print.bind("failed"))
		bar_tween = tween

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("other_debug "):
		start_warrior_qte(2,50,4)
	if searching_reaction_input:
		if Input.is_action_just_pressed("debug"):
			if %Bar.position.x >= %DodgeZone.position.x - 2 and %Bar.position.x <= %DodgeZone.position.x + %DodgeZone.size.x + 2:
				print("dodge,swaggier")
			elif %Bar.position.x >= %BlockZone.position.x - 5 and %Bar.position.x <= %BlockZone.position.x + %BlockZone.size.x + 5:
				print("block,swag")
			else:
				print("failed")
			bar_tween.kill()
			reaction_freeze()
	if searching_warrior_input:
		if Input.is_action_just_pressed("debug"):
			if bars[count].position.x >= %WarriorHitZone.position.x - 5 and bars[count].position.x <= %WarriorHitZone.position.x + %WarriorHitZone.size.x + 2:
				print("lezgo")
			else:
				print("failed")
			warrior_tweens[str(count)].kill()
			warrior_freeze()


func reaction_freeze():
	var timer = get_tree().create_timer(0.5)
	timer.timeout.connect(stop_reaction_qte)
func tank_freeze():
	active_tank_qte = false
	var timer = get_tree().create_timer(0.5)
	timer.timeout.connect(stop_tank_qte)

func stop_reaction_qte():
	%Bar.position.x = 0
	can_qte = true
	searching_reaction_input = false
	$reactionContainer.hide()

func stop_tank_qte():
	active_tank_qte = false
	tank_count = 0
	can_qte = true
	$Tank.hide()

func start_tank_qte(required_amount,time_difficulty):
	if can_qte:
		$Tank.show()
		%Tank_ProgressBar.value = 0
		%Tank_ProgressBar.max_value = required_amount
		active_tank_qte = true
		can_qte = false
		tank_count = 0
		required_tank_count = required_amount
		var timer = get_tree().create_timer(time_difficulty)
		timer.timeout.connect(check_tank_victory)

func check_tank_victory():
	if active_tank_qte:
		print("failed")
	tank_freeze()


func _on_tank_pressed() -> void:
	if active_tank_qte:
		tank_count+= 1
		%Tank_ProgressBar.value = tank_count
		if tank_count >= required_tank_count:
			print("Win")
			active_tank_qte = false
			tank_freeze()


func start_warrior_qte(bar_speed,hit_difficulty,number_of_hit):
	if can_qte:
		max_count = number_of_hit
		%WarriorHitZone.position.x = min(randi_range(100,$WarriorContainer.size.x-20),$WarriorContainer.size.x-hit_difficulty)
		$WarriorContainer.show()
		can_qte = false
		searching_warrior_input = true
		%WarriorHitZone.size.x = hit_difficulty
		for i in range(number_of_hit):
			var warrior_bar_instance = preload("res://scenes/warrior_bar.tscn").instantiate()
			$WarriorContainer.add_child(warrior_bar_instance)
			bars.append(warrior_bar_instance)
			if warrior_tweens[str(i)]: 
				warrior_tweens[str(i)].kill()
				warrior_tweens[str(i)] = null
			var tween = create_tween()
			tween.set_ease(Tween.EASE_OUT)
			tween.tween_property(warrior_bar_instance,"position:x",$WarriorContainer.position.x + $WarriorContainer.size.x,bar_speed)
			tween.tween_callback(print.bind("failed"))
			tween.tween_callback(warrior_freeze)
			warrior_tweens[str(i)] = tween
			await get_tree().create_timer(randf_range(0.1,0.4)).timeout 


func warrior_freeze():
	
	count += 1
	if count >= max_count:
		warrior_stop()

func warrior_stop():
	searching_warrior_input = false
	count = 0
	await  get_tree().create_timer(0.5).timeout
	$WarriorContainer.hide()
	for bar in bars:
		bar.queue_free()
	bars.clear()
	can_qte = true
