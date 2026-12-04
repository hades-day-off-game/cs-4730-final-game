class_name SealItem
extends DraggableItem
## Blank wax seal. Drop it on a document, then hit it with a stamp.


func can_be_handed_over() -> bool:
	return false
