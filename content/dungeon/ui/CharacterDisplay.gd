extends PanelContainer

var avatar
var character: Character

var morale_hit_tween: Tween
var health_hit_tween: Tween

func _ready():
	%PartyLead.visible = get_index() == 1

func set_avatar(a: Node2D):
	avatar = a
	avatar.changed_health.connect(on_changed_health)
	avatar.changed_morale.connect(on_changed_morale)
	avatar.died.connect(on_died)
	avatar.fled.connect(on_fled)
	%VisualCharacterSlot.add_child(a.get_visual_character().duplicate())

	character = a.character
	%HeroName.text = character.name
	%RankIconS.texture = load("res://content/icons/rank_" + Data.RANKS[character.rank].to_lower() + "_small.png")
	on_changed_health()
	on_changed_morale()


func on_changed_health():
	%HealthLabel.text = "%s/%s" % [character.health, character.max_health]
	%HealthCurrent.scale.x = avatar.get_relative_health()
	if health_hit_tween:
		health_hit_tween.kill()
	health_hit_tween = create_tween()
	health_hit_tween.tween_property( %HealthLoss, "scale:x", avatar.get_relative_health(), 0.4).set_delay(0.2)

func on_changed_morale():
	%MoraleLabel.text = "%s/%s" % [character.morale, character.max_morale]
	%MoraleCurrent.scale.x = float(character.morale) / float(character.max_morale)
	if morale_hit_tween:
		morale_hit_tween.kill()
	morale_hit_tween = create_tween()
	morale_hit_tween.tween_property( %MoraleLoss, "scale:x", float(character.morale) / float(character.max_morale), 0.4).set_delay(0.2)

func on_died():
	modulate = Color(0.9, 0.7, 0.7, 0.8)
	%VisualCharacterSlot.hide()
	%Headstone.show()
	%HealthContainer.hide()
	%MoraleContainer.hide()
	%Slainlabel.show()

func on_fled():
	modulate = Color(0.7, 0.7, 0.9, 0.8)
	%HealthContainer.hide()
	%MoraleContainer.hide()
	%Fledlabel.show()
	%VisualCharacterSlot.scale.x = -1
	var t: = create_tween()
	t.tween_property( %VisualCharacterSlot, "position:x", 16, 1.5)
