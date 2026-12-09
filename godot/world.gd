extends Node2D

const G=preload("res://art/grass.svg")
const H=preload("res://art/house.svg")
const T=preload("res://art/tree.svg")
const P=preload("res://art/hero.svg")
const B=preload("res://art/back.svg")
const N=preload("res://art/npc.svg")
const Q=preload("res://art/boar.svg")
const GOLD=Color("#d8c18b")
var hero=Vector2(600,510)
var elder=Vector2(550,460)
var cam=Vector2.ZERO
var goal=Vector2.ZERO
var facing=Vector2(0,1)
var joy=Vector2.ZERO
var joy_id=-1
var moving=false
var auto_mode=false
var hp=120
var mp=65
var lv=1
var xp=0
var silver=0
var potions=6
var loot=0
var weapon=0
var quest=0
var kills=0
var cd=0.0
var regen=0.0
var clock=0.0
var notice="Gặp Trưởng thôn để nhận nhiệm vụ"
var notice_time=5.0
var panel=""
var scenery=[]
var mobs=[]
var fx=[]
var rng=RandomNumberGenerator.new()
var font=ThemeDB.fallback_font

func _ready():
	rng.seed=2009
	for p in [Vector2(290,360),Vector2(760,310),Vector2(430,770),Vector2(980,790),Vector2(180,730)]:
		scenery.append({"p":p,"type":0})
	for i in range(90):
		var p=Vector2(rng.randf_range(90,1900),rng.randf_range(70,1240))
		if abs(p.x-640)>140 and abs(p.y-560)>110 and p.distance_to(elder)>160:
			scenery.append({"p":p,"type":1})
	for i in range(14):
		var p=Vector2(rng.randf_range(960,1770),rng.randf_range(160,1130))
		mobs.append({"p":p,"home":p,"hp":48,"time":0.0,"phase":rng.randf()*TAU})
	load_game()

func say(s):
	notice=s
	notice_time=3.0

func save_game():
	var f=FileAccess.open("user://save.json",FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"lv":lv,"xp":xp,"silver":silver,"potions":potions,"loot":loot,"weapon":weapon,"quest":quest,"kills":kills,"hp":hp,"mp":mp,"x":hero.x,"y":hero.y}))

func load_game():
	if not FileAccess.file_exists("user://save.json"): return
	var f=FileAccess.open("user://save.json",FileAccess.READ)
	if not f: return
	var d=JSON.parse_string(f.get_as_text())
	if not d is Dictionary: return
	lv=int(d.get("lv",1))
	xp=int(d.get("xp",0))
	silver=int(d.get("silver",0))
	potions=int(d.get("potions",6))
	loot=int(d.get("loot",0))
	weapon=int(d.get("weapon",0))
	quest=int(d.get("quest",0))
	kills=int(d.get("kills",0))
	hp=int(d.get("hp",120))
	mp=int(d.get("mp",65))
	hero=Vector2(d.get("x",600),d.get("y",510))

func _notification(what):
	if what==NOTIFICATION_APPLICATION_PAUSED or what==NOTIFICATION_WM_CLOSE_REQUEST: save_game()

func nearest():
	var index=-1
	var dist=INF
	for i in range(mobs.size()):
		var d=hero.distance_to(mobs[i].p)
		if mobs[i].hp>0 and d<dist:
			index=i
			dist=d
	return index

func attack(special=false):
	if cd>0: return
	var i=nearest()
	if i<0: return
	var m=mobs[i]
	if hero.distance_to(m.p)>115:
		goal=m.p
		moving=true
		return
	if special and mp<12:
		say("Không đủ nội lực")
		return
	var damage=18+lv*4+weapon*5
	if special:
		mp-=12
		damage*=2
	cd=.65
	facing=(m.p-hero).normalized()
	m.hp-=damage
	fx.append({"p":m.p,"t":.65,"d":damage,"special":special})
	if m.hp<=0:
		m.time=8.0
		xp+=30
		silver+=12
		loot+=1
		if quest==1: kills+=1
		if xp>=lv*100:
			xp-=lv*100
			lv+=1
			hp=120+(lv-1)*25
			mp=65+(lv-1)*5
			say("Thăng cấp! "+str(lv))
		save_game()

