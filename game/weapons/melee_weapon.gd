class_name MeleeWeapon
extends Area2D

@export var slash_sprite: Sprite2D
@export var hit_shape: CollisionShape2D

@export var damage: int = 1
@export var attack_force: float = 3200.0
var knockback: Knockback

func attack() -> void:
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = hit_shape.shape
	query.transform = hit_shape.global_transform
	query.collision_mask = collision_mask
	
	var already_hit: Array[Object]
	for result in get_world_2d().direct_space_state.intersect_shape(query):
		var body: Object = result.collider
		if body in already_hit:
			continue
		already_hit.append(body)
		
		if "damageable" in body and body.damageable:
			body.damageable.damage(HitInfo.new(self, body, damage, attack_force))
