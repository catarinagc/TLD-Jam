extends Node

enum Scheme { CONTROLLER, KEYBOARD }

const POOL := [
	JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN,
	JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT,
]

# Writer's keyboard. Physical keycodes: same key positions on every keyboard layout.
const KEY_TO_BUTTON := {
	KEY_W: JOY_BUTTON_DPAD_UP,
	KEY_S: JOY_BUTTON_DPAD_DOWN,
	KEY_A: JOY_BUTTON_DPAD_LEFT,
	KEY_D: JOY_BUTTON_DPAD_RIGHT,
	KEY_UP: JOY_BUTTON_DPAD_UP,
	#KEY_DOWN: JOY_BUTTON_DPAD_DOWN,
	#KEY_LEFT: JOY_BUTTON_DPAD_LEFT,
	#KEY_RIGHT: JOY_BUTTON_DPAD_RIGHT,
	#KEY_SPACE: JOY_BUTTON_A,
}

# Text shown in the sequence for each direction.
const LABELS := {
	Scheme.CONTROLLER: {
		JOY_BUTTON_DPAD_UP: "↑", JOY_BUTTON_DPAD_DOWN: "↓",
		JOY_BUTTON_DPAD_LEFT: "←", JOY_BUTTON_DPAD_RIGHT: "→",
	},
	Scheme.KEYBOARD: {
		JOY_BUTTON_DPAD_UP: "W", JOY_BUTTON_DPAD_DOWN: "S",
		JOY_BUTTON_DPAD_LEFT: "A", JOY_BUTTON_DPAD_RIGHT: "D",
	},
}


func random_sequence(length: int) -> Array[JoyButton]:
	var seq: Array[JoyButton] = []
	for i in length:
		seq.append(POOL.pick_random())
	return seq


func label_for(button: JoyButton, scheme: int) -> String:
	return LABELS[scheme].get(button, "?")
