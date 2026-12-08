// ─────────────────────────────────────────────────────────────────────────────
//  Night Train  ·  scenes/night-train.glsl
//  A steam train with lit windows crosses a desert viaduct beneath an engraved ringed planet, smoke trailing, a shooting star overhead.
//  Technique: Rock-strata lines · ring engraving · parallax silhouettes
//  Inks: #fae8bd #faba45 #7345a8 #381c57 #120a1a
//  SPDX-License-Identifier: MIT · © 2026 Innocrafted / Augustbuilds
//  Compiled after src/common.glsl — uses its toolkit and uniforms (R, t, T, O).
// ─────────────────────────────────────────────────────────────────────────────

const vec3 PAPER=vec3(.98,.91,.74);
const vec3 GOLD=vec3(.98,.73,.27);
const vec3 VI=vec3(.45,.27,.66);
const vec3 PL=vec3(.22,.11,.34);
const vec3 INK=vec3(.07,.04,.10);
const vec2 P=vec2(.07,.21);
const float PR=.14;
float mesa(float x,float s,float base,float amp){return base+amp*smoothstep(.42,.58,fbm(vec2(x*s,s)))+.008*fbm(vec2(x*40.,s));}
float cactus(vec2 p){
 float cs=sdSeg(p,vec2(-.215,-.32),vec2(-.215,-.07))-.016;
 cs=min(cs,sdSeg(p,vec2(-.215,-.20),vec2(-.262,-.20))-.010);
 cs=min(cs,sdSeg(p,vec2(-.262,-.20),vec2(-.262,-.13))-.010);
 cs=min(cs,sdSeg(p,vec2(-.215,-.16),vec2(-.172,-.16))-.010);
 cs=min(cs,sdSeg(p,vec2(-.172,-.16),vec2(-.172,-.10))-.010);
 cs=min(cs,sdSeg(p,vec2(-.12,-.37),vec2(-.12,-.25))-.011);
 cs=min(cs,sdSeg(p,vec2(-.12,-.31),vec2(-.095,-.31))-.007);
 cs=min(cs,sdSeg(p,vec2(-.095,-.31),vec2(-.095,-.27))-.007);
 return cs;
}
void main(){
 vec2 fc=gl_FragCoord.xy;vec2 p=(fc-.5*R)/R.y;T=TAU*t/L;float tt=t/L;
 float pd=length(p-P);
 float b=.05+.35*exp(-max(pd-PR,0.)*10.)+.35*exp(-(p.y+.02)*6.);
 vec3 col=mix(INK,mix(VI,PAPER,.45),stip(fc,clamp(b,0.,1.)));
 // stars
 if(p.y>.05){
  vec2 sp=p*38.;vec2 ci=floor(sp);float hs=h21(ci+.5);
  if(hs>.88){
   vec2 sc=ci+.5+(vec2(h21(ci+3.1),h21(ci+9.7))-.5)*.6;vec2 dd=sp-sc;float r=length(dd);
   float tw=.5+.5*sin(T*floor(1.+h21(ci+5.)*3.)+hs*40.);float sz=.09+.06*h21(ci+2.);
   float st=smoothstep(sz,sz*.4,r)*tw;
   if(hs>.985)st+=smoothstep(.03,0.,min(abs(dd.x),abs(dd.y)))*smoothstep(.5,0.,r)*tw;
   col=mix(col,GOLD,clamp(st,0.,1.));
  }
 }
 // shooting star
 if(tt>.30&&tt<.38){float k=(tt-.30)/.08;vec2 h=vec2(-.22+.30*k,.46-.10*k);vec2 dir=normalize(vec2(.30,-.10));
  vec2 v=p-h;float al=dot(v,-dir);float pe=abs(dot(v,vec2(-dir.y,dir.x)));
  if(al>0.&&al<.09&&pe<.0012*(1.-al/.09)+.0003)col=mix(col,PAPER,(1.-al/.09)*sin(k*PI));}
 // ringed planet
 vec2 rq=rot(.32)*(p-P);
 float rr=length(vec2(rq.x,rq.y*3.4))/PR;
 bool ring=rr>1.3&&rr<2.05&&!(rr>1.66&&rr<1.71);
 vec3 rc=mix(mix(GOLD,PAPER,.3),INK,lines(rr*55.,.25+.25*smoothstep(1.3,2.05,rr)));
 if(ring&&rq.y>0.)col=mix(rc,INK,.35);
 if(pd<PR){
  vec2 q=(p-P)/PR;float z=sqrt(max(1.-dot(q,q),0.));
  float dif=clamp(dot(vec3(q,z),normalize(vec3(.55,.35,.6))),0.,1.);
  vec2 tq=rot(.32)*q;
  float ph=asin(clamp(tq.y,-1.,1.))*9.+.4*sin(tq.x*5.+tq.y*3.)+fbm(tq*4.)*.6;
  col=mix(mix(PL,mix(GOLD,PAPER,.25),smoothstep(.05,.9,dif)),INK,lines(ph,(1.-dif)*.95+.05));
  if(pd>PR*.97)col=INK;
 }
 if(ring&&rq.y<=0.)col=rc;
 // mesas
 float m1=mesa(p.x,3.,-.04,.09);
 if(p.y<m1)col=mix(mix(PL,VI,.55),INK,lines(p.y*330.+fbm(p*8.)*.8,.35));
 float m2=mesa(p.x+3.,5.,-.07,.07);
 if(p.y<m2)col=mix(mix(PL,VI,.25),INK,lines(p.y*300.+fbm(p*10.)*.8,.5));
 // train position
 float xh=mix(-.40,.86,tt);
 float tm=xh-.23;
 float yb=-.058;
 // canyon interior
 if(p.y<-.06)col=mix(PL*.8,INK,lines(p.y*260.+fbm(p*6.)*1.5,.55+.25*smoothstep(-.06,-.35,p.y)));
 // river
 float rv=-.41+.006*sin(p.x*25.);
 if(p.y<rv){float w=rv-p.y;float rip=sin(p.x*90.+w*200.-T*3.);
  col=mix(mix(VI,GOLD,.6*exp(-abs(p.x-P.x)*8.)),INK,lines(-log(w+.002)*16.+rip*.2,.55));}
 // canyon walls
 float gl=-.055+.004*fbm(vec2(p.x*30.,4.));
 float wl=-.185-.025*fbm(vec2(p.y*9.,1.)),wr=.185+.025*fbm(vec2(p.y*9.,8.));
 if((p.x<wl||p.x>wr)&&p.y<gl){
  float sh=p.x<0.?.7:.4;
  col=mix(mix(PL,VI,sh),INK,lines(p.y*280.+fbm(p*vec2(4.,9.))*2.,(1.-sh)*.9));
  float e=p.x<0.?wl-p.x:p.x-wr;if(e<.002||gl-p.y<.002)col=INK;
 }
 // viaduct
 if(abs(p.x)<.205&&p.y<yb&&p.y>-.43){
  float u=fract((p.x+.19)/.076)-.5;float bay=floor((p.x+.19)/.076);
  bool open=abs(u)<.37&&p.y<-.112+.032*sqrt(max(0.,1.-(u/.37)*(u/.37)))&&bay>=0.&&bay<5.;
  if(!open){
   float lit=exp(-abs(p.x-tm)/.12)*exp(-(yb-p.y)*10.);
   vec3 base=mix(mix(PL,VI,.65),GOLD,lit*.75);
   float course=floor(p.y*140.);
   float ink=max(lines(p.y*140.,.14),lines(p.x*70.+mod(course,2.)*.5,.12));
   col=mix(base,INK,ink*.85);
   if(p.y>-.075)col=mix(mix(VI,PAPER,.25+lit*.4),INK,lines(p.y*600.,.3));
  }
 }
 // headlight beam
 vec2 hv=p-vec2(xh,yb+.02);
 if(hv.x>0.){float m=smoothstep(hv.x*.30+.004,hv.x*.05,abs(hv.y-hv.x*.04))*exp(-hv.x*5.);col=mix(col,GOLD,stip(fc,m*.9));}
 // smoke
 vec2 ch=vec2(xh-.0155,yb+.04);
 for(int i=0;i<10;i++){
  float fi=float(i);float age=(fi+fract(t*3.))/10.;
  vec2 c=ch+vec2(-age*.30,age*.10+.01*sin(age*9.+fi));
  float rad=.008+age*.045;
  float m=length(p-c)/rad+(fbm((p-c)*40.+fi*7.)-.5)*.7;
  if(m<1.)col=mix(col,mix(PAPER,VI,.3),stip(fc,(1.-age)*.85*smoothstep(1.,.6,m)));
 }
 // train
 float r=xh-p.x;float ry=p.y-yb;
 if(r>0.&&r<.46&&ry>0.&&ry<.05){
  if(r<.075){
   bool boiler=r>.004&&r<.055&&ry>.010&&ry<.026;
   bool cab=r>.050&&r<.075&&ry>.008&&ry<.036;
   bool chim=r>.012&&r<.019&&ry>.024&&ry<.038;
   bool bse=ry>.006&&ry<.012;
   bool catcher=r<.008&&ry<.010&&ry<(.008-r)*1.2+.002;
   if(boiler||cab||chim||bse||catcher){
    col=INK;
    if(boiler)col=mix(INK,VI*.9,lines(r*300.,.5)*.6);
    if(cab&&ry>.018&&ry<.030&&r>.056&&r<.070)col=GOLD;
    if(abs(ry-.026)<.0012&&(boiler||chim))col=GOLD*.9;
   }
   if(length(vec2(r-.004,ry-.02))<.004)col=PAPER;
   for(int w=0;w<3;w++){vec2 wv=vec2(r-(.018+float(w)*.016),ry-.008);float wl2=length(wv);
    if(wl2<.0075){col=INK;float a=atan(wv.y,wv.x)-xh/.0075;if(abs(wl2-.006)<.0009||(abs(sin(a*3.))<.18&&wl2<.006))col=VI;}}
  } else {
   float rc2=r-.078;float ci=floor(rc2/.076);float cu=rc2-ci*.076;
   if(ci<5.){
    if(cu>0.&&cu<.071&&ry>.006&&ry<.034){
     col=INK;
     float wi=floor((cu-.006)/.0118);float wu=fract((cu-.006)/.0118);
     if(cu>.006&&cu<.065&&wu<.62&&ry>.017&&ry<.028){
      col=GOLD*(.85+.15*h21(vec2(ci,wi)));
      if(h21(vec2(ci,wi+3.))>.55&&length(vec2(wu-.31,(ry-.019)*9.))<.17)col=INK;
     }
     if(ry>.032)col=mix(VI,PAPER,.3);
    }
    if(cu>.071&&ry>.010&&ry<.013)col=INK;
    for(int w=0;w<2;w++){vec2 wv=vec2(cu-(.012+float(w)*.047),ry-.005);float wl2=length(wv);
     if(wl2<.0055){col=INK;if(abs(wl2-.0045)<.0008)col=VI;}}
   }
  }
 }
 // foreground ledge + cacti
 float lg=-.30-.16*smoothstep(-.28,.02,p.x)+.02*fbm(vec2(p.x*12.,9.));
 if(p.y<lg){col=mix(PL*.7,INK,lines((lg-p.y)*220.+fbm(p*10.)*2.,.72));if(lg-p.y<.002)col=INK;}
 float cs=cactus(p);
 if(cs<0.){col=mix(PL*.9,INK,lines(p.x*300.,.6));if(cs>-.0025&&cactus(p+vec2(.004,0.))>0.)col=VI;}
 O=vec4(finish(col,fc,p),1.);
}
