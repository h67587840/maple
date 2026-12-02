extends RefCounted

signal changed
signal leveled_up(new_level: int)

enum Attribute { STR, DEX, INT, LUK }

const ATTRIBUTES: Array[String] = ["力量 STR", "敏捷 DEX", "智力 INT", "幸運 LUK"]
const MIN_ATTRIBUTE: int = 4
const ATTRIBUTE_TOTAL: int = 25
const INITIAL_HP: int = 50
const INITIAL_MP: int = 30
const JOB: String = "初心者"

var character_name: String
var attributes: Array[int]
var level: int = 1
var exp: int = 0
var ap: int = 0
var sp: int = 0
var hp: int
var mp: int


func _init(new_name: String, rolled: Array[int]) -> void:
	character_name = new_name
	attributes = rolled.duplicate()
	hp = max_hp()
	mp = max_mp()


static func roll_attributes() -> Array[int]:
	# 隨機選三個分隔位置，讓所有合法的四維組合等機率出現。
	var extra_points: int = ATTRIBUTE_TOTAL - MIN_ATTRIBUTE * ATTRIBUTES.size()
	var slots: Array[int] = []
	for index: int in range(extra_points + ATTRIBUTES.size() - 1):
		slots.append(index)
	slots.shuffle()
	var dividers: Array[int] = slots.slice(0, ATTRIBUTES.size() - 1)
	dividers.sort()
	dividers.append(slots.size())

	var rolled: Array[int] = []
	var previous: int = -1
	for divider: int in dividers:
		rolled.append(MIN_ATTRIBUTE + divider - previous - 1)
		previous = divider
	return rolled


func max_hp() -> int:
	return INITIAL_HP + (level - 1) * 12


func max_mp() -> int:
	return INITIAL_MP + attributes[Attribute.INT] + (level - 1) * 10


func required_exp() -> int:
	return floori(100.0 * pow(float(level), 1.8))


func add_exp(amount: int) -> void:
	exp += amount
	var previous_level: int = level
	while exp >= required_exp():
		exp -= required_exp()
		level += 1
		ap += 5
		sp += 3

	if level > previous_level:
		hp = max_hp()
		mp = max_mp()
	changed.emit()
	if level > previous_level:
		leveled_up.emit(level)


func allocate_ap(attribute: int) -> void:
	if ap <= 0 or attribute < 0 or attribute >= attributes.size():
		return
	attributes[attribute] += 1
	ap -= 1
	changed.emit()


func physical_damage(target_defense: int) -> int:
	var attack_power: int = 6 + attributes[Attribute.STR]
	return maxi(1, roundi(maxf(1.0, attack_power - target_defense * 0.5) * randf_range(0.9, 1.1)))


func take_contact_damage(attack_power: int) -> void:
	var defense: int = floori(attributes[Attribute.STR] / 3.0)
	hp = maxi(0, hp - maxi(1, attack_power - defense))
	changed.emit()


func restore_vitals() -> void:
	hp = max_hp()
	mp = max_mp()
	changed.emit()
