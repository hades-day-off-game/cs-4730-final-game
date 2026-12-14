@abstract
class_name IntakeItemData
extends Resource


const DEFAULT_HANDOFF: StringName = &"default"

## Which hand-off group this item belongs to. Dialogue hands items over per group with
## [code]do give_items("group")[/code]; [code]do give_items()[/code] gives the "default" group.
@export var handoff: StringName = DEFAULT_HANDOFF
## The verdict is set once every given item with this enabled has been wax sealed.
@export var requires_seal: bool = false


@abstract
func get_item_scene() -> PackedScene
