class_name DamageInfo
extends RefCounted

enum DamageType {
	PHYSICAL,
	EXPLOSIVE,
	FIRE,
	TRUE # Ignores armor/shields
}

var amount: float = 0.0
var dealer: Node = null
var receiver: Node = null
var hit_position: Vector3 = Vector3.ZERO
var type: DamageType = DamageType.PHYSICAL

func _init(
	p_amount: float = 0.0,
	p_dealer: Node = null,
	p_receiver: Node = null,
	p_hit_position: Vector3 = Vector3.ZERO,
	p_type: DamageType = DamageType.PHYSICAL
) -> void:
	amount = p_amount
	dealer = p_dealer
	receiver = p_receiver
	hit_position = p_hit_position
	type = p_type
