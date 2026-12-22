extends RefCounted
class_name QuestRewardService

## Grants a quest reward exactly once, and only after its objectives are complete.
static func grant_reward(player: Node, quest: QuestDefinition) -> bool:
	if player == null or quest == null or quest.quest_id.is_empty():
		return false
	if not player.has_method("has_claimed_quest") or not player.has_method("mark_quest_claimed"):
		return false
	if bool(player.call("has_claimed_quest", quest.quest_id)):
		return false
	if not quest.objectives.is_empty() and not QuestProgressService.is_quest_complete(player, quest):
		return false

	var item_id: StringName = quest.reward_item_id
	var quantity: int = quest.reward_item_quantity
	if quantity > 0:
		if item_id.is_empty() or not player.has_method("add_inventory_item"):
			return false
		var max_stack: int = ItemCatalog.get_max_stack(item_id)
		if max_stack <= 0:
			return false
		var accepted: int = int(player.call("add_inventory_item", item_id, quantity, max_stack))
		if accepted != quantity:
			if accepted > 0 and player.has_method("remove_inventory_item"):
				player.call("remove_inventory_item", item_id, accepted)
			return false

	if quest.experience_reward > 0:
		if not player.has_method("add_experience"):
			if quantity > 0 and player.has_method("remove_inventory_item"):
				player.call("remove_inventory_item", item_id, quantity)
			return false
		player.call("add_experience", quest.experience_reward)

	if not quest.objectives.is_empty() and not QuestProgressService.mark_rewarded(player, quest):
		if quantity > 0 and player.has_method("remove_inventory_item"):
			player.call("remove_inventory_item", item_id, quantity)
		return false
	player.call("mark_quest_claimed", quest.quest_id)
	if player.has_method("notify_quest_rewarded"):
		player.call("notify_quest_rewarded", quest.quest_id)
	return true
