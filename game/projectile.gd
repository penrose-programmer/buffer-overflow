extends Area2D

var speed: float = 8192

func _physics_process(delta: float) -> void:
	var new_pos := global_position + global_transform.x * speed * delta
	var query := PhysicsRayQueryParameters2D.create(global_position, new_pos)
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if hit:
		global_position = hit.position
		_on_hit(hit.collider)
	else:
		global_position = new_pos

func _on_hit(collider: Node) -> void:
	if "damageable" in collider and collider.damageable:
		collider.damageable.damage(1)
		queue_free()
	else:
		queue_free()
