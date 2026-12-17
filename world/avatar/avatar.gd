extends Node3D

@export var cabelo_curto=false
@export var jaqueta=true
@export var botas=true
@export var bolsos=true
@onready var rig:Skeleton3D=find_children("*","Skeleton3D",true,false)[0]

func _ready():
	$Ari.scale=Vector3(1.045,.945,1.04)
	rig.set_bone_pose_scale(rig.find_bone("Head"),Vector3(1.23,1.21,1.25))
	for side in [".L",".R"]:
		rig.set_bone_pose_scale(rig.find_bone("Hand"+side),Vector3(1.24,1.09,1.12))
	aplicar()

const ROUPAS=["Expedição","Guardião","Academia","Maré","Bosque","Festival","Chuva","Eclipse","Verão","Oficina","Neve","Horizonte","Universitário","Ronin","Aviador","Náutico","Sentinela"]
const CABELOS=["Original","Curto","Vento","Cachos","Camadas","Chamas","Bosque","Nevasca","Fagulha","Sombra","Rebelde","Solar","Cortina","Vendaval","César","Retro","Raios"]
const CUT_IDS=[0,1,2,5,7,11,12,13,14,15,16,17,18,19,20,21,22]
const TINTAS=["Natural","Ébano","Prata","Esmeralda","Azul noite","Cobre","Dourado","Cereja","Ametista","Gelo","Castanho","Petróleo"]
const HEX=["ffffff","242233","c5cede","23604c","263e6a","be542c","edbf57","993047","76519a","e2edff","674036","296575"]
@export var tinta=0
const PELES=["ffdbc1","fce3d5","f4bd91","d99263","b5704c","8e543b","693a2d","482823"]
const OLHOS=["f3a52e","36bc86","3e9be2","8055cd","854631","d34443","83a7b5"]
const FACES=["Sorriso","Foco","Alegria","Surpresa","Sardas"]
@export var roupa=0
@export var cabelo=0
@export var pele=0
@export var olhos=0
@export var olhar=0
@export var face=0
@export var perna=-1
@export var sapato=-1

func aplicar():
	var cut=1 if cabelo_curto else CUT_IDS[cabelo]
	var pants=roupa if perna<0 else perna
	var shoes=roupa if sapato<0 else sapato
	var body=rig.get_node("Corpo")
	for key in ["Fit","Shoes","Calf"]:
		var shape=body.find_blend_shape_by_name(key)
		assert(shape>=0)
		body.set_blend_shape_value(shape,1. if key=="Fit" or (key=="Shoes" and botas) or (key=="Calf" and pants!=0) else 0.)
	var chosen=["Corpo","Rosto","Olhar"+str(olhar),"Iris" if olhar==0 else "Iris"+str(olhar),"Expressao"+str(face)]
	chosen.append("Cabelo" if cut==0 else "CabeloCurto" if cut==1 else "Hair%02d"%(cut-2))
	if cut==0:chosen.append("Presilha")
	if roupa==0 or not jaqueta:chosen.append("Camiseta")
	if jaqueta:
		if roupa==0:chosen.append_array(["Jaqueta","Insignia"])
		else:chosen.append("Top%02d"%(roupa-1))
	chosen.append("Bermuda" if pants==0 else "Leg%02d"%(pants-1))
	if pants==0 and bolsos:chosen.append_array(["Bolso_L","Bolso_R"])
	if botas:chosen.append("Botas" if shoes==0 else "Shoe%02d"%(shoes-1))
	for piece in rig.get_children():
		if not piece is MeshInstance3D:continue
		piece.visible=String(piece.name) in chosen
		if not piece.visible:continue
		if not piece.material_override:
			var toon=ShaderMaterial.new()
			toon.shader=preload("res://world/avatar/toon.gdshader")
			if piece.name!="Rosto" and not piece.name.begins_with("Iris") and not piece.name.begins_with("Olhar") and not piece.name.begins_with("Expressao"):
				var ink=ShaderMaterial.new()
				ink.shader=preload("res://world/avatar/ink.gdshader")
				ink.set_shader_parameter("width",.0012 if piece.name=="Corpo" else .0011)
				toon.next_pass=ink
			piece.material_override=toon
		var mat=piece.material_override
		if piece.name.begins_with("Hair") or piece.name.begins_with("Cabelo"):
			mat.set_shader_parameter("hair",tinta!=0)
			mat.set_shader_parameter("pigment",Color(HEX[tinta]))
		if piece.name=="Corpo":
			var ratio=Color(PELES[pele]).srgb_to_linear()/Color(PELES[0]).srgb_to_linear()
			mat.set_shader_parameter("dye",Vector3(ratio.r,ratio.g,ratio.b))
		if piece.name.begins_with("Iris"):
			mat.set_shader_parameter("recolor",olhos!=0)
			mat.set_shader_parameter("iris",Color(OLHOS[olhos]))
		if piece.name=="Camiseta":mat.set_shader_parameter("dye",Vector3.ONE if jaqueta else Vector3(.072,.11,.28))

func pose(enabled:bool):
	for nome in ["Forearm.L","Shin.R"]:
		var idx=rig.find_bone(nome)
		if idx<0:idx=rig.find_bone(nome.replace(".","_"))
		if enabled:rig.set_bone_pose_rotation(idx,Quaternion(Vector3.RIGHT,.72))
		else:rig.reset_bone_pose(idx)


