((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,A,B,E,D={
b2f(d,e,f){return new D.zX(e,d,null,f.i("zX<0>"))},
FT:function FT(d,e){this.a=d
this.b=e},
kD:function kD(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.$ti=h},
zX:function zX(d,e,f,g){var _=this
_.c=d
_.d=e
_.a=f
_.$ti=g},
Oc:function Oc(d){var _=this
_.d=null
_.e=$
_.c=_.a=null
_.$ti=d},
aLA:function aLA(d,e){this.a=d
this.b=e},
aLz:function aLz(d,e){this.a=d
this.b=e},
aLB:function aLB(d,e){this.a=d
this.b=e},
aLy:function aLy(d,e,f){this.a=d
this.b=e
this.c=f},
bpg(){return new D.Lc(null)},
Lc:function Lc(d){this.a=d},
Qt:function Qt(d,e,f,g,h,i){var _=this
_.d=d
_.e=$
_.f=e
_.x=_.r=1
_.y=0
_.z=!1
_.Q=null
_.as=f
_.at=g
_.ax=!1
_.ay=null
_.CW=_.ch=1
_.cx=0
_.eu$=h
_.bN$=i
_.c=_.a=null},
aVF:function aVF(d,e){this.a=d
this.b=e},
aVD:function aVD(d){this.a=d},
aVE:function aVE(d,e){this.a=d
this.b=e},
aVf:function aVf(d){this.a=d},
aVy:function aVy(d){this.a=d},
aVx:function aVx(d){this.a=d},
aVK:function aVK(d){this.a=d},
aVl:function aVl(d){this.a=d},
aVm:function aVm(d){this.a=d},
aVn:function aVn(d,e){this.a=d
this.b=e},
aVo:function aVo(d){this.a=d},
aVp:function aVp(d,e){this.a=d
this.b=e},
aVq:function aVq(d){this.a=d},
aVr:function aVr(d){this.a=d},
aVs:function aVs(d){this.a=d},
aVt:function aVt(d,e){this.a=d
this.b=e},
aVu:function aVu(d){this.a=d},
aVv:function aVv(d,e){this.a=d
this.b=e},
aVw:function aVw(d){this.a=d},
aVB:function aVB(d){this.a=d},
aVC:function aVC(d){this.a=d},
aVz:function aVz(d){this.a=d},
aVA:function aVA(d){this.a=d},
aVI:function aVI(d){this.a=d},
aVJ:function aVJ(d){this.a=d},
aVk:function aVk(d,e,f){this.a=d
this.b=e
this.c=f},
aVj:function aVj(d,e,f){this.a=d
this.b=e
this.c=f},
aVh:function aVh(d,e){this.a=d
this.b=e},
aVi:function aVi(d,e){this.a=d
this.b=e},
aVg:function aVg(d){this.a=d},
aVc:function aVc(d){this.a=d},
aVb:function aVb(d,e){this.a=d
this.b=e},
aVe:function aVe(d){this.a=d},
aVd:function aVd(d,e){this.a=d
this.b=e},
aVG:function aVG(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
aVH:function aVH(d,e){this.a=d
this.b=e},
a5c:function a5c(d){this.a=d},
Ed:function Ed(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
aXK:function aXK(d){this.a=d},
aXJ:function aXJ(d){this.a=d},
aXL:function aXL(d){this.a=d},
aXI:function aXI(d){this.a=d},
Sd:function Sd(){},
xs:function xs(d,e){this.c=d
this.a=e},
aaB:function aaB(){var _=this
_.d=!1
_.e=$
_.c=_.a=null},
aV9:function aV9(d){this.a=d},
aV8:function aV8(d){this.a=d},
aV5:function aV5(d){this.a=d},
aV7:function aV7(d){this.a=d},
aVa:function aVa(d){this.a=d},
aV6:function aV6(d){this.a=d},
aV4:function aV4(d){this.a=d},
aV3:function aV3(d){this.a=d},
Mw:function Mw(){},
bci(d,e,f,g){var w,v,u,t,s,r,q,p,o,n=null,m=e.length,l="",k=n
if(m!==0){v=0
for(;;){if(!(v<m)){w=0
break}if(e.charCodeAt(v)===64){l=B.c.R(e,0,v)
w=v+1
break}++v}if(w<m&&e.charCodeAt(w)===91){for(u=w,t=-1;u<m;++u){s=e.charCodeAt(u)
if(s===37&&t<0){r=B.c.dO(e,"25",u+1)?u+2:u
t=u
u=r}else if(s===93)break}if(u===m)throw A.d(A.cz("Invalid IPv6 host entry.",e,w))
q=t<0?u:t
A.bba(e,w+1,q);++u
if(u!==m&&e.charCodeAt(u)!==58)throw A.d(A.cz("Invalid end of authority",e,u))}else u=w
for(;u<m;++u)if(e.charCodeAt(u)===58){p=B.c.bc(e,u+1)
k=p.length!==0?A.dZ(p,n):n
break}o=B.c.R(e,w,u)}else o=n
return A.Eg(n,o,n,A.b(f.split("/"),x.s),k,g,d,l)},
afS(){var w=0,v=A.x(x.H)
var $async$afS=A.t(function(d,e){if(d===1)return A.u(e,v)
for(;;)switch(w){case 0:w=2
return A.q(A.qR("signals_page_visited",null),$async$afS)
case 2:return A.v(null,v)}})
return A.w($async$afS,v)},
afR(d,e,f){var w=0,v=A.x(x.H)
var $async$afR=A.t(function(g,h){if(g===1)return A.u(h,v)
for(;;)switch(w){case 0:w=2
return A.q(A.qR("signal_viewed",A.a5(["signal_id",d,"ticker",f,"name",e],x.N,x.X)),$async$afR)
case 2:return A.v(null,v)}})
return A.w($async$afR,v)}},C
J=c[1]
A=c[0]
B=c[2]
E=c[9]
D=a.updateHolder(c[4],D)
C=c[10]
D.FT.prototype={
L(){return"ConnectionState."+this.b}}
D.kD.prototype={
j(d){var w=this
return"AsyncSnapshot("+w.a.j(0)+", "+A.i(w.b)+", "+A.i(w.c)+", "+A.i(w.d)+")"},
k(d,e){var w=this
if(e==null)return!1
if(w===e)return!0
return w.$ti.b(e)&&e.a===w.a&&J.c(e.b,w.b)&&J.c(e.c,w.c)&&e.d==w.d},
gC(d){return A.O(this.a,this.b,this.c,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a)}}
D.zX.prototype={
aa(){return new D.Oc(this.$ti.i("Oc<1>"))}}
D.Oc.prototype={
ap(){var w=this
w.aF()
w.a.toString
w.e=new D.kD(C.rd,null,null,null,w.$ti.i("kD<1>"))
w.WB()},
aK(d){var w,v=this
v.aY(d)
if(d.c===v.a.c)return
if(v.d!=null){v.d=null
w=v.e
w===$&&A.a()
v.e=new D.kD(C.rd,w.b,w.c,w.d,w.$ti)}v.WB()},
J(d){var w,v=this.a
v.toString
w=this.e
w===$&&A.a()
return v.d.$2(d,w)},
l(){this.d=null
this.av()},
WB(){var w,v=this,u=v.a
u.toString
w=v.d=new A.D()
u.c.fM(new D.aLA(v,w),new D.aLB(v,w),x.H)
u=v.e
u===$&&A.a()
if(u.a!==C.mf)v.e=new D.kD(C.jn,u.b,u.c,u.d,u.$ti)}}
D.Lc.prototype={
aa(){var w=x.t
return new D.Qt(new D.Mw(),A.b2R(0,1),A.b([],w),A.b([],w),null,null)}}
D.Qt.prototype={
MZ(d){var w=A.dp(d,!1,x.g).c
if(w==null)return!0
return new A.el(Date.now(),0,!1).HM(w)},
a2Y(d){A.fi(null,!1,new D.aVF(this,d),d,x.z)},
alr(d){var w=null,v=B.d.aA(178.5)
return A.d3(A.aV(A.b([A.h3(B.hX,A.a4(v,B.C.n()>>>16&255,B.C.n()>>>8&255,B.C.n()&255),w,60),B.e_,C.aaE,B.af,new A.aB(C.PW,A.ad("Renew your premium subscription to view "+d,w,w,w,w,A.ck(w,w,A.a4(v,B.e.n()>>>16&255,B.e.n()>>>8&255,B.e.n()&255),w,w,w,w,w,w,w,w,16,w,w,w,w,w,!0,w,w,w,w,w,w,w,w),B.az,w),w),B.e_,A.b7v(C.S5,C.abw,new D.aVf(this),A.all(B.aS,w,C.PS,w))],x.p),B.o,B.b_,B.l),w,w)},
ZH(){var w=this.c.wg(x.U)
if((w==null?null:w.e)!=null){w.e.$1(4)
A.rj(B.ep,new D.aVy(this),x.P)}else this.c.ac(x.q).f.eq(C.a4n)},
a31(d){var w,v,u,t,s,r,q="action_type",p="recharge_credits"
try{w=J.bn(d)
v=A.aE("\\{.*\\}",!0,!1,!1).ek(w)
if(v!=null){s=v.b[0]
s.toString
u=B.a3.fE(0,s,null)
t=J.X(u,"detail")
if(x.f.b(t)&&J.c(J.X(t,q),p))return!0}s=J.lD(w,q)&&J.lD(w,p)
return s}catch(r){return!1}},
ap(){var w,v=this
v.aF()
v.e=A.baB(2,v)
$.ae.rx$.push(new D.aVK(v))
w=v.c
w.toString
A.dp(w,!1,x.g).V(0,v.ga32())},
aBp(){var w=this,v=w.c
if(v==null)return
v=A.dp(v,!1,x.g).f
if((v==null?"":v).length!==0){if(J.fV(w.as))w.nu()
if(J.fV(w.at))w.nv()}},
nu(){var w=0,v=A.x(x.H),u,t=2,s=[],r=[],q=this,p,o,n,m,l
var $async$nu=A.t(function(d,e){if(d===1){s.push(e)
w=t}for(;;)switch(w){case 0:m=q.c
if(m==null){w=1
break}m=A.dp(m,!1,x.g).f
if((m==null?"":m).length===0){q.K(new D.aVl(q))
w=1
break}q.K(new D.aVm(q))
t=4
m=q.c
m.toString
w=7
return A.q(q.d.pX(!0,m,10,q.r),$async$nu)
case 7:p=e
if(q.c==null){r=[1]
w=5
break}q.K(new D.aVn(q,p))
r.push(6)
w=5
break
case 4:t=3
l=s.pop()
o=A.ac(l)
if(q.a31(o)){if(q.c!=null){q.K(new D.aVo(q))
if(q.r===1){m=q.c
m.toString
q.a2Y(m)}}}else{if(q.c==null){r=[1]
w=5
break}q.K(new D.aVp(q,o))}r.push(6)
w=5
break
case 3:r=[2]
case 5:t=2
if(q.c!=null)q.K(new D.aVq(q))
w=r.pop()
break
case 6:case 1:return A.v(u,v)
case 2:return A.u(s.at(-1),v)}})
return A.w($async$nu,v)},
nv(){var w=0,v=A.x(x.H),u,t=2,s=[],r=[],q=this,p,o,n,m,l
var $async$nv=A.t(function(d,e){if(d===1){s.push(e)
w=t}for(;;)switch(w){case 0:m=q.c
if(m==null){w=1
break}m=A.dp(m,!1,x.g).f
if((m==null?"":m).length===0){q.K(new D.aVr(q))
w=1
break}q.K(new D.aVs(q))
t=4
m=q.c
m.toString
w=7
return A.q(q.d.pX(!1,m,10,q.ch),$async$nv)
case 7:p=e
if(q.c==null){r=[1]
w=5
break}q.K(new D.aVt(q,p))
r.push(6)
w=5
break
case 4:t=3
l=s.pop()
o=A.ac(l)
if(q.a31(o)){if(q.c!=null)q.K(new D.aVu(q))}else{if(q.c==null){r=[1]
w=5
break}q.K(new D.aVv(q,o))}r.push(6)
w=5
break
case 3:r=[2]
case 5:t=2
if(q.c!=null)q.K(new D.aVw(q))
w=r.pop()
break
case 6:case 1:return A.v(u,v)
case 2:return A.u(s.at(-1),v)}})
return A.w($async$nv,v)},
avK(){var w=this
w.K(new D.aVB(w))
w.nu()
w.f.wq(0)},
ayw(){var w=this
if(w.r===1)return
w.K(new D.aVC(w))
w.nu()
w.f.wq(0)},
atZ(){var w=this
w.K(new D.aVz(w))
w.nv()
w.f.wq(0)},
au0(){var w=this
if(w.ch===1)return
w.K(new D.aVA(w))
w.nv()
w.f.wq(0)},
l(){var w,v,u=this,t=u.c
t.toString
w=A.dp(t,!1,x.g)
try{J.biX(w,u.ga32())}catch(v){}t=u.e
t===$&&A.a()
t.l()
u.f.l()
u.ajn()},
J(d){var w,v,u,t,s,r,q,p=null,o=A.dp(d,!0,x.g).f
o=o==null?p:o.length!==0
w=A.aW(p,C.ac_,B.n,A.a4(38,C.c4.n()>>>16&255,C.c4.n()>>>8&255,C.c4.n()&255),p,p,p,p,p,C.PJ,p,p,1/0)
v=this.e
v===$&&A.a()
u=x.p
v=A.b([A.aV(A.b([w,A.baz(v,p,p,C.UM,p),A.bP(A.baA(A.b([this.akW(),this.ale()],u),v,p),1)],u),B.o,B.k,B.l)],u)
if(o!==!0){o=A.b2o(8,8)
w=A.a4(89,B.i.n()>>>16&255,B.i.n()>>>8&255,B.i.n()&255)
t=A.a4(140,B.i.n()>>>16&255,B.i.n()>>>8&255,B.i.n()&255)
s=A.aO(20)
r=A.eR(B.fg,1)
q=A.b([new A.d2(0,B.b4,A.a4(102,B.i.n()>>>16&255,B.i.n()>>>8&255,B.i.n()&255),B.j,20)],x.V)
v.push(A.Z1(0,A.j8(B.ap,A.b1s(A.aW(B.V,A.aW(p,A.aV(A.b([C.Sa,B.af,C.abf,B.ab,new A.aB(B.hT,A.ad("Login to view the full trade: chart, theory, and live commentary, plus the AI conviction score and a step-by-step rationale.",p,p,p,p,B.bw,B.az,p),p),B.bg,A.b3(A.b([A.oN(B.jX,C.aaO,new D.aVI(d),A.jd(p,p,B.C,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)),B.bt,A.eI(C.ac6,new D.aVJ(d),p)],u),B.o,B.b_,B.l,0,p)],u),B.o,B.k,B.aa),B.n,p,p,new A.bd(t,p,r,s,q,p,B.v),p,p,p,B.dO,p,p,420),B.n,w,p,p,p,p,p,p,p,p,p),o),B.aU)))}return A.iR(p,B.i,A.fL(B.bc,v,B.t,B.b1,p),p)},
WP(d,e){var w=null
if(d)return B.cz
if(e!=null)return A.d3(new A.aB(B.dO,A.ad("Could not load trades:\n"+e,w,w,w,w,B.F4,B.az,w),w),w,w)
return w},
WU(d){var w=this.c
w.toString
return A.kT(new D.aVk(this,d,this.MZ(w)))},
akW(){var w,v,u,t,s=this,r=s.WP(s.z,s.Q)
if(r!=null)return r
w=s.c
w.toString
v=s.MZ(w)
if(J.fV(s.as)){if(v)return s.alr("active trades")
return C.JG}w=A.bP(s.WU(s.as),1)
u=s.x
t=s.r
return A.aV(A.b([w,B.ab,s.a30(t<u,t>1,t,s.z,s.gavJ(),new D.aVc(s),s.gayv(),u,s.y),B.af],x.p),B.o,B.k,B.l)},
ale(){var w,v,u,t=this,s=t.WP(t.ax,t.ay)
if(s!=null)return s
if(J.fV(t.at))return C.JF
w=A.bP(t.WU(t.at),1)
v=t.CW
u=t.ch
return A.aV(A.b([w,B.ab,t.a30(u<v,u>1,u,t.ax,t.gatY(),new D.aVe(t),t.gau_(),v,t.cx),B.af],x.p),B.o,B.k,B.l)},
a30(d,e,f,g,h,i,j,k,l){var w=null,v=x.p,u=A.b([A.dh(w,w,w,w,w,B.nv,w,w,e&&!g?j:w,w,w,w,w,"Previous list page",w)],v)
B.b.E(u,this.aBq(f,g,i,k))
u.push(A.dh(w,w,w,w,w,B.nu,w,w,d&&!g?h:w,w,w,w,w,"Next list page",w))
return A.b3(A.b([A.bP(A.b3(u,B.o,B.b_,B.l,0,w),1),A.ad("Total trades: "+l,w,w,w,w,C.a8B,w,w),B.kL],v),B.o,B.k,B.l,0,w)},
aBq(d,e,f,g){var w,v,u,t,s=A.b([],x.p),r=new D.aVG(d,s,e,f)
if(g<=7)for(w=1;w<=g;++w)r.$1(w)
else{r.$1(1)
if(d>4)s.push(C.G3)
v=g-1
u=B.h.bX(d-2,2,v)
t=B.h.bX(d+2,2,v)
for(w=u;w<=t;++w)r.$1(w)
if(d<g-3)s.push(C.G3)
r.$1(g)}return s}}
D.a5c.prototype={
J(d){return B.zx}}
D.Ed.prototype={
J(d){var w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=m.c,j=J.a6(k),i=j.h(k,"stock_name"),h=A.i(i==null?"":i)
i=j.h(k,"stock_ticker")
w=A.i(i==null?"":i)
i=j.h(k,"entry_range")
v=A.i(i==null?"-":i)
i=j.h(k,"exit_range")
u=A.i(i==null?"-":i)
k=j.h(k,"_id")
t=k==null?l:J.bn(k)
if(t==null)t=""
s=new D.Mw()
k=A.bU(d,l,x.w).w
j=m.e
if(j&&m.f!=null){i=m.f
i.toString}else i=m.d
r=A.aO(14)
if(k.a.a<600){k=x.p
k=A.aV(A.b([A.j8(C.pZ,A.cD(t.length===0?A.aW(l,C.f7,B.n,B.b8,l,l,l,l,l,l,l,l,l):D.b2f(new D.aXK(m),s.nX(d,t),x.K),180,l),B.aU),new A.aB(B.c1,A.aV(A.b([A.d3(A.ad(h+" ("+w+")",l,l,l,l,B.cO,l,l),l,l),B.ab,A.b3(A.b([A.bP(m.EH("Entry",v),1),E.kM,A.bP(m.EH("Exit",u),1)],k),B.o,B.k,B.l,0,l)],k),B.o,B.b_,B.l),l)],k),B.dJ,B.k,B.aa)}else{k=x.p
k=A.aV(A.b([A.bP(A.j8(C.pZ,t.length===0?A.aW(l,C.f7,B.n,B.b8,l,l,l,l,l,l,l,l,l):D.b2f(new D.aXL(m),s.nX(d,t),x.K),B.aU),3),A.bP(new A.aB(B.c1,A.aV(A.b([A.d3(A.ad(h+" ("+w+")",l,l,l,l,B.cO,l,l),l,l),B.ab,A.b3(A.b([A.bP(m.EH("Entry",v),1),E.kM,A.bP(m.EH("Exit",u),1)],k),B.o,B.k,B.l,0,l)],k),B.o,B.b_,B.l),l),1)],k),B.dJ,B.k,B.l)}q=x.p
r=A.b([A.uM(k,C.fe,l,l,l,new A.c4(r,B.q))],q)
if(j){k=A.aO(14)
j=A.b2o(5,5)
p=A.b([A.a4(153,B.i.n()>>>16&255,B.i.n()>>>8&255,B.i.n()&255),A.a4(204,B.i.n()>>>16&255,B.i.n()>>>8&255,B.i.n()&255)],x.O)
o=A.aO(14)
n=A.eR(A.a4(51,B.e.n()>>>16&255,B.e.n()>>>8&255,B.e.n()&255),0.5)
r.push(A.Z1(0,A.j8(k,A.b1s(A.aW(l,A.d3(A.aV(A.b([A.aW(l,C.RH,B.n,l,l,new A.bd(A.W(d).ax.b.b2(0.3),l,l,l,A.b([new A.d2(1,B.b4,A.a4(B.d.aA(76.5),B.i.n()>>>16&255,B.i.n()>>>8&255,B.i.n()&255),B.o1,8)],x.V),l,B.j0),l,l,l,B.bD,l,l,l),B.bg,A.aW(l,C.abx,B.n,l,l,new A.bd(A.a4(153,B.i.n()>>>16&255,B.i.n()>>>8&255,B.i.n()&255),l,l,A.aO(20),l,l,B.v),l,l,l,B.jy,l,l,l),B.ab,C.abl],q),B.o,B.b_,B.l),l,l),B.n,l,l,new A.bd(l,l,n,o,l,new A.hQ(B.eY,B.iU,B.bh,p,l,l),B.v),l,l,l,l,l,l,l),j),B.aU)))}return new A.aB(B.c1,A.ib(!1,l,!0,A.fL(B.bc,r,B.t,B.b1,l),l,!0,l,l,l,l,l,l,l,l,i,l,l,l,l,l,l,l),l)},
EH(d,e){var w=null,v=A.aO(12)
return A.aW(w,A.b3(A.b([A.ad(d+": ",w,w,w,w,C.a8f,w,w),A.bP(A.ad(e,w,B.ah,w,w,B.cP,w,w),1)],x.p),B.o,B.k,B.l,0,w),B.n,w,w,new A.bd(B.b8,w,w,v,w,w,B.v),w,w,w,C.PB,w,w,w)}}
D.Sd.prototype={
l(){var w=this,v=w.bN$
if(v!=null)v.I(0,w.ghf())
w.bN$=null
w.av()},
bM(){this.ct()
this.cn()
this.hg()}}
D.xs.prototype={
aa(){return new D.aaB()}}
D.aaB.prototype={
ap(){this.aF()
this.e=A.bb4()},
l(){var w=this.e
w===$&&A.a()
w.U$=$.aj()
w.a3$=0
this.av()},
apQ(d){switch(d.toLowerCase()){case"low":return B.aS
case"medium":return C.Zu
case"high":return B.aK
default:return B.za}},
J(b5){var w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8=this,a9=null,b0="stock_name",b1="-",b2="profit_made",b3=J.X(a8.a.c,"_id"),b4=b3==null?a9:J.bn(b3)
if(b4==null)b4=""
b3=A.bU(b5,a9,x.w).w
w=b4.length===0?a8.E9():D.b2f(new D.aV9(a8),new D.Mw().nX(b5,b4),x.K)
v=x.O
u=A.b([C.fe,B.b8],v)
t=A.aO(20)
s=B.d.aA(25.5)
r=A.eR(A.a4(s,B.e.n()>>>16&255,B.e.n()>>>8&255,B.e.n()&255),1)
q=B.d.aA(76.5)
p=x.V
o=A.b([new A.d2(0,B.b4,A.a4(q,B.i.n()>>>16&255,B.i.n()>>>8&255,B.i.n()&255),C.o0,20)],p)
n=A.b([A.a4(q,B.fc.n()>>>16&255,B.fc.n()>>>8&255,B.fc.n()&255),A.a4(51,C.m3.n()>>>16&255,C.m3.n()>>>8&255,C.m3.n()&255)],v)
m=A.a4(s,B.e.n()>>>16&255,B.e.n()>>>8&255,B.e.n()&255)
l=x.p
n=A.aW(a9,A.b3(A.b([A.aW(a9,C.RD,B.n,a9,a9,new A.bd(A.a4(51,B.cm.n()>>>16&255,B.cm.n()>>>8&255,B.cm.n()&255),a9,a9,A.aO(10),a9,a9,B.v),a9,a9,a9,B.c1,a9,a9,a9),B.bt,C.ab4],l),B.o,B.k,B.l,0,a9),B.n,a9,a9,new A.bd(a9,a9,new A.dm(B.q,B.q,new A.aS(m,1,B.r,-1),B.q),C.Hm,a9,new A.hQ(B.ca,B.dC,B.bh,n,a9,a9),B.v),a9,a9,a9,B.dk,a9,a9,a9)
m=J.X(a8.a.c,b0)
m=a8.Ek("Stock Name",A.i(m==null?b1:m),C.QL)
k=J.X(a8.a.c,"stock_ticker")
k=a8.Ek("Ticker",A.i(k==null?b1:k),C.QZ)
j=J.X(a8.a.c,"entry_range")
j=a8.yD("Entry Range",A.i(j==null?b1:j),B.ns,C.Zo)
i=J.X(a8.a.c,"exit_range")
i=a8.yD("Exit Range",A.i(i==null?b1:i),B.jT,C.Zp)
h=J.X(a8.a.c,"stop_loss")
h=a8.yD("Stop loss",A.i(h==null?b1:h),C.Rm,B.ka)
g=J.X(a8.a.c,"risk")
g=A.i(g==null?b1:g)
f=J.X(a8.a.c,"risk")
f=a8.apQ(f==null?"":f)
e=A.h3(C.R7,A.a4(153,B.e.n()>>>16&255,B.e.n()>>>8&255,B.e.n()&255),a9,20)
d=A.ad("Risk",a9,a9,a9,a9,A.ck(a9,a9,A.a4(153,B.e.n()>>>16&255,B.e.n()>>>8&255,B.e.n()&255),a9,a9,a9,a9,a9,a9,a9,a9,13,a9,a9,B.a0,a9,a9,!0,a9,0.5,a9,a9,a9,a9,a9,a9),a9,a9)
a0=A.a4(51,f.n()>>>16&255,f.n()>>>8&255,f.n()&255)
a1=A.aO(8)
a2=A.eR(A.a4(B.d.aA(127.5),f.n()>>>16&255,f.n()>>>8&255,f.n()&255),1)
a1=A.b3(A.b([e,B.bt,A.bP(A.aV(A.b([d,B.oJ,A.aW(a9,A.ad(g,a9,a9,a9,a9,A.ck(a9,a9,f,a9,a9,a9,a9,a9,a9,a9,a9,14,a9,a9,B.ac,a9,a9,!0,a9,a9,a9,a9,a9,a9,a9,a9),a9,a9),B.n,a9,a9,new A.bd(a0,a9,a2,a1,a9,a9,B.v),a9,a9,a9,B.mD,a9,a9,a9)],l),B.I,B.k,B.l),1)],l),B.I,B.k,B.l,0,a9)
a2=J.X(a8.a.c,"conviction_level")
g=a8.yD("Conviction (AI backed)",A.i(a2==null?b1:a2),C.R9,C.Zq)
f=J.X(a8.a.c,"timeframe")
f=a8.Ek("Timeframe",A.i(f==null?b1:f),C.QH)
e=J.X(a8.a.c,"date")
m=A.b([m,k,C.mt,j,i,h,C.mt,new A.aB(E.mz,a1,a9),g,f,a8.Ek("Date",A.i(e==null?b1:e),C.QM)],l)
if(J.X(a8.a.c,b2)!=null){k=A.i(J.X(a8.a.c,b2))
a3=A.eY(k)
a4=a3!=null&&a3>0
j=a4?A.b([A.a4(51,B.aS.n()>>>16&255,B.aS.n()>>>8&255,B.aS.n()&255),A.a4(s,B.aS.n()>>>16&255,B.aS.n()>>>8&255,B.aS.n()&255)],v):A.b([A.a4(51,B.aK.n()>>>16&255,B.aK.n()>>>8&255,B.aK.n()&255),A.a4(s,B.aK.n()>>>16&255,B.aK.n()>>>8&255,B.aK.n()&255)],v)
i=A.aO(12)
h=A.eR(a4?A.a4(q,B.aS.n()>>>16&255,B.aS.n()>>>8&255,B.aS.n()&255):A.a4(q,B.aK.n()>>>16&255,B.aK.n()>>>8&255,B.aK.n()&255),1)
g=a4?C.Rb:C.Ra
g=A.h3(g,a4?B.aS:B.aK,a9,28)
f=A.ad("Profit made",a9,a9,a9,a9,A.ck(a9,a9,A.a4(B.d.aA(178.5),B.e.n()>>>16&255,B.e.n()>>>8&255,B.e.n()&255),a9,a9,a9,a9,a9,a9,a9,a9,13,a9,a9,B.a0,a9,a9,!0,a9,a9,a9,a9,a9,a9,a9,a9),a9,a9)
e=a4?"+":""
B.b.E(m,A.b([C.mt,A.aW(a9,A.b3(A.b([g,B.bt,A.bP(A.aV(A.b([f,B.bX,A.ad(e+k+"%",a9,a9,a9,a9,A.ck(a9,a9,a4?B.aS:B.aK,a9,a9,a9,a9,a9,a9,a9,a9,24,a9,a9,B.ac,a9,a9,!0,a9,a9,a9,a9,a9,a9,a9,a9),a9,a9)],l),B.I,B.k,B.l),1)],l),B.o,B.k,B.l,0,a9),B.n,a9,a9,new A.bd(a9,a9,h,i,a9,new A.hQ(B.ca,B.dC,B.bh,j,a9,a9),B.v),a9,a9,a9,B.at,a9,a9,a9)],l))}a5=A.aW(a9,A.aV(A.b([n,new A.aB(B.dO,A.aV(m,B.I,B.k,B.l),a9)],l),B.I,B.k,B.l),B.n,a9,a9,new A.bd(a9,a9,r,t,o,new A.hQ(B.cb,C.ht,B.bh,u,a9,a9),B.v),a9,a9,a9,a9,a9,a9,a9)
u=A.b([B.b8,C.fe],v)
t=A.aO(20)
r=A.eR(A.a4(q,C.c4.n()>>>16&255,C.c4.n()>>>8&255,C.c4.n()&255),1)
o=A.b([new A.d2(0,B.b4,A.a4(s,C.c4.n()>>>16&255,C.c4.n()>>>8&255,C.c4.n()&255),C.zn,20)],p)
n=A.b([C.r5,C.ra],v)
n=A.b3(A.b([A.aW(a9,C.Rr,B.n,a9,a9,new A.bd(a9,a9,a9,A.aO(12),A.b([new A.d2(0,B.b4,A.a4(q,C.c4.n()>>>16&255,C.c4.n()>>>8&255,C.c4.n()&255),B.kf,8)],p),new A.hQ(B.ca,B.dC,B.bh,n,a9,a9),B.v),a9,a9,a9,C.ry,a9,a9,a9),B.bt,C.abq],l),B.o,B.k,B.l,0,a9)
m=A.a4(q,B.i.n()>>>16&255,B.i.n()>>>8&255,B.i.n()&255)
k=A.aO(12)
j=A.eR(A.a4(13,B.e.n()>>>16&255,B.e.n()>>>8&255,B.e.n()&255),1)
i=J.X(a8.a.c,"theory")
a6=A.aW(a9,new A.aB(B.dO,A.aV(A.b([n,B.bg,A.aW(a9,A.ad(A.i(i==null?b1:i),a9,a9,a9,a9,C.Fa,a9,a9),B.n,a9,a9,new A.bd(m,a9,j,k,a9,a9,B.v),a9,a9,a9,B.at,a9,a9,a9)],l),B.I,B.k,B.l),a9),B.n,a9,a9,new A.bd(a9,a9,r,t,o,new A.hQ(B.cb,C.ht,B.bh,u,a9,a9),B.v),a9,a9,C.Pv,a9,a9,a9,a9)
u=A.b([B.b8,C.fe],v)
t=A.aO(20)
r=A.eR(A.a4(q,C.fI.n()>>>16&255,C.fI.n()>>>8&255,C.fI.n()&255),1)
s=A.b([new A.d2(0,B.b4,A.a4(s,C.fI.n()>>>16&255,C.fI.n()>>>8&255,C.fI.n()&255),C.zn,20)],p)
v=A.b([B.fc,C.K4],v)
v=A.b3(A.b([A.aW(a9,C.Rv,B.n,a9,a9,new A.bd(a9,a9,a9,A.aO(12),A.b([new A.d2(0,B.b4,A.a4(q,B.cm.n()>>>16&255,B.cm.n()>>>8&255,B.cm.n()&255),B.kf,8)],p),new A.hQ(B.ca,B.dC,B.bh,v,a9,a9),B.v),a9,a9,a9,C.ry,a9,a9,a9),B.bt,C.aaS],l),B.o,B.k,B.l,0,a9)
q=A.a4(q,B.i.n()>>>16&255,B.i.n()>>>8&255,B.i.n()&255)
o=A.aO(12)
n=A.eR(A.a4(13,B.e.n()>>>16&255,B.e.n()>>>8&255,B.e.n()&255),1)
m=J.X(a8.a.c,"live_commentary")
a7=A.aW(a9,new A.aB(B.dO,A.aV(A.b([v,B.bg,A.aW(a9,A.ad(A.i(m==null?b1:m),a9,a9,a9,a9,C.Fa,a9,a9),B.n,a9,a9,new A.bd(q,a9,n,o,a9,a9,B.v),a9,a9,a9,B.at,a9,a9,a9)],l),B.I,B.k,B.l),a9),B.n,a9,a9,new A.bd(a9,a9,r,t,s,new A.hQ(B.cb,C.ht,B.bh,u,a9,a9),B.v),a9,a9,C.mA,a9,a9,a9,a9)
v=J.X(a8.a.c,b0)
v=A.ad(A.i(v==null?"Trade Details":v),a9,B.ah,a9,a9,B.h8,a9,a9)
u=A.b([],l)
if(a8.d)u.push(A.dh(a9,a9,a9,a9,a9,B.S_,a9,a9,new D.aVa(a8),a9,a9,a9,a9,"Exit full screen",a9))
t=a8.d
s=t?0:2
r=t?B.i:C.fe
v=A.on(u,!t,r,s,a9,v,a9)
if(a8.d)b3=w
else{if(b3.a.a>700){b3=A.aO(20)
p=A.b([new A.d2(0,B.b4,A.a4(102,B.i.n()>>>16&255,B.i.n()>>>8&255,B.i.n()&255),C.o0,20)],p)
l=A.b3(A.b([A.bP(A.aV(A.b([A.aW(a9,new A.uB(1.7777777777777777,A.j8(A.aO(20),w,B.aU),a9),B.n,a9,a9,new A.bd(a9,a9,a9,b3,p,a9,B.v),a9,a9,a9,a9,a9,a9,a9),a6,a7],l),B.I,B.k,B.l),3),C.a45,A.bP(a5,2)],l),B.I,B.k,B.l,0,a9)
b3=l}else{b3=A.aO(20)
p=A.b([new A.d2(0,B.b4,A.a4(102,B.i.n()>>>16&255,B.i.n()>>>8&255,B.i.n()&255),C.o0,20)],p)
l=A.aV(A.b([A.aW(a9,new A.uB(1.7777777777777777,A.j8(A.aO(20),w,B.aU),a9),B.n,a9,a9,new A.bd(a9,a9,a9,b3,p,a9,B.v),a9,a9,C.mA,a9,a9,a9,a9),A.aW(a9,a5,B.n,a9,a9,a9,a9,a9,C.mA,a9,a9,a9,a9),a6,a7],l),B.o,B.k,B.l)
b3=l}b3=A.jy(new A.aB(B.at,b3,a9),a9,B.Y,a9,a9,B.W)}return A.iR(v,C.K7,b3,a9)},
ala(d){var w,v,u=null,t=this.e
t===$&&A.a()
t=A.ji(u,A.b8a(B.K,A.aW(u,A.d3(A.WQ(d,new D.aV3(this),B.lG,u,u),u,u),B.n,B.i,u,u,u,u,u,u,u,u,u),!0,4,0.5,!0,!0,t),B.Y,!1,u,new D.aV4(this),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,!1,B.bF)
w=A.b([A.a4(204,B.i.n()>>>16&255,B.i.n()>>>8&255,B.i.n()&255),A.a4(153,B.i.n()>>>16&255,B.i.n()>>>8&255,B.i.n()&255)],x.O)
v=A.aO(24)
return A.fL(B.bc,A.b([t,A.l5(24,A.d3(A.aW(u,C.aaF,B.n,u,u,new A.bd(u,u,A.eR(A.a4(51,B.e.n()>>>16&255,B.e.n()>>>8&255,B.e.n()&255),1),v,u,new A.hQ(B.ca,B.dC,B.bh,w,u,u),B.v),u,u,u,B.mG,u,u,u),u,u),u,u,0,0,u,u)],x.p),B.t,B.b1,u)},
E9(){var w=null,v=A.b([B.b8,C.fe],x.O)
return A.aW(w,A.d3(A.aV(A.b([A.h3(C.Rh,A.a4(B.d.aA(76.5),B.e.n()>>>16&255,B.e.n()>>>8&255,B.e.n()&255),w,80),B.bg,A.ad("No chart available",w,w,w,w,A.ck(w,w,A.a4(B.d.aA(127.5),B.e.n()>>>16&255,B.e.n()>>>8&255,B.e.n()&255),w,w,w,w,w,w,w,w,16,w,w,w,w,w,!0,w,w,w,w,w,w,w,w),w,w)],x.p),B.o,B.b_,B.l),w,w),B.n,w,w,new A.bd(w,w,w,w,w,new A.hQ(B.cb,C.ht,B.bh,v,w,w),B.v),w,w,w,w,w,w,w)},
yD(d,e,f,g){var w=null,v=A.h3(f,A.a4(153,B.e.n()>>>16&255,B.e.n()>>>8&255,B.e.n()&255),w,20),u=A.ad(d,w,w,w,w,A.ck(w,w,A.a4(153,B.e.n()>>>16&255,B.e.n()>>>8&255,B.e.n()&255),w,w,w,w,w,w,w,w,13,w,w,B.a0,w,w,!0,w,0.5,w,w,w,w,w,w),w,w),t=x.p
return new A.aB(E.mz,A.b3(A.b([v,B.bt,A.bP(A.aV(A.b([u,B.bX,A.ad(e,w,w,w,w,A.ck(w,w,g==null?B.e:g,w,w,w,w,w,w,w,w,16,w,w,B.bR,w,w,!0,w,w,w,w,w,w,w,w),w,w)],t),B.I,B.k,B.l),1)],t),B.I,B.k,B.l,0,w),w)},
Ek(d,e,f){return this.yD(d,e,f,null)}}
D.Mw.prototype={
nX(d,e){return this.aJe(d,e)},
aJe(d,e){var w=0,v=A.x(x.K),u,t=2,s=[],r,q,p,o,n,m,l,k,j,i
var $async$nX=A.t(function(f,g){if(f===1){s.push(g)
w=t}for(;;)switch(w){case 0:t=4
if($.b3l.am(0,e)){m=$.b3l.h(0,e)
m.toString
u=m
w=1
break}r=A.dp(d,!1,x.g)
w=7
return A.q(r.oF(),$async$nX)
case 7:l=g
q=l==null?r.f:l
if(q==null||q.length===0){m=A.c3("Authentication token not found")
throw A.d(m)}p=D.bci("https",y.c,"/api/v1/trade/get-trade-image/"+e,null)
m=x.N
w=8
return A.q(A.mO(p,A.a5(["Authorization","Bearer "+q],m,m)),$async$nX)
case 8:o=g
w=o.b===401?9:10
break
case 9:w=11
return A.q(r.oF(),$async$nX)
case 11:n=g
k=n
w=J.ba(k==null?"":k)!==0?12:13
break
case 12:w=14
return A.q(A.mO(p,A.a5(["Authorization","Bearer "+A.i(n)],m,m)),$async$nX)
case 14:o=g
case 13:case 10:if(o.b===200){$.b3l.m(0,e,o.w)
m=o.w
u=m
w=1
break}else{m=A.c3("Image fetch failed ("+o.b+"): "+J.b19(o))
throw A.d(m)}t=2
w=6
break
case 4:t=3
i=s.pop()
u=null
w=1
break
w=6
break
case 3:w=2
break
case 6:case 1:return A.v(u,v)
case 2:return A.u(s.at(-1),v)}})
return A.w($async$nX,v)},
pX(d,e,f,g){return this.aJf(d,e,f,g)},
aJf(d,a0,a1,a2){var w=0,v=A.x(x.E),u,t=2,s=[],r,q,p,o,n,m,l,k,j,i,h,g,f,e
var $async$pX=A.t(function(a3,a4){if(a3===1){s.push(a4)
w=t}for(;;)switch(w){case 0:t=4
r=A.dp(a0,!1,x.g)
w=7
return A.q(r.oF(),$async$pX)
case 7:j=a4
q=j==null?r.f:j
if(q==null||q.length===0){i=A.c3("Authentication token not found")
throw A.d(i)}i=x.N
p=D.bci("https",y.c,"/api/v1/trade/get-trades",A.a5(["active",String(d),"page",""+a2,"limit",""+a1],i,x.z))
w=8
return A.q(A.mO(p,A.a5(["Accept","application/json","Authorization","Bearer "+q],i,i)),$async$pX)
case 8:o=a4
w=o.b===401?9:10
break
case 9:w=11
return A.q(r.oF(),$async$pX)
case 11:n=a4
h=n
w=J.ba(h==null?"":h)!==0?12:13
break
case 12:w=14
return A.q(A.mO(p,A.a5(["Accept","application/json","Authorization","Bearer "+A.i(n)],i,i)),$async$pX)
case 14:o=a4
case 13:case 10:if(o.b===200){i=o
h=x.a
m=h.a(B.a3.fE(0,A.fC(A.fA(i.e)).cl(0,i.w),null))
g=x.L.a(J.X(m,"data"))
l=g==null?[]:g
i=A.d4(l,!0,h)
u=i
w=1
break}else{i=A.c3("GET "+A.i(p)+" failed ("+o.b+"): "+J.b19(o))
throw A.d(i)}t=2
w=6
break
case 4:t=3
e=s.pop()
k=A.ac(e)
i=A.c3("Error fetching trades: "+A.i(k))
throw A.d(i)
w=6
break
case 3:w=2
break
case 6:case 1:return A.v(u,v)
case 2:return A.u(s.at(-1),v)}})
return A.w($async$pX,v)}}
var z=a.updateTypes(["~()","f(Q,kD<li?>)","Ed(Q,p)","xs(Q)"])
D.aLA.prototype={
$1(d){var w=this.a
if(w.d===this.b)w.K(new D.aLz(w,d))},
$S(){return this.a.$ti.i("bg(1)")}}
D.aLz.prototype={
$0(){var w=this.a
w.e=new D.kD(C.mf,this.b,null,null,w.$ti.i("kD<1>"))},
$S:0}
D.aLB.prototype={
$2(d,e){var w=this.a
if(w.d===this.b)w.K(new D.aLy(w,d,e))},
$S:37}
D.aLy.prototype={
$0(){var w=this.a
w.e=new D.kD(C.mf,null,this.b,this.c,w.$ti.i("kD<1>"))},
$S:0}
D.aVF.prototype={
$1(d){var w=null,v=this.b,u=x.p,t=A.aV(A.b([A.h3(B.hX,A.W(v).ax.b,w,48),B.bg,C.aaC,B.ab,C.aaK],u),B.o,B.k,B.aa)
return A.iE(A.b([A.eI(C.abX,new D.aVD(v),w),A.b7u(C.abZ,new D.aVE(this.a,v),A.all(B.C,w,w,w))],u),B.D,w,t,new A.c4(A.aO(16),B.q),C.abp)},
$S:31}
D.aVD.prototype={
$0(){var w=this.a
A.bO(w,!1).cC(null)
w.ac(x.q).f.eq(C.a4m)},
$S:0}
D.aVE.prototype={
$0(){A.bO(this.b,!1).cC(null)
this.a.ZH()},
$S:0}
D.aVf.prototype={
$0(){return this.a.ZH()},
$S:0}
D.aVy.prototype={
$0(){var w=this.a,v=w.c
if(v==null)return
A.dp(v,!1,x.g).pY("https://tradeideaservice-production.up.railway.app").bp(new D.aVx(w),x.P)},
$S:16}
D.aVx.prototype={
$1(d){var w=this.a,v=w.c
v.toString
if(!w.MZ(v)){w.nu()
w.nv()}},
$S:33}
D.aVK.prototype={
$1(d){var w,v=this.a,u=v.c
u.toString
u=A.dp(u,!1,x.g).f
if((u==null?"":u).length!==0){v.nu()
v.nv()}try{D.afS()}catch(w){}},
$S:3}
D.aVl.prototype={
$0(){var w=this.a
w.z=!1
w.Q=null
w.as=A.b([],x.t)
w.x=1
w.y=0},
$S:0}
D.aVm.prototype={
$0(){var w=this.a
w.z=!0
w.Q=null},
$S:0}
D.aVn.prototype={
$0(){var w=this.a,v=w.as=this.b,u=J.a6(v)
if(u.gB(v)<10&&w.r===1){w.y=u.gB(v)
w.x=1}else{w.y=(w.r-1)*10+u.gB(v)
v=u.gB(v)
u=w.r
w.x=v<10?u:u+1}},
$S:0}
D.aVo.prototype={
$0(){var w=this.a
w.as=A.b([],x.t)
w.Q=null},
$S:0}
D.aVp.prototype={
$0(){return this.a.Q=J.bn(this.b)},
$S:0}
D.aVq.prototype={
$0(){return this.a.z=!1},
$S:0}
D.aVr.prototype={
$0(){var w=this.a
w.ax=!1
w.ay=null
w.at=A.b([],x.t)
w.CW=1
w.cx=0},
$S:0}
D.aVs.prototype={
$0(){var w=this.a
w.ax=!0
w.ay=null},
$S:0}
D.aVt.prototype={
$0(){var w=this.a,v=w.at=this.b,u=J.a6(v)
if(u.gB(v)<10&&w.ch===1){w.cx=u.gB(v)
w.CW=1}else{w.cx=(w.ch-1)*10+u.gB(v)
v=u.gB(v)
u=w.ch
w.CW=v<10?u:u+1}},
$S:0}
D.aVu.prototype={
$0(){var w=this.a
w.at=A.b([],x.t)
w.ay=null},
$S:0}
D.aVv.prototype={
$0(){return this.a.ay=J.bn(this.b)},
$S:0}
D.aVw.prototype={
$0(){return this.a.ax=!1},
$S:0}
D.aVB.prototype={
$0(){return++this.a.r},
$S:0}
D.aVC.prototype={
$0(){return--this.a.r},
$S:0}
D.aVz.prototype={
$0(){return++this.a.ch},
$S:0}
D.aVA.prototype={
$0(){return--this.a.ch},
$S:0}
D.aVI.prototype={
$0(){A.fc(this.a,x.X).e.xw()},
$S:0}
D.aVJ.prototype={
$0(){A.bO(this.a,!1).cC(null)
return null},
$S:0}
D.aVk.prototype={
$2(d,e){var w,v,u=e.b
if(u<600){w=1
v=1.2}else if(u<900){w=2
v=1}else{w=3
v=0.8}u=this.b
return A.b2h(new A.Ll(w,12,12,v),new D.aVj(this.a,u,this.c),J.ba(u),B.bD,null,!1)},
$S:161}
D.aVj.prototype={
$2(d,e){var w=J.X(this.b,e),v=this.c,u=v?new D.aVh(this.a,d):null
return new D.Ed(w,new D.aVi(w,d),v,u,null)},
$S:z+2}
D.aVh.prototype={
$0(){return this.a.a2Y(this.b)},
$S:0}
D.aVi.prototype={
$0(){var w,v,u,t,s,r,q,p,o,n,m=null
try{t=this.a
s=J.a6(t)
r=s.h(t,"_id")
q=r==null?m:J.bn(r)
w=q==null?"":q
r=s.h(t,"stock_ticker")
p=r==null?m:J.bn(r)
v=p==null?"":p
t=s.h(t,"stock_name")
o=t==null?m:J.bn(t)
u=o==null?"":o
if(J.ba(w)!==0)D.afR(w,u,v)}catch(n){}A.bO(this.b,!1).m2(A.b2D(new D.aVg(this.a),m,x.z))},
$S:0}
D.aVg.prototype={
$1(d){return new D.xs(this.a,null)},
$S:z+3}
D.aVc.prototype={
$1(d){var w=this.a
w.K(new D.aVb(w,d))
w.nu()},
$S:12}
D.aVb.prototype={
$0(){return this.a.r=this.b},
$S:0}
D.aVe.prototype={
$1(d){var w=this.a
w.K(new D.aVd(w,d))
w.nv()},
$S:12}
D.aVd.prototype={
$0(){return this.a.ch=this.b},
$S:0}
D.aVG.prototype={
$1(d){var w,v=this,u=null,t=d===v.a,s=t?B.C:B.D
s=A.jd(u,u,s,u,u,u,u,u,u,B.e,u,B.Em,B.K,u,u,u,u,u,u,u)
w=!v.c&&!t?new D.aVH(v.d,d):u
v.b.push(new A.aB(B.mH,A.hH(A.ad(""+d,u,u,u,u,u,u,u),w,s),u))},
$S:12}
D.aVH.prototype={
$0(){return this.a.$1(this.b)},
$S:0}
D.aXK.prototype={
$2(d,e){var w,v=null
if(e.a===C.jn)return B.cz
if(e.c!=null||e.b==null)return A.aW(v,C.f7,B.n,B.b8,v,v,v,v,v,v,v,v,v)
w=e.b
w.toString
return A.WQ(w,new D.aXJ(this.a),B.hw,v,v)},
$S:z+1}
D.aXJ.prototype={
$3(d,e,f){var w=null
return A.aW(w,C.f7,B.n,B.b8,w,w,w,w,w,w,w,w,w)},
$S:87}
D.aXL.prototype={
$2(d,e){var w,v=null
if(e.a===C.jn)return B.cz
if(e.c!=null||e.b==null)return A.aW(v,C.f7,B.n,B.b8,v,v,v,v,v,v,v,v,v)
w=e.b
w.toString
return A.WQ(w,new D.aXI(this.a),B.hw,v,v)},
$S:z+1}
D.aXI.prototype={
$3(d,e,f){var w=null
return A.aW(w,C.f7,B.n,B.b8,w,w,w,w,w,w,w,w,w)},
$S:87}
D.aV9.prototype={
$2(d,e){var w,v,u,t,s,r=null
if(e.a===C.jn)return B.cz
if(e.c!=null||e.b==null)return this.a.E9()
w=this.a
v=e.b
if(w.d)w=w.ala(v==null?x.D.a(v):v)
else{if(v==null)v=x.D.a(v)
v=A.WQ(v,new D.aV7(w),B.lG,1/0,1/0)
u=A.b([A.a4(B.d.aA(178.5),B.i.n()>>>16&255,B.i.n()>>>8&255,B.i.n()&255),A.a4(B.d.aA(127.5),B.i.n()>>>16&255,B.i.n()>>>8&255,B.i.n()&255)],x.O)
t=A.aO(12)
s=A.eR(A.a4(51,B.e.n()>>>16&255,B.e.n()>>>8&255,B.e.n()&255),1)
w=A.ji(r,A.fL(C.ht,A.b([v,A.l5(12,A.aW(r,A.b3(C.UK,B.o,B.k,B.aa,0,r),B.n,r,r,new A.bd(r,r,s,t,r,new A.hQ(B.ca,B.dC,B.bh,u,r,r),B.v),r,r,r,B.dN,r,r,r),r,r,r,12,r,r)],x.p),B.t,B.b1,r),B.Y,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,new D.aV8(w),r,r,r,r,r,r,!1,B.bF)}return w},
$S:z+1}
D.aV8.prototype={
$0(){var w=this.a
w.K(new D.aV5(w))},
$S:0}
D.aV5.prototype={
$0(){return this.a.d=!0},
$S:0}
D.aV7.prototype={
$3(d,e,f){return this.a.E9()},
$S:87}
D.aVa.prototype={
$0(){var w=this.a
return w.K(new D.aV6(w))},
$S:0}
D.aV6.prototype={
$0(){return this.a.d=!1},
$S:0}
D.aV4.prototype={
$0(){var w,v=this.a.e
v===$&&A.a()
w=new A.b5(new Float64Array(16))
w.dq()
v.sq(0,w)},
$S:0}
D.aV3.prototype={
$3(d,e,f){return this.a.E9()},
$S:87};(function aliases(){var w=D.Sd.prototype
w.ajn=w.l})();(function installTearOffs(){var w=a._instance_0u
var v
w(v=D.Qt.prototype,"ga32","aBp",0)
w(v,"gavJ","avK",0)
w(v,"gayv","ayw",0)
w(v,"gatY","atZ",0)
w(v,"gau_","au0",0)})();(function inheritance(){var w=a.mixinHard,v=a.inherit,u=a.inheritMany
v(D.FT,A.NX)
u(A.D,[D.kD,D.Mw])
u(A.V,[D.zX,D.Lc,D.xs])
u(A.a3,[D.Oc,D.Sd,D.aaB])
u(A.lN,[D.aLA,D.aVF,D.aVx,D.aVK,D.aVg,D.aVc,D.aVe,D.aVG,D.aXJ,D.aXI,D.aV7,D.aV3])
u(A.uR,[D.aLz,D.aLy,D.aVD,D.aVE,D.aVf,D.aVy,D.aVl,D.aVm,D.aVn,D.aVo,D.aVp,D.aVq,D.aVr,D.aVs,D.aVt,D.aVu,D.aVv,D.aVw,D.aVB,D.aVC,D.aVz,D.aVA,D.aVI,D.aVJ,D.aVh,D.aVi,D.aVb,D.aVd,D.aVH,D.aV8,D.aV5,D.aVa,D.aV6,D.aV4])
u(A.uS,[D.aLB,D.aVk,D.aVj,D.aXK,D.aXL,D.aV9])
v(D.Qt,D.Sd)
u(A.aG,[D.a5c,D.Ed])
w(D.Sd,A.fJ)})()
A.aXV(b.typeUniverse,JSON.parse('{"zX":{"V":[],"f":[]},"Oc":{"a3":["zX<1>"]},"Lc":{"V":[],"f":[]},"Ed":{"aG":[],"f":[]},"Qt":{"a3":["Lc"]},"a5c":{"aG":[],"f":[]},"xs":{"V":[],"f":[]},"aaB":{"a3":["xs"]}}'))
var y={c:"tradeideaservice-production.up.railway.app"}
var x=(function rtii(){var w=A.aa
return{g:w("op"),m:w("cY<p,z>"),V:w("E<d2>"),O:w("E<z>"),t:w("E<as<h,@>>"),s:w("E<h>"),p:w("E<f>"),E:w("G<as<h,@>>"),U:w("w2"),a:w("as<h,@>"),f:w("as<@,@>"),w:w("kX"),P:w("bg"),N:w("h"),D:w("li"),q:w("yi"),z:w("@"),L:w("G<@>?"),X:w("D?"),K:w("li?"),H:w("~")}})();(function constants(){var w=a.makeConstList
C.ht=new A.f4(1,1)
C.De=new A.aY(20,20)
C.Hm=new A.d1(C.De,C.De,B.B,B.B)
C.Db=new A.aY(14,14)
C.pZ=new A.d1(C.Db,C.Db,B.B,B.B)
C.abn=new A.aw("No inactive trades right now.",null,B.bw,null,null,null,null,null,null,null,null)
C.JF=new A.fY(B.V,null,null,C.abn,null)
C.aaZ=new A.aw("No active trades right now.",null,B.bw,null,null,null,null,null,null,null,null)
C.JG=new A.fY(B.V,null,null,C.aaZ,null)
C.QX=new A.bC(58164,"MaterialIcons",!1)
C.Rw=new A.bA(C.QX,48,B.dH,null,null)
C.f7=new A.fY(B.V,null,null,C.Rw,null)
C.K4=new A.z(1,0,0.6745098039215687,0.7568627450980392,B.f)
C.K7=new A.z(1,0.07058823529411765,0.07058823529411765,0.07058823529411765,B.f)
C.m3=new A.z(1,0.5568627450980392,0.1411764705882353,0.6666666666666666,B.f)
C.r5=new A.z(1,1,0.7019607843137254,0,B.f)
C.fe=new A.z(1,0.11764705882352941,0.11764705882352941,0.11764705882352941,B.f)
C.ra=new A.z(1,0.984313725490196,0.5490196078431373,0,B.f)
C.rd=new D.FT(0,"none")
C.jn=new D.FT(1,"waiting")
C.mf=new D.FT(3,"done")
C.mt=new A.r4(32,null,null,null,null,B.bQ,null)
C.mA=new A.ah(0,0,0,20)
C.Pv=new A.ah(0,20,0,20)
C.ry=new A.ah(10,10,10,10)
C.PB=new A.ah(10,8,10,8)
C.PJ=new A.ah(16,10,16,10)
C.PS=new A.ah(24,12,24,12)
C.PW=new A.ah(40,0,40,0)
C.QH=new A.bC(57402,"MaterialIcons",!1)
C.QL=new A.bC(57627,"MaterialIcons",!1)
C.QM=new A.bC(57634,"MaterialIcons",!1)
C.QZ=new A.bC(58208,"MaterialIcons",!0)
C.R7=new A.bC(58774,"MaterialIcons",!1)
C.R9=new A.bC(58873,"MaterialIcons",!1)
C.Ra=new A.bC(59005,"MaterialIcons",!0)
C.Rb=new A.bC(59007,"MaterialIcons",!0)
C.Rh=new A.bC(61738,"MaterialIcons",!1)
C.Rm=new A.bC(983712,"MaterialIcons",!1)
C.R2=new A.bC(58607,"MaterialIcons",!1)
C.Rr=new A.bA(C.R2,22,B.e,null,null)
C.QU=new A.bC(58051,"MaterialIcons",!1)
C.Rv=new A.bA(C.QU,22,B.e,null,null)
C.R8=new A.bC(58783,"MaterialIcons",!0)
C.RD=new A.bA(C.R8,24,B.cm,null,null)
C.RH=new A.bA(B.hX,32,B.e,null,null)
C.Rj=new A.bC(61917,"MaterialIcons",!1)
C.S5=new A.bA(C.Rj,null,null,null,null)
C.Ri=new A.bC(61746,"MaterialIcons",!1)
C.Sa=new A.bA(C.Ri,48,B.e,null,null)
C.Re=new A.bC(59133,"MaterialIcons",!1)
C.S1=new A.bA(C.Re,18,B.e,null,null)
C.aaf=new A.r(!0,B.e,null,null,null,null,13,B.a0,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
C.abT=new A.aw("View Full",null,C.aaf,null,null,null,null,null,null,null,null)
C.UK=w([C.S1,B.kN,C.abT],x.p)
C.a5b=new A.pS("Active",null,null)
C.a5d=new A.pS("Inactive",null,null)
C.UM=w([C.a5b,C.a5d],x.p)
C.NE=new A.z(1,0.7254901960784313,0.9647058823529412,0.792156862745098,B.f)
C.Nu=new A.z(1,0.4117647058823529,0.9411764705882353,0.6823529411764706,B.f)
C.MF=new A.z(1,0,0.9019607843137255,0.4627450980392157,B.f)
C.Nt=new A.z(1,0,0.7843137254901961,0.3254901960784314,B.f)
C.YP=new A.cY([100,C.NE,200,C.Nu,400,C.MF,700,C.Nt],x.m)
C.Zo=new A.w6(C.YP,1,0.4117647058823529,0.9411764705882353,0.6823529411764706,B.f)
C.Nf=new A.z(1,1,0.8196078431372549,0.5019607843137255,B.f)
C.NU=new A.z(1,1,0.6705882352941176,0.25098039215686274,B.f)
C.K8=new A.z(1,1,0.5686274509803921,0,B.f)
C.Ml=new A.z(1,1,0.42745098039215684,0,B.f)
C.YQ=new A.cY([100,C.Nf,200,C.NU,400,C.K8,700,C.Ml],x.m)
C.Zp=new A.w6(C.YQ,1,1,0.6705882352941176,0.25098039215686274,B.f)
C.N4=new A.z(1,1,0.8980392156862745,0.4980392156862745,B.f)
C.N8=new A.z(1,1,0.8431372549019608,0.25098039215686274,B.f)
C.ME=new A.z(1,1,0.7686274509803922,0,B.f)
C.NH=new A.z(1,1,0.6705882352941176,0,B.f)
C.YR=new A.cY([100,C.N4,200,C.N8,400,C.ME,700,C.NH],x.m)
C.Zq=new A.w6(C.YR,1,1,0.8431372549019608,0.25098039215686274,B.f)
C.MN=new A.z(1,1,0.9529411764705882,0.8784313725490196,B.f)
C.Nw=new A.z(1,1,0.8784313725490196,0.6980392156862745,B.f)
C.O0=new A.z(1,1,0.8,0.5019607843137255,B.f)
C.K5=new A.z(1,1,0.7176470588235294,0.30196078431372547,B.f)
C.MZ=new A.z(1,1,0.6549019607843137,0.14901960784313725,B.f)
C.Nm=new A.z(1,1,0.596078431372549,0,B.f)
C.MW=new A.z(1,0.9607843137254902,0.48627450980392156,0,B.f)
C.NB=new A.z(1,0.9372549019607843,0.4235294117647059,0,B.f)
C.Mp=new A.z(1,0.9019607843137255,0.3176470588235294,0,B.f)
C.Zb=new A.cY([50,C.MN,100,C.Nw,200,C.O0,300,C.K5,400,C.MZ,500,C.Nm,600,C.ra,700,C.MW,800,C.NB,900,C.Mp],x.m)
C.Zu=new A.kW(C.Zb,1,1,0.596078431372549,0,B.f)
C.ND=new A.z(1,0.8823529411764706,0.9607843137254902,0.996078431372549,B.f)
C.NM=new A.z(1,0.7019607843137254,0.8980392156862745,0.9882352941176471,B.f)
C.MG=new A.z(1,0.5058823529411764,0.8313725490196079,0.9803921568627451,B.f)
C.NO=new A.z(1,0.30980392156862746,0.7647058823529411,0.9686274509803922,B.f)
C.Nv=new A.z(1,0.1607843137254902,0.7137254901960784,0.9647058823529412,B.f)
C.Mg=new A.z(1,0.011764705882352941,0.6627450980392157,0.9568627450980393,B.f)
C.MK=new A.z(1,0.011764705882352941,0.6078431372549019,0.8980392156862745,B.f)
C.Mw=new A.z(1,0.00784313725490196,0.5333333333333333,0.8196078431372549,B.f)
C.NG=new A.z(1,0.00784313725490196,0.4666666666666667,0.7411764705882353,B.f)
C.Nn=new A.z(1,0.00392156862745098,0.3411764705882353,0.6078431372549019,B.f)
C.Zc=new A.cY([50,C.ND,100,C.NM,200,C.MG,300,C.NO,400,C.Nv,500,C.Mg,600,C.MK,700,C.Mw,800,C.NG,900,C.Nn],x.m)
C.fI=new A.kW(C.Zc,1,0.011764705882352941,0.6627450980392157,0.9568627450980393,B.f)
C.K6=new A.z(1,1,0.9725490196078431,0.8823529411764706,B.f)
C.Nh=new A.z(1,1,0.9254901960784314,0.7019607843137254,B.f)
C.N9=new A.z(1,1,0.8784313725490196,0.5098039215686274,B.f)
C.N7=new A.z(1,1,0.8352941176470589,0.30980392156862746,B.f)
C.NA=new A.z(1,1,0.792156862745098,0.1568627450980392,B.f)
C.Mi=new A.z(1,1,0.7568627450980392,0.027450980392156862,B.f)
C.MC=new A.z(1,1,0.6274509803921569,0,B.f)
C.Nc=new A.z(1,1,0.5607843137254902,0,B.f)
C.MH=new A.z(1,1,0.43529411764705883,0,B.f)
C.Zg=new A.cY([50,C.K6,100,C.Nh,200,C.N9,300,C.N7,400,C.NA,500,C.Mi,600,C.r5,700,C.MC,800,C.Nc,900,C.MH],x.m)
C.c4=new A.kW(C.Zg,1,1,0.7568627450980392,0.027450980392156862,B.f)
C.o0=new A.j(0,10)
C.zn=new A.j(0,5)
C.a45=new A.cV(24,null,null,null)
C.ab0=new A.aw("Premium required to view trade details",null,null,null,null,null,null,null,null,null,null)
C.P9=new A.bi(3e6)
C.a4m=new A.le(C.ab0,null,null,null,null,null,null,null,B.eN,null,null,null,null,C.P9,!1,null,null,null,B.t,null)
C.abH=new A.aw("Please navigate to Payments to recharge your account",null,null,null,null,null,null,null,null,null,null)
C.a4n=new A.le(C.abH,null,null,null,null,null,null,null,null,null,null,null,null,B.ru,!1,null,null,null,B.t,null)
C.a8f=new A.r(!0,B.F,null,null,null,null,null,B.bR,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
C.Fa=new A.r(!0,B.hF,null,null,null,null,15,null,null,null,null,null,1.6,null,null,null,null,null,null,null,null,null,null,null,null,null)
C.a8B=new A.r(!0,B.hH,null,null,null,null,14,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
C.a6L=new A.r(!0,null,null,null,null,null,null,B.a0,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
C.aaC=new A.aw("Your premium subscription has expired.",null,C.a6L,null,null,null,null,null,null,null,null)
C.aaE=new A.aw("Premium Required",null,B.p6,null,null,null,null,null,null,null,null)
C.a9c=new A.r(!0,B.e,null,null,null,null,14,B.a0,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
C.aaF=new A.aw("Pinch to zoom \u2022 Double-tap to reset",null,C.a9c,null,null,null,null,null,null,null,null)
C.aaK=new A.aw("To view trade details and access all premium features, please renew your subscription.",null,null,B.az,null,null,null,null,null,null,null)
C.aaO=new A.aw("Login to Learnings",null,null,null,null,null,null,null,null,null,null)
C.p8=new A.r(!0,B.e,null,null,null,null,20,B.ac,null,0.5,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
C.aaS=new A.aw("Live Commentary",null,C.p8,null,null,null,null,null,null,null,null)
C.ab4=new A.aw("Trade Details",null,C.p8,null,null,null,null,null,null,null,null)
C.a75=new A.r(!0,B.e,null,null,null,null,20,B.ac,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
C.abf=new A.aw("Want smarter trading signals?",null,C.a75,B.az,null,null,null,null,null,null,null)
C.abl=new A.aw("Tap to unlock",null,B.kS,null,null,null,null,null,null,null,null)
C.abp=new A.aw("Premium Access Required",null,B.h8,null,null,null,null,null,null,null,null)
C.abq=new A.aw("Theory",null,C.p8,null,null,null,null,null,null,null,null)
C.a8e=new A.r(!0,null,null,null,null,null,16,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
C.abw=new A.aw("Renew Premium",null,C.a8e,null,null,null,null,null,null,null,null)
C.a7j=new A.r(!0,B.e,null,null,null,null,16,B.ac,null,0.5,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
C.abx=new A.aw("Premium Required",null,C.a7j,null,null,null,null,null,null,null,null)
C.abX=new A.aw("Later",null,null,null,null,null,null,null,null,null,null)
C.abZ=new A.aw("Renew Premium",null,null,null,null,null,null,null,null,null,null)
C.a85=new A.r(!0,C.c4,null,null,null,null,15,B.ac,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
C.ac_=new A.aw("Disclaimer: All signals and information on this page are for academic purpose only. This is not financial advice.",null,C.a85,B.az,null,null,null,null,null,null,null)
C.ac6=new A.aw("Maybe later",null,null,null,null,null,null,null,null,null,null)
C.G3=new D.a5c(null)})();(function staticFields(){$.b3l=A.o(x.N,x.D)})()};
(a=>{a["Cba4xI8ssuhG/cayaOAkMpbNotQ="]=a.current})($__dart_deferred_initializers__);