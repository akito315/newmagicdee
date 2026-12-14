extends RefCounted
# Identity collections for targets, charged units, elemental marks and maps.
class Ledger:
	var pairs:bool
	var items=[]
	func _init(keyed=false,source=[]):
		pairs=keyed
		if source is Ledger:source=source.items
		for item in source:
			if pos(item[0] if pairs else item)==-1:items.append(item)
	func pos(key):
		for i in items.size():
			var item=items[i][0] if pairs else items[i]
			if is_same(item,key):return i
			if (item is int or item is float) and (key is int or key is float) and item==key:return i
		return -1

var failure=""
var _last
func _ok(x) -> Variant:
	if x is Array or x is Dictionary:return true
	if x is float:return x!=0 and not is_nan(x)
	return true if x else false

func _defined(x) -> Variant:
	_last=x
	return x!=null

func _test(x) -> Variant:
	_last=x
	return _ok(x)

func _value(x) -> Variant:
	return NAN if x==null else x

func _same(a,b) -> Variant:
	if is_same(a,b):return true
	if a is int or a is float:return (b is int or b is float) and a==b
	return false

func _kind(x) -> Variant:
	if x is int or x is float:return "number"
	if x is String:return "string"
	if x is bool:return "boolean"
	return "object"

func _array(a) -> Variant:
	return a is Array

func _integer(a) -> Variant:
	return a is int or (a is float and floor(a)==a and abs(a)<9007199254740992.)

func _finite(a) -> Variant:
	return (a is int or a is float) and is_finite(float(a))

func _number(a) -> Variant:
	if a==null:return 0
	if a is String:return a.to_float()
	if a is bool:return int(a)
	return a

func _mod(a,b) -> Variant:
	if a is int and b is int:return a%b
	return fmod(a,b)

func _plus(a,b) -> Variant:
	if a is String or b is String:return str(a)+str(b)
	return _number(a)+_number(b)

func _toFixed(v,n) -> Variant:
	return "%.*f"%[n,v]

func _read(obj,key) -> Variant:
	if obj is Dictionary:return obj.get(key)
	if obj is Array or obj is String:
		if not _integer(key) or key<0 or key>=_length(obj):return null
		return obj[int(key)]
	if obj is Ledger and key=="size":return obj.items.size()
	return null

func _length(obj) -> Variant:
	if obj is String:return obj.length()
	if obj is Array:return obj.size()
	if obj is Dictionary:return obj.get("length",0)
	return 0

func _write(obj,key,value) -> Variant:
	if obj is Array:
		if key is String and key=="length":obj.resize(int(value))
		else:
			if key>=obj.size():obj.resize(int(key)+1)
			obj[int(key)]=value
	else:obj[key]=value
	return value

func _ensure(obj,key,fallback) -> Variant:
	var value=_read(obj,key)
	if value==null:return _write(obj,key,fallback)
	return value

func _change(obj,key,op,value) -> Variant:
	var old=_read(obj,key)
	match op:
		"+=":return _write(obj,key,_plus(old,value))
		"-=":return _write(obj,key,old-value)
		"*=":return _write(obj,key,old*value)
		"|=":return _write(obj,key,int(old)|int(value))
	return null

func _advance(slot,step,first) -> Variant:
	var v=slot[0]
	slot[0]+=step
	return slot[0] if first else v

func _bump(obj,k,step,first) -> Variant:
	var v=obj[k]
	obj[k]+=step
	return obj[k] if first else v

func _keys(obj) -> Variant:
	return obj.keys()

func _items(a) -> Variant:
	if a is Ledger:return a.items
	return a if a!=null else []

func _combine(parts) -> Variant:
	var result={}
	for d in parts:
		if d is Dictionary:result.merge(d,true)
	return result

func _merge(a,b) -> Variant:
	a.merge(b,true)
	return a

func _entries(a) -> Variant:
	var out=[]
	if a is Array:
		for i in a.size():out.append([i,a[i]])
	else:
		for k in a:out.append([k,a[k]])
	return out

func _has(obj,k) -> Variant:
	if obj is Ledger:return obj.pos(k)!=-1
	return obj.has(k)

func _lookup(obj,k) -> Variant:
	var i=obj.pos(k)
	return obj.items[i][1] if i>=0 else null

func _record(obj,k,value) -> Variant:
	var i=obj.pos(k)
	if i<0:obj.items.append([k,value])
	else:obj.items[i][1]=value
	return obj

func _add(obj,v) -> Variant:
	if obj.pos(v)<0:obj.items.append(v)
	return obj

func _delete(obj,v) -> Variant:
	var i=obj.pos(v)
	if i>=0:obj.items.remove_at(i)
	return i>=0

func _clear(obj):
	_items(obj).clear()

