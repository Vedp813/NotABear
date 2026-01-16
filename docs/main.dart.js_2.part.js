((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={azM:function azM(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},azN:function azN(){},azO:function azO(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},azL:function azL(){},a_f:function a_f(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},Bj:function Bj(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.vI$=d
_.cW$=e
_.aq$=f
_.a=null},YR:function YR(d,e,f,g,h,i,j){var _=this
_.ap=d
_.y1=e
_.y2=f
_.cw$=g
_.a7$=h
_.cP$=i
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
b53(d,e,f,g,h,i){var x,w=null
if(h==null)x=C.l_
else x=h
return new A.r1(d,new B.KC(e,f,!0,!0,!0,w),g,C.a2,!1,w,w,x,w,i,w,0,w,f,C.kj,C.Z,w,w,C.r,C.aJ,w)},
r1:function r1(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x){var _=this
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
a_e:function a_e(d,e,f){this.f=d
this.d=e
this.a=f}},D
B=c[0]
C=c[2]
A=a.updateHolder(c[8],A)
D=c[10]
A.azM.prototype={
aac(d){var x=this.c
return d.yZ(this.d,x,x)},
k(d){var x=this
return"SliverGridGeometry("+C.b.bl(B.b(["scrollOffset: "+B.j(x.a),"crossAxisOffset: "+B.j(x.b),"mainAxisExtent: "+B.j(x.c),"crossAxisExtent: "+B.j(x.d)],y.x),", ")+")"}}
A.azN.prototype={}
A.azO.prototype={
aao(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.d.fs(d/x)-1)
return 0},
an2(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
Iq(d){var x=this,w=x.a,v=C.i.bb(d,w)
return new A.azM(C.i.kh(d,w)*x.b,x.an2(v*x.c),x.d,x.e)},
a4b(d){var x
if(d===0)return 0
x=this.b
return x*(C.i.kh(d-1,this.a)+1)-(x-this.d)}}
A.azL.prototype={}
A.a_f.prototype={
Sd(d){var x=this,w=x.c,v=x.a,u=Math.max(0,d.w-w*(v-1))/v,t=u/x.d
return new A.azO(v,t+x.b,u+w,t,u,B.lh(d.x))}}
A.Bj.prototype={
k(d){return"crossAxisOffset="+B.j(this.w)+"; "+this.aeD(0)}}
A.YR.prototype={
eO(d){if(!(d.b instanceof A.Bj))d.b=new A.Bj(!1,null,null)},
saaL(d){var x,w,v=this
if(v.ap===d)return
x=!0
if(B.A(d)===B.A(v.ap)){w=v.ap
if(w.a===d.a)if(w.b===d.b)if(w.c===d.c)x=w.d!==d.d}if(x)v.a_()
v.ap=d},
v7(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
by(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.z.prototype.gZ.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.ap.Sd(a8)
t=u.b
s=t>1e-10?u.a*C.d.kh(w,t):0
r=isFinite(v)?u.aao(v):a7
if(a6.a7$!=null){q=a6.a3S(s)
a6.r4(q,r!=null?a6.a3T(r):0)}else a6.r4(0,0)
p=u.Iq(s)
if(a6.a7$==null)if(!a6.NA(s,p.a)){o=u.a4b(a9.gv6())
a6.dy=B.l0(a7,!1,a7,a7,o,0,0,o,a7)
a9.rb()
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
for(;k>=s;--k){i=u.Iq(k)
h=i.c
g=a6.a6F(a8.yZ(i.d,h,h))
f=g.b
f.toString
t.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
m=Math.max(m,e+h)}if(j==null){h=a6.a7$
h.toString
h.fA(p.aac(a8))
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
h=B.m(a6).i("aj.1")
f=r!=null
while(!0){if(!(!f||k<=r)){d=!1
break}i=u.Iq(k)
e=i.c
a0=a8.yZ(i.d,e,e)
a1=j.b
a1.toString
g=h.a(a1).aq$
if(g!=null){a1=g.b
a1.toString
a1=l.a(a1).b
a1.toString
a1=a1!==k}else a1=!0
if(a1){g=a6.a6D(a0,j)
if(g==null){d=!0
break}}else g.fA(a0)
a1=g.b
a1.toString
t.a(a1)
a2=i.a
a1.a=a2
a1.w=i.b
m=Math.max(m,a2+e);++k
j=g}t=a6.cP$
t.toString
t=t.b
t.toString
t=l.a(t).b
t.toString
a3=d?m:a9.Ph(a8,s,t,n,m)
a4=a6.z5(a8,Math.min(x,n),m)
a5=a6.Fy(a8,n,m)
a6.dy=B.l0(a5,a3>a4||x>0||a8.f!==0,a7,a7,a3,a4,0,a3,a7)
if(a3===m)a9.R8=!0
a9.rb()}}
A.r1.prototype={
a3F(d){return new A.a_e(this.rx,this.ry,null)}}
A.a_e.prototype={
aL(d){var x=new A.YR(this.f,y.v.a(d),B.o(y.e,y.g),0,null,null,B.ak(y.d))
x.aK()
return x},
aN(d,e){e.saaL(this.f)},
Pg(d,e,f,g,h){var x
this.aeE(d,e,f,g,h)
x=this.f.Sd(d).a4b(this.d.gvz())
return x}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.B,[A.azM,A.azN,A.azL])
w(A.azO,A.azN)
w(A.a_f,A.azL)
w(A.Bj,B.fX)
w(A.YR,B.nq)
w(A.r1,B.EI)
w(A.a_e,B.nA)})()
B.aba(b.typeUniverse,JSON.parse('{"Bj":{"fX":[],"pt":[],"et":["E"],"lM":[],"di":[]},"YR":{"nq":[],"dB":[],"aj":["E","fX"],"z":[],"ax":[],"aj.1":"fX","aj.0":"E"},"r1":{"aG":[],"h":[]},"a_e":{"nA":[],"ay":[],"h":[]}}'))
var y={d:B.a7("fd"),x:B.a7("C<f>"),g:B.a7("E"),z:B.a7("nz"),t:B.a7("Bj"),v:B.a7("x2"),c:B.a7("fX"),e:B.a7("p")};(function constants(){D.m3=new B.af(0,0,0,16)
D.kh=new B.cX(4,null,null,null)})()};
(a=>{a["QpeD9U+M/pRVsn2LrwxTfw4QaPc="]=a.current})($__dart_deferred_initializers__);