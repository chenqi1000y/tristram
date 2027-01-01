extends Area2D

signal coin_absorbed(coin: RigidBody2D)

var gold_amount: = 1

func _ready():
	$Sprite.modulate.r = randf()

func _on_body_entered(coin):
	gold_amount += 1
	$Debug.text = str(gold_amount)
	coin_absorbed.emit(coin)
	if gold_amount >= 30:
		$Sprite.frame = 9
		$CollisionShape2D.set_deferred("disabled", true)
	if gold_amount >= 25:
		$Sprite.frame = 8
	if gold_amount >= 20:
		$Sprite.frame = 7
	elif gold_amount > 15:
		$Sprite.frame = 6
	elif gold_amount >= 12:
		$Sprite.frame = 5
	elif gold_amount >= 8:
		$Sprite.frame = 4
		$CollisionShape2D.set_deferred("shape", preload("res://content/dungeon/gold/coin_pool_coll_size_2.tres"))
	elif gold_amount >= 5:
		$Sprite.frame = 3
	elif gold_amount == 3:
		$Sprite.frame = 2
	elif gold_amount == 2:
		$Sprite.frame = 1
