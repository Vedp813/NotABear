((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={azF:function azF(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},azG:function azG(){},azH:function azH(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},azE:function azE(){},a_c:function a_c(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},Bg:function Bg(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.vG$=d
_.cW$=e
_.ap$=f
_.a=null},YO:function YO(d,e,f,g,h,i,j){var _=this
_.dG=d
_.y1=e
_.y2=f
_.cz$=g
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
b4V(d,e,f,g,h,i){var x,w=null
if(h==null)x=C.kZ
else x=h
return new A.qZ(d,new B.Kz(e,f,!0,!0,!0,w),g,C.a2,!1,w,w,x,w,i,w,0,w,f,C.ki,C.Z,w,w,C.r,C.aJ,w)},
qZ:function qZ(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x){var _=this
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
a_b:function a_b(d,e,f){this.f=d
this.d=e
this.a=f}},D
B=c[0]
C=c[2]
A=a.updateHolder(c[8],A)
D=c[10]
A.azF.prototype={
aab(d){var x=this.c
return d.yX(this.d,x,x)},
k(d){var x=this
return"SliverGridGeometry("+C.b.bo(B.b(["scrollOffset: "+B.k(x.a),"crossAxisOffset: "+B.k(x.b),"mainAxisExtent: "+B.k(x.c),"crossAxisExtent: "+B.k(x.d)],y.x),", ")+")"}}
A.azG.prototype={}
A.azH.prototype={
aan(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.d.fs(d/x)-1)
return 0},
an1(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
Iq(d){var x=this,w=x.a,v=C.i.ba(d,w)
return new A.azF(C.i.kh(d,w)*x.b,x.an1(v*x.c),x.d,x.e)},
a4a(d){var x
if(d===0)return 0
x=this.b
return x*(C.i.kh(d-1,this.a)+1)-(x-this.d)}}
A.azE.prototype={}
A.a_c.prototype={
Sc(d){var x=this,w=x.c,v=x.a,u=Math.max(0,d.w-w*(v-1))/v,t=u/x.d
return new A.azH(v,t+x.b,u+w,t,u,B.lg(d.x))}}
A.Bg.prototype={
k(d){return"crossAxisOffset="+B.k(this.w)+"; "+this.aeC(0)}}
A.YO.prototype={
eP(d){if(!(d.b instanceof A.Bg))d.b=new A.Bg(!1,null,null)},
saaK(d){var x,w,v=this
if(v.dG===d)return
x=!0
if(B.A(d)===B.A(v.dG)){w=v.dG
if(w.a===d.a)if(w.b===d.b)if(w.c===d.c)x=w.d!==d.d}if(x)v.a1()
v.dG=d},
v5(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
bx(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.z.prototype.ga_.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.dG.Sc(a8)
t=u.b
s=t>1e-10?u.a*C.d.kh(w,t):0
r=isFinite(v)?u.aan(v):a7
if(a6.a7$!=null){q=a6.a3R(s)
a6.r4(q,r!=null?a6.a3S(r):0)}else a6.r4(0,0)
p=u.Iq(s)
if(a6.a7$==null)if(!a6.NA(s,p.a)){o=u.a4a(a9.gv4())
a6.dy=B.l_(a7,!1,a7,a7,o,0,0,o,a7)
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
g=a6.a6E(a8.yX(i.d,h,h))
f=g.b
f.toString
t.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
m=Math.max(m,e+h)}if(j==null){h=a6.a7$
h.toString
h.fA(p.aab(a8))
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
a0=a8.yX(i.d,e,e)
a1=j.b
a1.toString
g=h.a(a1).ap$
if(g!=null){a1=g.b
a1.toString
a1=l.a(a1).b
a1.toString
a1=a1!==k}else a1=!0
if(a1){g=a6.a6C(a0,j)
if(g==null){d=!0
break}}else g.fA(a0)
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
a3=d?m:a9.Ph(a8,s,t,n,m)
a4=a6.z3(a8,Math.min(x,n),m)
a5=a6.Fw(a8,n,m)
a6.dy=B.l_(a5,a3>a4||x>0||a8.f!==0,a7,a7,a3,a4,0,a3,a7)
if(a3===m)a9.R8=!0
a9.rb()}}
A.qZ.prototype={
a3E(d){return new A.a_b(this.rx,this.ry,null)}}
A.a_b.prototype={
aL(d){var x=new A.YO(this.f,y.v.a(d),B.o(y.e,y.g),0,null,null,B.ak(y.d))
x.aK()
return x},
aN(d,e){e.saaK(this.f)},
Pg(d,e,f,g,h){var x
this.aeD(d,e,f,g,h)
x=this.f.Sc(d).a4a(this.d.gvx())
return x}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.B,[A.azF,A.azG,A.azE])
w(A.azH,A.azG)
w(A.a_c,A.azE)
w(A.Bg,B.fX)
w(A.YO,B.no)
w(A.qZ,B.EF)
w(A.a_b,B.ny)})()
B.ab5(b.typeUniverse,JSON.parse('{"Bg":{"fX":[],"pr":[],"es":["E"],"lL":[],"di":[]},"YO":{"no":[],"dB":[],"aj":["E","fX"],"z":[],"ax":[],"aj.1":"fX","aj.0":"E"},"qZ":{"aG":[],"f":[]},"a_b":{"ny":[],"ay":[],"f":[]}}'))
var y={d:B.a5("fd"),x:B.a5("C<h>"),g:B.a5("E"),z:B.a5("nx"),t:B.a5("Bg"),v:B.a5("x_"),c:B.a5("fX"),e:B.a5("p")};(function constants(){D.m2=new B.af(0,0,0,16)
D.kg=new B.cX(4,null,null,null)})()};
(a=>{a["HXnuCipUNRNqIdmVEfSbIMvzElQ="]=a.current})($__dart_deferred_initializers__);