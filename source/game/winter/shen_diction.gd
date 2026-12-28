extends RefCounted
# Silent Mandarin takes. These durations are authored in milliseconds, not
# measured from an audio recording. The same opening plays in both cameras.
# Text, finals (v = ü), duration per character, emphasis index, warmth.
const PHRASES=[
 ["你镜头歪了。","i ing ou uai e _",[157,191,150,251,128,235],3,.063],
 ["看桥面，","an iao ian _",[177,211,185,143],1,-.028],
 ["别跟着浪走。","ie en e ang ou _",[196,142,104,192,228,268],3,.075],
 ["我是沈弦，","uo shi en ian _",[159,145,188,232,185],3,.104],
 ["做波浪试验的。","uo o ang shi ian e _",[145,173,196,162,205,112,284],2,.022],
 ["今天听你指挥。","in ian ing i shi ui _",[146,170,177,211,177,255,254],3,.178],
 ["我算过潮位，","uo uan uo ao uei _",[161,191,137,210,242,232],3,.038],
 ["没算到你会选我。","ei uan ao i ui van uo _",[192,153,146,207,132,219,239,397],5,.228],
 ["陪我去喝杯热的吧，","ei uo v e ei e e a _",[204,154,152,138,178,157,112,203,199],0,.145],
 ["回来正好亮灯。","ui ai eng ao iang eng _",[173,182,144,191,204,274,318],4,.194],
]
# Jaw opening and horizontal lip rounding at the nucleus and offglide.
# Tongue closures in -n / -ng narrow the aperture, never sealing both lips.
const FORMS={
 "i":Vector4(.435,-.48,.318,-.41),"shi":Vector4(.347,.08,.264,.034),
 "in":Vector4(.426,-.39,.254,-.23),"ing":Vector4(.495,-.43,.258,-.28),
 "e":Vector4(.493,.04,.393,.03),"en":Vector4(.537,.02,.301,.015),
 "eng":Vector4(.535,.118,.315,.09),"v":Vector4(.271,.78,.248,.631),
 "a":Vector4(.787,-.116,.638,-.06),"an":Vector4(.781,-.073,.376,-.089),
 "ang":Vector4(.822,-.016,.429,-.037),"ao":Vector4(.75,.04,.398,.546),
 "o":Vector4(.567,.615,.422,.508),"ou":Vector4(.557,.493,.247,.74),
 "ai":Vector4(.741,-.103,.319,-.346),"ei":Vector4(.514,-.068,.308,-.427),
 "ie":Vector4(.395,-.346,.599,-.126),"iao":Vector4(.648,-.188,.414,.463),
 "ian":Vector4(.618,-.275,.386,-.203),"iang":Vector4(.753,-.242,.424,-.019),
 "uai":Vector4(.706,.288,.319,-.36),"uan":Vector4(.66,.365,.402,-.105),
 "uo":Vector4(.406,.74,.574,.469),"ui":Vector4(.412,.56,.312,-.355),
 "uei":Vector4(.38,.644,.304,-.351),"van":Vector4(.507,.459,.356,-.131),
 "_":Vector4.ZERO,
}
var active=false
var speech=Vector2.ZERO
var seal=.0
var accent=.0
var warmth=.0
var pause=.0
var syllable=""
var duration=.0
var _source=""
var _cues=[]

func _score(text:String):
 _source=text
 duration=.0
 _cues.clear()
 var words=text.replace("\n","")
 for row in PHRASES:
  if not words.begins_with(row[0]):continue
  var finals=row[1].split(" ")
  var beat=duration
  for i in row[3]:beat+=row[2][i]*.001
  for i in row[0].length():
   var c=row[0][i]
   var span=row[2][i]*.001
   var f=FORMS[finals[i]]
   var size=1.085 if i==row[3] else .79 if span<.14 else .956
   _cues.append({"char":c,"start":duration,"span":span,"beat":beat,"warmth":row[4],
    "on":Vector2(f.x*size,f.y),"off":Vector2(f.z*size,f.w),
    "hold":.051 if c in "面没" else .031 if c in "别波陪杯吧" else .0})
   duration+=span
  words=words.substr(row[0].length())
 # Future or edited lines must fall back to the general subtitle driver.
 if words!="":_cues.clear();duration=.0

# A recognised take remains consumed after its last syllable so it cannot
# restart the default jaw loop. Clocks come from the dialogue / portrait UI.
func sync(text:String,clock:float)->bool:
 if text!=_source:_score(text)
 active=false;syllable="";speech=Vector2.ZERO
 seal=.0;accent=.0;warmth=.0;pause=.0
 if _cues.is_empty():return false
 if clock<.0 or clock>=duration:return true
 active=true
 var i=0
 while i+1<_cues.size() and clock>=_cues[i+1].start:i+=1
 var c=_cues[i]
 var before=_cues[i-1].off if i>0 else Vector2.ZERO
 var after=_cues[i+1] if i+1<_cues.size() else null
 var next=after.on if after else Vector2.ZERO
 var elapsed=clock-c.start
 var left=c.span-elapsed
 var u=elapsed/c.span
 syllable=c.char
 accent=exp(-pow((clock-c.beat+.023)/.145,2.))
 warmth=c.warmth
 if c.char in "，。":
  pause=smoothstep(.0,.065,minf(elapsed,left))
  return true
 # Close in anticipation of a bilabial. A longer sustained /m/ is distinct
 # from the short pressure and release of /b/ and /p/.
 if c.hold>0.:seal=1.-smoothstep(c.hold,c.hold+.029,elapsed)
 if after and after.hold>0.:seal=maxf(seal,1.-smoothstep(.006,.053,left))
 var core=c.on.lerp(c.off,smoothstep(.31,.851,u))
 var enter=.34*(before+c.on) if before!=Vector2.ZERO and c.hold==0. else Vector2.ZERO
 var exit=.34*(next+c.off) if next!=Vector2.ZERO and after.hold==0. else Vector2.ZERO
 var attack=smoothstep(c.hold,c.hold+.037 if c.hold>0. else c.span*.32,elapsed)
 speech=enter.lerp(core,attack).lerp(exit,smoothstep(.786,1.,u))*(1.-seal)
 return true
