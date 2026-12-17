extends MeshInstance3D
var initial:Basis
var angle=0.0
func _ready():
	initial=basis
func _process(delta):
	angle=fmod(angle+.31*delta,TAU)
	basis=initial*Basis(Vector3.BACK,-angle)
