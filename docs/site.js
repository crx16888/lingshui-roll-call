'use strict';
const $=(selector,parent=document)=>parent.querySelector(selector);
const many=(selector,parent=document)=>Array.from(parent.querySelectorAll(selector));
const listen=$('#sample'),watch=$('#watch'),movie=$('#movie'),shareBox=$('#sharebox');
const locales={zh:'普通话',db:'东北话',sc:'四川话',yue:'粤语'};
const publicRoot='https://crx16888.github.io/lingshui-roll-call/';
const query=new URL(location.href).searchParams.get('voice');
let station=Object.hasOwn(locales,query)?query:'zh',cast=0,total=0,active=false,explicit=Object.hasOwn(locales,query);
const select=(buttons,n)=>buttons.forEach((b,i)=>b.setAttribute('aria-pressed',String(i===n)));
const timestamp=x=>Math.floor(x/60)+':'+String(Math.floor(x%60)).padStart(2,'0');
const audioButton=$('#sound'),wave=$('#wave'),scrub=$('#scrub');
const progress=()=>{
 const t=Number.isFinite(listen.currentTime)?listen.currentTime:0;
 const max=Number.isFinite(listen.duration)&&listen.duration>0?listen.duration:total;
 const percent=Math.min(t/Math.max(.01,max),1);
 $('#duration').textContent=timestamp(t)+' / '+timestamp(max);
 scrub.value=Math.round(percent*1000);
 scrub.setAttribute('aria-valuetext',timestamp(t));
 for(let i=0;i<wave.children.length;i++)wave.children[i].setAttribute('fill',i<percent*wave.children.length?'#ff8649':'#8fadae');
};
function indicate(playing){
 active=playing;
 $('#sound use').setAttribute('href',playing?'#pause':'#play');
 $('#sound').setAttribute('aria-label',playing?'暂停试听':'播放试听');
 if(playing)requestAnimationFrame(audioTick);
}
function audioTick(){progress();if(active)requestAnimationFrame(audioTick)}
async function playSample(){
 try{await listen.play()}catch(e){
   if(e.name!=='AbortError')$('#duration').textContent='点击重试';
 }
}
function tuning(autoplay=false){
 listen.pause();
 const [words,levels]=SAMPLES[station][cast];
 const name=locales[station];total=levels[0];
 $('#dialogue').textContent=words;
 const msg={zh:'普通话原声 · 70 / 70 句',db:'东北话 · 65 / 70 句，开场 5 句沿用普通话',sc:'四川话 · 70 / 70 句',yue:'粤语 · 59 / 70 句，桥上 4 句和银杏路 7 句沿用普通话'};
 $('#coverage').textContent=msg[station];
 listen.src='media/voices/'+station+cast+'.mp3';
 $('#enter-name').textContent='用'+name+'开局';
 $('#tease').classList.toggle('chosen',explicit);
 $('#tease').textContent=explicit?'正在收听  ·  '+name:'普通话　东北话　四川话　粤语';
 many('.playlink').forEach(l=>l.setAttribute('href',explicit||l.closest('#radio')?'play/?voice='+station:'play/'));
 select(many('#channels button'),Object.keys(locales).indexOf(station));
 select(many('.characters button'),cast);
 wave.replaceChildren();
 for(let i=1;i<levels.length;i++){
  const bar=document.createElementNS('http://www.w3.org/2000/svg','rect');
  const h=Math.max(2,levels[i]*.7);
  Object.entries({x:4*(i-1)+.6,y:36-h/2,width:2.65,height:h,rx:.7,fill:'#8fadae'}).forEach(([a,v])=>bar.setAttribute(a,v));
  wave.appendChild(bar);
 }
 progress();if(autoplay)playSample();
}
many('#channels button').forEach(button=>button.onclick=()=>{
 station=button.dataset.locale;explicit=true;
 const u=new URL(location.href);u.searchParams.set('voice',station);
 history.replaceState(null,'',u);
 tuning(true);
});
many('.characters button').forEach((b,i)=>b.onclick=()=>{cast=i;tuning(true)});
audioButton.onclick=()=>{if(listen.paused)playSample();else listen.pause()};
listen.addEventListener('playing',()=>indicate(true));
listen.addEventListener('pause',()=>indicate(false));
listen.addEventListener('ended',()=>{indicate(false);progress()});
listen.addEventListener('error',()=>{indicate(false);$('#duration').textContent='请重试'});
listen.addEventListener('loadedmetadata',progress);
scrub.addEventListener('input',()=>{
 const next=Number(scrub.value)*.001*total;
 if(listen.readyState===0){listen.addEventListener('loadedmetadata',()=>{listen.currentTime=next;progress()},{once:true});playSample()}
 else{listen.currentTime=next;progress()}
});
tuning();
const release='?v=0.13.0';
const castCaptions=`WEBVTT

00:00:00.000 --> 00:00:04.000
沈弦微微转头，目光回到镜头前

00:00:04.000 --> 00:00:09.000
她的嘴角扬起，眼角弯起来，露齿一笑

00:00:09.000 --> 00:00:15.000
侧脸特写，沈弦做出说话的口型
“你镜头歪了。看桥面，别跟着浪走。”

00:00:15.000 --> 00:00:18.750
沈弦换上长裙，镜头带到全身

00:00:18.750 --> 00:00:24.000
沈弦换回风衣长靴，向镜头走来，停下脚步
`;
const films={
 campus:['原作实机演示','media/campus.mp4','media/burst.webp','captions.vtt'],
 winter:['冬季篇与海边番外实机演示','media/winter.mp4'+release,'media/winter-7.webp'+release,'winter.vtt'+release],
 cast:['镜头之外 · 沈弦实机短片','media/cast.mp4'+release,'media/cast-shen.webp'+release,'data:text/vtt;charset=utf-8,'+encodeURIComponent(castCaptions)]
};
const clipChapters=$('#clip-chapters');
const clipButtons=many('button',clipChapters);
function markChapter(){
 if(clipChapters.hidden)return;
 const t=movie.currentTime;
 clipButtons.forEach((button,i)=>{
  const inRange=t>=Number(button.dataset.start)&&(!clipButtons[i+1]||t<Number(clipButtons[i+1].dataset.start));
  button.setAttribute('aria-current',String(inRange));
 });
}
for(const button of clipButtons)button.onclick=async()=>{
 movie.currentTime=Number(button.dataset.start);
 markChapter();
 try{await movie.play()}catch{}
};
movie.addEventListener('timeupdate',markChapter);
movie.addEventListener('seeked',markChapter);
for(const b of many('[data-film]'))b.onclick=async event=>{
 if(event.ctrlKey||event.metaKey||event.shiftKey||event.altKey)return;
 event.preventDefault();
 const [title,src,poster,captions]=films[b.dataset.film||'campus'];
 const source=movie.querySelector('source');
 clipChapters.hidden=b.dataset.film!=='cast';
 listen.pause();
 if(source.getAttribute('src')!==src){
  watch.setAttribute('aria-label',title);
  movie.poster=poster;
  source.src=src;
  movie.querySelector('track').src=captions;
  movie.load();
 }
 markChapter();
 watch.showModal();try{await movie.play()}catch{}
};
watch.addEventListener('close',()=>{movie.pause()});
function openShare(withVoice){
 $('#sharetitle').textContent=withVoice?'分享'+locales[station]+'频道':'分享给朋友';
 $('#code').src='media/qr-'+(withVoice?station:'home')+'.svg';
 $('#shareinfo').textContent=withVoice?'扫码试听'+locales[station]+'，电脑打开可以直接用这个频道开局。':'手机可以看演示、听广播、逛校园。建议用电脑游玩。';
 $('#shareurl').value=publicRoot+(withVoice?'?voice='+station+'#radio':'');
 $('#copied').textContent='';shareBox.showModal();
}
many('[data-share]').forEach(b=>b.onclick=()=>openShare(b.dataset.share==='voice'));
$('#shareurl').onfocus=e=>e.target.select();
$('#copyurl').onclick=async()=>{
 const field=$('#shareurl');let ok=false;
 try{await navigator.clipboard.writeText(field.value);ok=true}
 catch{field.focus();field.select();try{ok=document.execCommand('copy')}catch{}}
 $('#copied').textContent=ok?'已复制，可以发给朋友了':'已选中链接，请手动复制';
};
many('[data-close]').forEach(b=>b.onclick=()=>b.closest('dialog').close());
many('dialog').forEach(box=>box.addEventListener('click',e=>{
 if(e.target!==box)return;
 const r=box.getBoundingClientRect();
 if(e.clientX<r.left||e.clientX>r.right||e.clientY<r.top||e.clientY>r.bottom)box.close();
}));
const chapters=[
 ['第一章　·　主楼广场','再喊一遍','主楼台阶上还有一块备用电芯。取回来，守住电台，等第一声回应。','first'],
 ['第二章　·　彩虹桥','桥上回声','三组接收器，两段真假难辨的录音。听清那三下敲击声，再按下接收键。','rainbow'],
 ['第三章　·　银杏路','叶落之前','有人把录音留在满地的银杏叶里。等风声盖过脚步，带上它们，穿过长街。','woods'],
 ['终章　·　中心体育场','全员到齐','看台上的灯又亮了。接通两侧设备，回到中场，守住最后一次广播。','arena']
];
function slide(node,file,label){
 const ticket=node.dataset.file=file;
 const frame=new Image();
 frame.onload=()=>{
  if(node.dataset.file!==ticket)return;
  node.style.opacity=0;
  setTimeout(()=>{if(node.dataset.file===ticket){node.src=frame.src;node.alt=label;node.style.opacity=1}},125);
 };
 frame.onerror=()=>{if(node.dataset.file===ticket)node.style.opacity=1};
 frame.src='media/'+file+'.webp'+(file.startsWith('winter-')?release:'');
}
const chaptersUI=many('.chapter-list button');
chaptersUI.forEach((b,i)=>b.onclick=()=>{
 select(chaptersUI,i);
 const [place,title,mission,file]=chapters[i];
 $('#place-time').textContent=place;$('#storyh').textContent=title;$('#mission').textContent=mission;
 $('#counter').textContent='0'+(i+1)+' / 04';slide($('#chapter-img'),file,place+'游戏画面');
});
const modes=[['stadium','中心体育场　/　夜间'],['bridge','彩虹桥　/　无尽守台'],['lakeside','凌水湖　/　晚霞']];
const modeUI=many('.mode-list button');
modeUI.forEach((b,i)=>b.onclick=()=>{select(modeUI,i);slide($('#mode-img'),...modes[i]);$('#mode-caption').textContent=modes[i][1]});
const platform=navigator.userAgentData?.platform || navigator.platform || '';
if(!/Android|iPhone|iPad|iPod/.test(navigator.userAgent)&&navigator.maxTouchPoints<3){
 const os=/Mac/i.test(platform)?'macOS':/Win/i.test(platform)?'Windows':/Linux/i.test(platform)?'Linux':'';
 const label=$('a[data-os="'+os+'"] strong');
 if(label){const hint=document.createElement('small');hint.textContent='当前系统';label.append(hint)}
}
// Portraits are previews. The playable chapter owns the partner choice.
const partnerTabs=many('#partner-tabs [role=tab]');
const lightbox=$('#lightbox');
const photoCount=partnerTabs.length;
let selectedPhoto=partnerTabs.findIndex(tab=>tab.getAttribute('aria-selected')==='true');
function showPrint(){
 const portrait=$('.print img:not([aria-hidden=true])');
 const large=$('#large-photo');
 large.alt=portrait.alt;
 large.src=portrait.src;
 $('#photo-name').textContent=$('#print-index').textContent+'　'+partnerTabs[selectedPhoto].getAttribute('aria-label');
}
$('#enlarge').onclick=()=>{
 showPrint();
 lightbox.showModal();
};
$('#earlier-photo').onclick=()=>previewPartner((selectedPhoto+photoCount-1)%photoCount);
$('#later-photo').onclick=()=>previewPartner((selectedPhoto+1)%photoCount);
lightbox.addEventListener('keydown',event=>{
 if(event.key==='ArrowRight'||event.key==='ArrowLeft'){
  event.preventDefault();
  previewPartner((selectedPhoto+(event.key==='ArrowRight'?1:-1)+photoCount)%photoCount);
 }
});
const portraitControls={
 lin:['回眸','听原声','林夏的台词有配音和中文字幕。'],
 shen:['露齿笑','试台词','沈弦按字幕逐字做口型，没有单独录音。'],
 tang:['回眸','试台词','许棠按字幕逐字做口型，没有单独录音。']
};
function previewPartner(next){
 partnerTabs.forEach((tab,i)=>{
  const chosen=i===next;
  tab.setAttribute('aria-selected',String(chosen));
  tab.tabIndex=chosen?0:-1;
  document.getElementById(tab.getAttribute('aria-controls')).hidden=!chosen;
 });
 selectedPhoto=next;
 const face=partnerTabs[next].dataset.face;
 $('#partners').dataset.portrait=face;
 const [replay,line,note]=portraitControls[face];
 $('#replay-hint').textContent=replay;
 $('#line-hint').textContent=line;
 $('#line-note').textContent=note;
 for(const picture of many('.print img'))picture.setAttribute('aria-hidden',String(picture.dataset.face!==face));
 $('#print-index').textContent='0'+(next+1)+' / 03';
 $('#enlarge').setAttribute('aria-label','放大'+partnerTabs[next].getAttribute('aria-label')+'的照片');
 if(lightbox.open)showPrint();
}
function navigateRow(buttons,activate){
 buttons.forEach((button,i)=>{
  button.addEventListener('click',()=>activate(i));
  button.addEventListener('keydown',e=>{
   const n=buttons.length;
   const next={ArrowLeft:(i+n-1)%n,ArrowRight:(i+1)%n,Home:0,End:n-1}[e.key];
   if(!Number.isInteger(next))return;
   e.preventDefault();
   activate(next);
   buttons[next].focus({preventScroll:true});
  });
 });
}
navigateRow(partnerTabs,previewPartner);
const winterChapters=[
 ['第一教学馆 201','再背一遍','林夏卡在了最后一句。给她一点提示，还是再等五秒？记住她的停顿，雪夜里你会用得上。'],
 ['西山生活区 · 中心食堂','趁热吃','赵原要的煎饼，别放葱，也别放香菜。一年后食堂停了电，取餐屏上只剩一个号码。'],
 ['伯川图书馆 101','靠窗的座位','点杯咖啡，坐到林夏身边。考完最后一科，想不想一起去西门走走？'],
 ['凌水路 / 栾金东街','西门见','出西门取那张没拍清的合照，捎两个橘子。等雪落下来，试着从同一个角度再看一次橱窗。'],
 ['凌水广播站','十秒以后','接通广播，守住设备。相机已经架好了，这一次，别忘了把自己也拍进去。'],
 ['星海广场 · 星海湾','考完去看海','等跨海大桥的灯亮起来，和林夏一起走进镜头。只拍一张双人照，还是把大家都叫来？','去星海湾'],
 ['星海湾 · 灯塔','风从海上来','在栈道等林夏走来，去桥边找沈弦，再给许棠拍张照。按空格选片。最后一张合影，你想站在谁身边？','去办摄影展']
];
const frames=many('.reel button');
function showFrame(index){
 select(frames,index);
 const [place,title,task,action]=winterChapters[index];
 $('#frame-title').textContent=title;
 $('#frame-task').textContent=task;
 $('#frame-label').textContent='0'+(index+1)+'　/　'+place;
 $('#winter-play span').textContent=action||'进入第'+'一二三四五'[index]+'章';
 $('#winter-play').setAttribute('href','play/?winter='+(index+1)+'&voice=zh');
 slide($('#winter-img'),'winter-'+(index+1),place+'游戏画面');
}
navigateRow(frames,showFrame);
const sky=$('#flurry'),bounds=$('.hero'),context=sky.getContext('2d',{alpha:true});
const reduced=matchMedia('(prefers-reduced-motion:reduce)');
let visible=false,timer=0,last=0,glints=[];
function layoutGlow(){
 const w=sky.width=bounds.clientWidth,h=sky.height=bounds.clientHeight;
 glints=Array.from({length:Math.min(78,Math.ceil(w*h/23500))},()=>[Math.random()*w,Math.random()*h,.55+Math.random()**3*1.75,Math.random()*6.28]);
}
function drift(time){
 timer=0;
 if(!visible||reduced.matches||document.hidden||!context)return;
 const dt=Math.min(70,time-last);
 if(dt>30){
  last=time;
  context.clearRect(0,0,sky.width,sky.height);
  context.fillStyle='rgba(255,211,152,.46)';context.beginPath();
  for(const p of glints){
   const r=p[2],speed=(r+1)*dt*.006;
   p[0]+=speed*(Math.sin(time*.0011+p[3])*.38-.82);
   p[1]-=speed*(.38+Math.cos(time*.001+p[3])*.23);
   if(p[1]<-3){p[1]=sky.height+3;p[0]=Math.random()*sky.width}
   if(p[0]<-3)p[0]+=sky.width+6;
   context.moveTo(p[0]+r,p[1]);context.arc(p[0],p[1],r,0,Math.PI*2);
  }
  context.fill();
 }
 timer=requestAnimationFrame(drift);
}
function resumeGlow(){if(!timer&&visible)timer=requestAnimationFrame(drift)}
new ResizeObserver(layoutGlow).observe(bounds);
new IntersectionObserver(([entry])=>{visible=entry.isIntersecting;resumeGlow()}).observe(bounds);
reduced.addEventListener('change',resumeGlow);document.addEventListener('visibilitychange',resumeGlow);
window.addEventListener('pagehide',()=>{movie.pause();listen.pause()});
