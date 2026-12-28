/* مجسّم ثلاثي الأبعاد يُرسم مباشرة على بطاقة الرسوم، بدون مكتبات أو صور */
const Fig=(()=>{
const st={h:[99,33],s:[103,63],p:[105,112],l:[[102,147],[104,182],[90,185]],a:[[101,89],[95,113]]};
const P={
squat:[{...st,a:[[92,86],[72,80]]},{h:[84,66],s:[94,95],p:[123,141],l:[[86,146],[104,182],[90,185]],a:[[72,101],[48,97]]}],
push:[{h:[34,104],s:[62,116],p:[118,138],l:[[147,152],[175,168],[172,183]],a:[[62,150],[60,183]]},{h:[31,137],s:[60,148],p:[118,157],l:[[147,164],[175,170],[172,183]],a:[[87,160],[60,183]]}],
plank:[{h:[31,129],s:[60,139],p:[117,150],l:[[147,160],[175,170],[172,183]],a:[[62,180],[35,184]]},{h:[31,127],s:[60,137],p:[117,147],l:[[147,158],[175,170],[172,183]],a:[[62,180],[35,184]]}],
toe:[{...st},{h:[60,148],s:[75,126],p:[114,108],l:[[109,146],[104,182],[90,185]],a:[[72,151],[78,177]]}],
sit:[{h:[124,96],s:[131,126],p:[139,175],l:[[101,176],[62,181],[57,166]],a:[[110,142],[90,158]]},{h:[80,124],s:[103,141],p:[139,175],l:[[101,176],[62,181],[57,166]],a:[[82,154],[60,162]]}],
lean:[{...st},{h:[56,60],s:[73,83],p:[110,113],l:[[107,148],[104,182],[90,185]],a:[[49,88],[24,86]],l2:[[143,108],[177,104],[186,115]],a2:[[49,88],[24,86]]}],
rope:[{f:1,h:[100,33],s:[100,63],p:[100,112],l:[[94,146],[93,181],0],a:[[73,82],[57,101]],l2:[[106,146],[107,181],0],a2:[[127,82],[143,101]]}],
tree:[{f:1,h:[100,33],s:[100,63],p:[100,112],l:[[95,147],[94,182],0],a:[[72,42],[95,10]],l2:[[133,130],[103,146],1],a2:[[128,42],[105,10]]},{f:1,h:[102,33],s:[101,63],p:[100,112],l:[[95,147],[94,182],0],a:[[74,41],[98,10]],l2:[[134,129],[103,145],1],a2:[[130,43],[108,10]]}]};
P.rope[1]=P.rope[0];P.stand=[{f:1,h:[100,33],s:[100,63],p:[100,112],l:[[93,146],[91,181],0],a:[[78,87],[69,110]],l2:[[107,146],[109,181],0],a2:[[122,87],[131,110]]}];P.stand[1]=P.stand[0];
const cyc=(w,ph)=>{const o={s:[0,0]},leg=q=>{const S=Math.sin(q),C=Math.cos(q),a=w?.42*S:.55+.62*S,f=w?.12+.75*Math.max(0,C)*(1-Math.abs(S)*.4):.35+1.05*Math.max(0,S+.25),k=[-Math.sin(a)*35,Math.cos(a)*35],b=a-f,n=[k[0]-Math.sin(b)*36,k[1]+Math.cos(b)*36],t=b*.8+1.45;return[k,n,[n[0]-Math.sin(t)*14,n[1]+Math.cos(t)*14+2]]},
 arm=q=>{const a=(w?.45:.75)*Math.sin(q)-.1,b=a+(w?.45:1.5),e=[-Math.sin(a)*26,Math.cos(a)*26];return[e,[e[0]-Math.sin(b)*25,e[1]+Math.cos(b)*25]]};
 const l=leg(ph),l2=leg(ph+Math.PI),a=arm(ph+Math.PI),a2=arm(ph),lean=w?2:6,hop=w?0:5*Math.abs(Math.cos(ph)),p=[103,183-Math.max(l[1][1],l2[1][1])-hop],s=[p[0]-lean,p[1]-49],m=(b,v)=>v.map(q=>[b[0]+q[0],b[1]+q[1]]);
 return{p,s,h:[s[0]-3-lean*.3,s[1]-30],l:m(p,l),l2:m(p,l2),a:m(s,a),a2:m(s,a2)}};
const add=(a,b)=>[a[0]+b[0],a[1]+b[1]],sub=(a,b)=>[a[0]-b[0],a[1]-b[1]],mix=(a,b,t)=>[a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t];
function bone(a0,a1,b0,b1,t){const u=sub(a1,a0),v=sub(b1,b0),A=Math.atan2(u[1],u[0]);let d=Math.atan2(v[1],v[0])-A;if(d>Math.PI)d-=2*Math.PI;if(d<-Math.PI)d+=2*Math.PI;const L=Math.hypot(...u)*(1-t)+Math.hypot(...v)*t;return[L*Math.cos(A+d*t),L*Math.sin(A+d*t)]}
function pose2(k,t){const[A,B]=P[k],o={f:A.f,p:[0,0]},ch=(r,x,y)=>{let R=r;return x.slice(1).map((q,i)=>typeof q=='number'?q:(R=add(R,bone(x[i],q,y[i],y[i+1],t))))};
 const v=(z,n)=>z[n]||z[n[0]];o.s=ch(o.p,[A.p,A.s],[B.p,B.s])[0];o.h=ch(o.s,[A.s,A.h],[B.s,B.h])[0];
 for(const n of['l','l2'])o[n]=ch(o.p,[A.p,...v(A,n)],[B.p,...v(B,n)]);for(const n of['a','a2'])o[n]=ch(o.s,[A.s,...v(A,n)],[B.s,...v(B,n)]);
 const m=sub(mix(A.l[1],B.l[1],t),o.l[1]);for(const n in o)if(n!='f')o[n]=typeof o[n][0]=='number'?add(o[n],m):o[n].map(q=>typeof q=='number'?q:add(q,m));return o}
/* من وضعية مسطحة إلى مفاصل في الفراغ */
function solid(k,ph,sex){const w=k=='walk'||k=='run',o=w?cyc(k=='walk',ph):pose2(k,(1-Math.cos(ph))/2),F=sex=='f',sh=F?13:17,hp=F?5.9:5.7,wide={squat:15,push:6,plank:6,sit:7,toe:7}[k]||8;let hop=0;
 if(k=='rope')hop=8*Math.pow(Math.max(0,-Math.cos(ph)),.7);
 const V=(q,z)=>o.f?[0,190-q[1]+hop,q[0]-100]:[100-q[0],190-q[1],z],J={};
 J.h=V(o.h,0);J.s=V(o.s,0);J.p=V(o.p,0);
 const leg=(a,sg)=>{const H=o.f?[0,J.p[1],sg*hp]:V(o.p,sg*hp),K=V(a[0],sg*wide*(k=='squat'?1.25:1)),A=V(a[1],sg*wide);if(o.f)K[0]+=a[2]?6:3;const T=o.f?(a[2]?[A[0]+4,A[1]-13,A[2]]:[A[0]+14,A[1]-3-hop*.5,A[2]+sg*2]):V(a[2],sg*(wide+2));if(o.f&&a[2])A[0]+=2;return[H,K,A,T]};
 const wa=k=='toe'||k=='sit'?.7:1,arm=(a,sg)=>{const S=o.f?[0,J.s[1]-1,J.s[2]+sg*sh]:V([o.s[0],o.s[1]],sg*sh),off=o.f?sg*(sh-6):0,E=V(a[0],sg*(sh+(k=='push'?9:3))*wa),W=V(a[1],sg*(sh+(k=='push'?3:1))*wa);if(o.f&&k=='rope'){E[2]+=sg*3;W[2]+=sg*3;W[0]+=5}return[S,E,W]};
 J.l=[leg(o.l,o.f?-1:1),leg(o.l2,o.f?1:-1)];J.a=[arm(o.a,o.f?-1:1),arm(o.a2,o.f?1:-1)];
 const u=[J.h[0]-J.s[0],J.h[1]-J.s[1],J.h[2]-J.s[2]],n=Math.hypot(...u);J.u=u.map(q=>q/n);J.fw=o.f?[1,0,0]:[J.u[1],-J.u[0],0];return J}
const along=(a,b,t)=>a.map((q,i)=>q+(b[i]-q)*t);
function prims(J,sex){const F=sex=='f',R=[],c=(a,b,ra,rb,m,g)=>R.push([a,b,ra,rb,m,g]),z=(v,d)=>[v[0],v[1],v[2]+d],hd=J.h.map((q,i)=>q-J.u[i]*5.5),up=J.u,fw=J.fw,off=(v,a,b)=>v.map((q,i)=>q+up[i]*a+fw[i]*b);
 c(off(hd,3.5,-1),off(hd,-5,1.5),11.6,8.2,0,0);c(off(hd,-8,-1.5),J.s,4.6,5.4,0,0);
 const ch=along(J.s,J.p,.2),wa=along(J.s,J.p,.62);
 c(z(J.a[0][0].map((q,i)=>(q*.86+J.s[i]*.14)),0),z(J.a[1][0].map((q,i)=>(q*.86+J.s[i]*.14)),0),6.6,6.6,1,0);
 c(z(ch,-5.5),z(ch,5.5),F?8.6:9.3,F?8.6:9.3,1,0);c(F?off(ch,0,2.2):ch,wa,F?9.5:11,F?7.8:9.7,1,0);c(wa,J.p,F?7.8:9.7,F?7.6:8.6,1,0);
 c(z(J.p,F?-3.4:-2.6),z(J.p,F?3.4:2.6),F?7:7,F?7:7,2,0);
 J.l.forEach((l,i)=>{const g=1+i,cal=along(l[1],l[2],.28);c(l[0],l[1],F?7.2:7.3,F?4.9:5.3,2,g);c(l[1],cal,F?4.9:5.3,F?4.8:5.3,2,g);c(cal,l[2],F?4.8:5.3,F?3.2:3.6,2,g);c(along(l[2],l[3],-.2),l[3],4.3,3.7,3,g)});
 J.a.forEach((a,i)=>{const g=3+i,e=along(a[1],a[2],1),d=a[2].map((q,j)=>q-a[1][j]),n=Math.hypot(...d);c(a[0],a[1],F?4.5:6,F?3.6:4.6,1,g);c(a[1],e,F?3.6:4.6,F?2.6:3.1,1,g);c(e,e.map((q,j)=>q+d[j]/n*6),3.3,2.7,0,g)});
 if(F)c(off(hd,3,-11.5),off(hd,-13,-14.5),4.6,2.4,4,0);else c(off(hd,3,-3),off(hd,4,-3),4,4,0,0);
 return R}
const cn=i=>`cone(p,A[${i}],B[${i}])`;
const limb=(b,n,k)=>{let q=`l=${cn(b)};`;for(let i=1;i<n;i++)q+=`l=sm(l,${cn(b+i)},${i==3?'1.5':'.6'});`;const g=(b-7)/(b<15?4:1);const o=b<15?(b-7)/4:2+(b-15)/3;return`e=length(p-BB[${o}].xyz)-BB[${o}].w;if(e<d+4.&&e<9.){${q}d=sm(d,l,1.6);}else d=min(d,max(e,6.));`};
const mapOf=(name,limb)=>`float ${name}(vec3 p){float l,e,d=${cn(0)};d=sm(d,${cn(1)},4.);float t=${cn(2)};${[3,4,5,6].map(i=>`t=sm(t,${cn(i)},${i==5?'.6':'5.'});`).join('')}d=sm(d,t,2.5);${limb(7,4,'3.')}${limb(11,4,'3.')}${limb(15,3,'2.')}${limb(18,3,'2.')}return sm(d,${cn(21)},1.5);}`;
const full=(b,n,k)=>`l=${cn(b)};${Array.from({length:n-1},(_,i)=>`l=sm(l,${cn(b+i+1)},${i==2?'1.5':'.6'});`).join('')}d=sm(d,l,1.6);`;const MAP=mapOf('map',limb)+mapOf('mapF',full);
const N=22,VS='attribute vec2 a;varying vec2 v;void main(){v=a;gl_Position=vec4(a,0.,1.);}';
const FS=`precision highp float;varying vec2 v;uniform vec4 A[${N}],B[${N}],BB[4];uniform vec3 C,X,U,D,H,HU,HF;uniform float S,hem;uniform vec3 Pv,Sp;uniform vec3 cS,cT,cL,rim;uniform float M[8];uniform float mon;
float cone(vec3 p,vec4 a,vec4 b){vec3 q=p-a.xyz,d=b.xyz-a.xyz;float h=clamp(dot(q,d)/max(dot(d,d),.001),0.,1.);return length(q-d*h)-mix(a.w,b.w,h);}
float sm(float a,float b,float k){float h=max(k-abs(a-b),0.)/k;return min(a,b)-h*h*k*.25;}
${MAP}
void main(){vec3 ro=C+X*v.x*S+U*v.y*S+D*190.,rd=-D;float t=95.,d=0.;bool hit=false;for(int i=0;i<44;i++){d=map(ro+rd*t);if(d<.18){hit=true;break;}t+=d*.95;if(t>290.)break;}
 float tf=(ro.y-1.5)/max(D.y,.001);
 if(!hit||(tf<t&&D.y>.02)){if(D.y<.02||tf>400.){gl_FragColor=vec4(0.);return;}vec3 f=ro+rd*tf;float a=mapF(f+vec3(0.,3.,0.)),b=mapF(f+vec3(4.,13.,4.));float s=.52*exp(-max(a,0.)*.16)+.26*exp(-max(b,0.)*.06);s*=smoothstep(1.,.7,length(v));gl_FragColor=vec4(vec3(.05,.07,.12)*s,s);return;}
 vec3 p=ro+rd*t;vec2 e=vec2(.35,0.);vec2 z=vec2(1.,-1.)*.3;vec3 n=normalize(z.xyy*map(p+z.xyy)+z.yyx*map(p+z.yyx)+z.yxy*map(p+z.yxy)+z.xxx*map(p+z.xxx));
 float best=1e3;int id=0;for(int i=0;i<${N};i++){float q=cone(p,A[i],B[i]);if(q<best){best=q;id=i;}}
 vec3 c=cS;float gl=.25;if(id>=2&&id<6)c=cT;else if(id==6||(id>=7&&id<15))c=cL;else if(id>=15&&id<21)c=cT;
 if(id>=2&&id<15){float q=dot(p-Pv,Sp);c=(q>hem&&(id<7||length(p-Pv)<21.))?cT:cL;}if(id==10||id==14){c=vec3(.93,.93,.9);}if(id==17||id==20)c=cS;
 vec3 hh=p-H;if((id<1||id==21)&&dot(hh,HU*.56-HF*.83)+.9*sin(dot(hh,HU)*.22)>.9||id==21&&A[21].w>4.5)c=vec3(.035,.021,.016),gl=.1;
 if(mon>.5&&id>1&&id<21){vec3 r=p-Pv;float q=dot(r,Sp),f=dot(r,HF),w=0.,fr=smoothstep(-1.5,4.,f),bk=smoothstep(1.5,-4.,f);
  vec3 la=cross(Sp,HF);float x=abs(dot(r,la));
#define EL(cx,cy,rx,ry) smoothstep(1.12,.78,length(vec2((x-cx)/rx,(q-cy)/ry)))
  if(id<7||((id==7||id==11)&&q>-9.)){
   w=max(w,M[0]*fr*EL(6.2,36.5,6.6,5.6)*smoothstep(.2,1.1,x));
   float ab=EL(0.,16.,6.6,14.)*smoothstep(.1,.8,x)*(1.-.75*smoothstep(.9,.2,abs(mod(q-3.,7.)-3.5)));w=max(w,M[1]*fr*ab);
   w=max(w,M[4]*bk*EL(5.8-(38.-q)*.07,32.,6.6,13.)*smoothstep(.3,1.3,x));
   w=max(w,M[5]*bk*EL(6.6,-1.,6.8,8.)*smoothstep(.3,1.3,x));}
  float sd=min(length(p-A[15].xyz-Sp*-1.),length(p-A[18].xyz-Sp*-1.));w=max(w,M[3]*smoothstep(9.5,6.5,sd));
  if(id==15||id==18||id==16||id==19){float h=id==15?dot(p-A[15].xyz,B[15].xyz-A[15].xyz)/dot(B[15].xyz-A[15].xyz,B[15].xyz-A[15].xyz):id==18?dot(p-A[18].xyz,B[18].xyz-A[18].xyz)/dot(B[18].xyz-A[18].xyz,B[18].xyz-A[18].xyz):0.;
   w=max(w,M[2]*(id==15||id==18?smoothstep(.3,.45,h)*smoothstep(.95,.8,h):0.));}
  if(id==7||id==11){vec3 a0=id==7?A[7].xyz:A[11].xyz,d0=(id==7?B[7].xyz:B[11].xyz)-a0;float h=dot(p-a0,d0)/dot(d0,d0);vec3 o2=p-a0-d0*h;float z=dot(o2,la);
   float quad=smoothstep(.16,.34,h)*smoothstep(.93,.78,h)*(1.-.6*smoothstep(1.1,.2,abs(z))*step(0.,dot(o2,HF))*smoothstep(.4,.6,h));w=max(w,M[6]*quad*smoothstep(-6.,1.,abs(dot(o2,HF))-1.));}
  if(id==8||id==9||id==12||id==13){vec3 a1=id<10?A[8].xyz:A[12].xyz,b1=id<10?B[9].xyz:B[13].xyz,d1=b1-a1;float h=dot(p-a1,d1)/dot(d1,d1);w=max(w,M[7]*smoothstep(3.5,-1.,dot(p-a1-d1*h,HF))*smoothstep(.06,.2,h)*smoothstep(.72,.5,h));}
  c=mix(c,mix(vec3(.86,.52,.16),vec3(.86,.2,.035),smoothstep(.45,1.,w)),smoothstep(0.,.3,w));}
 vec3 L=normalize(D*.55+X*-.55+vec3(0.,.85,0.)),F=normalize(D*.6+X*.8+vec3(0.,.1,0.));float sh=1.;float k=2.5;for(int i=0;i<7;i++){float q=map(p+n*.6+L*k);sh=min(sh,clamp(.5+5.*q/k,0.,1.));k+=clamp(q,3.,14.);}
 float ao=clamp(.35+.65*map(p+n*7.)/7.,0.,1.);float dl=max(dot(n,L),0.)*sh,fl=max(dot(n,F),0.),sk=.5+.5*n.y;float fr=pow(1.-max(dot(n,D),0.),3.);float sp=pow(max(dot(n,normalize(L+D)),0.),34.)*sh*gl;
 vec3 o=c*(dl*1.02*vec3(1.,.965,.91)+fl*.2*vec3(.7,.95,.95)+sk*.36*ao*vec3(.82,.97,1.))+sp+rim*fr*.55*ao;o=o/(1.+o*.16);o=pow(o,vec3(.4545));gl_FragColor=vec4(o,1.);}`;
let gl,cv,un={},ok=null,scale=1;
function boot(){if(ok!==null)return ok;cv=document.createElement('canvas');cv.width=cv.height=16;gl=cv.getContext('webgl',{premultipliedAlpha:true,alpha:true,preserveDrawingBuffer:true});if(!gl)return ok=false;
 const pr=gl.createProgram();for(const[t,s]of[[gl.VERTEX_SHADER,VS],[gl.FRAGMENT_SHADER,FS]]){const h=gl.createShader(t);gl.shaderSource(h,s);gl.compileShader(h);if(!gl.getShaderParameter(h,gl.COMPILE_STATUS)){console.error(gl.getShaderInfoLog(h));return ok=false}gl.attachShader(pr,h)}
 gl.linkProgram(pr);if(!gl.getProgramParameter(pr,gl.LINK_STATUS)){console.error(gl.getProgramInfoLog(pr));return ok=false}gl.useProgram(pr);const b=gl.createBuffer();gl.bindBuffer(gl.ARRAY_BUFFER,b);gl.bufferData(gl.ARRAY_BUFFER,new Float32Array([-1,-1,3,-1,-1,3]),gl.STATIC_DRAW);const a=gl.getAttribLocation(pr,'a');gl.enableVertexAttribArray(a);gl.vertexAttribPointer(a,2,gl.FLOAT,false,0,0);
 for(const n of['A','B','BB','C','X','U','D','H','HU','HF','S','cS','cT','cL','rim','hem','Pv','Sp','M','mon'])un[n]=gl.getUniformLocation(pr,n);return ok=true}
const box={};function bounds(k){if(box[k])return box[k];let lo=[1e3,1e3],hi=[-1e3,-1e3];for(const ph of k=='walk'||k=='run'?[0,1.5,3,4.5]:[0,Math.PI]){const J=solid(k,ph);for(const q of[J.h,J.s,J.p,...J.l.flat(),...J.a.flat()]){lo[0]=Math.min(lo[0],q[0]);hi[0]=Math.max(hi[0],q[0]);lo[1]=Math.min(lo[1],q[1]);hi[1]=Math.max(hi[1],q[1])}}
 const w=hi[0]-lo[0],h=hi[1]+12;return box[k]={c:[(lo[0]+hi[0])/2,h/2,0],s:Math.max(h/2,w/2*.98)+(k=='rope'?26:12)}}
const lin=h=>[1,3,5].map(i=>Math.pow(parseInt(h.slice(i,i+2),16)/255,2.2));
const YAW={stand:1.25,rope:1.05,tree:1.1,push:.5,plank:.5,sit:.55,lean:.35};
/* يرسم وضعية التمرين k عند الطور ph داخل لوحة 2D */
function draw(can,k,ph,o={}){if(!boot())return false;const W=can.width,Hh=can.height,M=Math.min(W,Hh),px=Math.round(M*scale*(o.q||1));if(cv.width!=px){cv.width=cv.height=px}gl.viewport(0,0,px,px);
 const J=solid(k,ph,o.sex),pr=prims(J,o.sex),a=new Float32Array(N*4),b=new Float32Array(N*4);pr.forEach((q,i)=>{a.set([...q[0],q[2]],i*4);b.set([...q[1],q[3]],i*4)});
 const y=(YAW[k]??.55)+(o.yaw||0),pi=.16,D=[Math.sin(y)*Math.cos(pi),Math.sin(pi),Math.cos(y)*Math.cos(pi)],X=[Math.cos(y),0,-Math.sin(y)],U=[-Math.sin(y)*Math.sin(pi),Math.cos(pi),-Math.cos(y)*Math.sin(pi)],bd=bounds(k),s=bd.s/(o.zoom||1),C=bd.c;
 {const bb=[];for(const[f,n]of[[7,4],[11,4],[15,3],[18,3]]){const q=pr.slice(f,f+n).flatMap(z=>[[z[0],z[2]],[z[1],z[3]]]),c=[0,1,2].map(i=>(Math.min(...q.map(z=>z[0][i]))+Math.max(...q.map(z=>z[0][i])))/2);bb.push(...c,Math.max(...q.map(z=>Math.hypot(...z[0].map((v,i)=>v-c[i]))+z[1])))}gl.uniform4fv(un.BB,new Float32Array(bb))}
 gl.uniform4fv(un.A,a);gl.uniform4fv(un.B,b);gl.uniform3fv(un.C,C);gl.uniform3fv(un.X,X);gl.uniform3fv(un.U,U);gl.uniform3fv(un.D,D);gl.uniform3fv(un.H,J.h.map((q,i)=>q-J.u[i]*5.5));gl.uniform3fv(un.HU,J.u);gl.uniform3fv(un.HF,J.fw);gl.uniform1f(un.S,s);gl.uniform1f(un.hem,o.sex=='f'?-1:3);gl.uniform3fv(un.Pv,J.p);{const w=J.s.map((q,i)=>q-J.p[i]),n=Math.hypot(...w);gl.uniform3fv(un.Sp,w.map(q=>q/n))}
 gl.uniform3fv(un.cS,lin(o.skin||'#d3a585'));gl.uniform3fv(un.cT,lin(o.top||(o.sex=='f'?'#e58a72':'#f4f1ea')));gl.uniform3fv(un.cL,lin(o.leg||'#2b5f6b'));gl.uniform3fv(un.rim,lin(o.rim||'#ffffff'));
 gl.uniform1f(un.mon,o.heat?1:0);gl.uniform1fv(un.M,new Float32Array(o.heat||8));
 gl.clearColor(0,0,0,0);gl.clear(gl.COLOR_BUFFER_BIT);gl.drawArrays(gl.TRIANGLES,0,3);
 const g=can.getContext('2d');g.clearRect(0,0,W,Hh);g.imageSmoothingQuality='high';const ox=(W-M)/2,oy=(Hh-M)/2,pj=p=>{const q=p.map((z,i)=>z-C[i]);return[ox+M/2+(q[0]*X[0]+q[2]*X[2])/s*M/2,oy+M/2-(q[0]*U[0]+q[1]*U[1]+q[2]*U[2])/s*M/2]};
 let segs=null;if(k=='rope'){const l=J.a[0][2],r=J.a[1][2],pt=[];for(let i=0;i<=40;i++){const u=i/40,w=Math.pow(Math.sin(Math.PI*u),.62),R=Math.cos(ph)>0?96:l[1]-3;pt.push([l[0]+(r[0]-l[0])*u+Math.sin(ph)*w*88,l[1]+Math.cos(ph)*w*R,l[2]+(r[2]-l[2])*u+Math.sin(2*Math.PI*u)*-13])}
  const front=(pt[20][0]-J.p[0])*D[0]>0,ln=()=>{g.beginPath();pt.forEach((p,i)=>{const q=pj(p);i?g.lineTo(...q):g.moveTo(...q)});g.strokeStyle='#e0862a';g.lineWidth=M*.0105;g.lineCap=g.lineJoin='round';g.stroke()};segs=[front,ln]}
 if(segs&&!segs[0])segs[1]();g.drawImage(cv,ox,oy,M,M);if(segs&&segs[0])segs[1]();return true}
const SPEED={stand:1,rope:4.3,run:9.5,walk:5.6,squat:2,push:2.1,plank:1.4,toe:1.3,sit:1.3,tree:1.1,lean:1.25};
return{draw,info:()=>{boot();const e=gl.getExtension('WEBGL_debug_renderer_info');return e?gl.getParameter(e.UNMASKED_RENDERER_WEBGL):'?'},cost:(c,k)=>{const b=new Uint8Array(4);draw(c,k,1);gl.readPixels(0,0,1,1,gl.RGBA,gl.UNSIGNED_BYTE,b);const t=performance.now();for(let i=0;i<8;i++){draw(c,k,i*.3);gl.readPixels(0,0,1,1,gl.RGBA,gl.UNSIGNED_BYTE,b)}return(performance.now()-t)/8},SPEED,still:{stand:0,squat:Math.PI,push:.4,plank:0,rope:.35,run:1.1,walk:1.4,toe:2.6,sit:2.7,tree:0,lean:Math.PI},ready:boot,setScale:v=>scale=v}})();
