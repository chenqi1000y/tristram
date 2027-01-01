extends Node

const NAME_VOCAL: = ["a", "e", "i", "o", "u", "au", "io", "ea", "ae", "ai", "ia", "ou", "oa"]

const NAME_KONSONANT_PER_CLASS: = {
	"class1": ["spl", "r", "g", "t", "schr", "b", "m", "thr", "v", "h", "fl", "j", "z", "c", "f"], 
	"class2": ["w", "p", "l", "th", "ph", "sp", "cr", "sl", "tr", "sk", "br", "sh", "sm", "ch", "schw"], 
	"class3": ["sn", "fr", "gl", "pr", "st", "dr", "sw", "cl", "s", "kl", "str", "wr", "kn", "wh", "gn"], 
	"class4": ["k", "scr", "schm", "n", "sph", "schl", "d", "x", "y", "qu", "zh", "tw", "zw", "dw", "kw"], 
	"class5": ["s", "ch", "z", "g", "p", "b", "v", "f", "w", "y", "th", "sh", "h", "j"], 
	"class6": ["k", "r", "g", "t", "n", "b", "m", "d", "v", "h", "s", "j", "z", "c", "f"], 
	"class7": ["w", "p", "l", "th", "ph", "sp", "cr", "sl", "tr", "sk", "br", "sh", "sm", "ch", "schw"], 
	"class8": ["sn", "fr", "gl", "pr", "st", "dr", "sw", "cl", "fl", "kl", "str", "wr", "kn", "wh", "gn"], 
	"class9": ["spl", "scr", "schm", "schr", "sph", "schl", "thr", "x", "y", "qu", "zh", "tw", "zw", "dw", "kw"]
}

func get_random_class_based_name(desired_class: String, length: int) -> String:
	var hero_name: String = ""
	var konsonant_list: Array = NAME_KONSONANT_PER_CLASS[desired_class]
	if konsonant_list == null: return "Invalid class"
	hero_name += NAME_VOCAL.pick_random().capitalize() as String
	var vocal_count: int = 1
	var konsonant_count: int = 0
	var source: Array
	for obj in range(length):
		if vocal_count < 1 && konsonant_count < 2:
			source = NAME_VOCAL
			vocal_count += 1
			konsonant_count = 0
		else:
			source = konsonant_list
			konsonant_count += 1
			vocal_count = 0
		print("vocal_count: ", vocal_count, " konsonant_count: ", konsonant_count)
		hero_name += source.pick_random()
	return hero_name as String
