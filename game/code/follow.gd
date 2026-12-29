extends SubViewport
## This camera shares the board's world and the selected actor's exact pose.
## Only layer 19 reaches it. No copy of the animation or clock is created.
const LAYER=19
var lens:Camera3D
var subject
var pieces=[]
var portrait:=true
var running:=true

func setup(stage):
	world_3d=stage.find_world_3d()
	transparent_bg=true
	handle_input_locally=false
	render_target_update_mode=SubViewport.UPDATE_DISABLED
	size=Vector2i(412,424)
	msaa_3d=Viewport.MSAA_2X
	lens=Camera3D.new()
	lens.projection=Camera3D.PROJECTION_ORTHOGONAL
	# A local fill on the portrait camera also lights a backlit actor.
	var fill=Environment.new()
	fill.background_mode=Environment.BG_COLOR
	fill.background_color=Color.TRANSPARENT
	fill.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	fill.ambient_light_color=Color("fff1ee")
	fill.ambient_light_energy=.61
	lens.environment=fill
	lens.cull_mask=1<<(LAYER-1)
	add_child(lens)
	lens.current=true

func attach(actor):
	for item in pieces:
		if is_instance_valid(item): item.set_layer_mask_value(LAYER,false)
	pieces.clear()
	subject=actor
	if subject:
		pieces=subject.model.find_children("*","MeshInstance3D",true,false)
		for item in pieces: item.set_layer_mask_value(LAYER,true)
		frame()
	wake(running)

func wake(on):
	running=on
	render_target_update_mode=SubViewport.UPDATE_ALWAYS if on and subject else SubViewport.UPDATE_DISABLED

func frame():
	if not subject: return
	var rig=subject.motion
	var bone=rig.skeleton.get_bone_global_pose(rig.neck)
	var anchor=rig.skeleton.global_transform*(bone*Vector3(0.,.329,.058))
	var unit=subject.scale_factor*.925
	var full=subject.global_position+Vector3.UP*1.904*unit
	var tilt=.341 if subject.reverse_camera else .153
	var yaw=subject.model.rotation.y-(.242 if portrait else .435)
	lens.rotation=Vector3(-tilt,yaw,0.)
	lens.size=(1.833 if portrait else 4.25)*unit
	# Keep air around the weapon and follow the chin during the release.
	var focus=anchor if portrait else full.lerp(anchor-Vector3.UP*.46*unit,.12)
	lens.position=focus+lens.basis.z*6.
