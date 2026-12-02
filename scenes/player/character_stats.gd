extends RefCounted

signal changed
signal leveled_up(new_level: int)

enum Attribute { STR, DEX, INT, LUK }

const ATTRIBUTES: Array[String] = ["力量 STR", "敏捷 DEX", "智力 INT", "幸運 LUK"]
const MIN_ATTRIBUTE: int = 4
const ATTRIBUTE_TOTAL: int = 25
const INITIAL_HP: int = 50
const INITIAL_MP: int = 30
const SKILL_CAP: int = 5

var character_name: String
var attributes: Array[int]
var level: int = 1
var exp: int = 0
var ap: int = 0
var sp: int = 0
var hp: int
var mp: int
var job: String = "novice"
var money: int = 75
var ammo: int = 0
var bag: Dictionary = {"hp_tea": 2, "mp_tea": 1}
var gear: Dictionary = {"weapon": "", "armor": ""}
var ranks: Dictionary = {}
var items: Dictionary
var jobs: Dictionary
var bonus_hp: int = 0
var bonus_mp: int = 0


func _init(new_name: String, rolled: Array[int]) -> void:
	character_name = new_name
	attributes = rolled.duplicate()
	items = JSON.parse_string(FileAccess.get_file_as_string("res://data/items.json"))
	jobs = JSON.parse_string(FileAccess.get_file_as_string("res://data/jobs.json"))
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
	return INITIAL_HP + bonus_hp


func max_mp() -> int:
	return INITIAL_MP + attributes[Attribute.INT] + bonus_mp


func required_exp() -> int:
	return floori(100.0 * pow(float(level), 1.8))


func add_exp(amount: int) -> void:
	exp += amount
	var previous_level: int = level
	while exp >= required_exp():
		exp -= required_exp()
		level += 1
		bonus_hp += int(jobs[job]["grow"][0])
		bonus_mp += int(jobs[job]["grow"][1])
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


func physical_damage(target_defense: int, multiplier: float = 1.0) -> int:
	var primary: int = int(jobs[job].get("attack_stat", jobs[job]["stat"]))
	var attack_power: int = 6 + attributes[primary] + equipment_bonus("weapon", "attack")
	return maxi(1, roundi(maxf(1.0, attack_power * multiplier - target_defense * 0.5) * randf_range(0.9, 1.1)))


func take_contact_damage(attack_power: int) -> void:
	var defense: int = floori(attributes[Attribute.STR] / 3.0) + equipment_bonus("armor", "defense")
	hp = maxi(0, hp - maxi(1, attack_power - defense))
	changed.emit()


func restore_vitals() -> void:
	hp = max_hp()
	mp = max_mp()
	changed.emit()


func job_name() -> String:
	return String(jobs[job]["name"])


func equipment_bonus(slot: String, stat: String) -> int:
	return int(items.get(gear[slot], {}).get(stat, 0))


func count_of(id: String) -> int:
	return int(bag.get(id, 0))


func receive_item(id: String) -> void:
	bag[id] = count_of(id) + 1
	changed.emit()


func remove_one(id: String) -> void:
	if count_of(id) == 1:
		bag.erase(id)
	else:
		bag[id] = count_of(id) - 1


func buy(id: String) -> String:
	var item: Dictionary = items[id]
	var price: int = int(item["price"])
	if money < price:
		return "金幣不足"
	money -= price
	if item["type"] == "supply":
		ammo += int(item["ammo"])
		changed.emit()
	else:
		receive_item(id)
	return "已購入%s" % item["name"]


func can_sell(id: String) -> bool:
	var retained: int = 1 if id in gear.values() else 0
	return count_of(id) > retained


func sell(id: String) -> String:
	if not can_sell(id):
		return "請先卸下已穿戴的裝備"
	var item: Dictionary = items[id]
	remove_one(id)
	money += int(item["sell"])
	changed.emit()
	return "賣出%s，獲得 %d 金幣" % [item["name"], int(item["sell"])]


func use_item(id: String) -> String:
	var item: Dictionary = items[id]
	if count_of(id) == 0:
		return "背包沒有%s" % item["name"]
	var kind: String = String(item["type"])
	if kind == "weapon" or kind == "armor":
		if not String(item.get("job", job)) == job:
			return "這件裝備需要對應職業"
		var equipped: bool = gear[kind] == id
		gear[kind] = "" if equipped else id
		changed.emit()
		return "已卸下%s" % item["name"] if equipped else "已裝備%s" % item["name"]
	if kind != "potion":
		return "可在商人處出售"
	if item.has("hp") and hp < max_hp():
		hp = mini(max_hp(), hp + int(item["hp"]))
	elif item.has("mp") and mp < max_mp():
		mp = mini(max_mp(), mp + int(item["mp"]))
	else:
		return "數值已滿，藥水仍在背包"
	remove_one(id)
	changed.emit()
	return "已使用%s" % item["name"]


func advancement_requirement(target: String) -> String:
	var plan: Dictionary = jobs[target]
	return "Lv. %d，%s ≥ %d" % [int(plan["level"]), ATTRIBUTES[int(plan["stat"])], int(plan["need"])]


func advance(target: String) -> String:
	var plan: Dictionary = jobs[target]
	if job != "novice":
		return "已完成一轉，現在是%s" % job_name()
	if level < int(plan["level"]) or attributes[int(plan["stat"])] < int(plan["need"]):
		return "尚未達到 " + advancement_requirement(target)
	for rank: int in ranks.values():
		sp += rank
	ranks.clear()
	job = target
	bonus_hp += int(plan["bonus"][0])
	bonus_mp += int(plan["bonus"][1])
	var weapon: String = String(plan["weapon"])
	bag[weapon] = count_of(weapon) + 1
	gear["weapon"] = weapon
	if job == "rogue":
		ammo += 60
	restore_vitals()
	return "已轉職為%s，並取得入門武器" % job_name()


func skill_at(slot: int) -> Array:
	return jobs[job]["skills"][slot]


func skill_rank(slot: int) -> int:
	return int(ranks.get(slot, 0))


func learn(slot: int) -> String:
	if sp < 1 or skill_rank(slot) >= SKILL_CAP:
		return "需要 1 SP，最高 5 級"
	ranks[slot] = skill_rank(slot) + 1
	sp -= 1
	changed.emit()
	return "已提升%s" % skill_at(slot)[0]


func spend_for_skill(slot: int) -> String:
	var skill: Array = skill_at(slot)
	var cost: int = int(skill[1])
	if skill_rank(slot) == 0:
		return "請先在技能頁投入 SP"
	if job != "novice" and skill.size() == 6 and gear["weapon"] != jobs[job]["weapon"]:
		return "請先裝備職業武器"
	if mp < cost:
		return "MP 不足"
	if job == "rogue":
		if ammo < 1:
			return "飛鏢用完了"
		ammo -= 1
	mp -= cost
	changed.emit()
	return ""
