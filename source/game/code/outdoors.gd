extends Node3D
# Shared outdoor terrain for wide-area exploration and mobile survival.
# Only the local neighborhood gets a navigation graph. The overall map is
# never stored as millions of individual engine nodes.
const SITE=3
const NAV_RADIUS=107
var site=SITE
var spawn=Vector2(262.,294.)
var spawn_yaw=.0
var is_stadium=false
var is_bridge=false
var effects=false
var day=true
var flash=.0
var cell_pos=Vector2.INF
var supply_pos=[]
var supply_meshes=[]
var equip_area
var kit
var env
var combat_sun
var lanes=PackedByteArray()
var nav:AStarGrid2D
var nav_centre=Vector2.INF
var receiver=Vector2.INF
var edge_limit=0.
var site_name="凌水主校区"
func field(v):
 var i=roundi(v.x*2.)+2048
 var j=roundi(v.y*2.)+2048
 if i<0 or j<0 or i>=4096 or j>=4096:return 65535
 return lanes.decode_u16((j*4096+i)*2)
func height(v,z=null):
 if z!=null:v=Vector2(v,z)
 return float(field(v)&32767)/128.-16.
func close_clear(v):
 if field(v)>=32768:return false
 var y=height(v)
 for h in [Vector2(.54,0.),Vector2(-.54,0.),Vector2(.0,.54),Vector2(.0,-.54)]:
  if field(v+h)>=32768 or absf(height(v+h)-y)>.44:return false
 return true
func nearby(v):
 if close_clear(v):return v
 var reach=.7
 while reach<151.:
  for j in 39:
   var p=v+Vector2.from_angle(j*TAU/39.+reach*.537)*reach
   if close_clear(p):return p
  reach+=maxf(.54,reach*.057)
 return Vector2.INF
func safe_pos(p):
 if field(p)<32768:return p
 var q=nearby(p)
 return q if q!=Vector2.INF else spawn
func world_point(p,offset=.0):
 return Vector3(p.x,height(p)+offset,p.y)
func slide(pos:Vector3,velocity:Vector3):
 var p=Vector2(pos.x,pos.z)
 var diff=Vector2(velocity.x,velocity.z)
 var steps=clampi(ceili(diff.length()/.192),1,16)
 var d=diff/steps
 for i in steps:
  var q=p+d
  if field(q)<32768:p=q
  elif field(Vector2(q.x,p.y))<32768:p.x=q.x
  elif field(Vector2(p.x,q.y))<32768:p.y=q.y
  else:break
 if receiver!=Vector2.INF and p.distance_squared_to(receiver)<.68:
  var outside=receiver+(p-receiver).normalized()*.826
  if field(outside)<32768:p=outside
 return world_point(p)
func available(p:Vector2):
 return field(p)<32768
func lightning(_pulse,_dt):
 pass
func grid_id(v):
 return Vector2i(roundi(v.x*2.),roundi(v.y*2.))
func build_graph(p):
 var centre=grid_id(p)
 nav_centre=p
 nav=AStarGrid2D.new()
 nav.region=Rect2i(centre-Vector2i.ONE*NAV_RADIUS,Vector2i.ONE*(2*NAV_RADIUS+1))
 nav.cell_size=Vector2(.5,.5)
 nav.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
 nav.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
 nav.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
 nav.update()
 for j in range(centre.y-NAV_RADIUS,centre.y+NAV_RADIUS+1):
  var base=((j+2048)*4096+2048)*2
  for i in range(centre.x-NAV_RADIUS,centre.x+NAV_RADIUS+1):
   if abs(i)>=2048 or abs(j)>=2048 or lanes[base+2*i+1]>127:
    nav.set_point_solid(Vector2i(i,j))
func traversable(a,b):
 var delta=b-a
 var n=clampi(ceili(delta.length()/.246),1,320)
 var d=delta/n
 for j in n:
  a+=d
  if field(a)>=32768:return false
 return true
func route(a,b):
 if nav_centre.distance_to(b)>49.7 or nav_centre.distance_to(a)>49.7:
  build_graph((a+b)*.5 if a.distance_to(b)>46. else b)
 var start=grid_id(a);var end=grid_id(b)
 if not nav.is_in_boundsv(start) or not nav.is_in_boundsv(end):return PackedVector2Array()
 return nav.get_point_path(start,end,false)
