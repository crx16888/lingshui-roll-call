/* One origin, no analytics or remote saves. Each browser keeps its own progress. */
'use strict';
const $ = selector => document.querySelector(selector);
const canvas = $('#canvas'), gate = $('#front'), lang = $('#lang'), launch = $('#launch');
const delay = ms => new Promise(resolve => setTimeout(resolve,ms));
const locales = {zh:'普通话',db:'东北话',sc:'四川话',yue:'粤语'};
const winter = new URL(location.href).searchParams.get('winter');
const winterOn = /^[1-8]$/.test(winter || '');
const voice = new URL(location.href).searchParams.get('voice');
if(Object.hasOwn(locales, voice)) lang.value=voice;
function voiceTitle(){
  if(winterOn){
    document.documentElement.classList.add('snow');
    $('#station').hidden=true;
    const place=['第一教学馆','中心食堂','伯川 101','凌水西门','凌水广播站','星海湾','灯塔摄影展','潮声入眸'][Number(winter)-1];
    $('.signal').innerHTML='<i></i> '+place+' <b>/</b> 考完见';
    $('#launch span').textContent=winter==='8'?'看沈弦':winter==='7'?'去摄影展':winter==='6'?'去星海湾':'进入冬季篇';
    if(winter==='7'||winter==='8')document.documentElement.classList.add('beacon');
    if(winter==='6')document.documentElement.classList.add('shore');
    document.title='凌水 · 晚点名 | '+(winter==='8'?'潮声入眸':winter==='7'?'风从海上来':winter==='6'?'考完去看海':'考完见');
    $('#desc').textContent=(winter==='8'?'自由镜头  /  ':winter==='7'?'摄影番外  /  ':winter==='6'?'海边番外  /  ':'考完见  /  ')+['再背一遍','趁热吃','靠窗的座位','西门见','十秒以后','考完去看海','风从海上来','人物近景'][Number(winter)-1]+(winter==='8'?'　·　Q / E 环绕，空格看步态':winter==='7'?'　·　中文字幕':'　·　普通话配音，中文字幕');
    return;
  }
  document.title = '凌水 · 晚点名  |  '+(locales[lang.value] || '在线游玩');
  $('#desc').textContent=lang.value ? locales[lang.value]+'频道。点到名字的同学，请回答。':'带上耳机。听到自己的名字，记得答到。';
}
voiceTitle();lang.addEventListener('change',voiceTitle);
let manifest=null,engine=null,sessionStarted=false,wasm=null,game=null,mode='',locked=false,lockTimer=0;
async function fetchBytes(url, signal, progress, expected=0){
  const inner=new AbortController();
  const end=()=>inner.abort();
  if(signal.aborted) throw new Error('cancelled');
  signal.addEventListener('abort',end,{once:true});
  let watchdog=setTimeout(end,25000);
  try{
    const res=await fetch(url,{signal:inner.signal,cache:expected?'default':'no-cache',credentials:'omit'});
    if(!res.ok)throw new Error('HTTP '+res.status);
    if(!expected || !res.body)return new Uint8Array(await res.arrayBuffer());
    const reader=res.body.getReader(), buffer=new Uint8Array(expected);
    let offset=0;
    for(;;){
      const {value,done}=await reader.read();
      if(done)break;
      clearTimeout(watchdog);watchdog=setTimeout(end,25000);
      buffer.set(value,offset);offset+=value.length;progress(offset);
    }
    if(offset!==expected)throw new Error('length mismatch');
    return buffer;
  }finally{
    clearTimeout(watchdog);signal.removeEventListener('abort',end);
  }
}
async function checked(part,signal,progress) {
  const [hex,size]=part;
  const path='data/'+hex.slice(0,32)+'.bin';
  for(let n=0;n<5;n++) {
    if(signal.aborted)throw new Error('cancelled');
    try {
      const data=await fetchBytes(path+(n?'?retry='+n:''),signal,progress,size);
      const hash=new Uint8Array(await crypto.subtle.digest('SHA-256',data));
      if(data.length!==size || hash.some((v,i)=>v!==parseInt(hex.slice(i*2,i*2+2),16)))throw new Error('checksum');
      progress(size);
      return data;
    }catch(error){
      if(n===4||signal.aborted)throw error;
      progress(0);await delay(450*2**n);
    }
  }
}
async function getFiles(group,signal,onRatio,store){
  const list=manifest[group],queue=[];
  const sizes=list.map(f=>f.parts.reduce((n,x)=>n+x[1],0)),total=sizes.reduce((a,b)=>a+b,0);
  let transferred=0,index=0;
  const buffers=list.map(()=>null),pending=list.map(f=>f.parts.length);
  list.forEach((f,i)=>{
    let offset=0;
    f.parts.forEach(part=>{queue.push({i,part,offset});offset+=part[1]});
  });
  async function worker(){
    while(index<queue.length){
      if(signal.aborted)throw new Error('cancelled');
      const {i,part,offset}=queue[index++];
      let previous=0;
      const bytes=await checked(part,signal,received=>{
        transferred+=received-previous;previous=received;
        onRatio(transferred/total,transferred,total);
      });
      if(signal.aborted)throw new Error('cancelled');
      if(!buffers[i])buffers[i]=new Uint8Array(sizes[i]);
      buffers[i].set(bytes,offset);
      if(--pending[i]===0){
        const f=list[i];
        let result=buffers[i].buffer;
        buffers[i]=null;
        if(f.gzip){
          const stream=new Blob([result]).stream().pipeThrough(new DecompressionStream('gzip'));
          result=await new Response(stream).arrayBuffer();
        }
        if(signal.aborted)throw new Error('cancelled');
        if(f.size!==result.byteLength)throw new Error('incomplete map');
        await store(f.name,result);
      }
    }
  }
  await Promise.all([worker(),worker(),worker(),worker()]);
}
const maps=new Set();
let current=null;
window.LingshuiMaps={
  progress:0,status:0,
  hasMap(group){return maps.has(group)},
  stop(){
    if(current)current.abort();
    current=null;
  },
  requestMap(group){
    this.stop();
    this.progress=0;this.status=0;
    const task=current=new AbortController();
    getFiles(group,task.signal,progress=>{this.progress=progress},(name,bytes)=>{
      engine.copyToFS('/tmp/ls_'+name.replaceAll('/','_'),bytes);
    }).then(()=>{
      if(current!==task)return;
      maps.add(group);this.progress=1;this.status=1;current=null;
    }).catch(error=>{
      if(current!==task)return;
      task.abort();current=null;this.status=-1;
      console.warn('Map download',group,error.message);
    });
  },
  wasmResponse(){
    const result=new Response(wasm,{headers:{'content-type':'application/wasm'}});
    wasm=null;
    return Promise.resolve(result);
  },
  started(selected){
    this.channel=selected;sessionStarted=true;
    document.title='凌水 · 晚点名  |  '+(winterOn?(winter==='8'?'潮声入眸':winter==='7'?'风从海上来':winter==='6'?'考完去看海':'考完见'):locales[selected]);
    requestAnimationFrame(()=>requestAnimationFrame(()=>{gate.hidden=true;canvas.focus();refreshControls()}));
  },
  setState(state,playmode){
    game=state;mode=playmode;
    this.state=game;this.mode=mode;
    refreshControls();
  }
};
function refreshControls(){
  clearTimeout(lockTimer);
  const active=sessionStarted && game==='play';
  if(!active||document.pointerLockElement)$('#lock').hidden=true;
  if(active&&!document.pointerLockElement&&!matchMedia('(pointer:coarse)').matches){
    lockTimer=setTimeout(()=>{
      if(game==='play'&&!document.pointerLockElement&&gate.hidden)$('#lock').hidden=false;
    },370);
  }
  $('#turn').hidden=!(sessionStarted&&matchMedia('(pointer:coarse) and (orientation: portrait)').matches);
}
function pauseGame(){
  canvas.focus();
  for(const type of ['keydown','keyup'])canvas.dispatchEvent(new KeyboardEvent(type,{code:'Escape',key:'Escape',keyCode:27,which:27,bubbles:true,cancelable:true}));
}
document.addEventListener('pointerlockchange',()=>{
  const wasLocked=locked;
  locked=Boolean(document.pointerLockElement);
  if(!locked && wasLocked && game==='play')setTimeout(()=>{if(game==='play'&&!document.pointerLockElement)pauseGame()},85);
  refreshControls();
});
window.addEventListener('resize',refreshControls);
// Godot pauses on canvas blur. Keep focus on the game while the user clicks
// either overlay control, including after a download outlasts user activation.
$('#lock').addEventListener('mousedown', e=>e.preventDefault());
const rawLock=canvas.requestPointerLock?.bind(canvas);
if(rawLock){
  // The engine also requests capture after timers and scene changes. Defer
  // those requests to a real click when the browser requires a fresh gesture.
  canvas.requestPointerLock=(...args)=>{
    if(document.pointerLockElement===canvas)return;
    if(navigator.userActivation && !navigator.userActivation.isActive){
      refreshControls();return;
    }
    try{
      return Promise.resolve(rawLock(...args)).catch(()=>refreshControls());
    }catch{refreshControls()}
  };
}
$('#pause').onclick=pauseGame;
$('#resume').onclick=()=>{
  canvas.focus();
  try{
    Promise.resolve(rawLock()).catch(()=>{if(game==='play')pauseGame()});
  }catch{pauseGame()}
};
canvas.addEventListener('contextmenu', e=>e.preventDefault());
function message(title,caption,again='重新连接'){
  gate.hidden=false;sessionStarted=false;
  $('#desc').textContent=title;$('#info').textContent=caption;
  $('.loader').hidden=true;$('.buttons').hidden=false;$('#station').hidden=true;
  launch.querySelector('span').textContent=again;launch.disabled=false;launch.onclick=()=>location.reload();launch.focus();
  refreshControls();
}
function ratio(n,transferred,total){
  const pc=Math.min(98,Math.floor(98*n));
  $('progress').value=pc;$('#percent').textContent=pc+'%';
  $('#status').textContent=pc===98?'准备进入校园…':'接收信号　'+(transferred/1e6).toFixed(1)+' / '+(total/1e6).toFixed(1)+' MB';
}
launch.onclick=async()=>{
  if(launch.disabled)return;
  launch.disabled=true;
  const request=new AbortController();
  try{
    if(!window.Engine||!window.DecompressionStream||!window.crypto?.subtle||!document.createElement('canvas').getContext('webgl2')){
      message('当前浏览器无法运行游戏。','请换用开启硬件加速的现代浏览器，或返回主页下载桌面版。','重新检测');return;
    }
    $('.buttons').hidden=true;$('.loader').hidden=false;
    $('#info').textContent=winter==='8'?'R 回眸微笑，G 沈弦换装，Q / E 环绕，F 切焦距，Y 表情，V 台词，空格走动，Tab 换人，Esc 返回。':winterOn?'WASD 移动，E 互动，X 自动引路。按 Esc 暂停。':'按 K 进入冬季篇，按 L 切换广播，按 Esc 暂停。';
    for(let attempt=0;attempt<4;attempt++){
      try{
        const res=await fetchBytes('maps.json?v=__MANIFEST__',request.signal);
        manifest=JSON.parse(new TextDecoder().decode(res));
        break;
      }catch(e){
        if(attempt===3||request.signal.aborted)throw e;
        await delay(500*2**attempt);
      }
    }
    const args=['--main-pack','Lingshui.pck'];
    if(winterOn||Object.hasOwn(locales,lang.value))args.push('--');
    if(Object.hasOwn(locales,lang.value))args.push('--voice='+lang.value);
    if(winterOn)args.push('--winter='+winter);
    engine=new Engine({canvas,executable:'Lingshui',args,canvasResizePolicy:2,focusCanvas:true,unloadAfterInit:true,
      onExit:code=>message(code?'游戏已中断':'收到，晚安。',code?'请检查图形加速或下载桌面版。':'下次使用同一浏览器，可从存档点继续。','再玩一次'),
      onPrintError:line=>console.error(line)
    });
    let pck;
    await getFiles('core',request.signal,ratio,async(name,data)=>{
      if(name==='wasm')wasm=data;else pck=data;
    });
    $('#percent').textContent='99%';$('progress').value=99;
    await Promise.all([engine.init('Lingshui'),engine.preloadFile(pck,'Lingshui.pck')]);
    pck=null;
    $('#status').textContent='打开广播站…';
    await engine.start();
    setTimeout(()=>{if(!sessionStarted&&gate.hidden===false&&$('.buttons').hidden)message('启动时间过长。','请检查浏览器硬件加速，或返回主页下载桌面版。')},60000);
  }catch(error){
    request.abort();
    console.warn('Startup:',error.message);
    message('暂时没能接通广播。','请重试，或返回主页下载桌面版。已缓存的地图可以继续使用。');
  }
};
