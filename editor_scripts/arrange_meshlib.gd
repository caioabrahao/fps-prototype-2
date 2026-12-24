@tool
extends EditorScript

# Set to true to spread objects out in a grid; false to reset all to (0, 0, 0) for export
const SPREAD_IN_GRID := false
const SPACING := 4.0 # Distance between objects in meters

func _run() -> void:
	var root := EditorInterface.get_edited_scene_root()
	if not root:
		return

	# Collect direct Node3D children
	var items: Array[Node3D] = []
	for child in root.get_children():
		if child is Node3D:
			items.append(child)

	# Optional: Sort children alphabetically in the Scene tree
	items.sort_custom(func(a: Node3D, b: Node3D) -> bool:
		return a.name.naturalnocasecmp_to(b.name) < 0
	)
	for i in range(items.size()):
		root.move_child(items[i], i)

	# Arrange in a square grid or reset to origin
	var columns := ceili(sqrt(items.size()))
	for i in range(items.size()):
		if SPREAD_IN_GRID:
			var row := i / columns
			var col := i % columns
			items[i].position = Vector3(col * SPACING, 0.0, row * SPACING)
		else:
			items[i].position = Vector3.ZERO
