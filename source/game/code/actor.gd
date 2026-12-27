extends Node3D
var category:=0
var mesh_parts={}
var coat:ShaderMaterial
var body:Node3D
var head:Node3D
var jaw:Node3D
var arms=[]
var hands=[]
var legs=[]
var boots=[]
var shoes=[]
var twitch=0.
var cry=.0
var style=.0
var footmark=-1
var blink=.0
var shade:Node3D
var phase:=0.
var stride:=0.
var idle:=0.
var windup:=0.
var strike:=0.
var stumble:=0.
var hit_effect:=0.
var falling:=0.
var fall_side:=1.
var down:=false
var life:=100.
var armor:=1.
var speed:=1.85
var anger:=0.
var attack_cd:=0.
var strike_ready=false
var strafe_side=.0
var step_sound=.0
var echo_mark=0.
var charge_cd:=0.
var charging:=0.
var dash:=0.
var sense_clock:=0.
var noise_clock:=0.
var target=Vector3.ZERO
var nav_path=PackedVector2Array()
var nav_index:=0
var nav_delay:=0.
var last_goal=Vector2.INF
var impulse=Vector3.ZERO
var flash_eye=[]
var chosen_scale=1.
var mortis=Vector3.ZERO
var flinch_side=1.
var last_stuck=Vector3.ZERO
var stuck_time=0.
var born:=0.
var waking=false
var investigation:=0.
var focus:=0.
var echo_cd:=0.
var saw_player:=false
var for_test:=false
func build(models,kind:int,variation:float):
 category=kind
 coat=models.base_mat.duplicate()
 coat.set_shader_parameter("is_creature",true)
 mesh_parts=models.instantiate("husk"+str(kind),self,coat)
 body=mesh_parts.body
 head=mesh_parts.head
 jaw=mesh_parts.jaw
 head.reparent(body,false)
 head.position=Vector3(0,.583,-.15)
 jaw.reparent(head,false)
 jaw.position=Vector3(0,.066,-.043)
 for s in [-1,1]:
  var a=mesh_parts["arm"+str(s)]
  var f=mesh_parts["claw"+str(s)]
  var l=mesh_parts["leg"+str(s)]
  var b=mesh_parts["shin"+str(s)]
  a.reparent(body,false)
  a.position=Vector3(.202*s,.478,-.043)
  f.reparent(a,false)
  f.position=Vector3(.021*s,-.292,.0)
  b.reparent(l,false)
  b.position=Vector3(0,-.416,0)
  var foot=mesh_parts["shoe"+str(s)]
  foot.reparent(b,false)
  foot.position=Vector3(0,-.372,0)
  arms.append(a);hands.append(f);legs.append(l);boots.append(b);shoes.append(foot)
 shade=models.contact(self,Vector3(0,.025,0),Vector2(1.3,1.14))
 style=variation
 coat.set_shader_parameter("tone",variation)
 phase=variation*6.28
 idle=phase
 chosen_scale=(.945+variation*.098)*[1.,.988,1.144][kind]
 scale=Vector3.ONE*chosen_scale
 life=[86.,61.,174.][kind]
 speed=[1.89,3.23,1.57][kind]*(.94+.12*variation)
 fall_side=1. if variation>.5 else -1.
 flinch_side=fall_side
 born=.0
 animate(.0,0.)
