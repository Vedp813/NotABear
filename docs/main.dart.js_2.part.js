((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={ayr:function ayr(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},ays:function ays(){},ayt:function ayt(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},ayq:function ayq(){},ZB:function ZB(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},AV:function AV(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.vt$=d
_.cW$=e
_.ap$=f
_.a=null},Yc:function Yc(d,e,f,g,h,i,j){var _=this
_.dE=d
_.y1=e
_.y2=f
_.cw$=g
_.a7$=h
_.cQ$=i
_.b=_.dy=null
_.c=0
_.y=_.d=null
_.z=!0
_.Q=null
_.as=!1
_.at=null
_.ay=$
_.ch=j
_.CW=!1
_.cx=$
_.cy=!0
_.db=!1
_.dx=$},
b2Y(d,e,f,g,h,i){var x,w=null
if(h==null)x=C.kZ
else x=h
return new A.qL(d,new B.K0(e,f,!0,!0,!0,w),g,C.a2,!1,w,w,x,w,i,w,0,w,f,C.ki,C.a1,w,w,C.r,C.aM,w)},
qL:function qL(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x){var _=this
_.rx=d
_.ry=e
_.db=f
_.c=g
_.d=h
_.e=i
_.f=j
_.r=k
_.w=l
_.x=m
_.y=n
_.z=o
_.Q=p
_.as=q
_.at=r
_.ax=s
_.ay=t
_.ch=u
_.CW=v
_.cx=w
_.a=x},
ZA:function ZA(d,e,f){this.f=d
this.d=e
this.a=f}},D
B=c[0]
C=c[2]
A=a.updateHolder(c[8],A)
D=c[10]
A.ayr.prototype={
a9D(d){var x=this.c
return d.yL(this.d,x,x)},
k(d){var x=this
return"SliverGridGeometry("+C.b.bn(B.b(["scrollOffset: "+B.j(x.a),"crossAxisOffset: "+B.j(x.b),"mainAxisExtent: "+B.j(x.c),"crossAxisExtent: "+B.j(x.d)],y.x),", ")+")"}}
A.ays.prototype={}
A.ayt.prototype={
a9P(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.d.fp(d/x)-1)
return 0},
amq(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
Ib(d){var x=this,w=x.a,v=C.i.b9(d,w)
return new A.ayr(C.i.kb(d,w)*x.b,x.amq(v*x.c),x.d,x.e)},
a3K(d){var x
if(d===0)return 0
x=this.b
return x*(C.i.kb(d-1,this.a)+1)-(x-this.d)}}
A.ayq.prototype={}
A.ZB.prototype={
RU(d){var x=this,w=x.c,v=x.a,u=Math.max(0,d.w-w*(v-1))/v,t=u/x.d
return new A.ayt(v,t+x.b,u+w,t,u,B.l7(d.x))}}
A.AV.prototype={
k(d){return"crossAxisOffset="+B.j(this.w)+"; "+this.ae1(0)}}
A.Yc.prototype={
eL(d){if(!(d.b instanceof A.AV))d.b=new A.AV(!1,null,null)},
saab(d){var x,w,v=this
if(v.dE===d)return
x=!0
if(B.u(d)===B.u(v.dE)){w=v.dE
if(w.a===d.a)if(w.b===d.b)if(w.c===d.c)x=w.d!==d.d}if(x)v.a0()
v.dE=d},
uU(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
bv(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.v.prototype.ga1.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.dE.RU(a8)
t=u.b
s=t>1e-10?u.a*C.d.kb(w,t):0
r=isFinite(v)?u.a9P(v):a7
if(a6.a7$!=null){q=a6.a3q(s)
a6.qT(q,r!=null?a6.a3r(r):0)}else a6.qT(0,0)
p=u.Ib(s)
if(a6.a7$==null)if(!a6.Ni(s,p.a)){o=u.a3K(a9.guT())
a6.dy=B.kP(a7,!1,a7,a7,o,0,0,o,a7)
a9.r_()
return}n=p.a
m=n+p.c
t=a6.a7$
t.toString
t=t.b
t.toString
l=y.c
t=l.a(t).b
t.toString
k=t-1
t=y.t
j=a7
for(;k>=s;--k){i=u.Ib(k)
h=i.c
g=a6.a69(a8.yL(i.d,h,h))
f=g.b
f.toString
t.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
m=Math.max(m,e+h)}if(j==null){h=a6.a7$
h.toString
h.fv(p.a9D(a8))
j=a6.a7$
h=j.b
h.toString
t.a(h)
h.a=n
h.w=p.b}h=j.b
h.toString
h=l.a(h).b
h.toString
k=h+1
h=B.m(a6).i("ah.1")
f=r!=null
while(!0){if(!(!f||k<=r)){d=!1
break}i=u.Ib(k)
e=i.c
a0=a8.yL(i.d,e,e)
a1=j.b
a1.toString
g=h.a(a1).ap$
if(g!=null){a1=g.b
a1.toString
a1=l.a(a1).b
a1.toString
a1=a1!==k}else a1=!0
if(a1){g=a6.a67(a0,j)
if(g==null){d=!0
break}}else g.fv(a0)
a1=g.b
a1.toString
t.a(a1)
a2=i.a
a1.a=a2
a1.w=i.b
m=Math.max(m,a2+e);++k
j=g}t=a6.cQ$
t.toString
t=t.b
t.toString
t=l.a(t).b
t.toString
a3=d?m:a9.P_(a8,s,t,n,m)
a4=a6.yS(a8,Math.min(x,n),m)
a5=a6.Fi(a8,n,m)
a6.dy=B.kP(a5,a3>a4||x>0||a8.f!==0,a7,a7,a3,a4,0,a3,a7)
if(a3===m)a9.R8=!0
a9.r_()}}
A.qL.prototype={
a3e(d){return new A.ZA(this.rx,this.ry,null)}}
A.ZA.prototype={
aL(d){var x=new A.Yc(this.f,y.v.a(d),B.n(y.e,y.g),0,null,null,B.ak(y.d))
x.aK()
return x},
aN(d,e){e.saab(this.f)},
OZ(d,e,f,g,h){var x
this.ae2(d,e,f,g,h)
x=this.f.RU(d).a3K(this.d.gvk())
return x}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.B,[A.ayr,A.ays,A.ayq])
w(A.ayt,A.ays)
w(A.ZB,A.ayq)
w(A.AV,B.fR)
w(A.Yc,B.nf)
w(A.qL,B.Ea)
w(A.ZA,B.np)})()
B.aag(b.typeUniverse,JSON.parse('{"AV":{"fR":[],"pj":[],"er":["D"],"lC":[],"df":[]},"Yc":{"nf":[],"dy":[],"ah":["D","fR"],"v":[],"ax":[],"ah.1":"fR","ah.0":"D"},"qL":{"aG":[],"f":[]},"ZA":{"np":[],"ay":[],"f":[]}}'))
var y={d:B.a5("f9"),x:B.a5("E<h>"),g:B.a5("D"),z:B.a5("no"),t:B.a5("AV"),v:B.a5("wL"),c:B.a5("fR"),e:B.a5("p")};(function constants(){D.m1=new B.ae(0,0,0,16)
D.kg=new B.cU(4,null,null,null)})()};
(a=>{a["fuHapp5ibUcvk9UYNLjXu6aoZWE="]=a.current})($__dart_deferred_initializers__);