func _zeros(n) -> Variant:
	var a=[]
	a.resize(n)
	a.fill(0)
	return a

func _randoms(a) -> Variant:
	for i in a.size():a[i]=randi()
	return a

func _invoke(f,args) -> Variant:
	var n=f.get_argument_count()
	if n!=args.size():args.resize(n)
	return f.callv(args)

func _run_at(f,a,i) -> Variant:
	if f.get_argument_count()==1:return f.call(a)
	if f.get_argument_count()==2:return f.call(a,i)
	return _invoke(f,[a,i])

func _enumerate(a,f=null) -> Variant:
	var values=_zeros(a.length) if a is Dictionary else _items(a).duplicate()
	return _map(values,f) if f!=null else values

func _forEach(a,f):
	for i in a.size():_run_at(f,a[i],i)

func _map(a,f) -> Variant:
	var out=[]
	out.resize(a.size())
	for i in a.size():out[i]=_run_at(f,a[i],i)
	return out

func _flat(a) -> Variant:
	var out=[]
	for x in a:
		if x is Array:out.append_array(x)
		else:out.append(x)
	return out

func _flatMap(a,f) -> Variant:
	return _flat(_map(a,f))

func _filter(a,f) -> Variant:
	if a==null:return []
	var out=[]
	for i in a.size():
		if _ok(_run_at(f,a[i],i)):out.append(a[i])
	return out

func _findIndex(a,f) -> Variant:
	for i in a.size():
		if _ok(_run_at(f,a[i],i)):return i
	return -1

func _find(a,f) -> Variant:
	var i=_findIndex(a,f)
	return a[i] if i>=0 else null

func _some(a,f) -> Variant:
	return _findIndex(a,f)>=0

func _every(a,f) -> Variant:
	for i in a.size():
		if not _ok(_run_at(f,a[i],i)):return false
	return true

func _reduce(a,f,value=&"first") -> Variant:
	var i=0
	if value is StringName:
		value=a[0]
		i=1
	var n=f.get_argument_count()
	while i<a.size():
		value=f.call(value,a[i]) if n==2 else f.call(value,a[i],i)
		i+=1
	return value

func _includes(a,k) -> Variant:
	return _indexOf(a,k)>=0

func _indexOf(a,k) -> Variant:
	for i in a.size():
		if _same(a[i],k):return i
	return -1

func _startsWith(s,prefix) -> Variant:
	return s.begins_with(prefix)

func _sort(a,f) -> Variant:
	# Keep the order of ties when offering equivalent hands.
	var tmp=_entries(a)
	tmp.sort_custom(func(i,j):
		var difference=f.call(i[1],j[1])
		return difference<0 if difference!=0 else i[0]<j[0])
	for i in a.size():a[i]=tmp[i][1]
	return a

func _slice(a,start=0,end=2147483647) -> Variant:
	if end==null:end=a.size()
	if a is String:return a.substr(start,end-start)
	return a.slice(start,end)

func _splice(a,start,count=2147483647) -> Variant:
	var part=a.slice(start,mini(a.size(),start+count))
	if count>=a.size():a.resize(start)
	else:
		for j in part.size():a.remove_at(start)
	return part

func _push(a,b) -> Variant:
	a.append_array(b)
	return a.size()

func _concat(a,b) -> Variant:
	var out=a.duplicate()
	for v in b:
		if v is Array:out.append_array(v)
		else:out.append(v)
	return out

func _at(a,i) -> Variant:
	return _read(a,i if i>=0 else a.size()+i)

func _shift(a) -> Variant:
	return a.pop_front()

func _pop(a) -> Variant:
	return a.pop_back()

func _join(a,sep) -> Variant:
	var parts=PackedStringArray()
	for v in a:parts.append(str(v))
	return sep.join(parts)

func _choice() -> Variant:
	return {"children":[],"textContent":"","dataset":{},"isConnected":true,"style":{}}

func _replaceChildren(obj,items):
	for item in obj.children:
		if item is Dictionary:item.erase("onclick")
	obj.children=items

func _prepend(obj,items):
	obj.children=items+obj.children

func _append(obj,items):
	obj.children.append_array(items)

func _text(v) -> Variant:
	if v is not Dictionary:return str(v)
	var parts=[]
	if v.get("textContent","")!="":parts.append(v.textContent)
	for it in v.get("children",[]):
		var s=_text(it)
		if s!="":parts.append(s)
	return "\n".join(parts)

func _skip() -> Variant:
	return null


func _bits(n):
	return int(n) if n!=null and not (n is float and is_nan(n)) else 0

func _dist(a,b):
	var x=a.x-b.x
	var y=a.y-b.y
	return sqrt(x*x+y*y)
func _range_random(lo,hi):
	return lo+v_random_fraction()*(hi-lo)
func v_random_fraction():
	return randf()
