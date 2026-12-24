extends AudioStreamPlayer3D

const REVOLVER_SHOT_1 = preload("uid://bnkb02ssftixk")
const REVOLVER_SHOT_2 = preload("uid://gvmvjeef5pa7")
const REVOLVER_SHOT_3 = preload("uid://cy2m0hvhk1s6e")
const REVOLVER_SHOT_4 = preload("uid://18q3fi31ybx8")

func play_revolver_shot() -> void:
	stream = REVOLVER_SHOT_1
	play()
