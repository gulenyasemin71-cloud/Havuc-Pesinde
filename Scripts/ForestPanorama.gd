extends Node2D

# Pencere boyutu ve kamera konumu degistiginde panoramayi bosluksuz uzatir.
# Oyuncu ve dusman kodlarindan bagimsizdir.
@onready var image: Sprite2D = $Image

func _ready():
	fit_panorama()

func _process(_delta):
	fit_panorama()

func fit_panorama():
	var viewport = get_viewport()
	var world_view: Rect2 = viewport.get_canvas_transform().affine_inverse() * viewport.get_visible_rect()
	var camera = get_parent().get_node_or_null("Player/Camera2D")
	var level_right: float = camera.limit_right if camera else world_view.end.x
	var image_height: float = maxf(768.0, world_view.size.y + 128.0)
	var image_scale: float = image_height / image.texture.get_height()
	# Kenarlardaki pay, kamera sinirlarinda ve uzun pencerelerde de boslugu kapatir.
	image.position = Vector2(minf(0.0, world_view.position.x) - 64.0, world_view.position.y - 64.0)
	image.scale = Vector2.ONE * image_scale
	var world_width: float = maxf(level_right, world_view.end.x) + 128.0 - image.position.x
	image.region_rect = Rect2(0.0, 0.0, ceilf(world_width / image_scale), image.texture.get_height())
