extends Node3D
# 以逻辑人数作为唯一真值，渲染实例随人数同步。
const WIDTH := 12.0
const LENGTH := 260.0
const SPEED := 8.2
const GATE_Z := [22.0,45.0,75.0,102.0,134.0,164.0,198.0,229.0]
const ENEMIES := [
	[[56.0,-3.1,9],[87.0,3.1,14],[115.0,0.0,20],[148.0,-3.0,24],[179.0,3.1,32],[213.0,0.0,38],[246.0,-3.0,45]],
	[[58.0,3.2,14],[89.0,-2.7,22],[117.0,2.3,28],[151.0,-3.0,33],[181.0,0.0,42],[215.0,3.0,50],[245.0,-2.5,60]],
	[[55.0,0.0,20],[85.0,-3.1,28],[118.0,3.0,40],[147.0,0.0,43],[180.0,-3.0,50],[212.0,3.0,64],[248.0,0.0,70]],
	[[56.0,-3.5,26],[57.0,2.8,25],[89.0,0.0,42],[117.0,-2.6,45],[150.0,2.8,60],[180.0,0.0,65],[214.0,-3.0,70],[246.0,2.9,92]],
	[[55.0,-3.2,34],[55.0,3.2,35],[85.0,0.0,45],[119.0,3.0,60],[148.0,-2.8,68],[180.0,3.1,80],[213.0,0.0,95],[247.0,-2.9,100]]
]
const TRAPS := [
	[[65.0,2.8,2.3,1.2,0],[127.0,-2.8,2.5,1.3,0],[189.0,0.0,2.0,1.2,1]],
	[[64.0,-2.8,2.5,1.4,0],[94.0,3.1,1.7,1.3,1],[126.0,0.0,2.8,1.1,0],[190.0,0.0,2.2,1.3,1],[238.0,3.1,2.3,1.2,0]],
	[[64.0,0.0,2.4,1.3,1],[95.0,-3.0,2.0,1.2,0],[128.0,3.0,2.0,1.4,0],[157.0,0.0,2.5,1.4,1],[188.0,-2.8,2.7,1.6,0],[238.0,0.0,2.0,1.2,1]],
	[[63.0,-3.0,2.5,1.5,0],[65.0,3.0,2.5,1.5,0],[94.0,0.0,2.5,1.4,1],[126.0,-2.5,3.0,1.5,0],[157.0,0.0,2.3,1.5,1],[188.0,3.0,2.6,1.5,0],[238.0,0.0,2.8,1.4,1]],
	[[64.0,0.0,2.7,1.5,1],[94.0,-3.0,2.6,1.5,0],[95.0,3.0,2.6,1.5,0],[126.0,0.0,3.0,1.6,1],[157.0,3.0,2.6,1.5,0],[188.0,0.0,2.7,1.5,1],[220.0,-2.8,2.2,1.5,0],[238.0,0.0,3.1,1.6,1]]
]
const RESCUES := [
	[[37.0,2.9,8],[96.0,-2.9,12],[173.0,2.5,16]],
	[[36.0,-3.0,10],[68.0,2.8,12],[156.0,-2.7,16],[234.0,-3.0,20]],
	[[35.0,3.0,12],[97.0,2.7,16],[172.0,-3.0,20],[237.0,3.1,18]],
	[[36.0,-2.8,14],[70.0,0.0,14],[127.0,2.8,20],[235.0,-3.0,24]],
	[[35.0,2.8,18],[70.0,0.0,18],[157.0,-2.7,22],[234.0,3.0,28]]
]
const BLUE := Color("#1268d8")
const RED := Color("#d42d48")
const MINT := Color("#44e7af")
const NAVY := Color("#12314f")
const WHITE := Color("#f4fbff")
var level := 0
var count := 1
var distance := 0.0
var player_x := 0.0
var target_x := 0.0
var state := "ready"
var clock_time := 0.0
var drag_id := -1
var dragging := false
var gates: Array = []
var squads: Array = []
var traps: Array = []
var rescues: Array = []
var formation_target: Array[Vector2] = []
var scale_target := 1.0
var reform_wait := 0.0
var reform_dirty := false
var reform_active := false
var boss_zone_right: MeshInstance3D
var boss_round := 0
var boss_pattern := 0
var boss_width := 4.4
var boss_danger: Array = []
var finish_arch: Array[Node3D] = []
var rescue_total := 0
var test_gate_locked := false
var blue_offsets: Array[Vector2] = []
var blue_scale := 1.0
var blue_bound := 0.3
var prev_pos := Vector2.ZERO
var boss: Node3D
var boss_tag: Label3D
var boss_zone: MeshInstance3D
var boss_hp := 0
var boss_max_hp := 0
var boss_time := 0.0
var boss_shot := 0.0
var boss_attack_x := 0.0
var boss_attack_active := false
var boss_hit_count := 0
var paused_from := "running"
var boss_bar: ProgressBar
var boss_ui: Label
var test_levels := 0
var tested_red := false
var tested_trap := false
var world: Node3D
var level_root: Node3D
var player: Node3D
var bodies: MultiMeshInstance3D
var heads: MultiMeshInstance3D
var feet: MultiMeshInstance3D
var crowd_label: Label3D
var camera: Camera3D
var materials := {}
var hud: CanvasLayer
var count_ui: Label
var progress_ui: ProgressBar
var level_ui: Label
var message_ui: Label
var overlay: PanelContainer
var title_ui: Label
var info_ui: Label
var action_ui: Button
var high_ui: Label
var best := 0
var message_timer := 0.0
var tone: AudioStreamPlayer
var sound_gate: AudioStreamWAV
var sound_hit: AudioStreamWAV
var sound_win: AudioStreamWAV
var autotest := false
var test_tick := 0
var test_stage := 0
var font_main := SystemFont.new()

func _ready() -> void:
	font_main.font_names = PackedStringArray(["Microsoft YaHei UI","Noto Sans CJK SC","Arial"])
	font_main.font_weight = 700
	autotest = "--verify" in OS.get_cmdline_user_args()
	_load_best()
	_build_world()
	_build_ui()
	_build_level()
	sound_gate = _sound(720.0,0.12,true)
	sound_hit = _sound(140.0,0.18,false)
	sound_win = _sound(530.0,0.38,true)
	tone = AudioStreamPlayer.new()
	add_child(tone)
	tone.volume_db = -12.0
	_show_overlay("蓝色大军", "左右滑动 / 方向键\n比较算式门 · 救援绿人\n绕开巡逻和陷阱 · 击败 Boss", "开始奔跑")
	if autotest:
		_run_checks()

