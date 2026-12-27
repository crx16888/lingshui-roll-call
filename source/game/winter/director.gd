extends RefCounted
# Chapter direction. Every choice has a way back into the story, including
# the incorrect answers, the quiet route and the three different invitations.
static func start(w,k):
 var d=w.flags
 var a=w.actors
 var m=w.b.marks
 match k:
  "enter":
   w.fx("clack");w.next();w.toast("雪融在鞋底。走廊尽头，有人在一遍遍背同一句。",4.)
  "notice":
   w.cut(Vector3(11.6,1.46,-12.61),m.notice,52.)
   w.dialogue("go","一馆  /  有声自习","201 无课时可以出声背诵。四楼共享自习空间按月预约。\n门口的便签上画着一只缺角的橘子。",["去找林夏"],"","notice")
  "door":
   w.fx("clack");w.teleport("room");w.fade=.63;w.next()
  "study","cards":
   w.cut(Vector3(16.42,1.27,-4.13),Vector3(15.87,1.124,-2.66),39.)
   w.hand.show_item("card");w.fx("paper")
   if k=="study":
    var card=w.b.get_node_or_null("HallCard")
    if card:card.visible=false
   if k=="study":w.dialogue("study","林夏","",["等她五秒","提示她「端点」","把卡翻给她看"],"lin0","card")
   elif d.has("mistake"):w.dialogue("cards","卡背  /  林夏","回信：上次那行我改啦。你再看看，这次哪张写错了？",["正弦的导数是余弦","圆周率等于 3.14","一的自然对数是零"])
   else:w.dialogue("cards","林夏","卡片掉了一地，帮我挑出混在里面的那张错题。",["正弦的导数是余弦","圆周率等于 3.14","一的自然对数是零"])
  "frost","reply","ask":
   w.cut(Vector3(14.97,1.57,-2.31),m.window,51.)
   w.hand.show_item("")
   if k=="frost":
    w.fx("paper");w.dialogue("go","林夏","",["再画一个歪嘴角"],"lin5")
   elif k=="reply":w.dialogue("reply","我","我也有个不好意思说的秘密。",["早八走错过教室","背着背着睡着了","那道题我也不会"])
   else:w.dialogue("ask","92.6  /  实时连线","录音会背题。怎样才能知道，她此刻真的在听？",["问她谁补完了笑脸","再问一遍罗尔定理"],"","wave")
  "chalk":
   w.cut(Vector3(23.1,1.58,-6.05),m.board,53.)
   w.dialogue("chalk","黑板上的最后一道题","函数在闭区间连续，在开区间可导，两端函数值相等。\n罗尔定理保证，区间内至少有一点……",["导数为零","函数值为零","翻看题卡"])
  "stairs":
   w.next();w.toast("四楼  /  中厅共享自习区",3.)
  "charge":
   w.cut(Vector3(-16.92,1.41,-4.85),m.charge,55.)
   w.hand.use();w.fx("card")
   w.dialogue("charge","录音笔  /  文件 012","红灯亮了。给一年后的自己，留一句什么？",["这题我真会","考完就去看海","别忘了拍合照"],"","wave")
  "replay":
   w.cut(Vector3(15.82,1.24,-3.93),Vector3(16.53,1.04,-3.3),55.)
   w.hand.show_item("recorder");w.hand.use()
   w.dialogue("feed","旧录音  /  去年冬天",["纸响，五秒停顿，椅子轻轻动了一下。","你提醒她「端点」。她笑了。","先翻了一下题卡，然后她才开口。"][int(d.get("study",0))],["听频道 A","听频道 B"],"lin0","wave")
  "relay":w.dialogue("defend","广播站","接收器正在同步。撑过十六秒，带上录音笔就走。\n按 Q 投放声音信标，可以把感染体引开。",["接上电台","只收听广播"])
  "escape":
   w.hand.show_item("ticket")
   w.dialogue("go","早餐券  /  背面","「替我带一份，老规矩。赵原」\n纸角卷起来了。数字还在，二十七。",["收好早餐券"])
  "queue":
   w.dialogue("queue","赵原  /  语音留言","",["等新一锅薄脆","排短队，先拿热的"],"zhao0")
  "order":
   w.cut(Vector3(-2.62,1.35,-6.83),Vector3(-2.27,1.34,-9.54),42.)
   w.dialogue("order","早点铺  /  两份杂粮煎饼","师傅把摊子一转。你的已经摊上了，另一份呢？",["不放葱和香菜","加辣，什么都放","再听一遍留言"],"","menu")
  "pay":
   w.cut(Vector3(-1.68,1.47,-6.85),m.pay,49.)
   w.use_hand();w.dialogue("go","玉兰卡  /  消费成功","两份杂粮煎饼　　12.00 元\n小票右下角印着一个熟悉的取餐号。",["收好 27 号小票"],"","ticket")
  "pickup":
   w.hand.show_item("pancake");w.fx("bag");w.record_time=w.clock
   w.dialogue("pack","师傅","你同学还有多久到？路上容易捂软。",["薄脆单独装","卷进去，趁热吃"])
  "bonus":
   w.cut(Vector3(6.51,1.42,-5.15),Vector3(6.07,1.44,-8.01),61.)
   w.dialogue("egg","考研专属窗口","牌子上写着「说出你的愿望」。旁边的同学捧着一颗煎蛋走了。",["阿姨，我要成功上岸！","给我来点好运气","笑着挥挥手"])
  "deliver":
   w.cut(m.sit,Vector3(4.03,1.06,2.73),49.)
   w.use_hand();w.dialogue("go","赵原","" if d.get("dry",true) else ("有点凉了。分着吃吧，你拿厚的那头。" if w.clock-w.record_time>75. else "烫！先咬个角，散散热。"),["坐着把早饭吃完"],"zhao1" if d.get("dry",true) else "")
  "clear":
   w.fx("clack");w.next()
  "number":
   w.cut(Vector3(9.41,1.57,1.22),m.screen,50.)
   w.dialogue("number","取餐屏  /  缓存的叫号","02、07、27。哪一张小票背后，写着赵原的名字？",["02 号","07 号","27 号"],"","ticket")
  "locker":
   w.cut(Vector3(9.42,1.51,4.53),m.locker,69.)
   w.fx("acquire");w.dialogue("go","27 号格","两块干电池藏在纸袋里。\n底下压着一张纸条，「一块救屏，一块救电台。」",["拿好电池"],"zhao3")
  "screen":w.dialogue("defend","取餐屏  /  备用电源","充电保护需要二十秒。撑到叫号恢复就能离开。",["启动供电","只听叫号"])
  "leave","goodbye":
   w.next()
  "library":w.fx("clack");w.next();w.toast("伯川 101　 ·　 把声音放轻一点。")
  "coffee":
   w.cut(Vector3(-5.4,1.51,-5.22),Vector3(-5.16,1.44,-7.66),53.)
   w.dialogue("coffee","伯川咖吧  /  今日供应","热饮一会儿就好。林夏说她那杯自己来。",["燕麦拿铁","热美式","热柚子茶或不点"],"","menu")
  "cup":
   if d.get("drink")==3:w.next();return
   w.hand.show_item("coffee");w.hand.set_drink(int(d.get("drink",0)));w.fx("bag")
   w.dialogue("go","取餐号  /  B 07",["奶泡上是一只耳朵短了半截的兔子。","她闻见咖啡香，悄悄把练习册往里挪。","柚子皮浮起来，像水面上几盏小灯。"][int(d.get("drink",0))],["端到窗边"])
  "seat":
   w.cut(m.sit,Vector3(5.44,1.31,-6.83),51.)
   w.dialogue("sip","林夏","等会儿我要接个电话。棋盘上那步，帮我看一眼？",["喝一口，放左边","放在右手边","先去看棋"] if w.hand.item!="" else ["我去看看"])
  "chess","audio","draw","unfinished":
   w.hand.show_item("");w.minigame("draw" if k=="unfinished" else k)
  "invite":
   w.cut(Vector3(4.35,1.54,-7.64),a.lin.position+Vector3.UP*1.42,40.)
   w.dialogue("invite","林夏","",["就咱们俩多走一段？","叫上赵原和小舟","我想先睡一觉"],"lin7")
  "pod":
   w.hand.show_item("recorder")
   w.dialogue("go","林夏  /  未听完的留言","",["我记住了"],"lin9")
  "quiet":w.dialogue("quiet","给下一个靠窗的人","这里空着一个位置。页脚还有半行空白。",["留给明天","考完见","先去睡一觉"])
  "gate","bend","cross","turn","market","shop","soundwalk","walkout":
   if k in ["shop","soundwalk"]:w.fx("ping",-13.)
   var notes={"gate":"凌水路　·　雪落在车篷上，听起来像炒栗子。","bend":"风从路口吹上来。杯套塞进衣兜，别让它跑了。","cross":"就认准那只缺了角的橘子。","turn":"栾金东街　·　沿街往前走。","market":"卷帘门哗啦一声落下。照相馆的灯还开着。","shop":"街角照相馆　·　欢迎光临","soundwalk":"街声  02　/　门铃","walkout":"还差最后一种声音。去前面的水果摊。"}
   w.next();w.toast(notes[k],3.7)
  "meet":
   w.cut(Vector3(-168.22,1.57,110.24),Vector3(-171.42,1.37,111.5),51.)
   w.dialogue("go","林夏",["你来了。说好了，取完照片再陪我往前走一段。","等你半天了。小舟带了相机，赵原只带了一张嘴。","睡醒了？正好，照片还没取呢。"][int(d.get("invite",1))],["一起去相馆"])
  "snap","align","stroll":
   w.hand.show_item("")
   w.cut(m.camera,m.window,52.)
   if k=="align":
    w.aim=Vector2(138,-73);w.panel("align")
   else:
    w.flash=.22;w.fx("snap")
    w.dialogue("go","取景器  /  03","檐角刚好碰到那盏灯。\n当时谁都没想到，明年还要站在这里。" if k=="snap" else ("玻璃里有两个人。林夏靠近了一点。" if d.get("invite",1)==0 else "街声  01　/　相馆门前的快门声"),["收起相机"])
  "prints":
   w.hand.show_item("print");w.fx("paper")
   w.dialogue("prints","相馆老板","有点糊，要不要再印一张？\n光面亮，绒面写字不容易蹭花。",["光面，保留暖色","绒面，留白边"])
  "write":
   w.use_hand();w.dialogue("write","相片背面","谁来写第一行？",["四个人，一个都别少","下一张，换我按快门","明年，还是这里"])
  "detour":
   w.dialogue("detour","林夏","前面有卖橘子的。要不要再多走八十米？",["好啊，慢慢走","今天先回去"])
  "fruit":
   w.hand.show_item("orange");w.fx("bag")
   w.cut(Vector3(-284.24,1.54,239.57),a.date.position+Vector3.UP*1.36,46.)
   w.dialogue("fruit","林夏","下次还一起走吗？" if d.get("invite",1)==0 else "塑料袋簌簌的。这声音正好能剪进毕业节目。",["下次我来约","四个人再来一次"])
  "knock":
   w.fx("knock");w.dialogue("knock","小舟  /  隔着玻璃","咚。咚。咚。围巾后面那张脸在笑。",["敲一下","敲三下","向他招手"])
  "battery":w.dialogue("go","赵原","两节电池一节也没浪费。你看，灯亮了。",["把备用电源接好"])
  "tape","listen":
   w.use_hand();w.dialogue("go","林夏  /  节目母带","这份用铅笔倒过带。\n别从头放，最后那句我留给你了。",["收好母带"])
  "online":w.dialogue("defend","调音台  /  一路","把节目送上电波。坚持二十四秒，播出灯就会亮。",["开麦","安静收听"])
  "transmit":
   w.dialogue("second","调音台  /  二路","最后一段，留在主台还是切到备份？",["主台直播，守住三十秒","备用带，争取十五秒","安静听完"])
  "finish":
   w.dialogue("go","毕业节目  /  尾声","最后，放出来的是你的声音。\n「"+["这题我真会。","考完就去看海。","别忘了拍合照。"][int(d.get("message",2))]+"」",["去灯下拍张合照"],"studio5")
  "tripod":
   w.dialogue("tripod","小舟","十秒够了。灯一闪，往大家中间跑。\n想省事也可以直接站进画面。",["十秒自拍","直接入镜"])
  "portrait","autopic":w.portrait()
  "send":w.dialogue("go","送播室","声音明信片已经录好了。\n收件人：明年，坐在同一个位置的你。",["寄出去"],"studio5")
  "waves":
   w.cut(Vector3(-11.5,1.58,1.1),Vector3(-16.,.1,-12.),57.)
   w.dialogue("wavepick","录音笔  /  12.22","「考完就去看海。」\n一馆那次录到这里就停了。这次，换海来接后半句。",["留五秒给海浪","先不按录音，听一会儿"])
  "span":
   w.cut(Vector3(0.,1.62,.87),Vector3(0.,2.,-100.),48.)
   w.dialogue("go","星海湾跨海大桥  /  主跨 460 米","林夏把手机递过来。「你看，设计这座桥的团队，\n就是咱们大工的张哲老师带的。」",["沿着海边去找她"])
  "reunion":
   a.lin.wave=false;a.lin.rotation.y=3.04
   w.cut(Vector3(14.26,1.56,2.98),Vector3(14.75,1.468,1.62),36.)
   var old=d.get("message",0)==1
   w.dialogue("ocean","林夏","你在四楼录那句话的时候，我就在门外。\n今天你算是说到做到了。" if old else "你背罗尔定理的时候老把两端的值写反。\n可我说想看海，一次你就记住了。",["一起拍一张吧","把大家都叫过来","陪我再看一会儿"])
  "shutter":
   w.cut(Vector3(14.78,1.5,6.29),Vector3(15.35,1.38,1.62),42.)
   w.dialogue("go","相机  /  延时快门","把天际线放在上面三分之一。\n这次不倒数，你站好再按。",["走到她身边"])
  "seaframe":w.portrait(d.get("ocean",1)==0)
  "leaf":w.dialogue("go","银杏路","一片银杏落在书脊上。背面写着「还欠一张清楚的」。",["夹进那页旧题卡"])
  "autumn":w.dialogue("go","赵原","你看，这次谁都没迟到。",["走进画面"])
