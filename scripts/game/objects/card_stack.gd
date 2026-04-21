extends Node3D

var card_scene = preload("res://scenes/game/objects/card.tscn")

var current_x_offset = 0.0;
var x_step = 2.7

var amount_of_cards = 0

var value = 0
var ace_value = 0
var has_ace_value = false
var has_blackjack = false

var dealer_card_shown = false;

@export var is_dealer = true

#------------------------------------------------------------------
#_ready ye _input muestran ejemplo de cartas presionando espacio
#func _ready():
	#add_card(randi_range(0,51))
#
#func _input(event):
	#if event.is_action_pressed("ui_accept"):
		#add_card(randi_range(0,51));
		#show_dealer_card()
#------------------------------------------------------------------
func add_card(id):
	var new_card = card_scene.instantiate()
	new_card.transform.origin.x = current_x_offset
	if is_dealer && amount_of_cards == 0:
		new_card.rotation.z = deg_to_rad(180)
	
	current_x_offset += x_step
	$cards.add_child(new_card)
	new_card.set_card(id)
	$cards.transform.origin.x = -(current_x_offset-x_step)/2
	
	amount_of_cards += 1
	
	calculate_value();

func show_dealer_card():
	if is_dealer:
		$cards.get_child(0).rotation.z = 0
		dealer_card_shown = true

func calculate_value():
	var total_value = 0
	var ace_count = 0

	for card in $cards.get_children():
		var card_value = card.id % 13

		if card_value == 0:
			total_value += 1
			ace_count += 1
		elif card_value >= 10:
			total_value += 10
		else:
			total_value += card_value + 1

	var final_value = total_value
	
	while ace_count > 0 and final_value + 10 <= 21:
		final_value += 10
		ace_count -= 1

	value = total_value
	ace_value = final_value
	has_ace_value = final_value != total_value

	has_blackjack = false
	if amount_of_cards == 2 and final_value == 21:
		has_blackjack = true

	if !is_dealer:
		if has_ace_value:
			print("PLAYER: " + str(value) + "/" + str(ace_value))
		else:
			print("PLAYER: " + str(value))
	else:
		# Dealer solo cuando revela
		if dealer_card_shown:
			if has_ace_value:
				print("DEALER: " + str(value) + "/" + str(ace_value))
			else:
				print("DEALER: " + str(value))


func reset():
	current_x_offset = 0
	amount_of_cards = 0
	value = 0
	ace_value = 0
	has_ace_value = false
	dealer_card_shown = false
	has_blackjack = false
	for card in $cards.get_children():
		card.queue_free()
