extends HeroAction

class_name HeroAction_Chat

const DEBUG = false

var hero
var partner
var my_turn
var passed_duration

signal partner_found
signal partner_reached
signal pass_turn

func _init() -> void :
	pass

func is_action_possible(hero: VillageHero) -> bool:
	return randf() < 0.3

func get_action_location(hero: VillageHero):
	self.hero = hero
	if len(GameWorld.waiting_to_chat) > 0:
		var p = GameWorld.waiting_to_chat[0]
		GameWorld.waiting_to_chat.remove_at(0)
		debugp("2 Chat between %s and %s req" % [hero.name, p.hero.name])
		found_partner(p)
		p.found_partner(self)
		my_turn = true
		return p.hero.position + Vector2(8, 0)
	else:
		GameWorld.waiting_to_chat.append(self)
		debugp("1 %s waiting to chat" % hero.name)

	my_turn = false
	return null

func get_action_name():
	return "chat"

func start_action(hero: VillageHero):
	debugp("2.1 start_action by %s (%s)" % [hero.name, self.hero])
	await wait_for_partner_reached()
	if aborted:
		return
	debugp("4 Chat started between %s and %s (%s)" % [hero.name, partner.hero.name, my_turn])
	await conversation()
	if aborted:
		return
	debugp("5 Chat finished between %s and %s" % [hero.name, partner.hero.name])
	partner = null
	finish_action()

func wait_for_partner_reached():
	if partner == null:
		debugp("2.4 %s waiting for partner" % [hero.name])
		await partner_found
		if aborted:
			return
		debugp("2.5 %s found partner %s " % [hero.name, partner.hero.name])

		await partner_reached
		if aborted:
			return
		debugp("3.5 reached")
	else:
		debugp("3 %s started chat with parter %s" % [hero.name, partner.hero.name])
		partner.notify_reached()

func conversation():
	await conversation_snippet(GREETINGS)
	if aborted: return
	await conversation_snippet(GREETINGS)
	if aborted: return


	var dur = 0
	if my_turn:
		dur = randi_range(3, 10)
		partner.passed_duration = dur
		await HeroActionUtils.wait_time(0.1, hero)
		partner.notify_turn_pass()
	else:
		await pass_turn
		dur = passed_duration

	if aborted: return

	for x in dur:
		await conversation_snippet("...")
		if aborted: return
		await conversation_snippet("...")
		if aborted: return

	await conversation_snippet(GOODBYES)
	if aborted: return
	await conversation_snippet(GOODBYES)
	if aborted: return

func conversation_pass():
	if my_turn:
		await HeroActionUtils.wait_time(0.1, hero)
		partner.notify_turn_pass()
	else:
		await pass_turn
	my_turn = !my_turn

func conversation_snippet(pool):
	if !is_instance_valid(hero):
		return

	if my_turn:
		var line = pool
		if line is Array:
			line = pool.pick_random()
		hero.say(line)
		await HeroActionUtils.wait_time(3, hero)
		partner.notify_turn_pass()
	else:
		await pass_turn
	my_turn = !my_turn

func get_description() -> String:
	if partner != null and partner.hero:
		return "Chatting with " + partner.hero.data.name
	return "Waiting for someone"

func notify_turn_pass():
	pass_turn.emit()

func notify_reached():
	partner_reached.emit()

func found_partner(partner):
	self.partner = partner
	partner_found.emit()

func debugp(str):
	if DEBUG:
		Logger.info(str)

const GREETINGS: = [
	"Hi", 
"Hello", 
"Hey there", 
"Good morning", 
"Good afternoon", 
"Good evening", 
"Howdy", 
"Hola", 
"Bonjour", 
"Ciao", 
"Namaste", 
"Salut", 
"Shalom", 
"Nice to see you", 
"Hey", 
"Hiya", 
"Good day", 
"Greetings"
]

const GOODBYES: = [
"Goodbye", 
"Farewell", 
"See you later", 
"See you soon", 
"Take care", 
"Catch you later", 
"Adios", 
"Bye bye", 
"So long", 
"Until next time", 
"Ciao", 
"Later", 
"Adieu", 
"Bye for now", 
"Peace out", 
"Sayonara", 
"Arrivederci", 
"Auf Wiedersehen", 
"Goodnight", 
"Have a good one", 
"Bye now", 
"Take it easy"
]
