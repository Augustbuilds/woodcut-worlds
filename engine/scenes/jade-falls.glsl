// ─────────────────────────────────────────────────────────────────────────────
//  Jade Falls  ·  scenes/jade-falls.glsl
//  A waterfall pours between cross-hatched cliffs under a full moon; a deer watches from a boulder while fireflies blink above the pool.
//  Technique: Cross-hatching · falling sine streaks · stipple mist
//  Inks: #e6f2cc #5cb270 #174a2e #09120d #dbfa94
//  SPDX-License-Identifier: MIT · © 2026 Innocrafted / Augustbuilds
//  Compiled after src/common.glsl — uses its toolkit and uniforms (R, t, T, O).
// ─────────────────────────────────────────────────────────────────────────────

const vec3 PAPER=vec3(.90,.95,.80);
const vec3 JD=vec3(.36,.70,.44);
const vec3 DG=vec3(.09,.29,.18);
const vec3 INK=vec3(.035,.07,.05);
const vec3 LIME=vec3(.86,.98,.58);
float eL(float y){return -.072-.045*fbm(vec2(y*6.,1.3));}
float eR(float y){return .072+.045*fbm(vec2(y*6.,7.1));}
float leaf(vec2 p,vec2 B,float a,float Lg,float W,float bend,out float v,out float u){
 vec2 lp=rot(a)*(p-B);u=lp.y/Lg;v=lp.x-bend*u*u*Lg;
 float hw=W*pow(max(sin(PI*clamp(u,0.,1.)),0.),.7)*(1.-.35*u);
 return (u>0.&&u<1.)?abs(v)-hw:1.;
}
float rock(vec2 p){
 float a=sdE(p-vec2(-.24,-.19),vec2(.10,.06));
 float b=sdE(p-vec2(.25,-.18),vec2(.08,.05));
 return min(a,b)+(fbm(p*20.)-.5)*.015;
}
void main(){
 vec2 fc=gl_FragCoord.xy;vec2 p=(fc-.5*R)/R.y;T=TAU*t/L;
 vec3 col;
 vec2 MO=vec2(0.,.435);float md=length(p-MO);
 col=mix(INK,LIME*.85,stip(fc,clamp(.10+.5*exp(-md*9.),0.,1.)));
 if(md<.04){col=mix(PAPER,DG,lines(p.y*300.,.12+.45*smoothstep(.0,.04,length(p-MO-vec2(-.012,.01)))));if(md>.037)col=INK;}
 // back cliff / cave
 float bt=.33+.03*fbm(vec2(p.x*10.,5.));
 if(p.y<bt){float c=.6+.3*fbm(p*vec2(8.,4.));
  col=mix(DG*.8,INK,max(lines(dot(p,vec2(.8,.6))*170.,c),lines(dot(p,vec2(-.8,.6))*170.,c-.3)));}
 // waterfall
 float fw=.05*(1.+(.27-p.y)*.55);
 if(p.y<.272&&p.y>-.17&&abs(p.x)<fw){
  float u=p.x/fw;float id=floor(p.x*170.);
  float a1=h21(vec2(id,1.))*TAU,a2=h21(vec2(id,2.))*TAU;
  float st=.5+.3*sin(p.y*55.+T*16.+a1)+.2*sin(p.y*130.+T*31.+a2);
  float c=.85-st*.85+smoothstep(.7,1.,abs(u))*.5;
  col=mix(mix(JD,PAPER,.55),INK,lines(p.x*170.,c));
  if(p.y>.258)col=mix(PAPER,DG,lines(p.y*700.,.35));
 }
 // side cliffs, cross-hatched
 float top=.40+.05*fbm(vec2(p.x*9.,2.))-.03*step(0.,p.x);
 bool inL=p.x<eL(p.y),inR=p.x>eR(p.y);
 if((inL||inR)&&p.y>-.18&&p.y<top){
  vec2 s=p*vec2(7.,3.5);
  float h0=fbm(s),hx=fbm(s+vec2(.03,0.)),hy=fbm(s+vec2(0.,.03));
  float sh=clamp(.5+((hx-h0)*-.7+(hy-h0)*.6)*9.+(inL?.08:-.06),0.,1.);
  float c=1.-sh;
  float ink=max(lines(dot(p,vec2(.8,.6))*150.,c*1.05),lines(dot(p,vec2(-.8,.6))*150.,(c-.5)*1.7));
  col=mix(mix(DG,JD,sh),INK,ink);
  float vx=abs(fract(p.x*18.+.25*sin(p.y*25.+p.x*9.))-.5);
  float vlen=fbm(vec2(floor(p.x*18.),3.));
  if(vx<.035&&p.y>top-.08-vlen*.25)col=mix(DG,INK,.5);
  float ed=inL?eL(p.y)-p.x:p.x-eR(p.y);
  if(ed<.002)col=INK;
 }
 // canopy
 float ct=top+.03*pow(abs(sin(p.x*24.+1.)),.6)+.012*fbm(vec2(p.x*30.,1.));
 if(abs(p.x)>.1&&p.y>=top-.002&&p.y<ct){col=mix(DG*.7,JD,stip(fc,.3+.35*fbm(p*40.)));if(ct-p.y<.002)col=INK;}
 // pool
 float WL=-.16;
 if(p.y<WL){
  float w=WL-p.y;
  float rip=sin(p.x*70.+w*300.-T*3.)*.6+sin(p.x*29.-w*140.+T*2.)*.4;
  float refl=smoothstep(.075,.045,abs(p.x+rip*.004))*exp(-w*3.5);
  float rl=length((p-vec2(0.,WL))*vec2(1.,3.2));
  float rings=max(sin(rl*130.-T*10.),0.)*exp(-rl*7.);
  float ph=-log(w+.002)*22.+rip*.25;
  float c=.6-refl*.45-rings*.4+(vn(vec2(p.x*25.,floor(ph)*3.1))-.5)*.3;
  vec3 base=mix(mix(DG,JD,.35+refl*.4),PAPER,refl*.6);
  col=mix(base,INK,lines(ph,c));
 }
 // boulders, contour-carved
 float rk=rock(p);
 if(rk<0.){
  float sh=clamp(.35+.5*smoothstep(-.03,.05,p.y+.17),0.,1.);
  col=mix(mix(DG,JD,sh),INK,lines(-rk*260.+fbm(p*9.)*2.,(1.-sh)*.9+.1));
  if(rk>-.0025)col=INK;
 }
 // deer
 float hb=.004*sin(T*2.);
 vec2 dq=p-vec2(-.215,-.128);
 float deer=sdE(dq-vec2(0.,.026),vec2(.032,.014));
 deer=smin(deer,sdSeg(dq,vec2(.022,.032),vec2(.036,.058+hb))-.0065,.006);
 deer=smin(deer,sdE(dq-vec2(.045,.064+hb),vec2(.012,.0065)),.004);
 deer=min(deer,sdSeg(dq,vec2(-.022,.02),vec2(-.025,0.))-.0028);
 deer=min(deer,sdSeg(dq,vec2(-.014,.02),vec2(-.012,0.))-.0028);
 deer=min(deer,sdSeg(dq,vec2(.016,.02),vec2(.019,0.))-.0028);
 deer=min(deer,sdSeg(dq,vec2(.024,.02),vec2(.027,0.))-.0028);
 vec2 ah=vec2(.04,.068+hb);
 float ant=min(min(sdSeg(dq,ah,ah+vec2(-.012,.028)),sdSeg(dq,ah+vec2(-.006,.014),ah+vec2(-.018,.020))),min(sdSeg(dq,ah+vec2(-.010,.022),ah+vec2(-.003,.034)),sdSeg(dq,ah+vec2(.004,0.),ah+vec2(.010,.024))));
 deer=min(deer,ant-.0012);
 deer=min(deer,sdSeg(dq,ah+vec2(-.002,0.),ah+vec2(-.012,.004))-.002);
 deer=min(deer,sdSeg(dq,vec2(-.032,.03),vec2(-.038,.036))-.002);
 if(deer<0.){col=INK;if(deer>-.0018&&dq.x>-.005)col=LIME;}
 // mist
 float mz=fbm(p*vec2(8.,13.)+vec2(cos(T),sin(T))*.5)*smoothstep(.12,0.,abs(p.y-WL-.01))*smoothstep(.2,.03,abs(p.x));
 col=mix(col,PAPER,stip(fc,clamp((mz-.2)*2.5,0.,.9)));
 // foreground leaves
 for(int i=0;i<7;i++){
  float fi=float(i);float sd=i<4?-1.:1.;
  float r1=h11(fi+3.),r2=h11(fi+9.),r3=h11(fi+17.);
  vec2 B=vec2(sd*(.20+.10*r1),-.53+.04*r2);
  float a=sd*(.15+.75*r3)+.05*sin(T+fi*1.3);
  float Lg=.17+.13*r2,W=.028+.016*r1;
  float v,u;
  float ld=leaf(p,B,a,Lg,W,sd*.35,v,u);
  if(ld<0.){
   float sh=v*sd>0.?.25:.8;
   col=mix(mix(DG,JD,sh),INK,lines(u*15.-abs(v)/W*3.2,.2+.55*(1.-sh)));
   if(abs(v)<.0018||ld>-.0022)col=INK;
  }
 }
 // fireflies
 for(int i=0;i<16;i++){
  float fi=float(i);
  vec2 bp=vec2((h11(fi+.5)-.5)*.5,-.30+h11(fi+4.4)*.5);
  vec2 fp=bp+vec2(.03*sin(T*floor(1.+h11(fi+2.)*2.)+fi),.025*sin(T*floor(1.+h11(fi+6.)*3.)+fi*2.));
  float bl=pow(.5+.5*sin(T*floor(2.+h11(fi+8.)*3.)+fi*3.),3.);
  float d=length(p-fp);
  col=mix(col,LIME,clamp(smoothstep(.0035,.001,d)*bl+exp(-d*140.)*bl*.35,0.,1.));
 }
 O=vec4(finish(col,fc,p),1.);
}
