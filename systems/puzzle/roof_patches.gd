extends RefCounted

const SHAPES := [
	[-.19,-.20,.02,-.22,.22,-.12,.19,.03,.13,.21,-.04,.16,-.22,.09,-.17,-.03],
	[-.16,-.19,.07,-.17,.22,-.07,.16,.08,.17,.23,-.08,.19,-.16,.09,-.23,-.08],
	[-.23,-.19,-.03,-.23,.14,-.14,.22,.02,.10,.16,-.02,.23,-.21,.17,-.18,-.02]
]
const START := [0,0,0,1,0,1]
const DONE := [1,1,1,0,0,0]

static func shape(index: int, flipped := false) -> PackedVector2Array:
	var result := PackedVector2Array()
	for i in range(0,SHAPES[index].size(),2):
		var x: float = SHAPES[index][i]
		result.append(Vector2(-x if flipped else x,SHAPES[index][i+1]))
	return result
