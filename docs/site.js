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
for(const b of many('[data-film]'))b.onclick=async()=>{
 listen.pause();watch.showModal();try{await movie.play()}catch{}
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
 frame.src='media/'+file+'.webp';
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
const rain=$('#drizzle'),bounds=$('.hero'),context=rain.getContext('2d',{alpha:true});
const reduced=matchMedia('(prefers-reduced-motion:reduce)');
let wet=false,timer=0,last=0,streaks=[];
function layoutRain(){
 rain.width=bounds.clientWidth;rain.height=bounds.clientHeight;
 streaks=Array.from({length:Math.round(rain.width*rain.height/6700)},()=>[Math.random()*(rain.width+80),Math.random()*(rain.height+60),.32+.84*Math.random()]);
}
function drizzle(t){
 timer=0;
 if(!wet||reduced.matches||document.hidden||!context)return;
 const dt=Math.min(64,t-last);
 if(dt>30){
  last=t;context.clearRect(0,0,rain.width,rain.height);
  context.strokeStyle='rgba(208,231,243,.27)';context.lineWidth=.81;context.beginPath();
  for(const a of streaks){
   const speed=a[2]*dt*.68;
   a[0]-=speed*.125;a[1]+=speed;
   if(a[1]>rain.height+30||a[0]<0){a[1]=-40*Math.random();a[0]=Math.random()*(rain.width+85)}
   context.moveTo(a[0],a[1]);context.lineTo(a[0]-a[2]*2.6,a[1]+a[2]*21);
  }context.stroke();
 }
 timer=requestAnimationFrame(drizzle);
}
function resumeRain(){if(!timer&&wet)timer=requestAnimationFrame(drizzle)}
new ResizeObserver(layoutRain).observe(bounds);
new IntersectionObserver(([entry])=>{wet=entry.isIntersecting;resumeRain()}).observe(bounds);
reduced.addEventListener('change',resumeRain);document.addEventListener('visibilitychange',resumeRain);
window.addEventListener('pagehide',()=>{movie.pause();listen.pause()});
