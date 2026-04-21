extends Node3D

@onready var game_state_label = $Camera3D/game_ui/game_state_label
@onready var bet_label = $Camera3D/game_ui/bet_label

@onready var game_options = $Camera3D/game_ui/game_options
@onready var chip_options = $Camera3D/game_ui/chip_options
@onready var new_game_button = $Camera3D/game_ui/new_game_button

@onready var player_card_stack = $player_card_stack
@onready var dealer_card_stack = $dealer_card_stack

@onready var chips = $Chips

var state = 0

var current_bet = 0;

var dealing_counter = 0;
var dealing_timer = 0.0;
var dealing_timer_max = 0.3;

func _ready() -> void:
	change_state(0)
	

func change_state(new_state):
	state = new_state
	if state == 0:
		player_card_stack.reset()
		dealer_card_stack.reset()
		chips.reset();
		game_state_label.text = "Place your bets"
		chip_options.show()
		game_options.hide()
		new_game_button.hide();
	if state == 1:
		game_state_label.text = "dealing cards..."
		dealing_counter = 0;
		chip_options.hide()
		game_options.hide()
		new_game_button.hide();
	if state == 2:
		if player_card_stack.has_blackjack:
			change_state(3)
		game_state_label.text = "players turn"
		chip_options.hide()
		game_options.show()
		new_game_button.hide();
	if state == 3:
		if player_card_stack.has_blackjack || dealer_card_stack.has_blackjack:
			dealer_card_stack.show_dealer_card()
			change_state(4)
		game_state_label.text = "dealers turn"
		chip_options.hide()
		game_options.hide()
		new_game_button.hide();
	if state == 4:
		var outcome = calculate_winner();
		if outcome == 0:
			game_state_label.text = "PLAYER WINS"
		if outcome == 1:
			game_state_label.text = "DEALER WINS"
		if outcome == 2:
			game_state_label.text = "DRAW"
		chip_options.hide()
		game_options.hide()
		new_game_button.show();

func _process(delta):
	if state == 1:
		dealing_timer += delta;
		if dealing_timer > dealing_timer_max:
			if dealing_counter == 0:
				player_card_stack.add_card(randi_range(0,51))
			if dealing_counter == 1:
				dealer_card_stack.add_card(randi_range(0,51))
			if dealing_counter == 2:
				player_card_stack.add_card(randi_range(0,51))
			if dealing_counter == 3:
				dealer_card_stack.add_card(randi_range(0,51))
			if dealing_counter == 4:
				change_state(2)
			dealing_counter += 1
			dealing_timer = 0
	if state == 3:
		dealing_timer += delta;
		if dealing_timer > dealing_timer_max:
			if !dealer_card_stack.dealer_card_shown:
				dealer_card_stack.show_dealer_card()
			else:
				var true_dealer_value = dealer_card_stack.value
				if dealer_card_stack.has_ace_value:
					if dealer_card_stack.ace_value <= 21:
						true_dealer_value = dealer_card_stack.ace_value
				
				if true_dealer_value < 17:
					dealer_card_stack.add_card(randi_range(0,51))
				else:
					change_state(4)
			dealing_timer = 0

func calculate_winner():
	var true_player_value = player_card_stack.value
	if player_card_stack.has_ace_value and player_card_stack.ace_value <= 21:
		true_player_value = player_card_stack.ace_value

	var true_dealer_value = dealer_card_stack.value
	if dealer_card_stack.has_ace_value and dealer_card_stack.ace_value <= 21:
		true_dealer_value = dealer_card_stack.ace_value

	print("----- RESULTADO FINAL -----")
	print("PLAYER FINAL: " + str(true_player_value))
	print("DEALER FINAL: " + str(true_dealer_value))
	
	var player_bust = true_player_value > 21
	var dealer_bust = true_dealer_value > 21

	# Blackjacks
	if player_card_stack.has_blackjack and !dealer_card_stack.has_blackjack:
		return 0
	if dealer_card_stack.has_blackjack and !player_card_stack.has_blackjack:
		return 1
	if player_card_stack.has_blackjack and dealer_card_stack.has_blackjack:
		return 2

	# Busts
	if dealer_bust and !player_bust:
		return 0
	if player_bust and !dealer_bust:
		return 1
	if player_bust and dealer_bust:
		return 2

	# Comparación normal
	if true_player_value > true_dealer_value:
		return 0
	if true_player_value < true_dealer_value:
		return 1

	return 2


func _on_done_button_pressed() -> void:
	if state == 0 && current_bet > 0:
		change_state(1)


func _on__chip_button_pressed(chip_id) -> void:
	if state == 0:
		chips.add_chip(chip_id)
		current_bet = chips.stack_value
		bet_label.text = "BET : $" + str(current_bet)


func _on_hit_button_pressed() -> void:
	player_card_stack.add_card(randi_range(0,51))


func _on_stand_button_pressed() -> void:
	change_state(3)


func _on_new_game_button_pressed() -> void:
	if state == 4:
		change_state(0)
