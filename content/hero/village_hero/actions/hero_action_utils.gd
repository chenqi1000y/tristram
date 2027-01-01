extends Node

func wait_time(time: float, node: Node):
	await node.create_tween().tween_interval(time).finished

func wait_until_without_action(hero, node):
	while true:
		await wait_time(1, node)
		if !hero.actions.has_action():
			return

func wait_until_all_without_action(heroes, node):
	var all_ready = false
	while !all_ready:
		await wait_time(1, node)

		all_ready = true
		for h in heroes:
			if h != null && h.actions.has_action():
				all_ready = false
				break
