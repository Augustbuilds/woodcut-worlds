// ─────────────────────────────────────────────────────────────────────────────
//  The Lantern Turtle  ·  scenes/lantern-turtle.glsl
//  A stone turtle island carries a lighthouse across a still lake; its beam sweeps a stippled sky while a lone lantern canoe bobs among the reeds.
//  Technique: Contour carving — lines follow the shape's distance field · stipple sky · mirrored water
//  Inks: #f5deb0 #e8692b #942e12 #160e0a #fff2c7
//  SPDX-License-Identifier: MIT · © 2026 Innocrafted / Augustbuilds
//  Compiled after src/common.glsl — uses its toolkit and uniforms (R, t, T, O).
// ─────────────────────────────────────────────────────────────────────────────

const float H=-.10;
const vec3 PAPER=vec3(.96,.87,.69);
const vec3 OR=vec3(.91,.41,.17);
const vec3 DEEP=vec3(.58,.18,.07);
const vec3 INK=vec3(.085,.055,.04);
const vec3 GLOW=vec3(1.,.95,.78);
const vec2 SC=vec2(-.045,H);
const vec2 LAMP=vec2(-.045,.2085);
const vec2 M=vec2(.14,.35);

float turtle(vec2 p){
 vec2 q=p-SC;
 float edge=(fbm(q*14.)-.5)*.024+(fbm(q*42.+3.)-.5)*.007;
 float sh=sdE(q-vec2(0.,-.03),vec2(.20,.215))+edge;
 vec2 hp=p-vec2(.19,H+.032);
 float hd=sdE(hp,vec2(.047,.035))+(fbm(hp*30.)-.5)*.007;
 float nk=sdE(p-vec2(.15,H+.012),vec2(.06,.026));
 return smin(sh,smin(hd,nk,.025),.02);
}

