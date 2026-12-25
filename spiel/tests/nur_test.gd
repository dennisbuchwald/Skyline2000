extends Node
## Lets only the events of a test through, so the real mouse cannot disturb it. Test events carry device 77.
func _input(e: InputEvent) -> void:
	if e is InputEventMouse and e.device != 77: get_viewport().set_input_as_handled()
