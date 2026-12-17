extends "res://systems/rendering/paper.gd"

var rng := RandomNumberGenerator.new()

func tree(at: Vector3, size: float, yaw: float, far := false) -> void:
	place(at,size,yaw)
	var base := frame
	var bark := ["492e25","855033","a86340","bd7b4f"]
	for i in (1 if far else 4):
		frame = base.scaled_local(Vector3(1.0-i*.14,1.0,1))
		cut([-1,0,-.57,.32,-.35,1,-.29,2.1,-.43,2.57,-1.35,3.15,-1.6,3.87,-1.28,3.28,-.48,2.98,-.59,4.75,-.18,5,.02,3.42,.55,3.86,.82,4.91,.82,3.89,1.6,4.3,1.23,3.88,.57,3.55,.19,2.93,.22,2.46,.65,2.85,1.52,3.04,1.83,3.5,1.63,2.9,.81,2.58,.32,2.02,.24,1.31,.44,.41,1,0], "446458" if far else bark[i], i*.071,.065)
	frame = base
	if not far:
		for i in 3:
			var offset := -.13+i*.13
			frame = base.translated_local(Vector3(offset,i*.18,0))
			cut([-.18,.11,-.04,.66,.02,1.17,-.05,1.8,-.03,2.32,-.11,1.82,-.03,1.14,-.08,.68],"673921",.22+i*.002,.002)
	frame = base
	var leaves := ["21473d","326452","558050","7e9946","a9b856"]
	for i in (3 if far else 7):
		var x := (i%3-1)*1.32 + rng.randf_range(-.22,.22)
		oval(x,4.1+i*.24+rng.randf_range(-.32,.32),rng.randf_range(1.04,1.48),1.17, "507969" if far else leaves[mini(4,i/2)],i*.094,.102)
	if not far:
		for i in 7:
			frame = base.translated_local(Vector3(1.38-i*.46,3.28+rng.randf_range(-.18,.22),.39)).rotated_local(Vector3.BACK,i*.47-1.4)
			leaf(.55,"92ab51")

func leaf(length: float,ink: String) -> void:
	var l := length
	cut([0,0,-.19*l,.32*l,-.18*l,.63*l,0,l,.19*l,.63*l,.18*l,.28*l],ink,0,.018)
	cut([0,0,-.021*l,.36*l,0,.85*l,.016*l,.32*l],"395539",.004,.003)

func bush(at: Vector3,size: float) -> void:
	place(at,size,rng.randf_range(-.55,.55))
	var base := frame
	var colors := ["245444","47784b","91a849","c3be57","649664"]
	var start := rng.randi_range(0,3)
	for i in 9:
		frame = base.translated_local(Vector3(0,0,i*.025)).rotated_local(Vector3.BACK,rng.randf_range(-1.28,1.28))
		leaf(rng.randf_range(.4,1.05),colors[(start+i/3)%5])

func pine(at: Vector3,size: float) -> void:
	for i in 3:
		place(at,size,i*PI/3+.25)
		rect(-.1,0,.2,1,"704831")
		cut([0,4,-.55,2.61,-.31,2.71,-.85,1.62,-.51,1.78,-1.12,.57,-.43,.76,0,.54,.61,.75,1.06,.61,.48,1.84,.8,1.67,.29,2.79,.53,2.62],["275446","487354","62834c"][i])

func house(at: Vector3,size: float,yaw: float,red: bool) -> void:
	place(at,size,yaw)
	var base := frame
	cut([-1.4,0,1.4,0,1.4,1.52,0,2.7,-1.4,1.52],"ffe1ac",0,2.15)
	rect(.69,1.88,.34,1.04,"94523a",-1.2,.4)
	rect(.63,2.83,.46,.14,"6b392e",-1.16,.49)
	for side in [-1,1]:
		frame = base.translated_local(Vector3(0,2.79,.28)).rotated_local(Vector3.BACK,-side*.71)
		rect(minf(0,side*2.22),-.11,2.22,.12,"703427",0,2.66)
		frame = frame.rotated_local(Vector3.RIGHT,PI/2)
		for row in 6:
			for j in 8:
				var x: float = side*(1.83-row*.36)
				var y := -2.66+j*.333
				var tiles := ["b43624","db492a","c33721"] if red else ["cc812b","eba83f","d98f26"]
				cut([x,y,x+.39*side,y,x+.47*side,y+.085,x+.49*side,y+.2,x+.4*side,y+.32,x,y+.32],tiles[rng.randi_range(0,2)],-.045-row*.028)
	frame = base
	rect(-1.4,0,2.8,.14,"955032",.04)
	oval(-.62,.91,.36,.41,"713923",.05)
	rect(-.98,0,.72,.92,"713923",.06)
	for i in 5:
		rect(-.93+i*.13,.02,.11,.98-abs(i-2)*.05,"a7532f",.1)
	oval(-.41,.5,.045,.045,"ffcf56",.15)
	for i in 2:
		if i: frame = base.translated_local(Vector3(-1.4,0,-1.56)).rotated_local(Vector3.UP,-PI/2)
		for k in 2:
			var r := .4-k*.064
			var ink: String = ["84452a","ffca56"][k]
			oval(.59,1,r,r,ink,.06+k*.05)
			rect(.59-r,.48+k*.06,r*2,.53,ink,.065+k*.05)
		rect(.56,.49,.06,.9,"84452a",.16)
		rect(.23,.91,.72,.065,"84452a",.16)
		rect(.1,.42,.98,.09,"733828",.17,.18)

