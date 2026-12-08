// ─────────────────────────────────────────────────────────────────────────────
//  Dawn Balloons  ·  scenes/dawn-balloons.glsl
//  Hot air balloons rise over terraced hills at sunrise; birds cross in a V, clouds drift and blossom petals fall from a branch.
//  Technique: Linocut terraces — lines follow each ridge · radiating sun · striped gores
//  Inks: #fcf2de #f27061 #fcc499 #178085 #083d47 #121a1f
//  SPDX-License-Identifier: MIT · © 2026 Innocrafted / Augustbuilds
//  Compiled after src/common.glsl — uses its toolkit and uniforms (R, t, T, O).
// ─────────────────────────────────────────────────────────────────────────────

const vec3 PAPER=vec3(.99,.95,.87);
const vec3 CO=vec3(.95,.44,.38);
const vec3 PE=vec3(.99,.77,.60);
const vec3 TE=vec3(.09,.50,.52);
const vec3 DT=vec3(.03,.24,.28);
const vec3 INK=vec3(.07,.10,.12);
const vec2 S=vec2(-.03,-.05);
const float BX[6]=float[6](-.18,.17,-.05,.20,-.16,.03);
const float BS[6]=float[6](.42,.55,.70,.90,1.25,.48);
const int BLY[6]=int[6](0,0,1,2,3,0);
const vec2 FL[10]=vec2[10](vec2(.27,.355),vec2(.235,.322),vec2(.19,.375),vec2(.176,.405),vec2(.15,.352),vec2(.115,.31),vec2(.10,.348),vec2(.07,.33),vec2(.035,.318),vec2(.02,.338));
float hill(float x,int k){float fk=float(k);
 return -.03-fk*.095+.12*(fbm(vec2(x*(2.5+fk),fk*3.))-.5)+.02*sin(x*(6.+fk*2.)+fk);}
