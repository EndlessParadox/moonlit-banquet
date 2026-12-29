extends RefCounted

const PAINT=preload("res://materials/porcelain.gdshader")
const EDGE=preload("res://materials/ink.gdshader")
static func paint(model: Node3D, thickness = 0.007, hue=Color.WHITE):
	var mat = ShaderMaterial.new()
	mat.shader = PAINT
	mat.set_shader_parameter("sheen",hue)
	if thickness > 0.0:
		var outline = ShaderMaterial.new()
		outline.shader = EDGE
		outline.set_shader_parameter("thickness",thickness)
		mat.next_pass = outline
	var meshes = model.find_children("*","MeshInstance3D",true,false)
	for m in meshes:
		if m.name=="Complexion":
			var source=m.get_active_material(0)
			if source is BaseMaterial3D and source.albedo_texture:
				mat.set_shader_parameter("makeup",source.albedo_texture)
			else:
				push_error("Missing complexion texture on "+str(model.name))
		m.material_override = mat
		m.lod_bias = 2.0
	return mat
