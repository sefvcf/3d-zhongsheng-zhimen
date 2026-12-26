extends RefCounted
const GOODS=["松脂","赤铜","溪绢","霜牙","月髓","凝露散","回气丹"]
const TOWNS=["青松城南铺","赤沙城南铺","听溪客栈"]
const GEAR=["松纹剑穗","赤铜刃","逐风履","踏雪靴","凝神玉","护身符"]
const EFFECT=["攻击 +8%","攻击 +16%","疾行消耗 −20%","闪避消耗 −5","回灵 +3/秒","承伤 −12%"]
const COST=[{"herb":2,"ore":1},{"1":2,"3":2,"ore":3},{"herb":3,"0":1},{"2":2,"3":3},{"4":1,"0":1},{"3":2,"ore":2},{"herb":2,"0":1},{"herb":1,"ore":1}]
const ROLES=["行旅人","猎手","行商","药师"]
const NEED=[0,3,4,5]
static func init(b):
	if not b.has("trail"):b.trail={"goods":[0,0,0,0,0,0,0],"wear":[-1,-1,-1],"owned":[],"xp":[0,0,0,0],"role":0,"stock":{}}
	return b.trail
static func number(n,cap,low=0):
	return typeof(n) in [TYPE_INT,TYPE_FLOAT] and is_finite(n) and n>=low and n<=cap and int(n)==n
static func valid(t):
	if not t is Dictionary or not number(t.get("role"),3):return false
	for k in ["goods","wear","owned","xp"]:
		if not t.get(k) is Array:return false
	if t.goods.size()!=7 or t.wear.size()!=3 or t.xp.size()!=4 or t.owned.size()>6:return false
	for n in t.goods+t.xp:
		if not number(n,99999):return false
	for n in t.owned:
		if not number(n,5):return false
	for i in 3:
		var v=t.wear[i]
		if not number(v,5,-1) or (v!=-1 and (int(v/2)!=i or not v in t.owned)):return false
	if not t.get("stock") is Dictionary:return false
	for k in t.stock:
		var a=t.stock[k]
		if not k in TOWNS or not a is Array or a.size()!=4:return false
		for i in 4:
			if not number(a[i],100000000000 if i==3 else 10):return false
	for k in ["owned","wear","goods","xp"]:
		for j in t[k].size():t[k][j]=int(t[k][j])
	t.role=int(t.role)
	return t.xp[int(t.role)]>=NEED[int(t.role)]
static func gain(t,i):
	t.xp[i]=mini(99999,t.xp[i]+1)
static func add(t,i,n):
	t.goods[i]=mini(99999,t.goods[i]+n)
static func stock(t,town,now):
	var i=TOWNS.find(town)
	var base=[2,2,2,now]
	base[i]=7
	if not t.stock.has(town):t.stock[town]=base
	var a=t.stock[town]
	var steps=floori((now-a[3])/240.)
	if steps>0:
		for j in 3:a[j]=int(move_toward(a[j],base[j],steps))
		a[3]+=240*steps
	return a
static func price(t,town,j,a):
	var i=TOWNS.find(town)
	if i==j:return 6+maxi(0,5-a[j])
	return (13 if (j+1)%3==i else 9)-int(a[j]/2)+int(t.role==2)
static func recipe(i):
	var text=""
	for k in COST[i]:
		var label={"herb":"草药","ore":"矿石"}.get(k,GOODS[int(k)])
		text+=label+"×"+str(COST[i][k])+"  "
	return text
static func action(g,town,page,i,now):
	var b=g.vitals.bag
	var t=init(b)
	if page==0:
		if i<0 or i>=8:return ""
		if i in t.owned:
			var slot=int(i/2)
			t.wear[slot]=-1 if t.wear[slot]==i else i
			return "已卸下" if t.wear[slot]==-1 else "已装备 "+GEAR[i]
		if i>=6 and t.goods[i-1]>=99999:return "行囊已满"
		for k in COST[i]:
			if (t.goods[int(k)] if k.is_valid_int() else b[k])<COST[i][k]:return "缺少材料"
		for k in COST[i]:
			if k.is_valid_int():t.goods[int(k)]-=COST[i][k]
			else:b[k]-=COST[i][k]
		gain(t,3)
		if i<6:
			t.owned.append(i)
			t.wear[int(i/2)]=i
			return "制成并装备 "+GEAR[i]
		add(t,i-1,1)
		return "制成 "+GOODS[i-1]
	if page==1:
		if i<0 or i>=3:return ""
		if not town in TOWNS:return "在南铺或客栈门前交易"
		var a=stock(t,town,now)
		var cost=price(t,town,i,a)
		if TOWNS[i]==town:
			if a[i]<1 or b.coin<cost or t.goods[i]>=99999:return "缺货、行囊已满或铜钱不足"
			b.coin-=cost
			a[i]-=1
			add(t,i,1)
			return "购入 "+GOODS[i]
		if a[i]>=10 or t.goods[i]<1 or b.coin+cost>99999:return "商铺满仓、无货或钱袋已满"
		a[i]+=1
		t.goods[i]-=1
		b.coin+=cost
		gain(t,2)
		return "售出 "+GOODS[i]+"  +%d 文"%cost
	if i in [0,1,2,3]:
		if t.xp[i]<NEED[i]:return "阅历不足"
		if town=="":return "在南铺或客栈门前更换身份"
		t.role=i
		return "现为 "+ROLES[i]
	if i in [4,5]:
		var key="spirit" if i==4 else "stamina"
		if t.goods[i+1]<1 or g.vitals[key]>=100:return "没有药品或状态已满"
		t.goods[i+1]-=1
		g.vitals[key]=minf(100,g.vitals[key]+(65 if t.role==3 else 45))
		if i==5:g.vitals.exhausted=false
		return "已服用 "+GOODS[i+1]
	return ""