func talk():
	if hero.distance_to(elder)>110:
		goal=elder+Vector2(35,30)
		moving=true
		return
	if quest==0:
		quest=1
		say("Săn 5 lợn rừng phía đông")
	elif quest==1 and kills>=5:
		quest=2
		silver+=120
		potions+=3
		say("Hoàn thành! +120 bạc")
	else: say("Thiếu hiệp, hãy bảo trọng!")
	save_game()

func _process(dt):
	clock+=dt
	cd=maxf(0,cd-dt)
	notice_time=maxf(0,notice_time-dt)
	var dir=joy
	if Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A): dir.x-=1
	if Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D): dir.x+=1
	if Input.is_physical_key_pressed(KEY_UP) or Input.is_physical_key_pressed(KEY_W): dir.y-=1
	if Input.is_physical_key_pressed(KEY_DOWN) or Input.is_physical_key_pressed(KEY_S): dir.y+=1
	if panel=="":
		if dir.length()>.1: moving=false
		elif auto_mode:
			var i=nearest()
			if i>=0:
				if hero.distance_to(mobs[i].p)>100: dir=(mobs[i].p-hero).normalized()
				else: attack()
		elif moving:
			if hero.distance_to(goal)>12: dir=(goal-hero).normalized()
			else: moving=false
		if dir.length()>.1:
			facing=dir.normalized()
			hero=(hero+facing*205*dt).clamp(Vector2(50,100),Vector2(1930,1270))
		regen+=dt
		if regen>=1:
			regen=0
			mp=mini(65+(lv-1)*5,mp+2)
		for m in mobs:
			if m.hp<=0:
				m.time-=dt
				if m.time<=0:
					m.hp=48
					m.p=m.home
			elif hero.distance_to(m.p)<125 and (m.hp<48 or auto_mode):
				if hero.distance_to(m.p)>55: m.p=m.p.move_toward(hero,45*dt)
				elif int(clock+m.phase)!=int(clock-dt+m.phase):
					hp-=5
					if hp<=0:
						hero=Vector2(600,510)
						hp=120+(lv-1)*25
						auto_mode=false
						say("Trọng thương — trở về thôn")
			else:
				m.p=m.p.move_toward(m.home+Vector2(sin(clock*.35+m.phase)*25,cos(clock*.3+m.phase)*20),24*dt)
	for i in range(fx.size()-1,-1,-1):
		fx[i].t-=dt
		if fx[i].t<=0: fx.remove_at(i)
	var v=get_viewport_rect().size
	cam=(hero-v/2).clamp(Vector2.ZERO,Vector2(maxf(0,2000-v.x),maxf(0,1320-v.y)))
	queue_redraw()

