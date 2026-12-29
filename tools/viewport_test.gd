extends SceneTree
var game
var failures:=0
func _initialize():
	call_deferred("run")
func check(ok:bool,msg:String):
	if not ok:
		failures+=1
		push_error(msg)
func click(p:Vector2,mouse:int=MOUSE_BUTTON_LEFT,shift:bool=false):
	for down in [true,false]:
		var e:=InputEventMouseButton.new()
		e.position=p
		e.global_position=p
		e.button_index=mouse
		e.shift_pressed=shift
		e.pressed=down
		root.push_input(e,true)
func key(k:int):
	for down in [true,false]:
		var e:=InputEventKey.new()
		e.keycode=k
		e.pressed=down
		root.push_input(e,true)
func ticks(s:float):
	for i in range(ceili(s/.05)):game._process(.05)
func select(i:int,shift:bool=false):
	click(Vector2(927,315+108*i),MOUSE_BUTTON_LEFT,shift)
func move(p:Vector2):
	click(p,MOUSE_BUTTON_RIGHT)
func until_phase(p:int):
	for i in range(1200):
		if game.phase==p or game.result!="":return
		game._process(.05)
func run():
	root.size=Vector2i(1100,720)
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	await process_frame
	check(game.phase==0 and game.paused and game.locked_target==game.BEACON,"Initial locked beacon telegraph")
	var t:float=game.time_left
	var p0:Vector2=game.units[0].pos
	var p1:Vector2=game.units[1].pos
	select(0);move(Vector2(520,350))
	select(1);move(Vector2(152,295))
	ticks(2)
	check(game.time_left==t and game.locked_target==game.BEACON and game.beacon_hp==2 and game.boss_hp==84.0,"Pause freezes countdown, target and integrity")
	check(game.units[0].pos==p0 and game.units[1].pos==p1,"Pause freezes positions")
	check(game.units[0].target==Vector2(520,350) and game.units[1].target==Vector2(152,295),"Independent queued orders while paused")
	key(KEY_SPACE);ticks(1)
	check(game.engaging() and game.phase==0 and game.locked_target==game.BEACON,"Boss remains locked to distant beacon while Lark engages")
	key(KEY_SPACE); t=game.time_left; p0=game.units[0].pos; p1=game.units[1].pos
	select(0);move(Vector2(535,350))
	select(1);move(Vector2(152,295))
	ticks(2)
	check(game.time_left==t and game.units[0].pos==p0 and game.units[1].pos==p1 and game.beacon_hp==2 and game.locked_target==game.BEACON,"Freeze mid-warning with replaced orders")
	key(KEY_SPACE);until_phase(1)
	check(game.phase==1 and game.beacon_hp==2 and game.guard_count==1 and game.pulse_count==1,"Warden blocks locked pulse")
	until_phase(2)
	check(game.phase==2 and game.boss_hp<84 and game.result=="","Tuner works only during opening")
	key(KEY_SPACE); t=game.time_left; p0=game.units[0].pos
	select(0);move(Vector2(592,252))
	ticks(2)
	check(game.time_left==t and game.units[0].pos==p0 and game.units[0].target==Vector2(592,252),"Lane dodge order freezes until resume")
	key(KEY_SPACE);until_phase(3)
	check(game.phase==3 and game.lane_hits==0 and game.units[0].hp==2 and game.units[1].hp==2,"Distinct lane telegraph avoided")
	ticks(4)
	check(game.result=="VICTORY" and game.beacon_hp==2,"Win with beacon intact")
	key(KEY_R)
	check(game.phase==0 and game.time_left==5.0 and game.boss_hp==84 and game.beacon_hp==2 and game.paused and game.units[0].target==game.units[0].pos and game.units[1].target==game.units[1].pos,"Restart clears orders, telegraphs and damage")
	# Ignore the pulse while actively approaching the bell; the beacon is hit.
	select(0); move(Vector2(520,350)); key(KEY_SPACE); ticks(1)
	check(game.engaging() and game.locked_target==game.BEACON,"Confronting unit does not divert target")
	until_phase(1)
	check(game.beacon_hp==1 and game.guard_count==0 and game.pulse_count==1,"Ignoring warning costs beacon integrity")
	key(KEY_R)
	select(0);move(Vector2(520,350));select(1);move(Vector2(152,350))
	key(KEY_SPACE);until_phase(1);until_phase(2);until_phase(3)
	check(game.lane_hits==2 and game.units[0].hp==1 and game.units[1].hp==1,"Ignoring distinct sweep hurts both units")
	key(KEY_R);key(KEY_SPACE);ticks(23)
	check(game.result=="BEACON LOST" and game.beacon_hp==0,"Idle loss")
	key(KEY_R);check(game.result=="" and game.guard_count==0 and game.lane_hits==0 and game.paused,"Loss restart")
	if failures==0:print("HOLLOW BELL VIEWPORT TEST PASSED")
	quit(1 if failures else 0)