func animate(dt:float,travel:float):
 idle+=dt
 var running=category==1 or dash>0.
 var fwd=clampf(travel/2.,0.,1.)
 stride=move_toward(stride,fwd,dt*6.)
 # Feet stay planted for the stance portion of the cycle. Solve the two limb angles
 # analytically so the knee folds naturally and the sole stays parallel to the ground.
 var length=clampf((2.16 if running else 1.47)*chosen_scale,1.21,2.51)
 var pace=clampf(travel,0.,5.6)
 phase+=dt*(pace*TAU/length+.13)
 var pend=sin(phase)
 var rhythm=cos(phase)
 var twist=sin(idle*2.68)
 var tilt=cos(idle*2.91)
 var shiver=maxf(0.,sin(idle*6.7+style*15.)-.92)*sin(idle*44.)
 var stagger=clampf(stumble*4.,0.,1.)
 var crouch=1. if category==1 else 0.
 var fall=clampf(falling*1.69,0.,1.)
 var f=1.-(1.-fall)*(1.-fall)
 var still=1.-f
 var attack=sin(clampf(1.-strike,0.,1.)*PI)*smoothstep(.0,.12,strike)
 var surge=clampf(attack*1.91,0.,1.)
 var primed=clampf(charging*3.,.0,1.)
 var calling=sin(clampf(cry,.0,1.)*PI)
 var limp=sin(phase+style*2.)*stride*(.43+style*.47)
 var hip=.842-.009*twist-.09*crouch-stride*(.029+.069*rhythm*rhythm)+.019*limp-.088*primed-.057*surge
 var forward=-(.135+.087*stride+.26*crouch)-surge*.36+windup*.095+stagger*.26-.211*primed+.157*calling
 if waking:
  var bent=1.-smoothstep(.11,.94+style*.56,born)
  hip-=.39*bent;forward-=.79*bent
  waking=born<1.56
 body.position=Vector3(.036*pend*stride*still,lerpf(hip,.163,f),f*.23-.089*surge)
 body.rotation=Vector3(lerpf(forward,1.49,f),(.162*pend+.044*rhythm)*stride*still+fall_side*f*.42+flinch_side*(windup*.47-surge*.34),(.024*twist+.094*limp+(.105-.23*style))*still+stagger*.192*flinch_side+fall_side*f*.48)
 head.rotation=Vector3(-forward*.76+.066*tilt-.121+shiver+stagger*.33-.18*surge+calling*.65,-body.rotation.y*.71+.064*twist,twist*.071+flinch_side*(.064+stagger*.32)+.083*twitch)
 jaw.rotation.x=-.25-.12*sin(idle*6.7)-.32*windup-.47*attack-.21*stagger-.61*calling
 if cry>.0 or blink>0.:
  blink=move_toward(blink,.0,dt*3.56)
  coat.set_shader_parameter("calling",maxf(blink,calling))
 for j in 2:
  var h=2*j-1
  var u=fposmod(phase/TAU+j*.5,1.)
  var stance=.43 if running else .572
  var rising=clampf((u-stance)/(1.-stance),0.,1.)
  var toeup=sin(rising*PI)
  var step=lerpf(-1.,1.,u/stance) if u<=stance else 1.-smoothstep(0.,1.,rising)*2.
  var dz=stride*step*length*.5*stance/chosen_scale*(.78 if running else .84)
  dz+=.038*h+.015-surge*.114*h
  var dy=hip-.083-.006*twist-stride*toeup*(.225 if running else .136)
  var reach=clampf(sqrt(dy*dy+dz*dz),.2,.787)
  var shin=-acos(clampf((reach*reach-.416*.416-.372*.372)/(2.*.416*.372),-1.,1.))
  var thigh=atan2(-dz,dy)+acos(clampf((reach*reach+.416*.416-.372*.372)/(.832*reach),-1.,1.))
  legs[j].position=Vector3(body.position.x*.82,.0,0.)+Vector3(.094*h,body.position.y,body.position.z)
  legs[j].rotation=Vector3(lerpf(thigh,-1.26+j*.32,f),-h*.08,(.082+.137*f)*h)
  boots[j].rotation=Vector3(lerpf(shin,-.29,f),0.,0.)
  shoes[j].rotation.x=lerpf(-thigh-shin+toeup*stride*(.39*rising-.22),.0,f)
  var guard=.59+.19*h*fall_side+.2*twist+.53*stride
  var swing=(step if running else step*.59)*stride
  var lift=guard+swing+stagger*.37-windup*(.51+.34*h*flinch_side)+.48*calling-primed*.53
  lift=lerpf(lift,1.87+.16*flinch_side*h,surge)
  var splay=h*(.184+.076*tilt+.654*f+.71*windup+.17*primed)
  arms[j].rotation=Vector3(lerpf(lift,-.09+j*.51,f),h*(-.124+.37*surge),splay)
  hands[j].rotation=Vector3(lerpf((.37+.21*h*tilt+.26*stride+.44*windup)*(1.-surge)+surge*.098,.13,f),h*.16,-.157*h)
 if hit_effect>0.:
  hit_effect=maxf(0.,hit_effect-dt)
  coat.set_shader_parameter("hit",hit_effect*2.8)
 if falling>1.45:
  coat.set_shader_parameter("fade",clampf((falling-1.45)*1.65,0.,1.))
  shade.visible=false
func aim_point()->Vector3:return head.to_global(Vector3(0,.141,-.021))
func chest_point()->Vector3:return body.to_global(Vector3(0,.35,-.036))
