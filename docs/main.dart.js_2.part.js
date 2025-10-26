((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={ay7:function ay7(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},ay8:function ay8(){},ay9:function ay9(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},ay6:function ay6(){},Zp:function Zp(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},AL:function AL(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.vl$=d
_.cV$=e
_.ap$=f
_.a=null},Y0:function Y0(d,e,f,g,h,i,j){var _=this
_.dE=d
_.y1=e
_.y2=f
_.ct$=g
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
b1b(d,e,f,g,h,i){var x,w=null
if(h==null)x=C.kK
else x=h
return new A.qw(d,new B.JP(e,f,!0,!0,!0,w),g,C.a2,!1,w,w,x,w,i,w,0,w,f,C.k4,C.a1,w,w,C.v,C.aH,w)},
qw:function qw(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x){var _=this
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
Zo:function Zo(d,e,f){this.f=d
this.d=e
this.a=f}},D
B=c[0]
C=c[2]
A=a.updateHolder(c[8],A)
D=c[10]
A.ay7.prototype={
a8X(d){var x=this.c
return d.yx(this.d,x,x)},
k(d){var x=this
return"SliverGridGeometry("+C.b.bl(B.b(["scrollOffset: "+B.k(x.a),"crossAxisOffset: "+B.k(x.b),"mainAxisExtent: "+B.k(x.c),"crossAxisExtent: "+B.k(x.d)],y.x),", ")+")"}}
A.ay8.prototype={}
A.ay9.prototype={
a98(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.d.fp(d/x)-1)
return 0},
alI(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
HX(d){var x=this,w=x.a,v=C.h.bd(d,w)
return new A.ay7(C.h.k5(d,w)*x.b,x.alI(v*x.c),x.d,x.e)},
a36(d){var x
if(d===0)return 0
x=this.b
return x*(C.h.k5(d-1,this.a)+1)-(x-this.d)}}
A.ay6.prototype={}
A.Zp.prototype={
Rt(d){var x=this,w=x.c,v=x.a,u=Math.max(0,d.w-w*(v-1))/v,t=u/x.d
return new A.ay9(v,t+x.b,u+w,t,u,B.kY(d.x))}}
A.AL.prototype={
k(d){return"crossAxisOffset="+B.k(this.w)+"; "+this.adl(0)}}
A.Y0.prototype={
eI(d){if(!(d.b instanceof A.AL))d.b=new A.AL(!1,null,null)},
sa9w(d){var x,w,v=this
if(v.dE===d)return
x=!0
if(B.u(d)===B.u(v.dE)){w=v.dE
if(w.a===d.a)if(w.b===d.b)if(w.c===d.c)x=w.d!==d.d}if(x)v.a_()
v.dE=d},
uL(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
bt(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.v.prototype.ga0.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.dE.Rt(a8)
t=u.b
s=t>1e-10?u.a*C.d.k5(w,t):0
r=isFinite(v)?u.a98(v):a7
if(a6.a7$!=null){q=a6.a2N(s)
a6.qP(q,r!=null?a6.a2O(r):0)}else a6.qP(0,0)
p=u.HX(s)
if(a6.a7$==null)if(!a6.MX(s,p.a)){o=u.a36(a9.guK())
a6.dy=B.kF(a7,!1,a7,a7,o,0,0,o,a7)
a9.qV()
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
for(;k>=s;--k){i=u.HX(k)
h=i.c
g=a6.a5v(a8.yx(i.d,h,h))
f=g.b
f.toString
t.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
m=Math.max(m,e+h)}if(j==null){h=a6.a7$
h.toString
h.fu(p.a8X(a8))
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
h=B.m(a6).i("ag.1")
f=r!=null
while(!0){if(!(!f||k<=r)){d=!1
break}i=u.HX(k)
e=i.c
a0=a8.yx(i.d,e,e)
a1=j.b
a1.toString
g=h.a(a1).ap$
if(g!=null){a1=g.b
a1.toString
a1=l.a(a1).b
a1.toString
a1=a1!==k}else a1=!0
if(a1){g=a6.a5t(a0,j)
if(g==null){d=!0
break}}else g.fu(a0)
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
a3=d?m:a9.OA(a8,s,t,n,m)
a4=a6.yE(a8,Math.min(x,n),m)
a5=a6.F1(a8,n,m)
a6.dy=B.kF(a5,a3>a4||x>0||a8.f!==0,a7,a7,a3,a4,0,a3,a7)
if(a3===m)a9.R8=!0
a9.qV()}}
A.qw.prototype={
a2z(d){return new A.Zo(this.rx,this.ry,null)}}
A.Zo.prototype={
aL(d){var x=new A.Y0(this.f,y.v.a(d),B.n(y.e,y.g),0,null,null,B.aj(y.d))
x.aK()
return x},
aN(d,e){e.sa9w(this.f)},
Oz(d,e,f,g,h){var x
this.adm(d,e,f,g,h)
x=this.f.Rt(d).a36(this.d.gvc())
return x}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.N,[A.ay7,A.ay8,A.ay6])
w(A.ay9,A.ay8)
w(A.Zp,A.ay6)
w(A.AL,B.fE)
w(A.Y0,B.n2)
w(A.qw,B.E_)
w(A.Zo,B.nc)})()
B.aa5(b.typeUniverse,JSON.parse('{"AL":{"fE":[],"p6":[],"en":["x"],"ls":[],"da":[]},"Y0":{"n2":[],"du":[],"ag":["x","fE"],"v":[],"at":[],"ag.1":"fE","ag.0":"x"},"qw":{"aC":[],"f":[]},"Zo":{"nc":[],"au":[],"f":[]}}'))
var y={d:B.a6("f_"),x:B.a6("y<h>"),g:B.a6("x"),z:B.a6("nb"),t:B.a6("AL"),v:B.a6("wC"),c:B.a6("fE"),e:B.a6("p")};(function constants(){D.iz=new B.t(0.5411764705882353,1,1,1,C.e)
D.lM=new B.ai(0,0,0,16)
D.k2=new B.db(4,null,null,null)})()};
(a=>{a["6w55Iq80MrQoUPQq8oxA4xQSZ50="]=a.current})($__dart_deferred_initializers__);