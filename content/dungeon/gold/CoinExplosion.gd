extends Node2D

const COIN_IN_AIR = preload("res://content/dungeon/gold/CoinInAir.tscn")
const COIN_POOL = preload("res://content/dungeon/gold/CoinPool.tscn")

var value: = 1
var impulse_x_range
var impulse_y_range
var coins: = {}
var coins_for_cleanup: = []
var coin_pools: = []

func set_value(v: int, impulse_x_range: = Vector2(-0.3, 0.3), impulse_y_range: = Vector2(250, 500)):
	value = v
	self.impulse_x_range = impulse_x_range
	self.impulse_y_range = impulse_y_range

func _ready():
	for i in value:
		var new_coin = COIN_IN_AIR.instantiate()
		new_coin.position.y = -15
		add_child(new_coin)
		new_coin.get_node("Sprite").modulate.r = randf()
		new_coin.get_node("Sprite").frame = randi_range(0, 6)
		new_coin.apply_central_impulse(Vector2.UP.rotated(
			randf_range(impulse_x_range.x, impulse_x_range.y)) * 
			randf_range(impulse_y_range.x, impulse_y_range.y) / pow(Engine.time_scale, 0.5))
		new_coin.gravity_scale = 1.0 / Engine.time_scale
		coins[new_coin] = randf_range(-3, 1)


func _process(delta):
	for c in coins:
		if c:
			c.gravity_scale = 1.0 / Engine.time_scale
			if c.position.y >= coins[c]:
				create_new_coin_pool(c)


func create_new_coin_pool(coin):
	var new_coin_pool = COIN_POOL.instantiate()
	new_coin_pool.position = round(coin.position)
	new_coin_pool.coin_absorbed.connect(coin_pool_absorbed_coin)
	coin_pools.append(new_coin_pool)
	add_child(new_coin_pool)
	coins_for_cleanup.append(coin)
	coins.erase(coin)
	coin.queue_free()


func coin_pool_absorbed_coin(coin):
	coins.erase(coin)
	coin.queue_free()
