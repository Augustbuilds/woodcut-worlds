// ─────────────────────────────────────────────────────────────────────────────
//  The Deep Bell  ·  scenes/deep-bell.glsl
//  A giant jellyfish pulses through halftone water; a diver's headlamp finds it while bubbles rise and a fish school crosses overhead.
//  Technique: Halftone dot screen · god rays · pulsing SDF bell
//  Inks: #e0f2fc #75ccf2 #2154a8 #050d24
//  SPDX-License-Identifier: MIT · © 2026 Innocrafted / Augustbuilds
//  Compiled after src/common.glsl — uses its toolkit and uniforms (R, t, T, O).
// ─────────────────────────────────────────────────────────────────────────────

const vec3 PAPER=vec3(.88,.95,.99);
const vec3 CY=vec3(.46,.80,.95);
const vec3 BL=vec3(.13,.33,.66);
const vec3 NV=vec3(.02,.05,.14);
void main(){
 vec2 fc=gl_FragCoord.xy;vec2 p=(fc-.5*R)/R.y;T=TAU*t/L;float tt=t/L;
 float pulse=sin(T*3.);
 vec2 J=vec2(.03,.12+.015*sin(T*3.-1.2));
 vec2 bs=vec2(.165*(1.+.07*pulse),.13*(1.-.08*pulse));
 vec2 q=p-J;
 vec2 D=vec2(-.16,-.27+.008*sin(T*2.));
 vec2 hd=D+vec2(.062,.04);
 vec2 bd=normalize(J-hd);
 vec2 bv=p-hd;float al=dot(bv,bd);float pe=abs(dot(bv,vec2(-bd.y,bd.x)));
 float beam=smoothstep(al*.28+.004,al*.10,pe)*smoothstep(0.,.02,al)*exp(-al*2.2);
 float depth=smoothstep(.5,-.5,p.y);
 float sx=p.x+p.y*.35;
 float ray=pow(.5+.5*sin(sx*38.+sin(T)*.8),6.)*.55+pow(.5+.5*sin(sx*17.-T+1.),8.)*.45;
 ray*=smoothstep(-.4,.45,p.y);
 float glowJ=exp(-length(q/bs)*1.6)*.5*(1.+.25*pulse);
 float c=mix(.12,.95,depth)-ray*.45-glowJ-beam*.6;
 vec3 col=mix(mix(CY,PAPER,.35+beam*.4),NV,halft(p,95.,c));
 // surface
 float sl=.44+.008*sin(p.x*30.+T*2.)+.004*sin(p.x*71.-T*3.);
 if(p.y>sl)col=mix(PAPER,BL,lines(p.y*260.+.3*sin(p.x*40.+T),.3));
 if(abs(p.y-sl)<.0015)col=NV;
 // fish school
 for(int i=0;i<14;i++){
  float fi=float(i);
  vec2 off=vec2(h11(fi+1.)*.16,(h11(fi+5.)-.5)*.07);
  vec2 fp=vec2(.45-.95*tt,.31+.015*sin(T*2.+fi))+off;
  vec2 fq=(p-fp)*vec2(-1.,1.);
  fq.y-=.0015*sin(fq.x*300.+T*20.);
  float body=sdE(fq,vec2(.011,.0045));
  vec2 tq=fq-vec2(-.011,0.);
  bool tail=tq.x<0.&&tq.x>-.007&&abs(tq.y)<-tq.x*.8;
  if(body<0.||tail)col=mix(NV,BL,.25);
 }
 // kelp + seafloor
 float fl=-.40+.05*fbm(vec2(p.x*6.,2.))+.03*smoothstep(.05,.28,p.x);
 for(int i=0;i<6;i++){
  float fi=float(i);
  float x0=mix(-.27,.27,h11(fi+21.));if(abs(x0+.16)<.06)x0+=.13;
  float hgt=.25+.25*h11(fi+31.);
  float s=(p.y+.45)/hgt;
  if(s>0.&&s<1.){
   float cx=x0+.035*s*sin(s*5.-T+fi)+.01*sin(s*13.-T*2.+fi);
   float wd=(.005+.0035*abs(sin(s*38.+fi)))*(1.-s*.5);
   float u=(p.x-cx)/wd;
   if(abs(u)<1.){col=mix(BL,NV,lines(u*1.5+s*8.,.3+.4*max(u,0.)));if(abs(u)>.82)col=NV;}
  }
 }
 if(p.y<fl){col=mix(BL*.6,NV,lines((fl-p.y)*300.+fbm(p*12.)*2.,.65));if(fl-p.y<.002)col=NV;}
 // tentacles
 for(int i=0;i<14;i++){
  float fi=float(i);float xr=(fi/13.-.5)*1.8;
  float x0=J.x+xr*bs.x*.95;
  float s=J.y-.015-p.y;
  if(s>0.&&s<.6){
   float cx=x0+xr*s*.06+.03*s*sin(s*12.-T*3.+fi*1.7)+.008*sin(s*29.-T*6.+fi);
   float wd=max(.0018*(1.-s*1.2)+.0006,.0005);
   float dd=abs(p.x-cx);float fade=smoothstep(.6,.3,s);
   if(dd<wd)col=mix(col,PAPER,.9*fade);else if(dd<wd+.0011)col=mix(col,NV,.7*fade);
  }
 }
 // oral arms
 for(int i=0;i<4;i++){
  float fi=float(i);float x0=J.x+(fi/3.-.5)*.06;
  float s=J.y-.01-p.y;
  if(s>0.&&s<.36){
   float cx=x0+.03*s*sin(s*9.-T*3.+fi*2.)+(fi/3.-.5)*s*.18;
   float wd=(.014*(1.-s/.4)+.002)*(1.+.35*sin(s*80.+fi*3.-T*3.));
   float u=abs(p.x-cx)/wd;
   if(u<1.){col=mix(mix(PAPER,CY,.45),BL,lines(s*150.+u*2.,.25+u*.45));if(u>.8)col=NV;}
  }
 }
 // bell
 float k=length(q/bs);
 float rimY=-bs.y*.18+.006*abs(sin(q.x/bs.x*16.));
 if(k<1.&&q.y>rimY){
  float ang=atan(q.x/bs.x,q.y/bs.y+.35);
  vec3 base=mix(PAPER,CY,smoothstep(.2,1.,k));
  col=mix(base,BL,max(lines(ang*7.,.12+.25*k),lines(k*10.,.08+.2*k)));
  float a2=atan(q.y/bs.y-.25,q.x/bs.x);
  float rg=length(vec2(q.x/bs.x,q.y/bs.y-.25));
  float lobe=.38*(.55+.45*abs(cos(2.*a2)));
  if(rg<lobe)col=mix(vec3(1.),mix(PAPER,CY,.3),lines(rg*40.,.25));
  if(abs(rg-lobe)<.012)col=BL;
  if(k>.86&&k<.95)col=mix(col,vec3(1.),pow(max(sin(atan(q.x,q.y)*18.-T*4.),0.),8.));
  if(k>.95||q.y<rimY+.004)col=NV;
 }
 // diver
 vec2 dq=p-D;float kick=.006*sin(T*6.);
 float dv=sdSeg(dq,vec2(0.),vec2(.05,.03))-.011;
 dv=min(dv,length(dq-vec2(.062,.04))-.009);
 dv=min(dv,sdSeg(dq,vec2(.004,.014),vec2(.042,.036))-.0075);
 dv=min(dv,sdSeg(dq,vec2(0.),vec2(-.045,-.022+kick))-.005);
 dv=min(dv,sdSeg(dq,vec2(0.,-.004),vec2(-.045,-.032-kick))-.005);
 dv=min(dv,sdSeg(dq,vec2(-.045,-.022+kick),vec2(-.065,-.02+kick*1.6))-.0035);
 dv=min(dv,sdSeg(dq,vec2(-.045,-.032-kick),vec2(-.065,-.036-kick*1.6))-.0035);
 dv=min(dv,sdSeg(dq,vec2(.045,.022),vec2(.074,.028))-.004);
 if(dv<0.){col=NV;if(dv>-.0016&&dq.y-dq.x*.6>0.)col=CY;}
 if(length(p-hd-bd*.007)<.003)col=vec3(1.);
 // bubbles
 for(int i=0;i<10;i++){
  float fi=float(i);float f=fract(tt*2.+fi*.1);
  vec2 bp=hd+vec2(.01+.015*sin(f*18.+fi*2.)+f*.03,f*.85);
  float r=.0025+.004*h11(fi)*(.4+f);
  float d=length(p-bp);
  if(abs(d-r)<.0008)col=PAPER;
  if(length(p-bp-vec2(-.3,.3)*r)<r*.25)col=vec3(1.);
 }
 O=vec4(finish(col,fc,p),1.);
}