func text_at(p,s,size=19,color=GOLD):
	draw_string_outline(font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,3,Color("#151912"))
	draw_string(font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func sprite(tex,p,sz):
	draw_texture_rect(tex,Rect2(p-Vector2(sz.x/2,sz.y),sz),false)

func _draw():
	draw_set_transform(-cam)
	for x in range(0,2304,384):
		for y in range(0,1536,384): draw_texture(G,Vector2(x,y))
	var road=PackedVector2Array([Vector2(640,-20),Vector2(600,230),Vector2(670,560),Vector2(600,900),Vector2(630,1350)])
	var cross=PackedVector2Array([Vector2(-20,580),Vector2(280,530),Vector2(670,560),Vector2(1020,540),Vector2(1450,660),Vector2(2020,580)])
	for path in [road,cross]:
		draw_polyline(path,Color("#48543a"),106,true)
		draw_polyline(path,Color("#9b8e6b"),94,true)
		draw_polyline(path,Color("#b3a17b"),72,true)
	var river=PackedVector2Array([Vector2(1860,-20),Vector2(1730,260),Vector2(1830,470),Vector2(1735,780),Vector2(1850,1040),Vector2(1760,1350)])
	draw_polyline(river,Color("#3b5144"),142,true)
	draw_polyline(river,Color("#7d9e90"),119,true)
	draw_polyline(river,Color("#557e7c"),96,true)
	for i in range(22):
		var p=Vector2(1800+sin(i*.9)*40,i*61)
		draw_line(p,p+Vector2(18,24),Color("#b4c9ab77"),2,true)
	var items=scenery.duplicate()
	items.append({"p":elder,"type":2})
	items.append({"p":hero,"type":3})
	for m in mobs:
		if m.hp>0: items.append({"p":m.p,"type":4,"m":m})
	items.sort_custom(func(a,b): return a.p.y<b.p.y)
	for a in items:
		var p=a.p
		match a.type:
			0: sprite(H,p,Vector2(300,200))
			1: sprite(T,p,Vector2(153,175))
			2:
				sprite(N,p,Vector2(66,98))
				text_at(p+Vector2(-45,-107),"Trưởng thôn",17)
				if quest==0 or (quest==1 and kills>=5): text_at(p+Vector2(-5,-130),"!",26)
			3:
				draw_arc(p-Vector2(0,4),22,0,TAU,32,GOLD,2,true)
				var bob=sin(clock*15)*2.5 if moving or joy.length()>.1 or auto_mode else 0.0
				sprite(B if facing.y<-.3 else P,p+Vector2(0,bob),Vector2(70,104))
				text_at(p+Vector2(-34,-112),"Lữ khách",17)
			4:
				sprite(Q,p,Vector2(85,55))
				text_at(p+Vector2(-35,-63),"Lợn rừng",15,Color("#e0c0a7"))
				draw_rect(Rect2(p+Vector2(-27,-58),Vector2(54,4)),Color("#392a24"))
				draw_rect(Rect2(p+Vector2(-27,-58),Vector2(54*maxf(0,a.m.hp)/48,4)),Color("#b34b3e"))
	for e in fx:
		var a=e.t/.65
		var c=Color(1,.75,.25,a)
		draw_arc(e.p-Vector2(0,28),38+(1-a)*35,0,TAU,32,c,4 if e.special else 2,true)
		text_at(e.p+Vector2(-12,-50-(1-a)*50),str(e.d),25,c)
	draw_set_transform(Vector2.ZERO)
	draw_ui(get_viewport_rect().size)

func box(r):
	draw_rect(r,Color("#22291fdc"))
	draw_rect(r,GOLD,false,2)

func bar(p,val,total,col):
	var r=Rect2(p,Vector2(215,15))
	draw_rect(r,Color("#161c18"))
	draw_rect(Rect2(p,Vector2(215*clampf(float(val)/maxf(total,1),0,1),15)),col)
	draw_rect(r,GOLD,false,1)
	text_at(p+Vector2(70,13),str(val)+"/"+str(total),13,Color.WHITE)

func button(p,r,s,active=false):
	draw_circle(p,r+3,Color("#141c17a0"))
	draw_circle(p,r,Color("#7d683c" if active else "#384234e8"))
	draw_arc(p,r,0,TAU,48,GOLD,2,true)
	text_at(p+Vector2(-font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x/2,6),s,17)

func draw_ui(v):
	box(Rect2(18,15,294,103))
	draw_texture_rect(P,Rect2(23,18,51,76),false)
	text_at(Vector2(82,37),"Thiên Vương · Lữ khách",19)
	bar(Vector2(82,46),hp,120+(lv-1)*25,Color("#ad4037"))
	bar(Vector2(82,66),mp,65+(lv-1)*5,Color("#387bab"))
	bar(Vector2(82,86),xp,lv*100,Color("#ac8b3c"))
	text_at(Vector2(26,110),"Lv."+str(lv),16)
	box(Rect2(18,130,285,65))
	text_at(Vector2(30,153),"Nhiệm vụ tân thủ",19)
	var s="Gặp Trưởng thôn" if quest==0 else ("Săn lợn rừng: "+str(mini(kills,5))+"/5" if quest==1 and kills<5 else ("Về gặp Trưởng thôn" if quest==1 else "Đã hoàn thành"))
	text_at(Vector2(30,179),s,17,Color("#eee0c2"))
	var map=Rect2(v.x-173,16,154,104)
	box(map)
	draw_rect(map.grow(-5),Color("#5c6a46"))
	draw_line(map.position+Vector2(48,7),map.position+Vector2(48,97),Color("#b3a67d"),5)
	draw_line(map.position+Vector2(5,47),map.position+Vector2(149,47),Color("#b3a67d"),5)
	draw_circle(map.position+Vector2(7,7)+hero/Vector2(2000,1320)*Vector2(140,90),4,Color("#fff3b0"))
	text_at(Vector2(v.x-170,140),"Thanh Khê Thôn",17)
	var j=Vector2(110,v.y-111)
	draw_circle(j,69,Color("#202a2277"))
	draw_arc(j,69,0,TAU,48,GOLD,2,true)
	draw_circle(j+joy*43,28,Color("#b7a275aa"))
	button(Vector2(v.x-91,v.y-98),57,"Đánh")
	button(Vector2(v.x-200,v.y-99),42,"Thương")
	button(Vector2(v.x-155,v.y-192),38,"Thuốc")
	button(Vector2(v.x-70,v.y-205),35,"Auto",auto_mode)
	button(Vector2(v.x-258,v.y-177),37,"NPC")
	var labels=["Hành trang","Nhân vật","Nhiệm vụ","Lưu"]
	for i in range(4):
		var r=Rect2(v.x/2-242+i*122,v.y-53,116,39)
		box(r)
		text_at(r.position+Vector2(12,26),labels[i],17)
	if notice_time>0:
		var w=font.get_string_size(notice,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x
		text_at(Vector2((v.x-w)/2,48),notice,21)
	if panel!="":
		draw_rect(Rect2(Vector2.ZERO,v),Color("#111710a0"))
		var r=Rect2(v/2-Vector2(220,145),Vector2(440,290))
		box(r)
		text_at(r.position+Vector2(20,35),panel,25)
		text_at(r.position+Vector2(20,78),"Bạc: "+str(silver)+"   Thuốc: "+str(potions),20)
		text_at(r.position+Vector2(20,110),"Cấp: "+str(lv)+"   Vũ khí +"+str(weapon),20)
		text_at(r.position+Vector2(20,142),"Chiến lợi phẩm: "+str(loot),20)
		if panel=="Hành trang":
			box(Rect2(r.position+Vector2(20,172),Vector2(230,42)))
			text_at(r.position+Vector2(32,199),"Cường hóa · 30 bạc",18)
		box(Rect2(r.position+Vector2(310,230),Vector2(110,40)))
		text_at(r.position+Vector2(330,256),"Đóng",20)

func press(p,id):
	var v=get_viewport_rect().size
	if panel!="":
		var start=v/2-Vector2(220,145)
		if panel=="Hành trang" and Rect2(start+Vector2(20,172),Vector2(230,42)).has_point(p):
			if silver>=30 and weapon<16:
				silver-=30
				weapon+=1
				save_game()
		else: panel=""
		return
	var j=Vector2(110,v.y-111)
	if p.distance_to(j)<88:
		joy_id=id
		joy=((p-j)/54).limit_length()
		return
	if p.distance_to(Vector2(v.x-91,v.y-98))<60: attack()
	elif p.distance_to(Vector2(v.x-200,v.y-99))<45: attack(true)
	elif p.distance_to(Vector2(v.x-155,v.y-192))<41:
		if potions>0 and hp<120+(lv-1)*25:
			potions-=1
			hp=mini(120+(lv-1)*25,hp+80)
	elif p.distance_to(Vector2(v.x-70,v.y-205))<38: auto_mode=not auto_mode
	elif p.distance_to(Vector2(v.x-258,v.y-177))<40: talk()
	elif p.y>v.y-55 and abs(p.x-v.x/2)<244:
		var i=clampi(int((p.x-(v.x/2-242))/122),0,3)
		if i==3:
			save_game()
			say("Đã lưu")
		else: panel=["Hành trang","Nhân vật","Nhiệm vụ"][i]
	else:
		goal=p+cam
		moving=true

func _input(event):
	if event is InputEventScreenTouch:
		if event.pressed: press(event.position,event.index)
		elif event.index==joy_id:
			joy_id=-1
			joy=Vector2.ZERO
	elif event is InputEventScreenDrag and event.index==joy_id:
		joy=((event.position-Vector2(110,get_viewport_rect().size.y-111))/54).limit_length()
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and not OS.has_feature("mobile"):
		if event.pressed: press(event.position,-2)
		else:
			joy_id=-1
			joy=Vector2.ZERO
	elif event is InputEventMouseMotion and joy_id==-2:
		joy=((event.position-Vector2(110,get_viewport_rect().size.y-111))/54).limit_length()
