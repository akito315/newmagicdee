extends "pc5.gd"
func times(k, cmd, crowd):
	start(0,9,0)
	b.handLimit=k
	var e=enemy(0,99.,600.,330.)
	e.shooter=false
	for i in range(1,crowd):enemy(0,99.,340.+i%9*63.,110.+i%7*52.)
	var dt=[]
	var cached=[]
	var base=[]
	for j in 42:
		b.player.mana=6
		r.v_replaceHand()
		r.v_drawHand()
		var t=Time.get_ticks_usec()
		tick([])
		var t1=Time.get_ticks_usec()
		tick([cmd])
		var t2=Time.get_ticks_usec()
		tick([cmd])
		var t3=Time.get_ticks_usec()
		if j>=2:
			base.append(t1-t)
			dt.append(t2-t1)
			cached.append(t3-t2)
	dt.sort()
	base.sort()
	cached.sort()
	print("enemies ",crowd," hand ",k," command ",cmd," us baseline p50 ",base[20]," first p50/95/max ",[dt[20],dt[37],dt[39]]," repeat p50/95 ",[cached[20],cached[37]])
func run():
	seed(681633)
	r.v_tick({"init":true,"trial":true})
	for k in [8,9,13]:
		for cmd in [["select",0],["find"]]:
			times(k,cmd,1)
	for cmd in [["select",0],["find"]]:times(13,cmd,64)
	r.release_run()
	quit()