func _mat(c: Color, rough: float = 0.8, transparent: bool = false) -> StandardMaterial3D:
	var key := str(c)+str(rough)+str(transparent)
	if materials.has(key):
		return materials[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	if transparent:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materials[key] = m
	return m

func _block(parent: Node3D, pos: Vector3, size: Vector3, color: Color, transparent: bool = false) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _mesh(parent,mesh,pos,color,transparent)

func _mesh(parent: Node3D, mesh: Mesh, pos: Vector3, color: Color, transparent: bool = false) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = _mat(color,0.72,transparent)
	n.position = pos
	parent.add_child(n)
	return n

func _ball(parent: Node3D, pos: Vector3, radius: float, color: Color, stretch: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var s := SphereMesh.new()
	s.radius = radius
	s.height = radius*2
	s.radial_segments = 12
	s.rings = 7
	var m := _mesh(parent,s,pos,color)
	m.scale = stretch
	return m

func _tag(parent: Node3D, pos: Vector3, words: String, size: int, pixel: float, color: Color) -> Label3D:
	var t := Label3D.new()
	t.text = words
	t.font_size = size
	t.pixel_size = pixel
	t.modulate = color
	t.outline_size = 13
	t.outline_modulate = Color("#163250")
	t.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	t.no_depth_test = true
	parent.add_child(t)
	t.position = pos
	return t

func _build_world() -> void:
	world = Node3D.new()
	add_child(world)
	var env_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#b2e2f1")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#d8edff")
	env.ambient_light_energy = 0.38
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env_node.environment = env
	world.add_child(env_node)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-56,-40,0)
	sun.light_color = Color("#fff3dc")
	sun.light_energy = 0.82
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 45.0
	world.add_child(sun)
	var water := PlaneMesh.new()
	water.size = Vector2(180, LENGTH+260)
	var sea := _mesh(world,water,Vector3(0,-2.6,-LENGTH/2),Color("#297b9b"))
	sea.material_override = _mat(Color('#297b9b'),0.8,true)
	_block(world,Vector3(0,-0.39,-LENGTH/2),Vector3(WIDTH+0.8,0.7,LENGTH+22),Color("#197ca2"))
	_block(world,Vector3(0,-0.08,-LENGTH/2),Vector3(WIDTH,0.2,LENGTH+20),Color("#557b99"))
	for sign_x in [-1,1]:
		_block(world,Vector3(sign_x*6.05,0.06,-LENGTH/2),Vector3(0.26,0.2,LENGTH+20),Color("#71e9ce"))
		_block(world,Vector3(sign_x*6.38,0.1,-LENGTH/2),Vector3(0.18,0.18,LENGTH+20),Color("#edfcff"))
	for i in range(34):
		var z := -float(i)*8.0
		_block(world,Vector3(0,0.034,z),Vector3(0.12,0.035,2.4),Color("#adc7d8"))
		for sx in [-1,1]:
			if i%2==0:
				_block(world,Vector3(sx*5.8,0.04,z),Vector3(0.4,0.04,1.5),Color("#ffffff"))
				_block(world,Vector3(sx*6.36,-1.45,z),Vector3(0.48,2.0,0.66),Color("#2f92b0"))
			if i%3==0:
				var isl := CylinderMesh.new()
				isl.top_radius = 2.0 + float(i%5)*0.2
				isl.bottom_radius = 1.6
				isl.height = 1.4
				isl.radial_segments = 6
				var x := float(sx)*(10.0+float(i%4)*1.5)
				_mesh(world,isl,Vector3(x,-1.9,z-3),Color("#f5e8c8"))
				_ball(world,Vector3(x,-0.9,z-3),1.0,Color("#31caa1"),Vector3(1.4,0.4,1.15))
				_ball(world,Vector3(x+0.8,-0.4,z-3.5),0.75,Color("#7be1ad"),Vector3(0.8,1.25,0.8))
	for i in range(16):
		var z := float(i)*(-17.0)
		for sx in [-1,1]:
			_block(world,Vector3(sx*(16.0+float(i%3)*2.5),-2.27,z),Vector3(4.0,0.02,0.10),Color("#90e5ed"))
	# 终点线、领奖台与远景
	for i in range(12):
		for j in range(2):
			_block(world,Vector3(-5.5+i,0.05,-LENGTH+float(j)*0.58-0.3),Vector3(1,0.05,0.58),NAVY if (i+j)%2==0 else WHITE)
	finish_arch.append(_block(world,Vector3(-5.65,2.0,-LENGTH),Vector3(0.48,4.0,0.65),MINT))
	finish_arch.append(_block(world,Vector3(5.65,2.0,-LENGTH),Vector3(0.48,4.0,0.65),MINT))
	finish_arch.append(_block(world,Vector3(0,4.0,-LENGTH),Vector3(11.8,0.95,0.7),NAVY))
	finish_arch.append(_tag(world,Vector3(0,4.05,-LENGTH+0.4),"F I N I S H",64,0.012,WHITE))
	# 独立战斗平台
	_block(world,Vector3(0,-0.28,-LENGTH-16),Vector3(13.5,0.55,22),Color("#284f72"))
	_block(world,Vector3(0,0.035,-LENGTH-16),Vector3(12.0,0.15,21),Color("#7295a9"))
	for sx in [-1,1]:
		_block(world,Vector3(sx*6.1,0.28,-LENGTH-16),Vector3(0.22,0.5,21),MINT)
		_block(world,Vector3(sx*5.8,0.09,-LENGTH-16),Vector3(0.12,0.04,21),WHITE)
	for i in range(6):
		_block(world,Vector3(-5.5+i*2.2,0.11,-LENGTH-25),Vector3(0.45,0.08,1.0),MINT)
	camera = Camera3D.new()
	camera.fov = 58
	camera.current=true
	camera.far=135
	add_child(camera)
	_update_camera(1.0)

func _build_level() -> void:
	if is_instance_valid(level_root):
		remove_child(level_root)
		level_root.queue_free()
	level_root = Node3D.new()
	add_child(level_root)
	gates.clear()
	squads.clear()
	traps.clear()
	rescues.clear()
	rescue_total=0
	for a in finish_arch:a.show()
	for i in range(GATE_Z.size()):
		var node := Node3D.new()
		level_root.add_child(node)
		node.position.z = -GATE_Z[i]
		var l := _make_gate(node,-3.0,"?")
		var r := _make_gate(node,3.0,"?")
		gates.append({"z":GATE_Z[i],"left":"?","right":"?","node":node,"l":l,"r":r,"used":false,"i":i,"basis":-1,"locked":false})
		node.hide()
	for ei in range(ENEMIES[level].size()):
		var e:Array=ENEMIES[level][ei]
		var group := Node3D.new()
		level_root.add_child(group)
		group.position = Vector3(float(e[1]),0,-float(e[0]))
		var n := int(e[2])
		var offsets := _formation(n)
		var mm := _make_people(group,RED,n)
		var tag := _tag(group,Vector3(0,1.9,0),str(n),68,0.013,Color("#ffced1"))
		squads.append({"z":float(e[0]),"x":float(e[1]),"n":n,"node":group,"offsets":offsets,"mm":mm,"scale":_person_scale(n),"label":tag,"home_x":float(e[1]),"moving":level>=1 and ei%3==1})
	for e in TRAPS[level]:
		_make_trap(e)
	for e in RESCUES[level]:
		_make_rescue(e)
	player = Node3D.new()
	level_root.add_child(player)
	var mm := _make_people(player,BLUE,1)
	bodies=mm[0]
	heads=mm[1]
	feet=mm[2]
	crowd_label=_tag(player,Vector3(0,1.65,0),"1",82,0.014,WHITE)
	count=1
	distance=0.0
	player_x=0.0
	target_x=0.0
	prev_pos=Vector2.ZERO
	dragging=false
	drag_id=-1
	boss_hp=0
	boss_max_hp=0
	boss_hit_count=0
	boss_round=0
	boss_danger.clear()
	boss_time=0
	boss_shot=0
	boss_attack_active=false
	_spawn_boss()
	_set_crowd(1)
	boss_bar.hide()
	boss_ui.hide()
	_update_hud()
	_update_camera(1.0)
	_update_gates()

func _make_gate(parent: Node3D, x: float, equation: String) -> Label3D:
	var c := Color("#5cd8ed")
	_block(parent,Vector3(x,1.77,0),Vector3(5.7,3.4,0.08),Color(c,0.20),true)
	for sx in [-1,1]:
		_block(parent,Vector3(x+sx*2.79,1.8,0),Vector3(0.18,3.6,0.34),c)
		_ball(parent,Vector3(x+sx*2.79,3.61,0),0.16,WHITE)
	_block(parent,Vector3(x,3.55,0),Vector3(5.7,0.64,0.4),NAVY)
	_block(parent,Vector3(x,0.08,0),Vector3(5.6,0.10,0.44),c)
	return _tag(parent,Vector3(x,3.52,0.3),equation,86,0.014,WHITE)

func _instance_multimesh(parent: Node3D, mesh: Mesh, col: Color) -> MultiMeshInstance3D:
	var m := MultiMesh.new()
	m.transform_format=MultiMesh.TRANSFORM_3D
	m.mesh=mesh
	var n := MultiMeshInstance3D.new()
	n.multimesh=m
	n.material_override=_mat(col)
	parent.add_child(n)
	return n

func _make_people(parent: Node3D, color: Color, n: int) -> Array:
	var body := CapsuleMesh.new()
	body.radius=0.20
	body.height=0.57
	body.radial_segments=8
	body.rings=3
	var head := SphereMesh.new()
	head.radius=0.20
	head.height=0.4
	head.radial_segments=10
	head.rings=5
	var foot := CapsuleMesh.new()
	foot.radius=0.09
	foot.height=0.27
	foot.radial_segments=6
	foot.rings=2
	var b := _instance_multimesh(parent,body,color)
	var h := _instance_multimesh(parent,head,color.lightened(0.18))
	var f := _instance_multimesh(parent,foot,color.darkened(0.18))
	_update_people(b,h,f,n,0.0)
	return [b,h,f]

func _formation_radius(n: int) -> float:
	return minf(2.5, 0.22 + sqrt(float(maxi(1,n)))*0.20)

func _update_people(b: MultiMeshInstance3D,h: MultiMeshInstance3D,f: MultiMeshInstance3D,n: int,t: float) -> void:
	_draw_offsets(b,h,f,_formation(n),_person_scale(n),t)

func _person_scale(n: int) -> float:
	return clampf(8.0/sqrt(float(maxi(1,n))),0.4,1.0)

func _formation(n: int) -> Array[Vector2]:
	var a: Array[Vector2]=[]
	var radius:=_formation_radius(n)
	var stretch:=clampf(sqrt(float(maxi(1,n)))/8.0,1.0,2.8)
	for i in range(n):
		var r:=radius*sqrt(float(i)/float(maxi(1,n-1)))
		var angle:=float(i)*2.39996323
		a.append(Vector2(cos(angle)*r,sin(angle)*r*stretch))
	return a

func _draw_offsets(b: MultiMeshInstance3D,h: MultiMeshInstance3D,f: MultiMeshInstance3D,offsets: Array,sc: float,t: float) -> void:
	var shown:=offsets.size()
	if b.multimesh.instance_count!=shown:
		b.multimesh.instance_count=shown
		h.multimesh.instance_count=shown
		f.multimesh.instance_count=shown*2
	var person_basis:=Basis.IDENTITY.scaled(Vector3.ONE*sc)
	for i in range(shown):
		var p:Vector2=offsets[i]
		var bob:=sin(t*19+float(i)*1.8)*0.07 if t>0 else 0.0
		b.multimesh.set_instance_transform(i,Transform3D(person_basis,Vector3(p.x,(0.49+bob)*sc,p.y)))
		h.multimesh.set_instance_transform(i,Transform3D(person_basis,Vector3(p.x,(0.88+bob)*sc,p.y)))
		for j in range(2):
			var stride:=sin(t*19+float(i)*1.8+j*PI)*0.11 if t>0 else 0.0
			var basis:=Basis(Vector3.RIGHT,stride*3.0).scaled(Vector3.ONE*sc)
			f.multimesh.set_instance_transform(i*2+j,Transform3D(basis,Vector3(p.x+(j*2-1)*0.115*sc,(0.16+maxf(0.0,stride)*0.35)*sc,p.y+stride*sc)))

func _set_crowd(n: int) -> void:
	count=maxi(0,n)
	blue_offsets=_formation(count)
	blue_scale=_person_scale(count)
	scale_target=blue_scale
	reform_wait=0.0
	reform_dirty=false
	reform_active=false
	formation_target.clear()
	_update_bound()
	_draw_offsets(bodies,heads,feet,blue_offsets,blue_scale,0)

func _schedule_reform() -> void:
	reform_dirty=true
	reform_active=false
	reform_wait=0.04 if state=="boss" else 0.18

func _sort_position(a:Vector2,b:Vector2)->bool:
	if absf(a.x-b.x)<0.00001:return a.y<b.y
	return a.x<b.x

func _reform_step(delta:float)->void:
	if reform_dirty:
		reform_wait-=delta
		if reform_wait<=0:
			reform_dirty=false
			formation_target=_formation(count)
			# Match left-to-right to reduce routes crossing and preserve continuity.
			blue_offsets.sort_custom(_sort_position)
			formation_target.sort_custom(_sort_position)
			scale_target=_person_scale(count)
			reform_active=true
	if reform_active:
		var blend:=1.0-exp(-13.0*delta)
		var max_gap:=0.0
		for i in range(blue_offsets.size()):
			blue_offsets[i]=blue_offsets[i].lerp(formation_target[i],blend)
			max_gap=maxf(max_gap,blue_offsets[i].distance_to(formation_target[i]))
		blue_scale=lerpf(blue_scale,scale_target,blend)
		if max_gap<0.02 and absf(blue_scale-scale_target)<0.01:
			blue_offsets.assign(formation_target)
			blue_scale=scale_target
			reform_active=false
		_update_bound()

func _update_bound() -> void:
	blue_bound=0.3
	for p in blue_offsets:
		blue_bound=maxf(blue_bound,absf(p.x)+0.25*blue_scale)

func _gate_pair(n: int,i: int,lv: int) -> Array[String]:
	var rng:=RandomNumberGenerator.new()
	rng.seed=12397+lv*99991+i*1307+n*17
	var ratio:=1.0+rng.randf_range(0.08,0.28)*(1.0 if rng.randi_range(0,1)==0 else -1.0)
	var a:String
	var b:String
	if n<=3:
		var k:=rng.randi_range(23+lv*8,29+lv*8)
		a="+"+str(k*n)
		b="×"+str(k+rng.randi_range(0,2))
	elif n<10:
		var k:=rng.randi_range(9+lv,14+lv)
		a="+"+str(k)
		b="×"+str(1.0+float(k)/float(n)*ratio).pad_decimals(1)
	elif lv>=1 and i%4==2 and n>=20:
		var loss:=maxi(2,int(n*0.22))
		a="×2-"+str(loss)
		b="+"+str(maxi(2,int((n-loss)*ratio)))
	elif lv>=2 and i%4==3 and n>=65:
		a="-"+str(maxi(1,int(n*0.20*ratio)))
		b="÷1.25"
	elif i%3==1:
		a="+"+str(maxi(2,int(n*0.5*ratio)))
		b="×1.5"
	elif i%3==2:
		a="+"+str(maxi(3,int(n*0.75*ratio)))
		b="×1.75"
	else:
		a="+"+str(maxi(4,int(n*ratio)))
		b="×2"
	if rng.randi_range(0,1)==0:return [a,b]
	return [b,a]

func _update_gates() -> void:
	# Gates stay hidden outside reveal range. At reveal the count is snapshotted;
	# the visible equations never change, even when pickups or combat change count.
	for g in gates:
		var d:float=float(g["z"])-distance
		if g["used"] or g["locked"] or d>22.1 or d<0.0:continue
		var label_pos:=Vector3(0,3.55,-float(g["z"]))
		var on_screen:=not camera.is_position_behind(label_pos) and get_viewport().get_visible_rect().has_point(camera.unproject_position(label_pos))
		if not on_screen and d>12.0:continue
		_lock_gate(g)

func _lock_gate(g:Dictionary)->void:
	if g["locked"]:return
	var pair:=_gate_pair(count,int(g["i"]),level)
	g["basis"]=count
	g["locked"]=true
	g["left"]=pair[0]
	g["right"]=pair[1]
	g["l"].text=pair[0].replace("×","x").replace("÷","/")
	g["r"].text=pair[1].replace("×","x").replace("÷","/")
	g["l"].font_size=68 if pair[0].length()>5 else 86
	g["r"].font_size=68 if pair[1].length()>5 else 86
	g["node"].show()

func _make_rescue(e:Array)->void:
	var group:=Node3D.new()
	level_root.add_child(group)
	group.position=Vector3(float(e[1]),0,-float(e[0]))
	var n:=int(e[2])
	var mm:=_make_people(group,Color("#43dd93"),n)
	var tag:=_tag(group,Vector3(0,1.7,0),"+"+str(n),62,0.013,Color("#9fffc7"))
	_block(group,Vector3(0,0.075,0),Vector3(2.5,0.05,2.0),Color(0.18,0.9,0.45,0.24),true)
	rescues.append({"z":float(e[0]),"x":float(e[1]),"node":group,"offsets":_formation(n),"mm":mm,"scale":_person_scale(n),"label":tag})

func _rescue_contacts(cent_a:Vector2,cent_b:Vector2,r:Dictionary)->int:
	var neutral:Array=r["offsets"]
	if neutral.is_empty() or count<=0:return 0
	var center:=Vector2(float(r["x"]),-float(r["z"]))
	var remain:Array[Vector2]=[]
	var join:Array[Vector2]=[]
	for offset in neutral:
		var point:Vector2=center+offset
		var touched:=false
		for off in blue_offsets:
			if _segment_dist(cent_a+off,cent_b+off,point)<0.34*(blue_scale+float(r["scale"])):
				touched=true
				break
		if touched:join.append(point-cent_b)
		else:remain.append(offset)
	if join.is_empty():return 0
	blue_offsets.append_array(join)
	count=blue_offsets.size()
	rescue_total+=join.size()
	r["offsets"]=remain
	r["label"].text="+"+str(remain.size())
	var mm:Array=r["mm"]
	_draw_offsets(mm[0],mm[1],mm[2],remain,r["scale"],0)
	if remain.is_empty():r["node"].hide()
	_update_bound()
	_schedule_reform()
	return join.size()

func _make_trap(e: Array) -> void:
	var root:=Node3D.new()
	level_root.add_child(root)
	root.position=Vector3(float(e[1]),0,-float(e[0]))
	var w:=float(e[2])
	var depth:=float(e[3])
	var moving:=int(e[4])==1
	_block(root,Vector3(0,0.09,0),Vector3(w,0.12,depth),Color("#ef9d38"))
	_block(root,Vector3(0,0.18,0),Vector3(w-0.10,0.13,depth-0.10),Color("#6c4354"))
	if moving:
		var blade:=CylinderMesh.new()
		blade.top_radius=depth/2
		blade.bottom_radius=depth/2
		blade.height=0.18
		blade.radial_segments=16
		for i in range(3):
			var m:=_mesh(root,blade,Vector3((i-1)*w/3,0.30,0),Color("#f8c65a"))
			m.rotation_degrees.y=20*i
	else:
		var spike:=CylinderMesh.new()
		spike.top_radius=0.0
		spike.bottom_radius=0.15
		spike.height=0.5
		spike.radial_segments=6
		for i in range(maxi(1,int(w/0.37))):
			for j in range(maxi(1,int(depth/0.38))):
				_mesh(root,spike,Vector3(-w/2+0.2+i*0.37,0.39,-depth/2+0.2+j*0.38),Color("#ffb74b"))
	traps.append({"z":float(e[0]),"x":float(e[1]),"w":w,"d":depth,"moving":moving,"node":root})

func _segment_dist(a: Vector2,b: Vector2,p: Vector2)->float:
	var ab:=b-a
	var t:=clampf((p-a).dot(ab)/maxf(ab.length_squared(),0.000001),0,1)
	return (a+ab*t).distance_to(p)

func _red_contacts(cent_a: Vector2,cent_b: Vector2,s: Dictionary) -> int:
	var red:Array=s["offsets"]
	if red.is_empty():return 0
	var center:=Vector2(float(s["x"]),-float(s["z"]))
	var hit_blue:Dictionary={}
	var hit_red:Dictionary={}
	var radius:=0.23*(blue_scale+float(s["scale"]))
	var extent:=0.0
	for q in red: extent=maxf(extent,(q as Vector2).length())
	for i in range(blue_offsets.size()):
		var a:=cent_a+blue_offsets[i]
		var b:=cent_b+blue_offsets[i]
		if _segment_dist(a,b,center)>extent+radius+0.2:continue
		for j in range(red.size()):
			if hit_red.has(j):continue
			if _segment_dist(a,b,center+red[j])<=radius:
				hit_blue[i]=true
				hit_red[j]=true
				break
	if hit_blue.is_empty():return 0
	var bsurvive:Array[Vector2]=[]
	var rsurvive:Array[Vector2]=[]
	for i in range(blue_offsets.size()):
		if not hit_blue.has(i):bsurvive.append(blue_offsets[i])
	for i in range(red.size()):
		if not hit_red.has(i):rsurvive.append(red[i])
	blue_offsets=bsurvive
	count=blue_offsets.size()
	s["offsets"]=rsurvive
	s["n"]=rsurvive.size()
	var mm:Array=s["mm"]
	_draw_offsets(mm[0],mm[1],mm[2],rsurvive,s["scale"],0.0)
	s["label"].text=str(rsurvive.size())
	if rsurvive.is_empty():s["node"].hide()
	_update_bound()
	_schedule_reform()
	return hit_blue.size()

func _trap_contacts(cent_a: Vector2,cent_b: Vector2,x: float,z: float,w: float,d: float)->int:
	var survivors:Array[Vector2]=[]
	var kills:=0
	var radius:=0.18*blue_scale
	var rect:=Rect2(Vector2(x-w/2-radius,z-d/2-radius),Vector2(w+radius*2,d+radius*2))
	for off in blue_offsets:
		var hit:=false
		for j in range(4):
			if rect.has_point(cent_a.lerp(cent_b,float(j)/3.0)+off):
				hit=true
				break
		if hit:kills+=1
		else:survivors.append(off)
	if kills>0:
		blue_offsets=survivors
		count=survivors.size()
		_update_bound()
		_schedule_reform()
	return kills

func _spawn_boss()->void:
	boss=Node3D.new()
	level_root.add_child(boss)
	boss.position=Vector3(0,0,-LENGTH-18)
	var col:Color=[Color("#dd5366"),Color("#bc5bde"),Color("#e88c3e"),Color("#536ee0"),Color("#dc3767")][level]
	_ball(boss,Vector3(0,2.0,0),1.55,col,Vector3(1.15,1.45,0.85))
	_ball(boss,Vector3(0,4.05,0),1.18,col.lightened(0.18))
	for sx in [-1,1]:
		_ball(boss,Vector3(sx*1.9,2.0,0),0.65,col,Vector3(0.85,2.0,1.0))
		_ball(boss,Vector3(sx*0.46,4.2,0.94),0.19,NAVY)
		_ball(boss,Vector3(sx*0.65,0.48,0.4),0.63,col.darkened(0.18))
	_block(boss,Vector3(0,5.25,0),Vector3(1.7,0.28,0.9),Color("#ffc85c"))
	for i in range(3):
		_block(boss,Vector3(-0.6+i*0.6,5.55,0),Vector3(0.32,0.48,0.6),Color("#ffc85c"))
	boss_tag=_tag(boss,Vector3(0,5.95,0),"BOSS",72,0.015,WHITE)
	boss_zone=_block(level_root,Vector3(0,0.21,-LENGTH-6),Vector3(4.6,0.05,9.0),Color(1,0.18,0.15,0.44),true)
	boss_zone.hide()
	boss_zone_right=_block(level_root,Vector3(0,0.21,-LENGTH-6),Vector3(4.6,0.05,9.0),Color(1,0.18,0.15,0.44),true)
	boss_zone_right.hide()

func _begin_boss()->void:
	state="boss"
	for a in finish_arch:a.hide()
	distance=LENGTH+6.0
	player.position.z=-distance
	prev_pos=Vector2(player_x,-distance)
	boss_max_hp=maxi(28+level*30,int(count*1.30))
	boss_hp=boss_max_hp
	boss_time=0.0
	boss_shot=0.0
	boss_attack_active=false
	boss_bar.max_value=boss_max_hp
	boss_bar.value=boss_hp
	boss_bar.show()
	boss_ui.show()
	boss_ui.text="BOSS  "+str(boss_hp)+("  ·  "+_warning_words() if boss_attack_active else "")
	_feedback("BOSS 挑战",true)

func _boss_step(delta:float)->void:
	boss_time+=delta
	boss_shot+=delta
	var strike_time:=2.15-level*0.07
	if not boss_attack_active and boss_time>=0.58:
		_boss_warning()
		if autotest and level==0 and not DisplayServer.get_name()=="headless":_capture("test_boss.png")
	if boss_time>=strike_time:
		var kills:=_boss_strike()
		if kills>0:_feedback("BOSS −"+str(kills),false)
		boss_hit_count+=kills
		boss_time=0
		boss_attack_active=false
		_hide_boss_zones()
		boss_tag.text="BOSS"
		boss_round+=1
		if count<1:
			_finish(false)
			return
	if boss_shot>=0.65:
		boss_shot=0
		boss_hp=maxi(0,boss_hp-maxi(1,int(count*0.17)))
		_boss_volley()
		boss_bar.value=boss_hp
		boss_ui.text="BOSS  "+str(boss_hp)+("  ·  "+_warning_words() if boss_attack_active else "")
		boss.scale=Vector3(1.05,0.94,1.05)
		var tw:=create_tween()
		tw.tween_property(boss,"scale",Vector3.ONE,0.18)
		if boss_hp==0:
			boss.hide()
			_hide_boss_zones()
			_finish(true)

func _crowd_center_x()->float:
	var mean:=0.0
	for off in blue_offsets:mean+=off.x
	return player_x+mean/float(maxi(1,count))

func _warning_words()->String:
	match boss_pattern:
		1:return "两侧危险"
		2:return "中间危险"
	return "躲开瞄准区"

func _boss_warning()->void:
	boss_attack_active=true
	boss_danger.clear()
	boss_width=4.0+level*0.22
	boss_pattern=(boss_round+level)%3
	if boss_round==0:boss_pattern=0
	if boss_pattern==0:
		boss_attack_x=clampf(_crowd_center_x(),-4.0,4.0)
		boss_danger.append(Vector2(boss_attack_x,boss_width))
		boss_tag.text="TARGET"
	elif boss_pattern==1:
		boss_attack_x=0.0
		boss_danger.append(Vector2(-4.0,3.8))
		boss_danger.append(Vector2(4.0,3.8))
		boss_tag.text="SIDES"
	else:
		boss_attack_x=0.0
		boss_danger.append(Vector2(0,4.8+level*0.15))
		boss_tag.text="CENTER"
	boss_ui.text="BOSS  "+str(boss_hp)+"  ·  "+_warning_words()
	var zones:Array=[boss_zone,boss_zone_right]
	for i in range(zones.size()):
		var zone:MeshInstance3D=zones[i]
		if i<boss_danger.size():
			var spec:Vector2=boss_danger[i]
			zone.position.x=spec.x
			zone.scale.x=spec.y/4.6
			zone.show()
		else:zone.hide()

func _boss_strike()->int:
	var kills:=0
	var center:=Vector2(player_x,-distance)
	for area in boss_danger:
		kills+=_trap_contacts(center,center,area.x,-LENGTH-6.0,area.y,9.0)
	return kills

func _hide_boss_zones()->void:
	if is_instance_valid(boss_zone):boss_zone.hide()
	if is_instance_valid(boss_zone_right):boss_zone_right.hide()
	boss_danger.clear()

func _apply_equation(n: int, eq: String) -> int:
	var expr:=eq.replace("x","×").replace("*","×").replace("/","÷").replace("%","×")
	var value:=float(n)
	var i:=0
	while i<expr.length():
		var op:=expr.substr(i,1)
		i+=1
		var start:=i
		while i<expr.length() and not expr.substr(i,1) in ["+","-","×","÷"]:
			i+=1
		var v:=float(expr.substr(start,i-start))
		match op:
			"+":value+=v
			"-":value-=v
			"×":value*=v
			"÷":value/=maxf(0.00001,v)
	return maxi(0,int(floor(value)))

func _boss_volley()->void:
	for i in range(mini(5,count)):
		var orb:=_ball(level_root,player.position+Vector3((i-2)*0.35,0.7,0),0.13,Color("#87ecff"))
		var tw:=create_tween()
		tw.tween_property(orb,"position",boss.position+Vector3((i-2)*0.3,2.1,0),0.22)
		tw.tween_callback(orb.queue_free)

func _process(delta: float) -> void:
	clock_time += 0.045 if autotest else delta
	if message_timer>0:
		message_timer-=delta
		message_ui.modulate.a=clampf(message_timer*2.5,0,1)
	if state!="running" and state!="boss":
		return
	var old_distance:=distance
	var old_center:=Vector2(player_x,-distance)
	if autotest:
		delta=0.045
		_auto_steer()
	else:
		var dir:=Input.get_axis("ui_left","ui_right")
		if Input.is_physical_key_pressed(KEY_A):dir-=1
		if Input.is_physical_key_pressed(KEY_D):dir+=1
		target_x+=dir*8.5*delta
	_reform_step(delta)
	var bound:=WIDTH*0.5-blue_bound-0.2
	target_x=clampf(target_x,-bound,bound)
	player_x=lerpf(player_x,target_x,1-exp(-14*delta))
	if state=="running":
		distance=minf(LENGTH,distance+SPEED*delta)
	player.position=Vector3(player_x,0,-distance)
	var center:=Vector2(player_x,-distance)
	if state=="boss":
		_boss_step(delta)
	else:
		for g in gates:
			if not g["used"] and old_distance<float(g["z"]) and distance>=float(g["z"]):
				g["used"]=true
				if not g["locked"]:_lock_gate(g)
				var eq:String=g["left"] if player_x<0 else g["right"]
				var prev:=count
				_set_crowd(_apply_equation(count,eq))
				g["node"].hide()
				_feedback(eq+"   ("+("%+d" % (count-prev))+")",count>=prev)
		var red_lost:=0
		for red in squads:
			var prior_x:=float(red["x"])
			if red["moving"]:
				red["x"]=clampf(float(red["home_x"])*0.35+sin(clock_time*0.8+float(red["z"]))*3.0,-3.7,3.7)
				red["node"].position.x=red["x"]
			if not red["offsets"].is_empty() and absf(distance-float(red["z"]))<12.0:
				red_lost+=_red_contacts(old_center+Vector2(float(red["x"])-prior_x,0),center,red)
		if red_lost>0:
			tested_red=true
			_feedback("−"+str(red_lost),false)
		var trap_lost:=0
		for t in traps:
			var x:=float(t["x"])
			if t["moving"]:
				x=sin(clock_time*0.92+float(t["z"]))*3.8
				t["node"].position.x=x
			if absf(distance-float(t["z"]))<12.0:
				trap_lost+=_trap_contacts(old_center,center,x,-float(t["z"]),float(t["w"]),float(t["d"]))
		if trap_lost>0:
			tested_trap=true
			_feedback("陷阱 −"+str(trap_lost),false)
		var rescued:=0
		for r in rescues:
			if absf(distance-float(r["z"]))<12.0:
				rescued+=_rescue_contacts(old_center,center,r)
		if rescued>0:_feedback("救援 +"+str(rescued),true)
		if count<1:
			_finish(false)
		elif distance>=LENGTH:
			_begin_boss()
	_draw_offsets(bodies,heads,feet,blue_offsets,blue_scale,clock_time)
	crowd_label.text=str(count)
	_update_camera(1-exp(-7*delta))
	if state=="running":_update_gates()
	_update_hud()

func _input(event: InputEvent) -> void:
	if state!="running" and state!="boss":
		return
	if event is InputEventScreenTouch:
		if event.pressed and drag_id==-1:
			drag_id=event.index
		elif not event.pressed and drag_id==event.index:
			drag_id=-1
	elif event is InputEventScreenDrag and event.index==drag_id:
		target_x+=event.relative.x*0.024
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and drag_id==-1:
		dragging=event.pressed
	elif event is InputEventMouseMotion and dragging and drag_id==-1:
		target_x+=event.relative.x*0.024
	elif event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE:
		_pause()

func _update_camera(weight: float) -> void:
	var pos := Vector3(player_x*0.16,17.5,-distance+14.4)
	camera.position=camera.position.lerp(pos,weight)
	camera.look_at(Vector3(player_x*0.12,0.0,-distance-6.5))

func _style(bg: Color, radius: int, border: Color=Color.TRANSPARENT) -> StyleBoxFlat:
	var s:=StyleBoxFlat.new()
	s.bg_color=bg
	s.set_corner_radius_all(radius)
	s.border_color=border
	s.set_border_width_all(2 if border.a>0 else 0)
	return s

func _label(words: String, px: int, col: Color) -> Label:
	var l:=Label.new()
	l.text=words
	l.add_theme_font_override("font",font_main)
	l.add_theme_font_size_override("font_size",px)
	l.add_theme_color_override("font_color",col)
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return l

func _build_ui() -> void:
	hud=CanvasLayer.new()
	add_child(hud)
	var root:=Control.new()
	hud.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var top:=PanelContainer.new()
	root.add_child(top)
	top.anchor_right=1
	top.offset_left=18
	top.offset_right=-18
	top.offset_top=16
	top.offset_bottom=112
	top.mouse_filter=Control.MOUSE_FILTER_IGNORE
	top.add_theme_stylebox_override("panel",_style(Color(0.045,0.14,0.25,0.92),22))
	var box:=VBoxContainer.new()
	top.add_child(box)
	box.add_theme_constant_override("separation",4)
	var row:=HBoxContainer.new()
	box.add_child(row)
	level_ui=_label("第 01 关",20,Color("#b2e6fb"))
	level_ui.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row.add_child(level_ui)
	count_ui=_label("1",36,WHITE)
	count_ui.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row.add_child(count_ui)
	high_ui=_label("纪录 0",18,Color("#b2e6fb"))
	high_ui.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row.add_child(high_ui)
	var pause:=Button.new()
	pause.text="Ⅱ"
	pause.add_theme_font_override("font",font_main)
	pause.add_theme_font_size_override("font_size",22)
	pause.add_theme_color_override("font_color",WHITE)
	pause.add_theme_stylebox_override("normal",_style(Color("#275678"),10))
	pause.add_theme_stylebox_override("hover",_style(Color("#397596"),10))
	pause.custom_minimum_size=Vector2(44,40)
	pause.pressed.connect(_pause)
	row.add_child(pause)
	progress_ui=ProgressBar.new()
	progress_ui.max_value=100
	progress_ui.show_percentage=false
	progress_ui.custom_minimum_size=Vector2(0,13)
	progress_ui.add_theme_stylebox_override("background",_style(Color("#2a4d6a"),8))
	progress_ui.add_theme_stylebox_override("fill",_style(MINT,8))
	box.add_child(progress_ui)
	message_ui=_label("",44,WHITE)
	message_ui.add_theme_constant_override("outline_size",12)
	message_ui.add_theme_color_override("font_outline_color",NAVY)
	root.add_child(message_ui)
	boss_ui=_label("BOSS",20,WHITE)
	root.add_child(boss_ui)
	boss_ui.anchor_right=1
	boss_ui.offset_top=118
	boss_ui.offset_bottom=148
	boss_bar=ProgressBar.new()
	root.add_child(boss_bar)
	boss_bar.anchor_right=1
	boss_bar.offset_left=35
	boss_bar.offset_right=-35
	boss_bar.offset_top=150
	boss_bar.offset_bottom=165
	boss_bar.show_percentage=false
	boss_bar.add_theme_stylebox_override("background",_style(NAVY,8))
	boss_bar.add_theme_stylebox_override("fill",_style(RED,8))
	message_ui.anchor_right=1.0
	message_ui.anchor_top=0.40
	message_ui.anchor_bottom=0.40
	message_ui.offset_top=-30
	message_ui.offset_bottom=30
	var hint:=_label("←     拖动控制     →",21,Color("#244864"))
	root.add_child(hint)
	hint.anchor_left=0
	hint.anchor_right=1
	hint.anchor_top=1
	hint.anchor_bottom=1
	hint.offset_top=-55
	hint.offset_bottom=-15
	overlay=PanelContainer.new()
	overlay.add_theme_stylebox_override("panel",_style(Color(0.04,0.12,0.22,0.96),28,Color("#58cde3")))
	root.add_child(overlay)
	overlay.anchor_left=0.075
	overlay.anchor_right=0.925
	overlay.anchor_top=0.31
	overlay.anchor_bottom=0.68
	var m:=MarginContainer.new()
	m.add_theme_constant_override("margin_left",24)
	m.add_theme_constant_override("margin_right",24)
	m.add_theme_constant_override("margin_top",20)
	m.add_theme_constant_override("margin_bottom",20)
	overlay.add_child(m)
	var vb:=VBoxContainer.new()
	vb.alignment=BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation",20)
	m.add_child(vb)
	title_ui=_label("",43,WHITE)
	vb.add_child(title_ui)
	info_ui=_label("",22,Color("#add5e8"))
	info_ui.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(info_ui)
	action_ui=Button.new()
	action_ui.text="开始"
	action_ui.add_theme_font_override("font",font_main)
	action_ui.add_theme_font_size_override("font_size",27)
	action_ui.add_theme_color_override("font_color",NAVY)
	action_ui.add_theme_color_override("font_hover_color",NAVY)
	action_ui.add_theme_color_override("font_pressed_color",NAVY)
	action_ui.add_theme_stylebox_override("normal",_style(MINT,18))
	action_ui.add_theme_stylebox_override("hover",_style(Color("#88f8d1"),18))
	action_ui.add_theme_stylebox_override("pressed",_style(Color("#2abf92"),18))
	action_ui.custom_minimum_size=Vector2(0,65)
	action_ui.pressed.connect(_on_action)
	vb.add_child(action_ui)

func _pause() -> void:
	if state=="running" or state=="boss":
		paused_from=state
		state="paused"
		dragging=false
		drag_id=-1
		_show_overlay("暂停","准备好了就继续奔跑","继续")

func _show_overlay(title: String,info: String,button: String) -> void:
	title_ui.text=title
	info_ui.text=info
	action_ui.text=button
	overlay.show()

func _on_action() -> void:
	if state=="paused":
		state=paused_from
		overlay.hide()
		return
	if state=="won":
		level=(level+1)%5
		_build_level()
	elif state=="lost":
		_build_level()
	state="running"
	overlay.hide()

func _update_hud() -> void:
	count_ui.text=str(count)
	level_ui.text="第 %02d 关" % (level+1)
	high_ui.text="纪录 "+str(best)
	progress_ui.value=minf(100.0,100*distance/LENGTH)

func _feedback(words: String,good: bool) -> void:
	message_ui.text=words
	message_ui.add_theme_color_override("font_color",MINT if good else Color("#ff8998"))
	message_timer=1.1
	message_ui.modulate.a=1
	_play_sfx(sound_gate if good else sound_hit)
	if OS.has_feature("mobile") and not autotest:
		Input.vibrate_handheld(25 if good else 60)

func _finish(win: bool) -> void:
	state="won" if win else "lost"
	_draw_offsets(bodies,heads,feet,blue_offsets,blue_scale,0.0)
	crowd_label.text=str(count)
	boss_bar.hide()
	boss_ui.hide()
	_hide_boss_zones()
	if win:
		best=maxi(best,count)
		if not autotest:_save_best()
		var title:="五关通关！" if level==4 else "击败 BOSS！"
		var button:="重新挑战五关" if level==4 else "下一关"
		_show_overlay(title,"最终人数  "+str(count)+"\n最高纪录  "+str(best),button)
		_play_sfx(sound_win)
	else:
		_show_overlay("全军覆没","队伍人数归零\n再试一次，选对路线！","重新挑战")
		_play_sfx(sound_hit)
	_update_hud()

func _sound(freq: float, duration: float, good: bool) -> AudioStreamWAV:
	var sample:=AudioStreamWAV.new()
	sample.format=AudioStreamWAV.FORMAT_16_BITS
	sample.mix_rate=22050
	var data:=PackedByteArray()
	data.resize(int(duration*sample.mix_rate)*2)
	for i in range(data.size()/2):
		var t:=float(i)/sample.mix_rate
		var env:=sin(PI*clampf(t/duration,0,1))*exp(-t*5)
		var wave:=sin(TAU*(freq*t+(freq*0.7 if good else -freq*0.5)*t*t/duration))
		data.encode_s16(i*2,int(wave*env*15000))
	sample.data=data
	return sample

func _play_sfx(s: AudioStreamWAV) -> void:
	if is_instance_valid(tone):
		tone.stream=s
		tone.play()

func _load_best() -> void:
	var c:=ConfigFile.new()
	if c.load("user://record.cfg")==OK:
		best=int(c.get_value("score","best",0))

func _save_best() -> void:
	var c:=ConfigFile.new()
	c.set_value("score","best",best)
	c.save("user://record.cfg")

func _auto_steer() -> void:
	test_tick+=1
	if test_tick>16000:
		push_error("Timeout")
		get_tree().quit(1)
		return
	if state=="boss":
		if boss_attack_active:
			if boss_pattern==1:target_x=0.0
			else:target_x=-3.7 if boss_attack_x>=0 else 3.7
		return
	var gate:Dictionary={}
	for g in gates:
		var d:=float(g["z"])-distance
		if not g["used"] and d>0 and d<22.2 and g["basis"]>=0:
			gate=g
			break
	var best_score:=1e12
	var bound:=WIDTH*0.5-blue_bound-0.2
	for candidate in [-bound,-2.0,0.0,2.0,bound]:
		var x:=clampf(candidate,-bound,bound)
		var score:=absf(player_x-x)*0.12
		if not gate.is_empty():
			var d:=float(gate["z"])-distance
			if d<8.0:
				var left:=_apply_equation(count,gate["left"])
				var right:=_apply_equation(count,gate["right"])
				var chosen:=left if x<0 else right
				score+=float(maxi(left,right)-chosen)*1.3
				if absf(x)<0.8:score+=1000
		for red in squads:
			var d:=float(red["z"])-distance
			if d>-5 and d<12 and not red["offsets"].is_empty():
				var weight:=1.0 if d<6 else 0.5
				var px:=float(red["x"])
				if red["moving"] and d>0:px=clampf(float(red["home_x"])*0.35+sin((clock_time+d/SPEED)*0.8+float(red["z"]))*3.0,-3.7,3.7)
				var gap:=absf(x-px)
				var overlap:=maxf(0.0,blue_bound+_formation_radius(int(red["n"]))-gap)
				score+=overlap*float(red["n"])*weight*0.9
		for t in traps:
			var d:=float(t["z"])-distance
			if d>-6 and d<12:
				var tx:=float(t["node"].position.x)
				var weight:=1.0 if d<6 else 0.45
				if t["moving"] and d>0:
					tx=sin((clock_time+d/SPEED)*0.92+float(t["z"]))*3.8
				var overlap:=maxf(0.0,blue_bound+float(t["w"])/2-absf(x-tx))
				score+=overlap*maxf(6,count*0.6)*weight
		for r in rescues:
			var d:=float(r["z"])-distance
			if d>-2 and d<7 and not r["offsets"].is_empty():
				score-=maxf(0,2.5-absf(x-float(r["x"])))*float(r["offsets"].size())*0.25
		if score<best_score:
			best_score=score
			target_x=x
	if test_tick==120 and not DisplayServer.get_name()=="headless":
		_capture("test_race.png")

func _capture(name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://"+name)

func _run_checks() -> void:
	assert(_apply_equation(1,"+10")==11)
	assert(_apply_equation(11,"×2")==22)
	assert(_apply_equation(11,"×0.5")==5)
	assert(_apply_equation(11,"÷2")==5)
	assert(_apply_equation(1,"-10")==0)
	assert(_gate_pair(12,1,0)!=_gate_pair(40,1,0))
	assert(_apply_equation(20,"×2-8")==32)
	var gate:Dictionary=gates[0]
	_lock_gate(gate)
	var eq_before:String=gate["left"]
	var basis_before:int=gate["basis"]
	_set_crowd(40)
	_update_gates()
	assert(gate["left"]==eq_before and gate["basis"]==basis_before and gate["locked"])
	# Repeated targeted impacts on a stationary group must keep causing damage after compaction.
	_set_crowd(300)
	state="boss"
	distance=LENGTH+6
	player_x=0
	boss_round=0
	_boss_warning()
	var first:=_boss_strike()
	assert(first>0 and first<300 and count==300-first)
	for i in range(45):_reform_step(0.03)
	_boss_warning()
	assert(_boss_strike()>0)
	if count==0:_set_crowd(48)
	# Partial cut at an edge, then formation fills all holes.
	_set_crowd(48)
	var partial:=_trap_contacts(Vector2.ZERO,Vector2.ZERO,1.15,0,0.65,5)
	assert(partial>0 and count>0)
	for i in range(45):_reform_step(0.03)
	assert(not reform_active and not reform_dirty and blue_offsets.size()==count)
	var mean:=_crowd_center_x()
	assert(absf(mean)<0.2)
	boss_round=0
	_boss_warning()
	assert(_boss_strike()>0)
	_hide_boss_zones()
	state="ready"
	var r:Dictionary=rescues[0]
	_set_crowd(1)
	var old_neutral:int=r["offsets"].size()
	var neutral:Vector2=r["offsets"][0]+Vector2(r["x"],-r["z"])
	var found:=_rescue_contacts(neutral,neutral,r)
	assert(found>0 and count==1+found and r["offsets"].size()==old_neutral-found)
	print("PASS gate locks, compound math, refill formation and repeated boss attacks, rescue")
	_build_level()
	# A red squad remains partly alive after grazing only a single red member.
	var red:Dictionary=squads[0]
	_set_crowd(1)
	var off:Vector2=red["offsets"][0]
	var pos:=Vector2(red["x"],-red["z"])+off
	var before:int=red["n"]
	assert(_red_contacts(pos,pos,red)==1)
	assert(red["n"]==before-1 and count==0)
	_set_crowd(8)
	var initial:=count
	var p0:=blue_offsets[0]
	var casualties:=_trap_contacts(Vector2.ZERO,Vector2.ZERO,p0.x,p0.y,0.01,0.01)
	assert(casualties>0 and casualties<initial and count==initial-casualties)
	print("PASS individual red grazing, trap contacts, gate scaling")
	_build_level()
	await get_tree().process_frame
	_on_action()
	for i in range(5):
		while state=="running" or state=="boss":
			await get_tree().process_frame
		if state!="won":
			push_error("Autoplay failed level "+str(i+1)+" count "+str(count)+" distance "+str(distance)+" boss HP "+str(boss_hp))
			get_tree().quit(1)
			return
		print("PASS level ",i+1," boss defeated, end count ",count)
		if i==4 and not DisplayServer.get_name()=="headless":
			await _capture("test_finish.png")
		_on_action()
	assert(level==0 and count==1 and state=="running")
	_set_crowd(0)
	_finish(false)
	_on_action()
	assert(count==1 and state=="running")
	print("PASS five levels, all bosses, failures/retry")
	get_tree().quit(0)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED and (state=="running" or state=="boss"):
		_pause()