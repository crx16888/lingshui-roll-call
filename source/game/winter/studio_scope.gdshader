shader_type spatial;
render_mode unshaded;
uniform int style=0;
uniform float phase=0.;
uniform float power=1.;
void fragment(){
    vec2 p=vec2(UV.x,1.-UV.y);
    float t=TIME+phase;
    vec2 cell=vec2(36.,18.);
    vec2 grid=fract(cell*p);
    vec2 tile=floor(cell*p);
    float trace=smoothstep(.74,.91,max(grid.x,grid.y));
    vec3 blue=vec3(.011,.026,.034);
    vec3 color=blue;
    if(style==0){
        // LED peak-hold meters. Irregular but coherent across bands.
        float u=tile.x/cell.x;
        float gain=.37+.071*sin(t*2.1+u*21.)+.122*sin(t*3.73+u*12.)+.076*cos(t*6.8+u*88.);
        gain*=.72+sin(u*4.)*.37;
        gain+=.15*pow(abs(sin(t*5.4+u*18.)),8.);
        float y=tile.y/cell.y;
        float led=1.-step(gain,y);
        float peak=step(abs(y-gain-.066),.024);
        vec3 c=mix(vec3(.047,.93,.566),vec3(1.,.52,.053),step(.447,y));
        c=mix(c,vec3(1.,.044,.013),step(.724,y));
        color+=c*(.072+led*.81+peak*.69)*(1.-trace);
    }else if(style==1){
        vec2 screen=abs(fract(p*vec2(21.,8.))-.5);
        color+=vec3(.0,.038,.05)*step(.482,max(screen.x,screen.y));
        for(int j=0;j<2;j++){
            float k=float(j);
            float u=p.x+t*.123+k*.137;
            float a=.082+.044*sin(42.*u)+.041*sin(19.*u+2.*k);
            float wave=a*(sin(286.*u)+cos(137.*u)+.53*sin(711.*u))*.46;
            float v=p.y-.274-k*.448;
            float dist=abs(v-wave);
            vec3 c=k==0.?vec3(.079,.693,.613):vec3(1.,.38,.076);
            color+=c*(.12*step(abs(v),a)+.85*exp(-130.*dist));
        }
        color+=vec3(.47,.8,.71)*step(abs(p.x-.764),.0025);
    }else{
        // Rotating aluminium tape reels.
        vec2 d=(p-.5)*2.;
        float l=length(d);
        if(l>1.) discard;
        float a=atan(d.y,d.x)+t*.86+phase;
        vec3 c=vec3(.316,.282,.218);
        c*=.83+.22*cos(2.*a-t*1.72)+.085*sin(l*96.);
        if(l>.93||l<.21) c*=.44;
        if(l>.96&&l<.99)c=vec3(.81,.714,.57);
        if(l>.287&&l<.844&&cos(a*3.)>.068)c=vec3(.035,.017,.013)+.004*sin(l*138.);
        if(l<.103)c=vec3(.88,.61,.29);
        color=c;
    }
    color*=.985-.056*cos(p.y*473.);
    ALBEDO=mix(blue,color,power);
}