static func answer(w,k,i):
 var d=w.flags
 match k:
  "wavepick":
   d.tide=i
   if i==0:
    w.fx("clack");w.dialogue("seawait","星海湾  /  正在录音","",[])
    w.wait=5.
   else:w.dialogue("go","星海湾  /  潮声","海鸥落到栏杆上。放下录音笔，你们都没说话。",["等下一阵浪过来再走"])
  "seawait":
   w.fx("clack");w.dialogue("go","已存入录音笔  /  00:05","上次等了五秒，是为了记住一道题。\n这一次，什么都不用背。",["去看大桥"])
  "ocean":
   d.ocean=i
   if i==0:w.dialogue("go","林夏","",["嗯，就我们两个"],"lin10")
   elif i==1:w.dialogue("go","林夏","那把相机往后挪一点，给他们留两个位置。",["我来摆相机"])
   else:
    w.cut(Vector3(14.87,1.55,2.92),Vector3(6.8,1.12,-24.),54.)
    w.dialogue("seaquiet","林夏","还好这次没约在图书馆。\n海边说话，说错了就等一阵浪再说一遍。",["我们拍一张","再招呼他们两个"])
  "seaquiet":d.ocean=i;w.next()
  "study":
   d.study=i
   if i==0:
    w.dialogue("waiting","林夏","两端的函数值……",[],"","card");w.wait=5.
   elif i==1:w.dialogue("study_end","林夏","",["该我了"],"lin3","card")
   else:
    w.use_hand();w.dialogue("study_end","林夏","",["把题卡还给她"],"lin4","card")
  "waiting":
   w.fx("paper");w.dialogue("study_end","林夏","相等！两端的函数值相等。\n她把那只橘子推到了你这边。",["收下橘子"],"","answer")
  "study_end":
   w.hand.show_item("");w.next()
   var card=w.b.get_node_or_null("HallCard")
   if card:card.visible=true
   if d.get("study",1)==0:w.hand.show_item("orange")
   w.toast("她在起雾的玻璃上，画了半张笑脸。")
  "cards":
   d.mistake=i;w.dialogue("go","卡背  /  更正","找到了，圆周率约等于 3.14。" if i==1 else "再看第二张。圆周率约等于 3.14，少写了个「约」。",["圈出笔误"])
  "reply":d.reply=i;w.next()
  "chalk":
   w.fx("paper")
   var chalk=w.b.get_node_or_null("HallChalk")
   if chalk:chalk.text="f (a)   =   f (b)"
   w.dialogue("go","罗尔定理","对了，在开区间里至少有一点，切线是水平的。" if i==0 else "导数为零。比如一段水平直线，函数值完全可以一直是 3。",["把录音笔带去充电"],"","answer")
  "charge":
   d.message=i;w.store_game();w.dialogue("go","红灯熄灭  /  录音完成","一年以后，暴雪让四个人走散。\n你在一馆听见去年那段录音，有人一直在等你回答。",["回到今冬"])
  "feed":
   d.channel=i
   if i==0:
    var desc=["停了五秒，连椅子响的时间都和去年一样。","「端点。」还是那句提示，一字不差。","先是纸声，节拍和去年一模一样。"][int(d.get("study",0))]
    w.fx("paper")
    w.dialogue("signal","频道 A  /  循环",desc,["切到频道 B","再听一遍"],"lin0","wave")
   else:w.dialogue("signal","频道 B  /  还有风声","电流里传来椅脚擦地的声音。这次，有人说起窗上的画。",["换个问题","听听频道 A"],"lin5","wave")
  "signal":
   if d.channel==0:answer(w,"feed",1 if i==0 else 0)
   elif i==1:answer(w,"feed",0)
   else:w.next()
  "ask":
   if i==1:
    w.dialogue("retry_signal","凌水广播","",["问她窗户上的笑脸"],"studio1","wave")
   else:w.dialogue("go","林夏  /  实时","",["收到，伯川见"],"lin6","wave")
  "retry_signal":answer(w,"ask",0)
  "defend","second":
   var q=w.quiet
   if i==(2 if k=="second" else 1):w.quiet=true
   w.prepare_fight((30. if i==0 else 15.) if k=="second" else [16.,20.,.0,.0,24.][w.lvl])
   w.quiet=q
  "queue":d.fresh=i==0;w.next();w.toast("热锅边，薄脆刚刚出炉。" if i==0 else "前面的同学把空位让给了你。")
  "order":
   if i==2:start(w,"order")
   elif i==1:w.dialogue("go","师傅","你同学刚说不要葱和香菜吧？辣的给你，另一份我给他留清淡的。",["就按这个来"])
   else:w.next()
  "pack":d.dry=i==0;w.next()
  "egg":
   d.egg=i==0;w.fx("ping",-15.)
   w.dialogue("go","窗口阿姨","加个煎蛋！祝你们都能上岸。" if i==0 else "早饭吃饱，今天顺顺利利。",["谢谢阿姨"])
  "number":
   if i!=2:w.dialogue("number","赵原","再看看那张早餐券。最后一位是七，前面是二。",["02 号","07 号","27 号"],"","ticket")
   else:w.next();w.radio.say("zhao3")
  "coffee":
   if i==2:w.dialogue("tea","咖啡角","热柚子茶没加咖啡。只是想坐会儿也行。",["来一杯柚子茶","今天先不喝"])
   else:d.drink=i;w.next()
  "tea":d.drink=i+2;w.next(2 if i else 1)
  "sip":
   d.side=i
   if i==0 and w.hand.item!="":
    w.use_hand();w.dialogue("go","靠窗的座位","杯沿很烫。玻璃上短暂地映出两个人的影子。",["去看那盘棋"])
   else:w.next()
  "invite":
   d.invite=i
   w.dialogue("go","林夏","" if i==0 else ("好，叫他们带上那张拍糊的照片。" if i==1 else "那先睡够。相馆开到晚上呢。"),["考完见"],"lin8" if i==0 else "")
  "quiet":d.note=i;w.next()
  "prints":d.paper=i;w.next()
  "write":d.inscription=i;w.next()
  "detour":w.next(1+i)
  "fruit":d.walk=i;w.next()
  "knock":
   if i==1:w.fx("knock")
   w.dialogue("go","小舟","暗号对了！还差一张合照，咱们回广播站。" if i==1 else "你还是记不住。是三下，下次换我在外面等你。",["一起回去"])
  "tripod":w.next();get_pose(w,i==1)
  "again":get_pose(w,i==0)
  _:w.next()
static func get_pose(w,now):
 if now:w.portrait()
 elif w.ui=="talk":w.task()
