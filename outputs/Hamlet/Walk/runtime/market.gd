extends RefCounted
# Local supply targets and time between deliveries in real seconds.
const TOWNS={"青松城南铺":[8,3,2,180],"赤沙城南铺":[3,9,4,240],"听溪客栈":[5,4,1,300]}
const GOODS=["herb","ore","bracer"]
const LIMIT=14

static func valid(book):
	if not book is Dictionary:return false
	for town in book:
		if not TOWNS.has(town):return false
		var row=book[town]
		if not row is Dictionary or row.size()!=4:return false
		for key in ["herb","ore","bracer","stamp"]:
			var n=row.get(key)
			if typeof(n) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(n) or n<0 or n>(1e11 if key=="stamp" else LIMIT) or n!=int(n):return false
	return true

static func stock(bag,town,now):
	if not bag.has("markets"):bag.markets={}
	var targets=TOWNS[town]
	if not bag.markets.has(town):
		bag.markets[town]={"herb":targets[0],"ore":targets[1],"bracer":targets[2],"stamp":now}
	var row=bag.markets[town]
	var steps=floori((now-row.stamp)/float(targets[3]))
	if steps>0:
		for i in GOODS.size():
			var key=GOODS[i]
			row[key]=int(move_toward(row[key],targets[i],steps))
		row.stamp+=steps*targets[3]
	return row

static func prices(row):
	var herb=4 if row.herb<=3 else (2 if row.herb>=10 else 3)
	var ore=6 if row.ore<=2 else (4 if row.ore>=8 else 5)
	return {3:herb,4:ore,5:8+5-ore,6:herb+2}

static func trade(bag,row,k):
	var cost=prices(row)[k]
	if k==3 or k==4:
		var key="herb" if k==3 else "ore"
		if row[key]>=LIMIT:return "商铺暂时不再收购这类物资"
		if bag[key]<1 or bag.coin+cost>99999:return "物资不足或铜钱已满"
		bag[key]-=1
		row[key]+=1
		bag.coin+=cost
		return "售出%s  ·  铜钱 +%d"%["草药" if k==3 else "矿石",cost]
	var key="bracer" if k==5 else "herb"
	if row[key]<=0:return "已售罄，等待下次补货"
	if bag.coin<cost:return "铜钱不足"
	if k==5 and bag.armor:return "已持有护腕"
	if k==6 and bag.herb>=99999:return "行囊已满"
	row[key]-=1
	bag.coin-=cost
	if k==5:
		bag.armor=true
		return "已购入青铜护腕，按 2 佩戴"
	bag.herb+=1
	return "购入草药  ·  铜钱 −%d"%cost