func ray_depth(o:Vector3,d:Vector3,limit:float,spacing=.17):
 var step=maxf(.19,spacing)
 var t=.13
 while t<limit:
  var x=o.x+d.x*t;var z=o.z+d.z*t
  var value=field(Vector2(x,z))
  var altitude=(value&32767)*.0078125-16.
  if o.y+t*d.y<=altitude+.017:return t
  t+=step
 return limit
func clear_view(a,b):
 var d=b-a
 var n=d.length()
 return ray_depth(a,d/maxf(.00001,n),n,.29)>=n
func patrol_spawn(g):
 var p=Vector2(g.position3.x,g.position3.z)
 if nav_centre.distance_to(p)>19.:build_graph(p)
 var aim=Vector2(-sin(g.yaw),-cos(g.yaw))
 var best=Vector2.INF;var best_score=-100.
 var tests=0
 var first=randf()*TAU
 for i in 33:
  var angle=first+2.39996*i
  var v=Vector2.from_angle(angle)
  var radius=randf_range(17.5,26.7)
  var q=p+v*radius
  if not close_clear(q):continue
  var occupied=false
  for a in g.foes:
   if not a.down and Vector2(a.position.x,a.position.z).distance_squared_to(q)<6.:
    occupied=true;break
  if occupied:continue
  var direct=traversable(p,q)
  if not direct:
   tests+=1
   if tests>4:continue
   var path=route(q,p)
   if path.is_empty() or path.size()>84:continue
  var facing=v.dot(aim)
  var score=randf()-.37*facing+(.0 if direct else .12)
  if facing>.375 and clear_view(g.camera.position,world_point(q,1.4)):score-=1.95
  if score>best_score:
   best=q;best_score=score
   if score>1.12 and i>=6:break
 if best==Vector2.INF:
  for ring in [13.,10.]:
   for i in 20:
    var q=p+Vector2.from_angle(first+i*.31416)*ring
    if available(q) and traversable(p,q):return q
  return p
 return best
func supply_available(i,enabled):
 supply_meshes[i].mesh=kit.bank("supply0" if enabled else "supply1")["case"]
func clear_equipment():
 receiver=Vector2.INF
 if equip_area:equip_area.visible=false
 if combat_sun:combat_sun.visible=false
func prepare_match(g):
 receiver=Vector2.INF
 env=g.plaza.env
 kit=g.models
 if not equip_area:
  equip_area=Node3D.new();add_child(equip_area)
  combat_sun=DirectionalLight3D.new()
  combat_sun.sky_mode=DirectionalLight3D.SKY_MODE_LIGHT_ONLY
  combat_sun.rotation_degrees=Vector3(-39,-49,0)
  combat_sun.light_energy=1.23
  combat_sun.light_color=Color("ffebcd")
  combat_sun.shadow_enabled=false
  add_child(combat_sun)
 for child in equip_area.get_children():child.queue_free()
 equip_area.visible=true;combat_sun.visible=true
 supply_pos.clear();supply_meshes.clear()
 nav_centre=Vector2.INF
 build_graph(spawn)
 if g.playmode=="line":return
 var angle=-spawn_yaw-PI*.5
 var street=[Vector2(-92.31,153.2),Vector2(-96.17,125.4),Vector2(-103.,94.8),Vector2(-102.1,70.6)]
 for i in (4 if g.playmode=="wind" else 20):
  if supply_pos.size()>=6:break
  var q=spawn+Vector2.from_angle(angle+.39+2.4*i)*(13.5+(i%5)*4.)
  if g.playmode=="wind":q=nearby(street[i])
  if not close_clear(q):continue
  if g.playmode!="wind" and not traversable(q,spawn) and route(q,spawn).is_empty():continue
  var group=Node3D.new()
  equip_area.add_child(group)
  group.position=world_point(q,.013)
  group.rotation.y=angle*1.47
  var pieces=kit.instantiate("supply0",group,kit.base_mat)
  kit.contact(group,Vector3(.0,.043,.0),Vector2(1.49,1.1))
  supply_pos.append(q)
  supply_meshes.append(pieces["case"])
func move_front(g):
 var p=Vector2(g.position3.x,g.position3.z)
 for a in g.foes:
  if a.down or a.born<3.:continue
  if a.position.distance_to(g.position3)>46.:
   var q=patrol_spawn(g)
   if q.distance_to(p)<9.:continue
   a.position=world_point(q);a.born=0.;a.nav_path=PackedVector2Array()
   a.saw_player=false;a.dash=.0;a.charging=.0;a.windup=.0;a.anger=22.
   break
