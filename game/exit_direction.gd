class_name ExitDirection

enum Dir { NORTH, EAST, SOUTH, WEST }

const OPPOSITES: Dictionary = {
	Dir.NORTH: Dir.SOUTH,
	Dir.SOUTH: Dir.NORTH,
	Dir.EAST: Dir.WEST,
	Dir.WEST: Dir.EAST,
}

static func opposite(d: Dir) -> Dir:
	return OPPOSITES[d]

static func to_name(d: Dir) -> String:
	return Dir.keys()[d].capitalize()

static func to_vector(d: Dir) -> Vector2:
	match d:
		Dir.NORTH: return Vector2.UP
		Dir.SOUTH: return Vector2.DOWN
		Dir.EAST: return Vector2.RIGHT
		Dir.WEST: return Vector2.LEFT
	return Vector2.ZERO
