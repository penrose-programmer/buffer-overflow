extends CanvasLayer

@export var health_bar: TextureProgressBar

func _ready() -> void:
	EventBus.player_health_changed.connect(set_health_bar)

func set_health_bar(x: int) -> void:
	health_bar.value = x
