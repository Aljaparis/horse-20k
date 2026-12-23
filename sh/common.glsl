uniform vec4 U[24];
uniform sampler2D N,A,F;
out vec4 O;
#define T U[0].x
#define B U[0].y
#define KK U[0].z
#define AAP U[0].w
#define R U[1].xy
#define FADE U[1].z
#define RO U[2].xyz
#define FOV U[2].w
#define BP U[6].xyz
#define GLS U[11].x
#define SCF U[11].y
#define HB U[11].w
#define TRV (U[16].x+BL)
#define Q U[17]
#define Q2 U[18]
const float PI=3.14159265;
float BL=0.;vec2 AP=vec2(0.); /* where in the shutter and in the lens this sample is */
mat2 rot(float a){float c=cos(a),s=sin(a);return mat2(c,-s,s,c);}
float h1(float n){return fract(sin(n*12.9898)*43758.5453);}
float h2(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
float n2(vec2 x){vec2 i=floor(x),f=fract(x);f=f*f*(3.-2.*f);return textureLod(N,(i+f+.5)/256.,0.).y;}
float n3(vec3 x){vec3 i=floor(x),f=fract(x);f=f*f*(3.-2.*f);vec2 u=i.xy+vec2(37.,17.)*i.z+f.xy;vec2 g=textureLod(N,(u+.5)/256.,0.).yx;return mix(g.x,g.y,f.z);}
float fb2(vec2 p){float a=.5,s=0.;for(int i=0;i<5;i++){s+=a*n2(p);p=mat2(1.6,1.2,-1.2,1.6)*p;a*=.5;}return s;}
float fb3(vec3 p){float a=.5,s=0.;for(int i=0;i<4;i++){s+=a*n3(p);p=p.yzx*2.03+3.1;a*=.5;}return s;}
float fall(float r){float q=sqrt(r);return q*r/1.5+2.*q-log((q+1.)/(q-1.));} /* far-away clock time a freely falling thing still needs at radius r (rs = c = 1) */
vec2 u2(vec2 a,vec2 b){return a.x<b.x?a:b;}
float cap(vec3 p,vec3 a,vec3 b,float r){vec3 q=p-a,d=b-a;return length(q-d*clamp(dot(q,d)/dot(d,d),0.,1.))-r;}
float con(vec3 p,vec3 a,vec3 b,float r,float s){vec3 q=p-a,d=b-a;float h=clamp(dot(q,d)/dot(d,d),0.,1.);return length(q-d*h)-mix(r,s,h);}
float ell(vec3 p,vec3 r){float k=length(p/r);return k*(k-1.)/length(p/(r*r));}
float sm(float a,float b,float k){float h=max(k-abs(a-b),0.)/k;return min(a,b)-h*h*k*.25;}
float bx(vec3 p,vec3 b,float r){p=abs(p)-b;return length(max(p,0.))+min(max(p.x,max(p.y,p.z)),0.)-r;}

/* ---- the horse, and nothing else that matters ----
 materials: 1 coat 4 eye 6 shades frame 8 hoof 9 nostril 10 mane, tail, lower legs 11 scarf 12 shades
 U[12..15]: hind, hind, fore, fore = knee.xy, fetlock.xy. U[16].y = pitch of the trunk */
vec2 horse(vec3 p){
  float f=length(max(abs(p-vec3(-.05,2.4,0))-vec3(3.2,2.5,.9),0.)),g,b=9.,l;
  vec2 d=vec2(9.,10.);
  if(f>.5)return vec2(f,1.); /* nobody home */
  /* legs */
  for(int i=0;i<4;i++){
    vec4 k=U[12+i];
    float z=i%2<1?.25:-.25,x=i<2?-1.:.8;
    l=max(p.y-2.9,abs(p.x-x)-1.9);if(l>.5){d.x=min(d.x,l);continue;}
    vec3 K=vec3(k.xy,z*.9),F=vec3(k.zw,z*.8),A=vec3(mix(x,k.z,.3),1.9,z);
    l=.45-clamp(k.w*2.6-.95,0.,1.9);                                        /* the hoof folds as it leaves the ground */
    vec3 D=vec3(sin(l),-cos(l),0.),H=F+D*.24;
    b=min(b,sm(con(p,vec3(x,2.5,z*.8),A,i<2?.44:.34,i<2?.25:.2),con(p,A,K,i<2?.24:.19,.095),.15));
    f=sm(con(p,K,F,.088,.066),length(p-K)-.108,.08);
    f=sm(f,length(p-F)-.088,.06);
    d=u2(d,vec2(min(f,con(p,F,H,.062,.09)),10.));
    d=u2(d,vec2(max(con(p,H-D*.03,H+D*.16,.1,.16),dot(p-H,D)-.12),8.));
  }
  /* trunk */
  vec3 q=p-vec3(-.1,2.55,0);q.xy=rot(U[16].y)*q.xy;
  vec3 e=q;
  f=ell(q-vec3(-.05,-.05,0),vec3(1.25,.66,.52));
  f=sm(f,ell(q-vec3(.75,-.03,0),vec3(.62,.68,.45)),.25);
  f=sm(f,ell(q-vec3(-.95,.08,0),vec3(.68,.57,.5)),.25);
  f=sm(f,cap(q,vec3(.65,.43,0),vec3(-.1,.36,0),.17),.25);
  b=sm(b,f,.16);
  /* neck and head nod together */
  q=p-vec3(.6,2.9,0);q.xy=rot(-HB*1.6)*q.xy;
  vec3 a=vec3(q.xy,abs(q.z)),n=vec3(q.xy,q.z*1.3);
  f=con(n,vec3(.2,-.2,0),vec3(1.28,.94,0),.52,.25);
  b=sm(b,f*.85,.22);
  /* h: along the face, out of the face, sideways. origin at the poll */
  vec3 h=q-vec3(1.36,1.06,0);h.xy=mat2(.66,.75,-.75,.66)*h.xy;
  f=con(h*vec3(1.,1.,1.25),vec3(.1,-.04,0),vec3(1.02,-.03,0),.25,.135)*.88;
  f=sm(f,ell(h-vec3(.27,-.16,0),vec3(.33,.27,.17)),.1);
  f=sm(f,ell(h-vec3(1.1,-.045,0),vec3(.17,.17,.13)),.1);
  vec3 s=vec3(h.xy,abs(h.z));
  f=sm(f,ell(s-vec3(.36,.08,.13),vec3(.13,.07,.07)),.08);
  b=sm(b,f,.12);
  f=con(s,vec3(-.04,.1,.12),vec3(-.33,.17+.02*sin(T*9.),.17),.075,.015);
  b=sm(b,max(f,-con(s,vec3(-.12,.2,.15),vec3(-.33,.24,.18),.05,.01)),.04);
  d=u2(d,vec2(b,1.));
  d=u2(d,vec2(length(s-vec3(.4,.045,.168))-.052,4.));
  d=u2(d,vec2(ell(s-vec3(1.18,.03,.085),vec3(.05,.03,.035)),9.));
  /* mane: a ragged sheet blown back off the crest */
  vec2 m=mat2(.7,-.72,.72,.7)*(q.xy-vec2(.1,.42));
  l=clamp(m.x/1.55,0.,1.);
  g=.25+.17*sin(m.x*11.+T*6.)*sin(m.x*5.-T*9.)+.08*sin(m.x*31.+4.*m.y);
  f=length(max(vec3(abs(m.x-.8)-.82,abs(m.y-.14-.06*l)-.2-g*.8+.55*max(m.x-1.1,0.),abs(q.z-.1*sin(m.x*5.+m.y*5.-T*13.4)*max(m.y,0.))-.055+.05*clamp(m.y,0.,.6)),0.))-.02;
  /* forelock */
  g=con(h,vec3(-.05,.2,0),vec3(.2,.26+.04*sin(T*13.4),.03),.08,.02);
  /* tail */
  l=clamp((-1.55-p.x)/1.55,0.,1.);
  vec2 w=p.yz-vec2(2.92+.35*l*(1.-l)*2.-.55*l*l+.13*l*sin(T*13.4-l*4.),.12*l*sin(T*6.7-l*5.));
  float r=.085+.24*sin(l*2.7)*l*(1.+.25*sin(atan(w.y,w.x)*6.+l*7.))+.04*l*sin(p.x*13.+w.x*20.);
  g=min(g,length(vec2(max(abs(p.x+2.27)-.8,0.),max(length(w*vec2(1.,1.35))-r*(1.-.75*l*l),0.)))-.02);
  d=u2(d,vec2(min(f*.65,g*.6),10.));
  if(GLS>.0){ /* wraparound, naturally */
    vec3 v=h-vec3(.38,(1.-GLS)*2.5,0.);
    f=(length(vec2((v.y+.03)/.28,v.z/.245))-1.)*.24;l=-v.y-.1;
    float k=v.x-.09*smoothstep(.08,.2,abs(v.z));
    d=u2(d,vec2(max(max(abs(f)-.012,l),abs(k)-.2)*.8,12.));
    d=u2(d,vec2(max(max(abs(f)-.03,l),abs(abs(k)-.21)-.022)*.8,6.));
  }
  if(SCF>0.){
    vec3 s=q-vec3(.62,.24,0);s.xy=rot(-.76)*s.xy;
    f=length(vec2(length(s.xz*vec2(1.,1.22))-.42,s.y*.7))-.085;
    l=clamp((.9-p.x)/2.2,0.,1.);
    vec3 v=p-vec3(0.,3.5+.2*sin(p.x*3.4+T*11.)*l+.15*l,.14+.3*sin(p.x*2.3+T*8.)*l);
    v.y+=v.z*.3;
    g=length(max(vec3(abs(p.x+.1)-1.05,abs(v.y)-.12-.06*l,abs(v.z)-.012),0.))-.012;
    d=u2(d,vec2(min(f*.85,g*.6),11.));
  }
  return d;
}
vec3 bn(vec3 p,float e){
  vec3 n=vec3(0.);
  for(int i=0;i<4;i++){vec3 k=.5773*(2.*vec3(((i+3)>>1)&1,(i>>1)&1,i&1)-1.);n+=k*horse(p+k*e).x;}
  return normalize(n);
}
vec2 bbox(vec3 ro,vec3 rd){
  vec3 c=vec3(-.05,2.4,0),b=vec3(3.6,2.9,1.3);
  vec3 m=1./rd,n=m*(ro-c),k=abs(m)*b,a=-n-k,e=-n+k;
  return vec2(max(max(a.x,a.y),a.z),min(min(e.x,e.y),e.z));
}
/* returns t, material (0 = miss), nearest miss distance */
vec3 march(vec3 ro,vec3 rd,float mx,int st){
  vec2 b=bbox(ro,rd);
  float t=max(b.x,0.),e=min(b.y,mx),m=0.,nr=9.;
  if(t<e)for(int i=0;i<st;i++){
    vec2 d=horse(ro+rd*t);
    nr=min(nr,d.x);
    if(d.x<.0009*t){m=d.y;break;}
    t+=d.x;
    if(t>e)break;
  }
  return vec3(t,m,nr);
}
float shad(vec3 ro,vec3 rd,float k,int st){
  vec2 b=bbox(ro,rd);
  float t=max(b.x,.03),s=1.;
  if(t<b.y)for(int i=0;i<st;i++){
    float d=horse(ro+rd*t).x;
    s=min(s,k*d/t);
    t+=clamp(d,.03,.5);
    if(s<.02||t>b.y)break;
  }
  s=clamp(s,0.,1.);return s*s*(3.-2.*s);
}
float occ(vec3 p,vec3 n){
  float o=0.;for(int i=1;i<4;i++){float h=.09*float(i*i);o+=max(h-horse(p+n*h).x,0.)/h*.33;}
  return clamp(1.-o,0.,1.);
}
/* world <-> bike */
vec3 toB(vec3 v){return vec3(dot(v,U[7].xyz),dot(v,U[8].xyz),dot(v,U[9].xyz));}
vec3 toW(vec3 v){return U[7].xyz*v.x+U[8].xyz*v.y+U[9].xyz*v.z;}
/* albedo + feather bump. g = gloss, rf = mirror */
vec3 mat(float m,vec3 p,inout vec3 n,out float g,out float rf){
  g=.15;rf=0.;
  vec3 c=vec3(1.);
  if(m<1.5){
    float k=smoothstep(2.3,1.3,p.y),z=smoothstep(.09,.05,abs(p.z)+.03*sin(p.x*9.));
    c=mix(vec3(.36,.135,.052),vec3(.03,.016,.012),k*.95);
    c=mix(c,vec3(.45,.21,.09),smoothstep(2.4,1.95,p.y)*(1.-k)*.6);
    c=mix(c,vec3(.12,.06,.045),smoothstep(2.62,2.85,p.x));                  /* muzzle */
    c=mix(c,vec3(.95,.9,.85),z*step(.35,n.x+n.y*.6)*smoothstep(2.05,2.15,p.x)); /* blaze */
    g=.5;
  }
  else if(m<4.5){c=vec3(.012);g=3.;rf=.12;}
  else if(m<6.5){c=U[19].xyz;g=2.;rf=.12;}
  else if(m<8.5){c=vec3(.13,.1,.08);g=.5;}
  else if(m<9.5)c=vec3(.02);
  else if(m<10.5){c=vec3(.022,.015,.014);g=.5;}
  else if(m<11.5){c=vec3(.85,.03,.05);g=.1;}
  else {c=.5+.5*cos(6.2831*(p.y*1.8+n.y*.3-n.x*.3+vec3(.85,.33,.62)));g=4.;rf=.3;}
  return c;
}
vec4 render(vec2 fc);
vec3 ray(vec2 fc){vec2 u=(2.*fc-R)/R.y;return normalize(U[3].xyz*u.x+U[4].xyz*u.y+U[5].xyz*FOV);}
/* hair: fine streaks that lie along the body, coarse locks in mane and tail */
void skin(float m,vec3 p,inout vec3 n,inout vec3 a,inout float g){
  if(m==1.||m==10.){
    vec2 u=m==1.?vec2(p.x*7.+p.y*3.,p.y*42.-p.x*16.+p.z*30.):p.y<1.6?vec2(p.y*7.,p.x*50.+p.z*50.):p.x<0.?vec2(p.x*3.,p.y*30.+p.z*24.+4.*sin(p.x*3.)):vec2(p.y*2.-p.x*2.,p.x*24.+p.y*24.+3.*sin(p.y*9.));
    float k=n2(u)*.6+n2(u*2.1+7.)*.4;
    a*=m==1.?.78+.44*k*(.7+.6*n2(p.xy*2.)):.5+1.3*k;
    n=normalize(n+(k-.5)*(m==1.?.22:.7)*vec3(.3,1.,.6));
  }
}
/* sunlight leaking through thin parts, 0 to 1 */
float leak(vec3 p,vec3 l,vec3 n){return smoothstep(-.09,.12,horse(p+l*.2).x)*smoothstep(.5,-.3,dot(n,l));}
