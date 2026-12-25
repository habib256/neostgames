// Géants en pixels indexés. Les pattes sont des chaînes à deux os,
// la queue et les ailes suivent la phase du galop ou du battement.
// Le cavalier partage la transformation locale du dos. Toute la
// géométrie est résolue sur l'hôte, jamais sur le 68000.
const Rig=require('../../sdk/tools/rig/engine.js')
const {sin,cos,round,PI}=Math
const encre=(m,x,y,c)=>{
  if(x>=0&&y>=0&&x<m.w&&y<m.h)m.l[y*m.w+x]=c
  else throw Error('Giant outside canvas')
}
function peint(m,ox,oy,a){
  const co=cos(a),si=sin(a)
  const proj=(x,y)=>[round(ox+x*co-y*si),round(oy+x*si+y*co)]
  function rond(x,y,rx,ry,c){
    const [u,v]=proj(x,y),r=Math.ceil(Math.max(rx,ry))
    for(let i=-r;i<=r;i++)for(let j=-r;j<=r;j++)
      if(((i*co+j*si)/rx)**2+((j*co-i*si)/ry)**2<=1)encre(m,u+i,v+j,c)
  }
  function trait(c,r,...p){
    for(let i=2;i<p.length;i+=2){
      const x=p[i-2],y=p[i-1],dx=p[i]-x,dy=p[i+1]-y
      const n=Math.max(1,Math.ceil(Math.hypot(dx,dy)*1.6))
      for(let j=0;j<=n;j++)rond(x+dx*j/n,y+dy*j/n,r,r,c)
    }
  }
  function forme(c,...p){
    const pts=[]
    for(let i=0;i<p.length;i+=2)pts.push(proj(p[i],p[i+1]))
    const ys=pts.map(q=>q[1])
    for(let y=Math.min(...ys);y<=Math.max(...ys);y++){
      const cut=[]
      pts.forEach(([x1,y1],i)=>{
        const [x2,y2]=pts[(i+1)%pts.length]
        if((y1<=y)!=(y2<=y))cut.push(x1+(y-y1)*(x2-x1)/(y2-y1))
      })
      cut.sort((a,b)=>a-b)
      for(let i=0;i<cut.length;i+=2)for(let x=round(cut[i]);x<=round(cut[i+1]);x++)encre(m,x,y,c)
    }
  }
  function patte(x,y,px,py,ry,loin,sens){
    const h=Rig.vec(x,y),p=Rig.vec(px,py)
    const {joint:j,end:f}=Rig.ik(h,p,8,8,sens)
    trait(loin?2:8,ry,x,y,j.x,j.y,f.x,f.y)
    if(!loin)trait(14,ry-1,x,y,j.x,j.y,f.x,f.y)
    rond(f.x+1,f.y,ry+1,1.8,loin?3:12)
    trait(1,.6,f.x,f.y+2,f.x+ry+1,f.y+2)
  }
  return {rond,trait,forme,patte}
}
function ours({rond:r,trait:t,forme:f,patte},k,cavalier){
  const z=sin(k),b=round(z)
  const pat=(x,l,phase)=>patte(x,-10+b,x+4*cos(phase),-2-3*Math.max(0,sin(phase)),3,l,x<0?180:0)
  pat(-12,true,k+PI);pat(13,true,k)
  r(-20,-11+b,3,3,14);r(-19,-12+b,2,2,15)
  r(-4,-12+b,17,9,12);r(-5,-14+b,15,7,14);r(-6,-16+b,14,5,15)
  r(10,-14+b,10,10,14);r(10,-16+b,9,8,15)
  pat(-12,false,k);pat(13,false,k+PI)
  r(-13,-12+b,7,7,14);r(-13,-14+b,6,5,15)
  f(12,-18,-9+b,-12,-6+b,-7,-6+b,-4,-10+b,5,-8+b,7,-12+b)
  t(4,1,-7,-19+b,-4,-9+b,1,-9+b,6,-20+b)
  t(10,.5,-6,-19+b,-3,-11+b,1,-11+b,5,-21+b)
  r(-1,-10+b,2,2,9);r(-1,-10+b,1,1,10)
  cavalier(-1,-21+b)
  // Collier, oreilles et long mufle. La nuque dépasse la selle.
  t(3,1.6,13,-21+b,15,-11+b);t(10,.7,14,-20+b,16,-12+b)
  const h=-15+round(1.5*z)
  r(19,h-3,6,6,14);r(21,h-3,6,5,15)
  r(17,h-8,2.4,2.4,15);r(17,h-8,1,1,8)
  r(25,h,6,3,14);r(26,h-1,5,2,15)
  t(1,.7,25,h+1,28,h+2);r(30,h-2,2,1.5,1)
  t(1,.6,21,h-5,24,h-4);r(23,h-4,1,1,1)
  f(12,15,h,18,h+5,18,h+2,21,h+4,20,h)
}
function lievre({rond:r,trait:t,forme:f,patte},k,cavalier){
  const z=sin(k),b=round(2*z),h=-17+b
  patte(-8,-10+b,-12+5*cos(k),-4-2*z,2,true,180)
  patte(9,-10+b,13+4*z,-4+2*z,2,true,0)
  r(-15,-11+b,5,5,14);r(-16,-12+b,4,4,15)
  r(-2,-11+b,13,8,8);r(-3,-13+b,12,7,12)
  t(4,1.5,-5,h,1,h+6,5,h)
  t(10,.6,-5,h,1,h+5,5,h)
  patte(8,-11+b,12-4*z,-2-3*Math.max(0,z),2,false,0)
  r(-9,-9+b,7,7,14);r(-10,-10+b,5,5,15)
  t(12,2,-11,-6+b,-14+5*z,-3,-5+5*z,-3)
  t(15,1,-11,-6+b,-14+5*z,-4,-5+5*z,-4)
  t(1,.5,-14+5*z,-1,-4+5*z,-1)
  cavalier(-3,-18+b)
  const oreille=(x,u,v,c)=>{
    t(8,2.6,x,h-3,u,v);t(c,2,x,h-3,u,v);t(6,.9,x,h-3,u,v+2)
  }
  oreille(10,4+4*z,-35+b,12);oreille(13,16+4*z,-36+b,15)
  r(11,h,7,7,14);r(12,h-1,6,6,15)
  r(16,h+2,4,3,15);r(19,h+1,1.5,1,4)
  r(14,h-1,2.1,2.5,1);r(15,h-2,.7,.7,15);r(11,h+2,2,1,6)
  t(13,1.5,4,h,8,h+6,12,h+7)
  f(9,5,h+2,-4,h+1,0,h+4,-3,h+6,6,h+5)
  t(10,1,10,h+6,10,h+8)
}
function dragon({rond:r,trait:t,forme:f,patte},k,cavalier){
  const b=round(1.5*sin(k)),h=-19+b
  // Queue articulée, avec une onde qui se propage jusqu'à la flèche.
  let x=-10,y=-10+b
  for(let i=0;i<7;i++){
    const u=x-4,v=y-1+2.6*sin(k-i*.65),ray=4-i*.48
    t(2,ray,x,y,u,v);t(3,ray*.7,x,y-1,u,v-1)
    if(i%2===0)f(10,x,y-2,x-3,y-7,x+2,y-2)
    x=u;y=v
  }
  f(10,x+1,y,x-5,y-3,x-3,y+1,x-5,y+4)
  const aile=(u,v,c)=>{
    const ax=u-6,ay=-14+b,ex=ax-5-3*cos(v),ey=ay-10+6*sin(v)
    const tx=ex-16+3*sin(v),ty=ey-1+6*sin(v-.5)
    f(c,ax,ay,ex,ey,tx,ty,tx+5,ty+4,tx+5,ty+9,ex-5,ey+8,ex-3,ey+13,ax-3,ay+3)
    t(2,1.5,ax,ay,ex,ey,tx,ty)
    t(12,.6,ax,ay-1,ex,ey-1,tx,ty-1)
    t(3,.8,ex,ey,tx+5,ty+8);t(3,.8,ex,ey,ex-3,ey+12)
    t(10,.7,ex,ey-1,ex-1,ey-4)
  }
  aile(10,k+.48,8)
  patte(-9,-9+b,-14,-4+b,2,true,180);patte(10,-10+b,8,-4+b,2,true,0)
  r(0,-11+b,17,8,2);r(1,-12+b,15,7,3)
  t(8,2,-6,-6+b,8,-7+b,17,-12+b,21,h)
  t(14,.8,-5,-5+b,8,-6+b,17,-11+b)
  t(3,4,10,-11+b,18,h,23,h-1)
  for(let i=0;i<4;i++)f(10,11+3*i,h+4-i*2,8+3*i,h-3-i*2,14+3*i,h+2-i*2)
  t(9,1,-3,h,-2,h+6,3,h+7,6,h)
  cavalier(0,-19+b)
  aile(-2,k,14)
  t(2,1.7,-8,-10+b,-13,-5+b,-12,-2+b,-9,-2+b)
  t(10,.6,-11,-2+b,-9,-2+b)
  // Cornes annelées et crâne en proue de drakkar.
  const n=h-2
  t(10,1.6,24,n-3,17,n-8,16,n-12);t(7,.5,16,n-12,16,n-9)
  f(8,27,n-2,22,n-5,20,n-12,25,n-7)
  r(24,n,7,5,3);r(25,n,5,4,8)
  f(2,24,n,34,n,36,n+3,33,n+6,25,n+4)
  t(14,1.6,26,n,34,n+1)
  t(8,.8,26,n+4,33,n+5)
  r(33,n,1,1,1);r(25,n-1,2,1.7,1);r(26,n-1,.8,.8,10)
  t(10,.6,23,n-4,27,n-3)
  f(15,29,n+2,30,n+5,31,n+2)
  f(15,32,n+2,33,n+4,34,n+2)
}
module.exports={Ours:ours,Dragon:dragon,Lievre:lievre,peint}