void balloon(vec2 p,vec2 pos,float sc,float var,float fi,inout vec3 col){
 vec2 bp=(p-pos)/sc;
 if(abs(bp.x)>.07||bp.y>.07||bp.y<-.11)return;
 vec3 o=col;bool hit=false;
 if(sdSeg(bp,vec2(-.011,-.075),vec2(-.007,-.092))<.0009||sdSeg(bp,vec2(.011,-.075),vec2(.007,-.092))<.0009){o=INK;hit=true;}
 if(abs(bp.x)<.009&&bp.y<-.091&&bp.y>-.104){o=mix(CO*.6,INK,lines(bp.y*900.,.4));hit=true;}
 if(sin(T*7.+fi*2.)>0.&&bp.y<-.074&&bp.y>-.086&&abs(bp.x)<.004*(bp.y+.086)/.012){o=PE;hit=true;}
 float env=smin(length(bp)-.05,sdE(bp-vec2(0.,-.045),vec2(.021,.034)),.02);
 if(env<0.){
  hit=true;
  float a=atan(bp.x,bp.y+.085);float g=a*9.;float gi=floor(g+.5);
  vec3 c1=var<.33?CO:(var<.66?TE:PE);
  vec3 c2=var<.66?PAPER:CO;
  vec3 base=mod(gi,2.)==0.?c1:c2;
  float sh=clamp(.6-bp.x/.05*.5+bp.y*2.,0.,1.);
  o=mix(base,DT,max(lines(g+.5,.14),lines(g*4.,(1.-sh)*.7)*.85));
  if(abs(bp.y+.012)<.004)o=mix(DT,CO,.3);
  if(env>-.0022)o=INK;
 }
 if(hit)col=mix(o,PE,(1.-clamp(sc,0.,1.))*.5);
}
void main(){
 vec2 fc=gl_FragCoord.xy;vec2 p=(fc-.5*R)/R.y;T=TAU*t/L;float tt=t/L;
 float sd=length(p-S);
 vec3 col=mix(PAPER,PE,smoothstep(.06,.3,p.y-S.y+.05));
 col=mix(col,CO,smoothstep(.25,.6,p.y));
 col=mix(col,mix(CO,DT,.35),lines(p.y*170.,smoothstep(.1,.55,p.y)*.55));
 float ang=atan(p.y-S.y,p.x-S.x);
 col=mix(col,CO,lines(ang*28./TAU+tt,.18)*smoothstep(.10,.16,sd)*smoothstep(.55,.2,sd)*.75);
 if(sd<.085){col=mix(PAPER,PE,lines(sd*320.,.15+.35*smoothstep(0.,.085,sd)));if(sd>.081)col=CO;}
 // drifting clouds
 for(int k=0;k<3;k++){
  float fk=float(k);float y0=.16+fk*.11;float per=.56;
  float cx=fract((p.x+tt*per*(k==1?-1.:1.)+fk*.21)/per);
  float e=sin(PI*clamp((cx-.05)/.7,0.,1.));
  float top=y0-.004+e*(.012+.014*abs(sin(cx*TAU*3.)));
  float bot=y0-.006;
  if(e>.05&&p.y<top&&p.y>bot){
   col=mix(PAPER,CO,lines(p.y*500.,.15+.55*(1.-(p.y-bot)/max(top-bot,.001))));
   if(top-p.y<.0016||p.y-bot<.0016)col=DT;
  }
 }
 // birds
 for(int i=0;i<7;i++){
  float fi=float(i);
  vec2 bc=vec2(.45-1.0*tt,.30+.02*sin(T))+vec2(abs(fi-3.)*.022,abs(fi-3.)*.012);
  vec2 bq=p-bc;float fl=sin(T*12.+fi);
  if(abs(bq.x)<.011&&abs(bq.y-abs(bq.x)*(.15+.6*fl)+.0)<.0012)col=INK;
 }
 // hills (back to front) with balloons in between
 for(int k=0;k<4;k++){
  float fk=float(k);
  float hy=hill(p.x,k);
  if(p.y<hy){
   float dh=(hill(p.x+.003,k)-hy)/.003;
   float sh=clamp(.55-dh*.9,0.,1.);
   vec3 tint=mix(mix(PE,TE,.35),DT,fk/3.);
   vec3 lit=mix(tint,PAPER,.35*(1.-fk/3.));
   float ph=(hy-p.y)*(180.+fk*60.)+fbm(p*vec2(5.,9.)+fk)*1.3;
   col=mix(mix(tint,lit,sh),mix(DT,INK,fk/3.),lines(ph,.3+.5*(1.-sh)));
   if(hy-p.y<.0018)col=mix(DT,INK,fk/3.);
  }
  if(k==1){
   vec2 tq=p-vec2(.15,hill(.15,1)-.004);
   for(int j=0;j<3;j++){float fj=float(j);float y0=fj*.021;
    if(abs(tq.x)<.011-fj*.002&&tq.y>y0&&tq.y<y0+.013){col=DT;if(abs(tq.x)<.003&&tq.y<y0+.009&&tq.y>y0+.002)col=PE;}
    float ry=tq.y-(y0+.012);float rw=.024-fj*.004;
    if(ry>0.&&ry<.008&&abs(tq.x)<rw-ry*1.6)col=DT;}
   if(abs(tq.x)<.0012&&tq.y>.06&&tq.y<.08)col=DT;
  }
  for(int i=0;i<6;i++){
   if(BLY[i]!=k)continue;
   float fi=float(i);
   vec2 pos=vec2(BX[i]+.012*sin(T+fi),-.70+1.45*fract(tt+h11(fi+50.)));
   balloon(p,pos,BS[i],h11(fi+60.),fi,col);
  }
 }
 // blossom branch
 vec2 bq=rot(.02*sin(T))*(p-vec2(.30,.37))+vec2(.30,.37);
 float br=sdSeg(bq,vec2(.31,.36),vec2(.21,.335))-.0065;
 br=min(br,sdSeg(bq,vec2(.21,.335),vec2(.13,.345))-.005);
 br=min(br,sdSeg(bq,vec2(.13,.345),vec2(.05,.32))-.0035);
 br=min(br,sdSeg(bq,vec2(.21,.335),vec2(.18,.41))-.003);
 br=min(br,sdSeg(bq,vec2(.13,.345),vec2(.105,.295))-.0028);
 br=min(br,sdSeg(bq,vec2(.05,.32),vec2(.02,.335))-.002);
 if(br<0.)col=mix(DT,INK,lines(bq.x*400.,.5)*.5+.5);
 for(int i=0;i<10;i++){
  float fi=float(i);vec2 fq=bq-FL[i];float sz=.012+.004*h11(fi+70.);
  float a=atan(fq.y,fq.x)+fi;float r=length(fq);
  float pet=sz*(.55+.45*abs(cos(2.5*a)));
  if(r<pet){col=mix(PAPER,CO,lines(r/sz*4.,.18));if(r>pet-.0015)col=DT;if(r<sz*.22)col=CO;}
 }
 for(int i=0;i<12;i++){
  float fi=float(i);float f=fract(tt+h11(fi+40.));
  vec2 pp=FL[i%10]+vec2(-.30*f+.02*sin(f*18.+fi),-1.05*f);
  vec2 lq=rot(f*12.+fi)*(p-pp);
  if(length(lq/vec2(.0055,.0032))<1.)col=mix(PAPER,CO,.35);
 }
 O=vec4(finish(col,fc,p),1.);
}
