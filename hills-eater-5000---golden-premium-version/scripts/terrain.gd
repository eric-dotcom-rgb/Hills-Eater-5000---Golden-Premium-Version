extends StaticBody2D

@onready var collision: CollisionPolygon2D = $CollisionPolygon2D
@onready var terrain: Polygon2D = $Polygon2D
@onready var borders: Line2D = $Line2D

func _ready() -> void:
	#terra.position = collisione.position
	borders.position = collision.position
	
	# Riempie la terra con la stessa forma della collisione
	terrain.polygon = collision.polygon
	terrain.color = Color("#3b2818") # Marrone terra scura
	
	# Disegna il manto erboso/dorato sopra
	borders.points = collision.polygon
	borders.width = 16.0
	borders.default_color = Color("#e6a817") # Oro / Terra battuta
