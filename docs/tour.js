'use strict';
const tour=(()=>{
 const byID=id=>document.getElementById(id),pad=(n,l=2)=>String(n).padStart(l,'0');
 function el(tag,t=''){const node=document.createElement(tag);node.textContent=t;return node}
 const sceneData=[{"label":"令希图书馆","period":"晴日","type":"校园漫游","tilt":9,"note":"「末班车」从这里出发。通往彩虹桥的路是六段引导路线中的第一段。","src":"media/views/lingxi.webp"},{"label":"彩虹桥","period":"晚霞","type":"地标漫游","tilt":6,"note":"第二章的守台地点。转向桥两侧看河岸，回到桥面可见红色拱架与吊杆。","src":"media/views/bridge.webp"},{"label":"凌水湖","period":"晚霞","type":"校园漫游","tilt":-6,"note":"沿湖的红色步道连着「末班车」的第三段。黑天鹅和野鸭来自校园原模型，在游戏里会游动。","src":"media/views/lake.webp"},{"label":"银杏路","period":"晚霞","type":"校园漫游","tilt":0,"note":"第三章的街道。近景树木按原模型的位置重新搭建，路面加了落叶，风声会影响追兵的听觉。","src":"media/views/ginkgo.webp"},{"label":"主楼广场","period":"雨夜","type":"地标漫游","tilt":9,"note":"第一章从这里开始。雨水映着主楼的灯，倒下的伞和广播设备是这一夜留下的线索。","src":"media/views/plaza.webp"},{"label":"伯川图书馆","period":"夜间","type":"地标漫游","tilt":6,"note":"沿水池两侧绕行，走上台阶，从正门就能进入伯川图书馆中庭。","src":"media/views/pool.webp"},{"label":"中心体育场","period":"月夜","type":"地标漫游","tilt":3,"note":"剧情终章与计时挑战共用这片场地。夜场打开照明，换为白天可以看清看台和顶棚。","src":"media/views/stadium.webp"},{"label":"伯川中庭","period":"夜间","type":"地标漫游","tilt":8,"note":"本版可以步行进入的室内区域。地面倒影随镜头变化，上层回廊保留外观。","src":"media/views/books.webp"},{"label":"校史馆","period":"晚霞","type":"校园漫游","tilt":9,"note":"校史馆是九处校园漫游落点之一。落地后可以从当前位置切换到全域生存。","src":"media/views/museum.webp"},{"label":"研究生教育大楼","period":"晴日","type":"校园漫游","tilt":10,"note":"换到校园漫游的第八处落点，可以从台阶前沿街走，也可以升空看周围的楼群。","src":"media/views/graduate.webp"},{"label":"凌水湖上空","period":"月夜","type":"校园漫游","tilt":-11,"note":"从空中看校园路网和夜间灯光。游戏里用 Tab 在空中与地面间切换，T 切换时段。","src":"media/views/sky.webp"}];

 let canvas=byID('window'),stage=byID('stage'),number=-1,img=null,ready=false,yaw=0,pitch=0,zoom=1,ar=1,vf=1;
 let painter=null,drag=null,token=0,frame=0,used=false,limited=false;
 const PI=Math.PI,D=Math.PI/180,clamp=(v,a,b)=>Math.min(b,Math.max(a,v));
 const resized = (image,limit)=>{
   if(image.width<=limit)return image;
   let small=el("canvas");small.width=limit;small.height=Math.floor(limit*image.height/image.width);
   small.getContext('2d').drawImage(image,0,0,small.width,small.height);return small;
 };
 function project(node){
   const gl=node.getContext("webgl",{alpha:false,antialias:false,depth:false,preserveDrawingBuffer:true,powerPreference:'low-power'});
   if(!gl)throw Error('WebGL disabled');
   const prog=gl.createProgram();
   function compile(type,src){
    let sh=gl.createShader(type);gl.shaderSource(sh,src);gl.compileShader(sh);
    if(!gl.getShaderParameter(sh,gl.COMPILE_STATUS))throw Error(gl.getShaderInfoLog(sh));
    gl.attachShader(prog,sh)
   }
   compile(gl.VERTEX_SHADER,'attribute vec2 corner;varying vec2 pixel;void main(){pixel=vec2(corner.x,-corner.y);gl_Position=vec4(corner,0.,1.);}');
   compile(gl.FRAGMENT_SHADER,'precision highp float;varying vec2 pixel;uniform sampler2D pano;uniform vec4 view;void main(){vec2 xy=pixel*vec2(view.z,1.)*view.w;float c=cos(view.y),s=sin(view.y);vec3 ray=normalize(vec3(xy.x,s-xy.y*c,c+xy.y*s));vec2 uv=vec2(fract(.5+(atan(ray.x,ray.z)+view.x)/6.28318530718),.5-asin(clamp(ray.y,-1.,1.))/1.57079632679);gl_FragColor=vec4(texture2D(pano,uv).rgb,1.);}');
   gl.linkProgram(prog);
   if(!gl.getProgramParameter(prog,gl.LINK_STATUS))throw Error(gl.getProgramInfoLog(prog));
   gl.useProgram(prog);
   const buf=gl.createBuffer(),index=gl.getAttribLocation(prog,'corner'),view=gl.getUniformLocation(prog,'view');
   gl.bindBuffer(gl.ARRAY_BUFFER,buf);
   gl.bufferData(gl.ARRAY_BUFFER,new Float32Array([-1,-1,3,-1,-1,3]),gl.STATIC_DRAW);
   gl.enableVertexAttribArray(index);gl.vertexAttribPointer(index,2,gl.FLOAT,false,0,0);
   const texture=gl.createTexture();gl.bindTexture(gl.TEXTURE_2D,texture);
   gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR);
   gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MAG_FILTER,gl.LINEAR);
   gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_S,gl.CLAMP_TO_EDGE);
   gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE);
   gl.uniform1i(gl.getUniformLocation(prog,"pano"),0);
   return {
     load(i){const tex=resized(i,gl.getParameter(gl.MAX_TEXTURE_SIZE));
       gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,gl.RGBA,gl.UNSIGNED_BYTE,tex);
       if(gl.getError()!==gl.NO_ERROR)throw Error('texture upload failed')},
     draw(){gl.viewport(0,0,node.width,node.height);gl.uniform4f(view,yaw,pitch,ar,Math.tan(vf/2));gl.drawArrays(gl.TRIANGLES,0,3)}
   }
 }
 function flat(){
   let replacement=canvas.cloneNode();canvas.replaceWith(replacement);canvas=replacement;
   let ctx=canvas.getContext('2d');limited=true;
   return {load(){},draw(){
    const h=canvas.height*(PI*.5/vf),w=h*4,x=(canvas.width-w)/2-yaw/(PI*2)*w,y=(canvas.height-h)/2+pitch*h/(PI*.5);
    for(let n=-1;n<=1;n++)ctx.drawImage(img,x+w*n,y,w+.7,h)
   }}
 }
 function redraw(){
   frame=0;if(!ready)return;
   let ratio=Math.min(2,devicePixelRatio||1,3584/stage.clientWidth,2144/stage.clientHeight);
   let w=Math.max(1,Math.round(stage.clientWidth*ratio)), h=Math.max(1,Math.round(stage.clientHeight*ratio));
   if(canvas.width!==w)canvas.width=w;if(canvas.height!==h)canvas.height=h;
   ar=w/h;vf=Math.min(67*D,2*Math.atan(1.18/ar))/zoom;
   let vMax=PI/4-vf/2-.008;pitch=clamp(pitch,-vMax,vMax);
   yaw=Math.atan2(Math.sin(yaw),Math.cos(yaw));
   painter.draw();
   byID('angle').textContent=pad((Math.round(yaw/D)+360)%360,3)+'°';
   byID('needle').style.transform='rotate('+(yaw/D)+'deg)';
   byID('less').disabled=zoom<=1.001;byID('more').disabled=zoom>=2.49;
 }
 function draw(){if(!frame)frame=requestAnimationFrame(redraw)}
 function dismiss(){used=true;byID('gesture').classList.add('hide')}
 function home(){yaw=0;pitch=sceneData[number].tilt*D;zoom=1;draw()}
 function scale(d){dismiss();zoom=clamp(zoom*d,1,2.5);draw()}
 function choose(i){
   if(number===i&&ready){home();return}
   number=(i+sceneData.length)%sceneData.length;
   const scene=sceneData[number],ticket=++token;
   ready=false;drag=null;
   select(many('#route button,#stops button'),number);
   byID('number').textContent=pad(number+1);
   byID('place').replaceChildren(document.createTextNode(scene.label),el('span',scene.period+'　 / 　'+scene.type));
   byID('panonote').replaceChildren(el('b',scene.label+'　'),document.createTextNode(scene.note));
   byID('gesture').hidden=true;byID('wait').hidden=false;byID('wait').textContent='正在加载环视画面';
   const next=new Image();
   next.onload=()=>{
     if(ticket!==token)return;
     img=next;
     try{if(!painter)painter=project(canvas);painter.load(img)}catch(err){painter=flat()}
     ready=true;home();byID('wait').hidden=true;
     if(!used){byID('gesture').hidden=false;setTimeout(dismiss,3700)}
   };
   next.onerror=()=>{if(ticket===token)byID('wait').textContent='图像未能载入，点击地点重试'};
   next.src=scene.src;
 }
 function expanded(){return Boolean(document.fullscreenElement||stage.classList.contains('full'))}
 function icon(){
   const yes=expanded();document.body.classList.toggle('expanded',yes);
   byID('expandIcon').setAttribute('href',yes?'#contract':'#expand');
   byID('fullscreen').title=yes?'收起画面':'放大画面';byID('fullscreen').setAttribute('aria-label',byID('fullscreen').title);
   draw()
 }
 async function enlarge(){
   dismiss();
   if(document.fullscreenElement){await document.exitFullscreen();icon();return}
   if(stage.classList.contains('full')){stage.classList.remove('full');icon();return}
   try{if(!stage.requestFullscreen)throw Error();await stage.requestFullscreen()}catch(e){stage.classList.add('full')}
   icon()
 }
 function keys(e){
   if(e.target!==canvas)return;
   if(e.key==='ArrowLeft')yaw-=(e.shiftKey?24:8)*D/zoom;
   else if(e.key==='ArrowRight')yaw+=(e.shiftKey?24:8)*D/zoom;
   else if(e.key==='ArrowUp')pitch+=4*D/zoom;
   else if(e.key==='ArrowDown')pitch-=4*D/zoom;
   else if(e.key===' '||e.key==='Home')home();
   else if(e.key==='+'||e.key==='=')scale(1.22);
   else if(e.key==='-')scale(1/1.22);
   else if(e.key==='Enter')enlarge();
   else return;
   e.preventDefault();dismiss();draw()
 }
 stage.addEventListener('pointerdown',e=>{
   if(e.target!==canvas||!ready||!e.isPrimary||e.button!==0)return;
   drag={x:e.clientX,y:e.clientY,yaw,pitch,id:e.pointerId};
   canvas.focus({preventScroll:true});canvas.setPointerCapture(e.pointerId);dismiss()
 });
 stage.addEventListener('pointermove',e=>{
   if(!drag||drag.id!==e.pointerId||!ready)return;
   yaw=drag.yaw-(e.clientX-drag.x)*vf/stage.clientHeight;
   pitch=drag.pitch+(e.clientY-drag.y)*vf/stage.clientHeight;
   draw()
 });
 for(let event of ['pointerup','pointercancel','lostpointercapture'])stage.addEventListener(event,e=>{if(drag?.id===e.pointerId)drag=null});
 stage.addEventListener('dblclick',e=>{if(e.target===canvas)enlarge()});
 stage.addEventListener('keydown',keys);
 stage.addEventListener('wheel',e=>{if(expanded()&&e.target===canvas){e.preventDefault();scale(Math.exp(-e.deltaY*.002))}},{passive:false});
 document.addEventListener('keydown',e=>{if(e.key==='Escape'&&stage.classList.contains('full'))enlarge()});
 document.addEventListener('fullscreenchange',icon);
 canvas.addEventListener('webglcontextlost',e=>{e.preventDefault();painter=flat();draw()});
 byID('prev').onclick=()=>{dismiss();choose(number-1)};
 byID('next').onclick=()=>{dismiss();choose(number+1)};
 byID('less').onclick=()=>scale(1/1.25);byID('more').onclick=()=>scale(1.25);
 byID('reset').onclick=()=>{dismiss();home()};
 byID('fullscreen').onclick=enlarge;
 sceneData.forEach((s,i)=>{
   const button=el('button');
   button.append(el('span',i===0?'起点':i<7?'第 '+pad(i)+' 站':pad(i-6)),document.createTextNode(s.label));
   button.onclick=()=>{dismiss();choose(i)};
   byID(i<7?'route':'stops').append(button)
 });
 new ResizeObserver(draw).observe(stage);
 if('IntersectionObserver' in window){const o=new IntersectionObserver(([entry])=>{if(entry.isIntersecting){if(number<0)choose(0);o.disconnect()}},{rootMargin:'550px'});o.observe(stage)}else choose(0);
 return {choose,get software(){return limited}}
})();
