extends RefCounted

class_name CONST

const DIRECTIONS: = [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]
const DIAGONALS: = [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]

const PHASE_START: = "start"
const PHASE_FORM_PARTY: = "form_party"
const PHASE_ENTER_DUNGEON: = "enter_dungeon"
const PHASE_FIGHT: = "fight"
const PHASE_RETURN_HOME: = "return_home"

const OVERLAY_COLOR_IN: = Color("29190fd3")
const OVERLAY_COLOR_OUT: = Color("29190f00")

const COLOR_HEALTH: = Color("db0013")
const COLOR_MORALE: = Color("52a97f")

const TUTORIAL_LISTENING: = 1
const TUTORIAL_DISPLAYING: = 2
const TUTORIAL_TIMEDOUT: = 3
const TUTORIAL_CONFIRMED: = 4

const BUILD_TYPE_FULL: = "full"
const BUILD_TYPE_DEMO: = "demo"
const BUILD_TYPE_PLAYTEST: = "playtest"
const BUILD_TYPE_EXHIBITION: = "exhibition"

const COL_RED: = Color(1.0, 0.15, 0.05, 1.0)
const COL_YELLOW: = Color(1, 0.843137, 0.05, 1)
const COL_GREEN: = Color(0.05, 0.75, 0.8, 1)
const COL_EXTRA: = Color(0.117647, 0.564706, 1, 1)

const BODY_HUMANOID: = "blood"
const BODY_BONES: = "bones"
const BODY_DEMON: = "demon"

const VFX: = {
	BODY_HUMANOID: {"color": Color("#b74037"), "guts": 0}, 
	BODY_BONES: {"color": Color("#f6cba7"), "guts": 1}, 
	BODY_DEMON: {"color": Color("#964234"), "guts": 2}
}

static var COMPARISONS: = {
	"==" = func(a, b) -> bool: return a == b, 
	"!=" = func(a, b) -> bool: return a != b, 
	">=" = func(a, b) -> bool: return a >= b, 
	"<=" = func(a, b) -> bool: return a <= b, 
}

# --- Mir 2 (Legend of Mir) class-skill mapping ---
# Each skill is keyed by character_class. A skill has:
#   chance   - proc probability per attack (0.0..1.0)
#   multiplier - damage/heal multiplier applied on proc
#   extra    - flat bonus damage/heal added on proc
#   kind     - "strike" (single target), "aoe" (all enemies), "heal", "dot"
#   name     - display name for the floating text
const SKILLS: = {
	# Warrior line (tank, captain)
	"tank": {
		"fire_blade": {"chance": 0.25, "multiplier": 1.0, "extra": 4, "kind": "strike", "name": "烈火剑法", "crit_bonus": 0.3}, 
		"thrust": {"chance": 0.20, "multiplier": 1.5, "extra": 0, "kind": "strike", "name": "刺杀剑术", "ignore_blockage": true}, 
	}, 
	"captain": {
		"fire_blade": {"chance": 0.25, "multiplier": 1.0, "extra": 3, "kind": "strike", "name": "烈火剑法", "crit_bonus": 0.3}, 
		"thrust": {"chance": 0.20, "multiplier": 1.5, "extra": 0, "kind": "strike", "name": "刺杀剑术", "ignore_blockage": true}, 
	}, 
	# Mage line (mage, ranger)
	"mage": {
		"thunder": {"chance": 0.25, "multiplier": 1.2, "extra": 2, "kind": "aoe", "name": "雷电术"}, 
		"fire_wall": {"chance": 0.15, "multiplier": 0.8, "extra": 3, "kind": "aoe", "name": "火墙"}, 
		"ice_roar": {"chance": 0.20, "multiplier": 1.0, "extra": 2, "kind": "aoe", "name": "冰咆哮", "slow": true}, 
	}, 
	"ranger": {
		"thunder": {"chance": 0.25, "multiplier": 1.2, "extra": 2, "kind": "aoe", "name": "雷电术"}, 
		"fire_wall": {"chance": 0.15, "multiplier": 0.8, "extra": 3, "kind": "aoe", "name": "火墙"}, 
		"ice_roar": {"chance": 0.20, "multiplier": 1.0, "extra": 2, "kind": "aoe", "name": "冰咆哮", "slow": true}, 
	}, 
	# Taoist line (healer, succubus)
	"healer": {
		"heal_boost": {"chance": 0.30, "multiplier": 1.5, "extra": 0, "kind": "heal", "name": "治愈术"}, 
		"poison": {"chance": 0.25, "multiplier": 1.0, "extra": 2, "kind": "dot", "name": "施毒术"}, 
		"summon": {"chance": 0.30, "multiplier": 1.5, "extra": 1, "kind": "strike", "name": "召唤神兽"}, 
	}, 
	"succubus": {
		"heal_boost": {"chance": 0.30, "multiplier": 1.5, "extra": 0, "kind": "heal", "name": "治愈术"}, 
		"poison": {"chance": 0.25, "multiplier": 1.0, "extra": 2, "kind": "dot", "name": "施毒术"}, 
		"summon": {"chance": 0.30, "multiplier": 1.5, "extra": 1, "kind": "strike", "name": "召唤神兽"}, 
	}, 
}
