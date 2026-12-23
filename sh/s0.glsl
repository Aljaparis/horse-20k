/* act I: a masterpiece */
float sg(vec2 p,vec2 a,vec2 b){vec2 q=p-a,d=b-a;return length(q-d*clamp(dot(q,d)/dot(d,d),0.,1.));}
float el(vec2 p,vec2 r){float k=length(p/r);return k*(k-1.)/length(p/(r*r));}
float tr(vec2 p,vec2 a,vec2 b,vec2 c){
  vec2 e=b-a,f=c-b,g=a-c,v=p-a,w=p-b,x=p-c;
  float s=sign(e.x*g.y-e.y*g.x);
  float m=min(min(sg(p,a,b),sg(p,b,c)),sg(p,c,a));
  float i=min(min(s*(v.x*e.y-v.y*e.x),s*(w.x*f.y-w.y*f.x)),s*(x.x*g.y-x.y*g.x));
  return i>0.?-m:m;
}
vec3 C;float px;
void fil(float d,vec3 c){C=mix(C,c,smoothstep(px,-px,d));}
void ink(float d,float w,vec3 c){C=mix(C,c,smoothstep(px,-px,abs(d)-w));}
void sha(float d,vec3 c){fil(d,c);ink(d,.032,vec3(.05));}
vec4 render(vec2 fc){
  vec2 u=(2.*fc-R)/R.y;
  float z=Q.x;px=1.5*z/R.y;
  vec2 p=Q.yz+u*z;
  float s=Q.w,ez=smoothstep(.11,.45,z),am=.075*min(1.,z/3.)*ez; /* ez: the pupil leaves the black hole as a true circle */
  float fr=mix(1.5,1.5,1.);
  vec2 wo=vec2(n2(p*fr+s*7.3),n2(p*fr+40.+s*3.7))-.5;
  p+=wo*am;
  float bo=.07*mod(s,2.),an=-s*.55;
  C=vec3(1.);
  /* sun */
  vec2 su=p-vec2(4.1,4.75);
  for(int i=0;i<7;i++){float a=float(i)*.9+.2;vec2 d=vec2(cos(a),sin(a));ink(sg(su,d*.72,d*1.08),.035,vec3(1.,.8,.1));}
  fil(length(su)-.55,vec3(1.,.87,.2));
  /* ground */
  ink(p.y+.07-.05*p.x*.2,.045,vec3(.25,.7,.25));
  p.y-=bo;
  vec3 br=vec3(.72,.45,.24),dk=vec3(.28,.16,.1);
  /* tail: three hairs, best effort */
  for(int i=0;i<3;i++){float k=float(i)*.28;ink(sg(p,vec2(-1.75,2.95),vec2(-2.45,2.75-k+.12*sin(s*2.+k))),.05,dk);ink(sg(p,vec2(-2.45,2.75-k+.12*sin(s*2.+k)),vec2(-2.8,2.1-k)),.05,dk);}
  /* legs: four, after a recount. knees are a rumor */
  for(int i=0;i<4;i++){
    float x=float(i)*.72-1.45+.25*step(1.5,float(i)),w=.42*sin(s*1.57+float(i)*2.4);
    vec2 h=vec2(x+w,.12+.22*max(cos(s*1.57+float(i)*2.4),0.)-bo);
    sha(sg(p,vec2(x,2.2),h+vec2(0.,.1))-.11,br);sha(el(p-h,vec2(.24,.13)),dk);
  }
  /* neck and body */
  vec3 wh=vec3(1.);
  sha(sg(p,vec2(.55,2.9),vec2(.75,4.3))-.3,br);
  sha(el(p-vec2(-.35,2.7),vec2(1.6,.82)),br);
  fil(sg(p,vec2(.55,2.9),vec2(.75,4.3))-.27,br);
  /* ears, head, muzzle */
  sha(tr(p,vec2(.3,4.85),vec2(.3,5.4),vec2(.62,4.98)),br);sha(tr(p,vec2(.72,4.98),vec2(.9,5.45),vec2(1.08,4.88)),br);
  sha(el((p-vec2(1.15,4.5))*rot(-.22),vec2(1.02,.56)),br);
  sha(el((p-vec2(1.95,4.28))*rot(-.22),vec2(.42,.42)),vec3(.95,.78,.62));
  fil(length(p-vec2(2.1,4.42))-.055,vec3(.05));ink(sg(p,vec2(1.75,4.02),vec2(2.15,4.03)),.028,vec3(.05));
  /* mane */
  for(int i=0;i<6;i++){float k=float(i)*.32;vec2 a=vec2(.36-.02*k,4.75-k);ink(sg(p,a,a+vec2(-.42,-.16+.1*sin(s*2.6+k*5.))),.055,dk);}
  sha(length(p-vec2(.78,4.65))-.36,wh);
  vec2 e=p-wo*am-vec2(.86,4.68);
  float bl=Q2.x;
  e+=wo*am*.4;
  fil(el(e,mix(vec2(.0846),vec2(.085,.085*bl+.004),ez)),vec3(0.));
  return vec4(pow(C,vec3(2.2)),1.);
}
