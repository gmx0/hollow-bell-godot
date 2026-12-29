extends Node2D

const FIELD = Rect2(26,125,744,481)
const BELL = Vector2(592,350)
const BEACON = Vector2(152,350)
const LANE = Rect2(27,307,742,86)
const GUARD_RANGE = 66.0
const ENGAGE_RANGE = 116.0
const PHASE_NAMES = ["BEACON PULSE","OPENING","CENTER SWEEP","OPENING"]
const PHASE_LENGTH = [5.0,3.3,4.0,4.0]
const INK = Color("#e8e5d5")
const DIM = Color("#b5b9c0")
const EDGE = Color("#536477")
const AMBER = Color("#edc18d")
const PINK = Color("#e08e9f")
const TEAL = Color("#9ad3bf")
const CREW_COLOR = [Color("#e8c585"),Color("#9acfcf")]
var units: Array[Dictionary] = []
var selected: Array[int] = [0]
var phase := 0
var time_left := 5.0
var boss_hp := 84.0
var beacon_hp := 2
var paused := true
var result := ""
var locked_target := BEACON
var resolution := "The bell marks the beacon, not the crew approaching it."
var order_note := "Plan your orders. The warning stays locked while paused."
var pulse_count := 0
var guard_count := 0
var lane_hits := 0
var font: Font

func _ready():
	font=ThemeDB.fallback_font
	restart()

func restart():
	units.clear()
	units.append({"name":"Lark","role":"Tuner / unwind the bell","pos":Vector2(420,350),"target":Vector2(420,350),"speed":118.0,"hp":2})
	units.append({"name":"Sable","role":"Warden / shield beacon","pos":Vector2(130,525),"target":Vector2(130,525),"speed":126.0,"hp":2})
	selected=[0]
	phase=0
	time_left=PHASE_LENGTH[0]
	boss_hp=84.0
	beacon_hp=2
	paused=true
	result=""
	locked_target=BEACON
	resolution="The bell marks the beacon, not the crew approaching it."
	order_note="Plan your orders. The warning stays locked while paused."
	pulse_count=0
	guard_count=0
	lane_hits=0
	queue_redraw()

func alive(i:int)->bool:
	return units[i].hp>0

func shielded()->bool:
	return alive(1) and units[1].pos.distance_to(BEACON)<=GUARD_RANGE

func engaging()->bool:
	return alive(0) and units[0].pos.distance_to(BELL)<=ENGAGE_RANGE

func finish(text:String):
	result=text
	paused=true
	selected.clear()
	queue_redraw()

func toggle_pause():
	if result=="":
		paused=not paused
		order_note="Tactical pause. Issue separate crew orders freely." if paused else "Time resumed. Follow the warning, then exploit openings."
	queue_redraw()

func select_unit(i:int,add:bool=false):
	if result!="" or not alive(i):return
	if add:
		if selected.has(i):selected.erase(i)
		else:selected.append(i)
	else:selected=[i]
	queue_redraw()

func order(at:Vector2):
	if result!="" or selected.is_empty():return
	for j in range(selected.size()):
		var i:=selected[j]
		var p:=at+Vector2(0,(j-(selected.size()-1)*0.5)*20)
		units[i].target=Vector2(clampf(p.x,FIELD.position.x+15,FIELD.end.x-15),clampf(p.y,FIELD.position.y+15,FIELD.end.y-15))
	order_note="%d crew ordered. %s" % [selected.size(),"Orders ready; time still paused." if paused else "Moving."]
	queue_redraw()

func advance_phase():
	match phase:
		0:
			pulse_count+=1
			if shielded():
				guard_count+=1
				resolution="PULSE BLOCKED. Sable's ward preserved the beacon."
			else:
				beacon_hp-=1
				resolution="BEACON STRUCK. The locked pulse hit its target."
			if beacon_hp<=0:
				finish("BEACON LOST")
				return
		2:
			var hits:=0
			for i in range(units.size()):
				if alive(i) and LANE.has_point(units[i].pos):
					units[i].hp-=1
					hits+=1
			lane_hits+=hits
			resolution="SWEEP AVOIDED. Both crew clear of the marked lane." if hits==0 else "SWEEP HIT. %d crew caught inside the marked lane." % hits
			if not alive(0):
				finish("TUNER LOST")
				return
			if not alive(1):selected.erase(1)
	phase=(phase+1)%4
	time_left=PHASE_LENGTH[phase]
	locked_target=BEACON if phase==0 else Vector2(FIELD.get_center().x,350)
	queue_redraw()