void main(){
 vec2 fc=gl_FragCoord.xy;
 vec2 p=(fc-.5*R)/R.y;
 T=TAU*t/L;
 vec3 col;
 float flick=.85+.08*sin(T*7.)+.07*sin(T*11.+1.3);

 // ---- lighthouse beams (two, opposite, one turn per loop)
 float phi=T+.6;
 float bm=0.;
 for(int k=0;k<2;k++){
  float sg=k==0?1.:-1.;
  float cc=cos(phi)*sg;
  vec2 dir=normalize(vec2(cc,.035));
  vec2 v=p-LAMP;
  float al=dot(v,dir);
  float pe=abs(dot(v,vec2(-dir.y,dir.x)));
  float len=.08+.7*abs(cc);
  float m=smoothstep(al*.11+.004,al*.03,pe)*smoothstep(0.,.02,al)*smoothstep(len,len*.3,al);
  bm+=m*(.35+.65*abs(cc));
 }
 float flash=pow(max(sin(phi),0.),24.);

 // ---- sky: stipple on ink
 float sy=p.y-H;
 float ld=length(p-LAMP);
 float md=length(p-M);
 float b=.07+.6*exp(-sy*8.);
 b+=.30*exp(-md*10.);
 b+=(1.1*exp(-ld*28.)+flash*.8*exp(-ld*7.))*flick;
 b+=bm*.75;
 b=clamp(b,0.,1.);
 vec3 dc=mix(PAPER*.9,GLOW,clamp(exp(-ld*20.)+bm*.5,0.,1.));
 col=mix(INK,dc,stip(fc,b));

 // stars
 if(sy>.08){
  vec2 sp=p*38.;vec2 ci=floor(sp);float hs=h21(ci+.5);
  if(hs>.90){
   vec2 sc=ci+.5+(vec2(h21(ci+3.1),h21(ci+9.7))-.5)*.6;
   vec2 dd=sp-sc;float r=length(dd);
   float fq=floor(1.+h21(ci+5.)*3.);
   float tw=.5+.5*sin(T*fq+hs*40.);
   float sz=.09+.06*h21(ci+2.);
   float st=smoothstep(sz,sz*.4,r)*tw;
   if(hs>.985) st+=smoothstep(.03,0.,min(abs(dd.x),abs(dd.y)))*smoothstep(.5,0.,r)*tw;
   col=mix(col,GLOW,clamp(st,0.,1.)*smoothstep(.08,.16,sy));
  }
 }

 // moon (crescent, engraved)
 if(md<.052){
  float md2=length(p-M-vec2(-.02,.012));
  if(md2>.046){
   float c=.12+.35*(1.-smoothstep(.046,.06,md2));
   col=mix(mix(PAPER,GLOW,.4),INK,lines(p.y*260.+vn(p*80.)*.6,c));
  } else {
   col=mix(INK,DEEP*.7,lines(p.y*260.,.3));
  }
  if(md>.049) col=INK;
 }

 // distant hills
 float hill=H+.004+.035*max(fbm(vec2(p.x*7.+2.,.5))-.35,0.);
 if(p.y>H&&p.y<hill) col=mix(DEEP*.55,INK,lines(p.y*520.,.75));

 // ---- the turtle island
 float d=turtle(p);
 if(d<0.&&p.y>H){
  vec2 e=vec2(.002,0.);
  vec2 g=vec2(turtle(p+e.xy)-d,turtle(p+e.yx)-d)/e.x;
  float dep=clamp(-d/.09,0.,1.);
  vec3 n=normalize(vec3(g*(1.-dep)*1.4,.2+dep));
  float dif=clamp(dot(n,normalize(vec3(-.55,.6,.55))),0.,1.);
  float lampL=exp(-ld*7.)*flick;
  float sh=clamp(dif*.9+lampL*.55,0.,1.);
  vec2 q=p-SC-vec2(0.,-.03);
  float isShell=smoothstep(.13,.10,p.x);
  float pv=vor(q/(.25+dep)*vec2(9.,10.)+.3);
  float seam=(1.-smoothstep(.04,.11,pv))*isShell*smoothstep(0.,.15,dep);
  float ph=-d*210.+fbm(p*9.)*2.4;
  vec3 base=mix(DEEP,OR,smoothstep(.1,.8,sh));
  base=mix(base,mix(OR,GLOW,.5),lampL*lampL*.6);
  col=mix(base,INK,lines(ph,(1.-sh)*1.05+.05));
  col=mix(col,INK,seam);
  col=mix(col,INK,smoothstep(-.003,-.0005,d));
  vec2 ep=p-vec2(.212,H+.042);
  if(length(ep*vec2(1.,1.3))<.0065) col=INK;
  if(length(ep-vec2(-.0015,.0015))<.0016) col=GLOW;
 }
 if(abs(p.y-H)<.0012&&d<.002) col=INK;

 // ---- lighthouse
 float dx=p.x-LAMP.x;
 if(p.y>.06&&p.y<.19){
  float k=(p.y-.06)/.13;float hw=mix(.019,.0125,k);
  if(abs(dx)<hw){
   float u=dx/hw;
   float band=step(.5,fract(k*3.5+.1));
   vec3 base=mix(PAPER,OR,band);
   float sh=clamp(.5-u*.55+exp(-ld*12.)*.2,0.,1.);
   float ph=asin(clamp(u,-1.,1.))*4.;
   col=mix(base,INK,lines(ph+.5,(1.-sh)*.95));
   if(abs(u)>.85) col=INK;
   if(abs(dx+.001)<.0028&&abs(k-.62)<.05) col=GLOW*flick;
   if(abs(dx)<.004&&k<.1) col=INK;
  }
 }
 if(p.y>.19&&p.y<.197&&abs(dx)<.0175){col=INK;if(p.y>.1945)col=OR;}
 if(p.y>.197&&p.y<.220&&abs(dx)<.011){
  float u=dx/.011;col=GLOW*mix(.92,1.,flick);
  if(fract(u*1.5+.5)<.13||abs(u)>.86) col=INK;
 }
 if(p.y>.22&&p.y<.246){
  float k=(p.y-.22)/.026;float hw=.0145*(1.-k);
  if(abs(dx)<hw){
   float u=dx/max(hw,1e-4);
   col=mix(OR,INK,lines(u*2.5+.5,.25+.5*clamp(u,0.,1.)));
   if(abs(u)>.8||k<.12) col=INK;
  }
 }
 if(length(p-vec2(LAMP.x,.249))<.003) col=INK;

 // ---- canoe geometry (needed by water)
 vec2 CP=vec2(-.13,-.275+.0035*sin(T*2.));
 vec2 cp=rot(.035*sin(T*2.+1.))*(p-CP);
 vec2 LN=vec2(.03,.063);
 float lg=exp(-length(cp-LN)*38.)*flick;

 // ---- water
 if(p.y<H){
  float w=H-p.y;
  float rip=sin(p.x*80.+w*320.-T*3.)*.6+sin(p.x*33.-w*150.+T*2.)*.4;
  vec2 pr=vec2(p.x+rip*.0035*(1.+w*8.),H+w*1.08);
  float refT=smoothstep(.004,-.004,turtle(pr));
  float rdx=pr.x-LAMP.x;
  float towerR=step(abs(rdx),mix(.019,.0125,clamp((pr.y-.06)/.13,0.,1.)))*step(pr.y,.246)*step(.06,pr.y);
  refT=max(refT,towerR);
  float lr=exp(-pow(abs(p.x-LAMP.x-rip*.006)/.013,1.4))*exp(-pow((w-.33)/.11,2.))*flick;
  float mr=exp(-abs(p.x-M.x-rip*.009)/(.004+w*.05))*.55*exp(-w*1.8);
  float lanR=exp(-abs(p.x-(CP.x+.03)-rip*.006)/.005)*exp(-pow((p.y-(CP.y-.07))/.045,2.))*flick;
  float br=clamp(lr+mr+lanR+lg*1.3,0.,1.);
  vec3 base=mix(PAPER*.86,OR,refT*.9);
  base=mix(base,GLOW,clamp(lr*1.2+mr*.6+lanR+lg,0.,1.));
  float ph=-log(w+.0025)*24.+rip*.22;
  float c=mix(.66,.42,refT)-br*.5;
  c+=(vn(vec2(p.x*25.,floor(ph)*3.1))-.5)*.35;
  c+=smoothstep(.15,.45,w)*.08;
  if(abs(cp.x)<.07&&cp.y<0.&&cp.y>-.03) c+=.35*(1.-abs(cp.x)/.07);
  col=mix(base,INK,lines(ph,c));
 }

 // ---- canoe, figure, lantern
 float hx=.075;float ax=abs(cp.x)/hx;
 if(ax<1.){
  float top=.003+.012*pow(ax,3.);
  float bot=-.011*(1.-ax*ax)+.003*pow(ax,6.);
  if(cp.y<top&&cp.y>bot){col=INK;if(cp.y>top-.0016&&ax<.97)col=OR;}
 }
 float fig=smin(sdE(cp-vec2(-.012,.022),vec2(.0135,.021)),sdE(cp-vec2(-.009,.046),vec2(.0085,.0105)),.006);
 if(fig<0.){col=INK;if(fig>-.0016&&cp.x>-.006)col=OR;}
 if(sdSeg(cp,vec2(.002,.006),vec2(.034,.088))<.0011) col=INK;
 if(sdSeg(cp,vec2(.033,.086),vec2(.03,.071))<.0005) col=INK;
 vec2 lp=cp-LN;
 if(abs(lp.x)<.0045&&abs(lp.y)<.0065){col=GLOW;if(abs(lp.x)>.0032||abs(lp.y)>.0052||abs(lp.y)<.0006)col=INK;}

 // ---- foreground reeds
 for(int i=0;i<24;i++){
  float fi=float(i);
  float sd=i<12?-1.:1.;
  float r1=h11(fi+1.),r2=h11(fi+11.3),r3=h11(fi+23.7);
  float x0=sd<0.?mix(-.31,-.16,r1):mix(.13,.31,r1);
  float y0=-.53;
  float hg=mix(.18,.52,r2);
  float s=(p.y-y0)/hg;
  if(s<0.||s>1.25) continue;
  float lean=(r3-.5)*.12-sd*.035;
  float sw=(.009+.006*r3)*sin(T+fi*.83)*s*s;
  float cx=x0+lean*s*s+sw;
  if(s<1.){
   float wd=.0062*pow(1.-s,.55)+.0004;
   float u=(p.x-cx)/wd;
   if(abs(u)<1.){
    float sh=clamp(.55-u*.6,0.,1.);
    vec3 bc=mix(OR,DEEP,.45*r1);
    col=mix(bc,INK,lines(u*1.6+.5,(1.-sh)*.9));
    if(abs(u)>.8) col=INK;
   }
  } else if(r2>.4){
   vec2 pc=p-vec2(cx,y0+hg*1.12);
   float e=length(pc/vec2(.0075,.028));
   if(e<1.){
    col=mix(INK,OR,step(.45,vn(pc*vec2(900.,300.))));
    if(e>.85) col=INK;
   }
  }
 }

 O=vec4(finish(col,fc,p),1.);
}
