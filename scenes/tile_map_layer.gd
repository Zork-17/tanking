extends TileMapLayer

const WALL_ATLAS := Vector2i(1, 0)   # wall tile's position in tiles.png
@export var clearance := 1           # cells kept free around walls (tanks are wider than a tile)

var _grid := AStarGrid2D.new()

func _ready() -> void:
	add_to_group("map")
	_build_grid()

func _build_grid() -> void:
	_grid.region = get_used_rect()
	_grid.cell_size = Vector2(tile_set.tile_size)
	_grid.offset = _grid.cell_size / 2.0
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.update()

	for cell in get_used_cells():
		if get_cell_atlas_coords(cell) == WALL_ATLAS:
			for dx in range(-clearance, clearance + 1):
				for dy in range(-clearance, clearance + 1):
					var near := cell + Vector2i(dx, dy)
					if _grid.is_in_boundsv(near):
						_grid.set_point_solid(near, true)                 # blank 1

func find_path(start_pos: Vector2, end_pos: Vector2) -> PackedVector2Array:
	var from_cell := local_to_map(to_local(start_pos))             # blank 2
	var to_cell := local_to_map(to_local(end_pos))
	if not _grid.is_in_boundsv(from_cell) or not _grid.is_in_boundsv(to_cell):
		return PackedVector2Array()
	var result := PackedVector2Array()
	for p in _grid.get_point_path(from_cell, to_cell, true):             # blank 3
		result.append(to_global(p))
	return result