func _process(delta):
	if paused or result!="":return
	for i in range(units.size()):
		if alive(i):
			var u:=units[i]
			var p:Vector2=u.pos
			u.pos=p.move_toward(u.target,float(u.speed)*delta)
	if phase%2==1 and engaging():
		boss_hp=maxf(0.0,boss_hp-15.0*delta)
		if boss_hp<=0:
			resolution="BELL SILENCED. The beacon and crew endure."
			finish("VICTORY")
			return
	time_left=maxf(0.0,time_left-delta)
	if time_left<=0: advance_phase()
	queue_redraw()

func roster(i:int)->Rect2:
	return Rect2(796,272+108*i,278,99)

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_SPACE:toggle_pause()
			KEY_R:restart()
			KEY_1,KEY_2:select_unit(e.keycode-KEY_1,e.shift_pressed)
			KEY_TAB:
				if result=="": 
					selected.clear()
					for i in range(2):
						if alive(i):selected.append(i)
					queue_redraw()
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_LEFT:
			if Rect2(796,520,278,53).has_point(e.position):toggle_pause();return
			if Rect2(916,665,158,40).has_point(e.position):restart();return
			for i in range(2):
				if roster(i).has_point(e.position) or (FIELD.has_point(e.position) and units[i].pos.distance_to(e.position)<22):
					select_unit(i,e.shift_pressed);return
		elif e.button_index==MOUSE_BUTTON_RIGHT and FIELD.has_point(e.position):order(e.position)

func label(at:Vector2,s:String,size:int=19,c:Color=INK):
	draw_string(font,at,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)

func panel(r:Rect2,c:Color,edge:Color=EDGE):
	draw_rect(r,c)
	draw_rect(r,edge,false,2)

func bar(r:Rect2,f:float,c:Color):
	draw_rect(r,Color("#303946"))
	draw_rect(Rect2(r.position,Vector2(r.size.x*clampf(f,0,1),r.size.y)),c)

