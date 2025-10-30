((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={ayf:function ayf(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},ayg:function ayg(){},ayh:function ayh(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},aye:function aye(){},Zw:function Zw(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},AP:function AP(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.vn$=d
_.cV$=e
_.ap$=f
_.a=null},Y7:function Y7(d,e,f,g,h,i,j){var _=this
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
b28(d,e,f,g,h,i){var x,w=null
if(h==null)x=C.kR
else x=h
return new A.qD(d,new B.JV(e,f,!0,!0,!0,w),g,C.a1,!1,w,w,x,w,i,w,0,w,f,C.k9,C.a0,w,w,C.r,C.aJ,w)},
qD:function qD(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x){var _=this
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
Zv:function Zv(d,e,f){this.f=d
this.d=e
this.a=f}},D
B=c[0]
C=c[2]
A=a.updateHolder(c[8],A)
D=c[10]
A.ayf.prototype={
a94(d){var x=this.c
return d.yA(this.d,x,x)},
k(d){var x=this
return"SliverGridGeometry("+C.b.bn(B.b(["scrollOffset: "+B.j(x.a),"crossAxisOffset: "+B.j(x.b),"mainAxisExtent: "+B.j(x.c),"crossAxisExtent: "+B.j(x.d)],y.x),", ")+")"}}
A.ayg.prototype={}
A.ayh.prototype={
a9g(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.d.fp(d/x)-1)
return 0},
alP(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
I0(d){var x=this,w=x.a,v=C.h.ba(d,w)
return new A.ayf(C.h.ka(d,w)*x.b,x.alP(v*x.c),x.d,x.e)},
a3e(d){var x
if(d===0)return 0
x=this.b
return x*(C.h.ka(d-1,this.a)+1)-(x-this.d)}}
A.aye.prototype={}
A.Zw.prototype={
RD(d){var x=this,w=x.c,v=x.a,u=Math.max(0,d.w-w*(v-1))/v,t=u/x.d
return new A.ayh(v,t+x.b,u+w,t,u,B.l0(d.x))}}
A.AP.prototype={
k(d){return"crossAxisOffset="+B.j(this.w)+"; "+this.adt(0)}}
A.Y7.prototype={
eK(d){if(!(d.b instanceof A.AP))d.b=new A.AP(!1,null,null)},
sa9D(d){var x,w,v=this
if(v.dE===d)return
x=!0
if(B.u(d)===B.u(v.dE)){w=v.dE
if(w.a===d.a)if(w.b===d.b)if(w.c===d.c)x=w.d!==d.d}if(x)v.a_()
v.dE=d},
uO(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
bu(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.v.prototype.ga1.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.dE.RD(a8)
t=u.b
s=t>1e-10?u.a*C.d.ka(w,t):0
r=isFinite(v)?u.a9g(v):a7
if(a6.a7$!=null){q=a6.a2V(s)
a6.qO(q,r!=null?a6.a2W(r):0)}else a6.qO(0,0)
p=u.I0(s)
if(a6.a7$==null)if(!a6.N5(s,p.a)){o=u.a3e(a9.guN())
a6.dy=B.kJ(a7,!1,a7,a7,o,0,0,o,a7)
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
for(;k>=s;--k){i=u.I0(k)
h=i.c
g=a6.a5D(a8.yA(i.d,h,h))
f=g.b
f.toString
t.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
m=Math.max(m,e+h)}if(j==null){h=a6.a7$
h.toString
h.fu(p.a94(a8))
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
break}i=u.I0(k)
e=i.c
a0=a8.yA(i.d,e,e)
a1=j.b
a1.toString
g=h.a(a1).ap$
if(g!=null){a1=g.b
a1.toString
a1=l.a(a1).b
a1.toString
a1=a1!==k}else a1=!0
if(a1){g=a6.a5B(a0,j)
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
a3=d?m:a9.OK(a8,s,t,n,m)
a4=a6.yH(a8,Math.min(x,n),m)
a5=a6.F5(a8,n,m)
a6.dy=B.kJ(a5,a3>a4||x>0||a8.f!==0,a7,a7,a3,a4,0,a3,a7)
if(a3===m)a9.R8=!0
a9.qV()}}
A.qD.prototype={
a2J(d){return new A.Zv(this.rx,this.ry,null)}}
A.Zv.prototype={
aL(d){var x=new A.Y7(this.f,y.v.a(d),B.n(y.e,y.g),0,null,null,B.aj(y.d))
x.aK()
return x},
aN(d,e){e.sa9D(this.f)},
OJ(d,e,f,g,h){var x
this.adu(d,e,f,g,h)
x=this.f.RD(d).a3e(this.d.gve())
return x}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.N,[A.ayf,A.ayg,A.aye])
w(A.ayh,A.ayg)
w(A.Zw,A.aye)
w(A.AP,B.fN)
w(A.Y7,B.n8)
w(A.qD,B.E3)
w(A.Zv,B.nh)})()
B.aaa(b.typeUniverse,JSON.parse('{"AP":{"fN":[],"p9":[],"eo":["C"],"lu":[],"de":[]},"Y7":{"n8":[],"du":[],"ah":["C","fN"],"v":[],"au":[],"ah.1":"fN","ah.0":"C"},"qD":{"aC":[],"f":[]},"Zv":{"nh":[],"aw":[],"f":[]}}'))
var y={d:B.a7("f2"),x:B.a7("D<h>"),g:B.a7("C"),z:B.a7("ng"),t:B.a7("AP"),v:B.a7("wG"),c:B.a7("fN"),e:B.a7("p")};(function constants(){D.iE=new B.t(0.5411764705882353,1,1,1,C.e)
D.lU=new B.af(0,0,0,16)
D.k8=new B.cS(4,null,null,null)})()};
(a=>{a["4wOIpWWqqkdMxF+mUdf9wBcODhQ="]=a.current})($__dart_deferred_initializers__);