func road(z: float) -> float:
	return sin(z*1.15)*.75+.24

func ground() -> void:
	frame = Transform3D(Basis(Vector3.RIGHT,-PI/2),Vector3.ZERO)
	rect(-40,-30,80,75,"9eae60",0,.25)
	rect(-40,-.63,80,1.26,"51a5a4",.025)
	for i in 70:
		rect(rng.randf_range(-8,8),rng.randf_range(-.55,.55),rng.randf_range(.08,.44),.021,"b0ded0",.031,.004)
	for side in [-1,1]:
		var path := []
		for edge in [-1,1]:
			for j in 101:
				var z: float = side*(.63+.18*(j if edge == -1 else 100-j))
				path.append_array([road(z)+edge*.68,-z])
		cut(path,"ffdda5",.054)
		for j in 24:
			var x := rng.randf_range(-9,9)
			if absf(x) > 1.55:
				oval(x,side*rng.randf_range(1.35,7),1.22,.63,"879c4a",.006+j*.001,.055)

func forest() -> void:
	rng.seed = 476
	ground()
	for row in 4:
		for i in range(-6,7):
			tree(Vector3(i*3.6+rng.randf_range(-1,1),0,-9-row*3.6),rng.randf_range(1.4,2.4),rng.randf_range(-.45,.45),true)
	house(Vector3(2.06,0,-2.8),1.07,-.32,true)
	house(Vector3(-2.1,0,-5.2),.8,.27,false)
	for side in [-1,1]:
		for j in 5:
			pine(Vector3(side*(4.5+rng.randf_range(0,2)),0,-6+j*1.7),rng.randf_range(.75,1.24))
		tree(Vector3(side*4.66,0,2.5),1.17,side*-.27)
		tree(Vector3(side*4.7,0,-3),1.15,side*.28)
		tree(Vector3(side*2.8,0,-7.2),1.32,0.0)
		for i in 60:
			var z := rng.randf_range(-7,7)
			var x: float = side*rng.randf_range(2.9,7)
			if absf(z)>.62:
				bush(Vector3(x,0,z),rng.randf_range(.44,1.24))
		for j in 15:
			var z := rng.randf_range(1.15,4.9)
			place(Vector3(road(z)+side*rng.randf_range(1.03,2.25),.02,z),rng.randf_range(.6,1.4))
			rect(-.013,0,.026,.22,"517235")
			oval(0,.22,.085,.072,"fff2ba" if j%3 else "e56938",.02,.19)
			oval(0,.22,.04,.04,"ffab28",.046)
		for j in 22:
			var z := rng.randf_range(.82,6)
			bush(Vector3(road(z)+side*rng.randf_range(1.04,2.27),0,z),rng.randf_range(.18,.49))

func puppet() -> void:
	for side in [-1,1]:
		rect(.09*side-.042,0,.084,.31,"502931")
		oval(.1*side,.06,.08,.055,"412632",.033)
		oval(.25*side,.44,.062,.07,"ffd39c",.04)
	cut([-.34,.19,-.18,.62,0,.76,.2,.62,.34,.19,.06,.24,-.09,.18],"ad1822",.065)
	cut([-.26,.25,-.12,.65,.03,.66,.18,.27,0,.3],"eb2a20",.082)
	oval(0,.81,.325,.346,"c91d20",.1)
	cut([-.31,.87,-.21,1.23,.14,1.12,.31,.83],"dc251d",.11)
	oval(0,.8,.261,.256,"59262a",.13)
	oval(.016,.776,.215,.197,"ffce93",.15)
	cut([-.21,.83,-.14,.99,.11,1,.21,.85,.07,.94,-.05,.83,-.035,.92],"52242a",.17)
	for side in [-1,1]:
		oval(.095*side+.02,.78,.023,.036,"341e25",.19)
		oval(.145*side+.02,.718,.037,.021,"f28462",.19)
	oval(0,.535,.055,.056,"ffca45",.2)