func _draw():
	if font==null:return
	draw_rect(Rect2(0,0,1100,720),Color("#151d29"))
	label(Vector2(26,43),"HOLLOW BELL",35)
	label(Vector2(26,78),"Tactical pause boss encounter / guard the beacon, tune the bell during openings.",19,DIM)
	label(Vector2(818,43),"BELL  %d / 84" % ceili(boss_hp),22,AMBER)
	bar(Rect2(818,55,255,11),boss_hp/84.0,AMBER)
	panel(FIELD,Color("#202c39"))
	for x in range(45,754,42):
		for y in range(141,597,42):
			draw_circle(Vector2(x,y),1.4,Color("#344454"))
	draw_arc(BELL,ENGAGE_RANGE,0,TAU,64,Color("#647383"),2)
	draw_arc(BEACON,GUARD_RANGE,0,TAU,48,TEAL,2)
	if phase==0 and result=="":
		draw_circle(locked_target,78,Color("#543b4c"))
		draw_arc(locked_target,78,0,TAU,64,PINK,3)
		draw_line(BELL,locked_target,PINK,3)
		# Distinct radial locked target marker and countdown.
		label(locked_target+Vector2(-68,-85),"LOCKED BEACON",17,PINK)
		label(locked_target+Vector2(-45,105),"PULSE  %.1fs" % time_left,18,PINK)
	elif phase==2 and result=="":
		draw_rect(LANE,Color("#543b4c"))
		draw_rect(LANE,PINK,false,3)
		for x in range(42,751,48):
			draw_line(Vector2(x,LANE.position.y+6),Vector2(x+36,LANE.end.y-6),Color("#835467"),2)
		label(Vector2(42,296),"LOCKED CENTER SWEEP  %.1fs" % time_left,19,PINK)
	var open:=phase%2==1
	var boss_color:=TEAL if open else AMBER
	draw_circle(BELL,62,Color("#292936"))
	draw_arc(BELL,62,0,TAU,56,boss_color,4)
	draw_colored_polygon(PackedVector2Array([BELL+Vector2(-26,-28),BELL+Vector2(26,-28),BELL+Vector2(43,35),BELL+Vector2(-43,35)]),Color("#6e6872"))
	draw_circle(BELL+Vector2(0,34),10,boss_color)
	draw_line(BELL+Vector2(0,-43),BELL+Vector2(0,-28),boss_color,4)
	label(BELL+Vector2(-48,-69),"THE BELL",19,boss_color)
	label(BELL+Vector2(-70,86),"EXPOSED" if open else "CHARGING",19,boss_color)
	draw_circle(BEACON,22,Color("#29484b"))
	draw_colored_polygon(PackedVector2Array([BEACON+Vector2(0,-24),BEACON+Vector2(17,0),BEACON+Vector2(0,24),BEACON+Vector2(-17,0)]),TEAL)
	label(BEACON+Vector2(-43,42),"BEACON",17,TEAL)
	if shielded():
		draw_arc(BEACON,50,0,TAU,48,TEAL,5)
		label(BEACON+Vector2(-51,-49),"WARD READY",17,TEAL)
	for i in range(2):
		var u:=units[i]
		var p:Vector2=u.pos
		var c:Color=CREW_COLOR[i] if alive(i) else Color("#6b6c72")
		if alive(i) and (p.distance_to(u.target)>0.5 or selected.has(i)):
			draw_line(p,u.target,c,2)
			draw_circle(u.target,7,c,false,2)
		if selected.has(i):draw_arc(p,21,0,TAU,32,c,3)
		draw_circle(p,14,Color("#171d29"))
		draw_rect(Rect2(p-Vector2(11,11),Vector2(22,22)),c)
		draw_rect(Rect2(p-Vector2(5,16),Vector2(10,8)),INK)
		label(p+Vector2(-24,34),u.name,16,c)
		if i==0 and engaging():label(p+Vector2(-35,-26),"TUNING" if open else "IN RANGE",15,TEAL if open else AMBER)
		for h in range(2):draw_circle(p+Vector2(-10+20*h,43),4,c if h<u.hp else Color("#45404d"))
	label(Vector2(37,150),"PAUSED" if paused and result=="" else (result if result!="" else "LIVE"),21,TEAL if result=="VICTORY" else (PINK if result!="" else AMBER))
	panel(Rect2(782,125,305,481),Color("#273440"))
	label(Vector2(796,152),"PHASE / "+PHASE_NAMES[phase],19,INK)
	label(Vector2(796,182),"%.1fs  %s" % [time_left,"FROZEN" if paused else "REMAINING"],23,AMBER)
	bar(Rect2(796,195,278,9),time_left/float(PHASE_LENGTH[phase]),PINK if not open else TEAL)
	label(Vector2(796,229),"Beacon integrity: %d / 2" % beacon_hp,20,TEAL if beacon_hp==2 else PINK)
	label(Vector2(796,253),"Locked: "+("Beacon" if phase==0 else ("Center lane" if phase==2 else "Opening")),17,PINK if not open else TEAL)
	for i in range(2):
		var r:=roster(i)
		panel(r,Color("#3c4a54") if selected.has(i) else Color("#303c46"),CREW_COLOR[i] if selected.has(i) else EDGE)
		var u:=units[i]
		label(r.position+Vector2(12,25),"%d  %s  |  %d/2" % [i+1,u.name,u.hp],20,CREW_COLOR[i])
		label(r.position+Vector2(12,52),u.role,17)
		label(r.position+Vector2(12,79),("IN RANGE" if engaging() else "MOVE TO BELL") if i==0 else ("WARD READY" if shielded() else "MOVE TO BEACON"),17,TEAL if (engaging() if i==0 else shielded()) else DIM)
	panel(Rect2(796,520,278,53),Color("#47574e"))
	label(Vector2(810,554),"SPACE  "+("RESUME" if paused else "PAUSE"),22)
	panel(Rect2(26,616,1061,40),Color("#293945"))
	label(Vector2(39,633),resolution,17,TEAL if guard_count>0 else INK)
	label(Vector2(39,651),order_note,15,DIM)
	label(Vector2(26,680),"Left-select / right-click orders | Shift add, Tab all | Space freezes everything but orders",17,DIM)
	label(Vector2(26,703),"Pink zone = warning. Sable blocks beacon pulse nearby. Lark tunes bell only when exposed.",16,DIM)
	panel(Rect2(916,665,158,40),Color("#3c4a54"))
	label(Vector2(934,693),"R Restart",20)
