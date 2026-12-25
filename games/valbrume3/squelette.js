// Pièces peintes, squelette du SDK, puis poses indexées. Chaque pièce est
// attachée à un os par deux points de sa planche. Le cap de la planche tourne
// tout le squelette avant la réduction : aucune rotation de pixels finis.
const fs=require('fs'),{execFileSync}=require('child_process')
const Rig=require('../../sdk/tools/rig/engine.js')
const costumes=require('./bram.js')
const costume=costumes[process.env.BRAM||'givre']
if(!costume)throw Error('BRAM must be forge, givre or braise')
const apercu=process.argv.includes('--apercu')
if(!process.argv.includes('--build'))process.chdir(__dirname)
const palette=c=>execFileSync('ruby',['-r'+__dirname+'/encres','-e',`print encres(${c}).join(" ")`]).toString().split(' ').map(s=>[...s].map(c=>c*255/7))
const RVB=palette(0),GLACE=palette(1)
// Échelle des acteurs à l'écran. Le terrain est réduit au tiers ; les
// personnages le sont un peu moins, pour rester lisibles de loin.
const ECH=.5
const G=6 // échantillons par pixel et par axe
function planche(nom){
  const rgb=execFileSync('magick',[`art/${nom}.png`,'-depth','8','rgb:-'],{maxBuffer:1e8})
  const w=1536,h=rgb.length/3/w
  if(h!==1024)throw Error('Unexpected sheet size '+nom)
  // Magenta : rouge et bleu dominent ensemble le vert.
  const plein=(x,y)=>{const i=3*(y*w+x);return !(Math.min(rgb[i],rgb[i+2])-rgb[i+1]>70)}
  return {rgb,w,h,plein}
}
// Aplats : une encre fixe par zone peinte, prise à la majorité de son
// voisinage. Tirée avant toute rotation, elle ne change pas avec l'angle ; une
// moyenne par pixel, elle, scintille d'une inclinaison à la suivante.
const PAS=6,RAYON=2,ACTEURS=[1,2,3,4,6,7,8,9,10,12,13,14,15]
function aplats(p,ombre){
  p.aplats??={}
  if(p.aplats[ombre])return p.aplats[ombre]
  const L=Math.ceil(p.w/PAS),H=Math.ceil(p.h/PAS),brut=new Int8Array(L*H).fill(-1),net=new Int8Array(L*H).fill(-1)
  for(let y=0;y<H;y++)for(let x=0;x<L;x++){
    const sx=Math.min(p.w-1,x*PAS+PAS/2),sy=Math.min(p.h-1,y*PAS+PAS/2)
    if(!p.plein(sx,sy))continue
    const i=3*(sy*p.w+sx),c=[0,1,2].map(k=>Math.max(0,Math.min(255,(p.rgb[i+k]*ombre-110)*1.18+118)))
    let best=1e9
    for(const e of ACTEURS){
      const [r,g,b]=RVB[e],d=3*(c[0]-r)**2+5*(c[1]-g)**2+2*(c[2]-b)**2
      if(d<best){best=d;brut[y*L+x]=e}
    }
  }
  for(let y=0;y<H;y++)for(let x=0;x<L;x++){
    const n=new Uint8Array(16)
    for(let j=Math.max(0,y-RAYON);j<=Math.min(H-1,y+RAYON);j++)for(let i=Math.max(0,x-RAYON);i<=Math.min(L-1,x+RAYON);i++)
      if(brut[j*L+i]>=0)n[brut[j*L+i]]++
    const m=Math.max(...n)
    if(m)net[y*L+x]=n.indexOf(m)
  }
  return p.aplats[ombre]=(x,y)=>net[Math.floor(y/PAS)*L+Math.floor(x/PAS)]
}
const B=planche('bram'),M=planche('montures'),D=!apercu&&planche('decor'),Y=!apercu&&planche('betes'),E=!apercu&&planche('decor2')
// Cellule de la grille 4 x 2, points d'attache A et B, échelle.
const piece=(p,n,a,b,k)=>({p,x0:n%4*384,y0:(n>>2)*512,x1:n%4*384+384,y1:(n>>2)*512+512,a,b,k})
const P={
  marteau:piece(B,3,[1333,400],[1333,150],.048),
  bras:piece(B,4,[200,690],[188,860],.046),main:piece(B,5,[563,660],[598,850],.044),
  cuisse:piece(B,6,[945,665],[948,870],.044),botte:piece(B,7,[1310,665],[1300,880],.044),
  corps:piece(M,0,[60,270],[330,270],.088),cou:piece(M,1,[545,385],[590,150],.064),
  gigot:piece(M,2,[955,140],[940,405],.034),sabot:piece(M,3,[1325,150],[1345,400],.032),
  oiseau:piece(M,4,[50,790],[320,790],.085),aile:piece(M,5,[620,940],[600,560],.06),
  queue:piece(M,6,[1080,760],[815,760],.05),
  tronc:piece(Y,0,[195,430],[195,140],.066),face:piece(Y,1,[590,370],[590,170],.072),
  poing:piece(Y,2,[950,140],[950,420],.052),pied:piece(Y,3,[1315,190],[1315,410],.05),
  loup:piece(Y,4,[60,770],[335,770],.088),gueule:piece(Y,5,[530,830],[600,700],.066),
  patte:piece(Y,6,[960,680],[960,890],.058),panache:piece(Y,7,[1450,760],[1215,760],.06)
}
const rad=Math.PI/180
class Vue{
  constructor(w,h,ox,oy,cap=0){
    Object.assign(this,{w,h,ox,oy,dx:0,dy:0,sol:0,x0:1e9,y0:1e9,x1:-1,y1:-1,c:Math.cos(cap),s:Math.sin(cap),W:w*G,H:h*G})
    this.px=new Float32Array(this.W*this.H*3);this.on=new Uint8Array(this.W*this.H);this.encre=new Int8Array(this.W*this.H).fill(-1)
  }
  projette(a){
    const x=a.x+this.dx-(this.axeX||0),y=a.y+this.dy-this.sol
    return [((x*this.c-y*this.s)*ECH+this.ox)*G,((x*this.s+y*this.c)*ECH+this.oy)*G]
  }
  // Poser une pièce : A sur le premier point, orientée vers le second.
  pose(q,u,v,ombre=1){
    const [ux,uy]=this.projette(u),[vx,vy]=this.projette(v)
    const t=Math.atan2(vy-uy,vx-ux)-Math.atan2(q.b[1]-q.a[1],q.b[0]-q.a[0])
    const k=q.k*G*ECH,c=Math.cos(t)*k,s=Math.sin(t)*k
    const coins=[[q.x0,q.y0],[q.x1,q.y0],[q.x0,q.y1],[q.x1,q.y1]].map(([x,y])=>[ux+(x-q.a[0])*c-(y-q.a[1])*s,uy+(x-q.a[0])*s+(y-q.a[1])*c])
    const encre=q.p.indice||this.acteur&&aplats(q.p,ombre)
    const borne=(i,f,n)=>Math.max(0,Math.min(n,Math.round(f(...coins.map(p=>p[i])))))
    for(let y=borne(1,Math.min,this.H);y<borne(1,Math.max,this.H);y++)for(let x=borne(0,Math.min,this.W);x<borne(0,Math.max,this.W);x++){
      const dx=x+.5-ux,dy=y+.5-uy
      const sx=Math.floor(q.a[0]+(dx*c+dy*s)/(k*k)),sy=Math.floor(q.a[1]+(dy*c-dx*s)/(k*k))
      if(sx<q.x0||sx>=q.x1||sy<q.y0||sy>=q.y1||!q.p.plein(sx,sy))continue
      const i=y*this.W+x,j=3*(sy*q.p.w+sx)
      this.on[i]=1
      if(x<this.x0)this.x0=x;if(x>this.x1)this.x1=x;if(y<this.y0)this.y0=y;if(y>this.y1)this.y1=y
      if(encre){this.encre[i]=encre(sx,sy);continue}
      for(let n=0;n<3;n++)this.px[3*i+n]=q.p.rgb[j+n]*ombre
    }
  }
  // Moyenne par pixel, encre la plus proche, puis contour sombre extérieur.
  reduit(contour=true,interdits=[0],teintes=RVB){
    const out=new Int8Array(this.w*this.h).fill(-1)
    // Seuls les pixels touchés comptent.
    const f=v=>Math.floor(v/G)
    for(let y=f(this.y0);y<=f(this.y1);y++)for(let x=f(this.x0);x<=f(this.x1);x++){
      if(this.acteur){
        const v=new Uint8Array(16);let n=0
        for(let j=0;j<G;j++)for(let i=0;i<G;i++){const e=this.encre[(y*G+j)*this.W+x*G+i];if(e>=0){n++;v[e]++}}
        if(n>=G*G*.45)out[y*this.w+x]=v.indexOf(Math.max(...v))
        continue
      }
      let n=0,c=[0,0,0]
      for(let j=0;j<G;j++)for(let i=0;i<G;i++){
        const a=(y*G+j)*this.W+x*G+i
        if(this.on[a]){n++;for(let m=0;m<3;m++)c[m]+=this.px[3*a+m]}
      }
      if(n<G*G*.45)continue
      c=c.map(v=>{v/=n;return Math.max(0,Math.min(255,(v-110)*1.18+118))})
      let best=1e9
      teintes.forEach(([r,g,b],i)=>{
        if(interdits.includes(i))return
        const d=3*(c[0]-r)**2+5*(c[1]-g)**2+2*(c[2]-b)**2
        if(d<best){best=d;out[y*this.w+x]=i}
      })
    }
    if(contour){
      const plein=out.slice()
      for(let y=0;y<this.h;y++)for(let x=0;x<this.w;x++){
        const i=y*this.w+x
        if(plein[i]>=0)continue
        if((x>0&&plein[i-1]>=0)||(x<this.w-1&&plein[i+1]>=0)||(y>0&&plein[i-this.w]>=0)||(y<this.h-1&&plein[i+this.w]>=0))out[i]=1
      }
    }
    return {w:this.w,h:this.h,l:out}
  }
}

// Squelette de Bram. Origine au pivot du moteur, la semelle de la planche
// est 17,5 pixels plus bas. Longueurs en pixels.
const MODELE={width:1,depth:2,spine:12,span:2,neck:2,arm:[7.5,8],leg:[8.5,8.5],weapon:12}
const BASE={hips:[-1,4,0],lean:14,turn:0,roll:0,nod:14,hand:[10,-3,4],backHand:[-12,-5,-4],
  foot:[7,14,2],backFoot:[-7,14,-2],elbow:0,backElbow:180,knee:180,backKnee:180,angle:-120,pitch:0,beard:0,impact:0,ease:'smooth'}
const cle=o=>({...BASE,...o})
const glisse=o=>cle({lean:20,nod:8,hand:[14,-3,4],backHand:[-15,1,-4],angle:-168,
  foot:[11,14,2],backFoot:[-11,14,-2],knee:0,backKnee:180,...o})
const CLIPS={
  // Glisse en fente, genoux ouverts, marteau en balancier. Quatre degrés de
  // flexion, de debout à ramassé ; le jeu passe de l'un au suivant.
  glisse:{n:4,ticks:1,keys:{
    0:glisse({hips:[-1,2,0],lean:23,ease:'linear'}),
    3:glisse({hips:[-5,7,0],lean:52,nod:17,hand:[15,4,4],backHand:[-13,-3,-4],angle:-175})}},
  // Posture du cavalier sur le yéti en boule.
  vrille:{n:1,ticks:1,keys:{0:glisse({hips:[-5,7,0],lean:52,nod:17,hand:[15,4,4],backHand:[-13,-3,-4],angle:-175})}},
  // Culbute, membres écartés.
  chute:{n:1,ticks:1,keys:{0:cle({hips:[-1,1,0],lean:-12,nod:-14,hand:[13,-12,4],backHand:[-14,-13,-4],foot:[11,13,2],backFoot:[-10,10,-2],angle:-60,elbow:180})}},
  // Figures : l'image 1 est la transition depuis la vrille, l'image 2 la figure.
  // Une main sur le bouclier, marteau au ciel.
  saisie:{n:3,ticks:1,keys:{0:cle({hips:[-2,6,0],lean:34,nod:22,hand:[11,12,4],backHand:[-14,-8,-4],angle:-140}),2:cle({hips:[-3,8,0],lean:20,nod:0,hand:[6,14,4],backHand:[-9,-15,-4],angle:-70})}},
  // Assis en roi, le marteau pour sceptre.
  trone:{n:3,ticks:1,keys:{0:cle({hips:[-2,6,0],lean:34,nod:22,hand:[11,12,4],backHand:[-14,-8,-4],angle:-140}),2:cle({hips:[-6,11,0],lean:-14,nod:-6,hand:[6,4,4],backHand:[-16,-3,-4],foot:[13,12,2],backFoot:[9,9,-2],angle:-92,elbow:180})}},
  // Marteau tournoyant au-dessus du casque.
  moulinet:{n:3,ticks:1,keys:{0:cle({hips:[-2,6,0],lean:34,nod:22,hand:[11,12,4],backHand:[-14,-8,-4],angle:-140}),2:cle({hips:[-1,6,0],lean:0,nod:-10,hand:[11,-19,4],backHand:[-11,-19,-4],angle:-55})}},
  // Corps à l'horizontale, bouclier à bout de bras.
  plane:{n:3,ticks:1,keys:{0:cle({hips:[-2,6,0],lean:34,nod:22,hand:[11,12,4],backHand:[-14,-8,-4],angle:-140}),2:cle({hips:[-9,1,0],lean:84,nod:40,hand:[14,11,4],backHand:[16,-6,-4],foot:[-24,-1,2],backFoot:[-22,4,-2],angle:-10})}},
  // Sur les mains, bottes au ciel.
  poirier:{n:3,ticks:1,keys:{0:cle({hips:[-2,6,0],lean:34,nod:22,hand:[11,12,4],backHand:[-14,-8,-4],angle:-140}),2:cle({hips:[0,-13,0],lean:178,nod:180,hand:[9,14,4],backHand:[-9,14,-4],foot:[6,-28,2],backFoot:[-8,-27,-2],angle:182})}},
  // Grand écart, bras ouverts.
  ecart:{n:3,ticks:1,keys:{0:cle({hips:[-2,6,0],lean:34,nod:22,hand:[11,12,4],backHand:[-14,-8,-4],angle:-140}),2:cle({hips:[0,4,0],lean:4,nod:-8,hand:[14,-13,4],backHand:[-14,-13,-4],foot:[13,13,2],backFoot:[-13,13,-2],angle:-100,elbow:180,backElbow:0})}},
  // En selle : les hanches suivent le galop.
  selle:{n:6,ticks:4,keys:{
    0:cle({hips:[-3,-6,0],foot:[1,7,3],backFoot:[0,7,-3],hand:[9,-9,4],backHand:[-10,-17,-4],lean:18,angle:-100}),
    3:cle({hips:[-3,-8,0],foot:[2,6,3],backFoot:[1,6,-3],hand:[10,-10,4],backHand:[-12,-20,-4],lean:8,angle:-125})}},
  // Accroupi sur le dos du corbeau.
  vol:{n:6,ticks:4,keys:{
    0:cle({hips:[-4,-7,0],foot:[3,3,2],backFoot:[-8,3,-2],hand:[8,-6,4],backHand:[-15,-16,-4],lean:26,nod:20}),
    3:cle({hips:[-4,-5,0],foot:[3,4,2],backFoot:[-8,4,-2],hand:[8,-3,4],backHand:[-15,-12,-4],lean:34,nod:24})}}
}
const v=(x,y)=>({x,y})
function membre(g,q1,q2,a,b,c,ombre){g.pose(q1,a,b,ombre);g.pose(q2,b,c,ombre)}
// Le même élan dans les deux sens. La dernière clé rejoint la première
// par interpolation, sans dupliquer l'image horizontale à la boucle.
const rotation=habit=>({n:24,ticks:1,keys:{
  0:CLIPS.glisse.keys[3], 5:glisse(habit.entree),
  12:glisse(habit.milieu), 19:glisse(habit.entree)}})
function bram(g,clip,k,ecu=true,habit=costume){
  const t=Rig.sample(clip==='salto'?rotation(habit):CLIPS[clip],k)
  const s=Rig.solve(t,MODELE)
  for(const [nom,d] of Object.entries(s.miss))if(d>6)throw Error(`${clip} ${k}: ${nom} misses by ${d.toFixed(1)}`)
  if(clip==='selle'||clip==='vol'||clip==='moulinet')g.pose(P.marteau,s.backHand,Rig.add(s.backHand,Rig.polar(12,t.angle)))
  else{
    // Sur le bouclier, le marteau est sanglé dans le dos : il suit le buste et
    // lui seul. Au poing, il valsait à chaque changement de posture.
    const bas=Rig.add(s.hips,Rig.polar(7,t.lean+180))
    g.pose(P.marteau,bas,Rig.add(bas,Rig.polar(14,t.lean-112)))
  }
  membre(g,P.bras,P.main,s.backShoulder,s.backElbow,s.backHand,.72)
  membre(g,P.cuisse,P.botte,s.backHip,s.backKnee,s.backFoot,.72)
  if(ecu)g.pose(habit.ecu,v(-18,17),v(18,17))
  membre(g,P.cuisse,P.botte,s.hip,s.knee,s.foot,1.35)
  g.pose(habit.veste,s.hips,s.torso)
  const menton=Rig.add(s.head,v(4.5,0))
  g.pose(habit.barbe,menton,Rig.add(menton,Rig.polar(11,99+t.beard)))
  g.pose(habit.tete,s.head,Rig.add(s.head,Rig.polar(10,t.nod-100)))
  membre(g,habit.manche,P.main,s.shoulder,s.elbow,s.hand)
  return s
}
// Bélier : quatre pattes à deux os. Le galop groupe puis détend les paires.
function belier(g,k,cavalier){
  const f=k/6*2*Math.PI,bond=Math.sin(f)*1.2
  const patte=(x,ph,ombre)=>{
    const h=v(x,6+bond),pied=v(x+Math.cos(f+ph)*7,16.5-Math.max(0,Math.sin(f+ph))*5)
    const l=Rig.ik({...h,z:0},{...pied,z:0},8,8,x>0?0:180)
    membre(g,P.gigot,P.sabot,h,l.joint,l.end,ombre)
  }
  patte(-9,.7,.74);patte(9,3.6,.74)
  g.pose(P.corps,v(-12,2+bond),v(12,2+bond-Math.cos(f)))
  patte(-11,0,1);patte(8,2.9,1)
  g.pose(P.cou,v(13,3+bond),v(16+Math.cos(f),-10+bond))
  if(cavalier)bram(g,'selle',k,false)
}
function corbeau(g,k,cavalier){
  // Battement complet : l'aile monte derrière Bram puis balaie vers le bas.
  const a=[-105,-140,-178,-215,-190,-140][k],y=[1,0,-1,-1,0,1][k]
  const aile=(x,d)=>[v(x,8+y),Rig.add(v(x,8+y),Rig.polar(20,a+d))]
  g.pose(P.aile,...aile(3,14),.7)
  g.pose(P.queue,v(-11,10+y),v(-24,9+y+Math.sin(k)))
  g.pose(P.oiseau,v(-13,9+y),v(11,9+y))
  if(cavalier)bram(g,'vol',k,false)
  g.pose(P.aile,...aile(-1,0))
}
// Yéti : jambes et bras d'une pièce, qui balancent en opposition. Bram est
// perché sur ses épaules. En boule, bras et jambes se referment.
function yeti(g,k,cavalier,boule=false){
  const f=k/4*2*Math.PI,b=boule?0:-Math.abs(Math.sin(f))*1.5,m=Math.sin(f)*36,y0=boule?7:0
  const place=(dx,dy)=>Object.assign(g,{dx,dy:dy+y0})
  const membre1=(q,x,y,l,a,o)=>g.pose(q,v(x,y+b),Rig.add(v(x,y+b),Rig.polar(l,a)),o)
  place(0,0)
  membre1(P.poing,3,-3,14,boule?25:80+m*1.2,.74)
  membre1(P.pied,-4,9,8.5,boule?60:90+m,.74)
  if(cavalier){place(boule?-7:-9,(boule?-2:-6)+b);bram(g,boule?'vrille':'selle',boule?0:k*1.5,false);place(0,0)}
  membre1(P.pied,0,9,8.5,boule?40:90-m,1)
  g.pose(P.tronc,v(-3,13+b),v(-1,-6+b))
  membre1(P.poing,-4,-2,14,boule?50:90-m*1.2,1)
  g.pose(P.face,v(9,4+b),v(10,-8+b),.86)
}
// Loup : pattes d'une pièce, galop groupé puis détendu.
function loup(g,k,cavalier){
  const f=k/6*2*Math.PI,b=Math.sin(f)*1.5
  const patte=(x,ph,o)=>g.pose(P.patte,v(x,6+b),Rig.add(v(x,6+b),Rig.polar(12,90+Math.cos(f+ph)*48)),o)
  g.pose(P.panache,v(-12,3+b),v(-26,1+b-Math.cos(f)*3))
  patte(-10,.6,.74);patte(8,3.4,.74)
  g.pose(P.loup,v(-12,3+b),v(12,3+b-Math.cos(f)))
  patte(-9,0,1);patte(9,2.8,1)
  g.pose(P.gueule,v(12,3+b),v(18,-7+b+Math.cos(f)))
  if(cavalier)bram(g,'selle',k,false)
}
// Au sol, tourner autour de la semelle. Les figures dépliées tournent
// autour du buste. Pour le salto groupé, le bassin descend et avance :
// axe fixe à la ceinture, commun aux trois costumes et aux 24 caps.
const L=96,H=72,OX=48,OY=40,SEMELLE=17.5,RAYON_TOUR=9
const CEINTURE={x:1,y:7}
// Liseré clair autour du contour sombre : ce qui se monte ou se joue doit se
// détacher des panoramas.
function detache(m,couleur=15){
  const plein=m.l.slice()
  for(let y=0;y<m.h;y++)for(let x=0;x<m.w;x++){
    const i=y*m.w+x
    if(plein[i]>=0)continue
    if((x>0&&plein[i-1]>=0)||(x<m.w-1&&plein[i+1]>=0)||(y>0&&plein[i-m.w]>=0)||(y<m.h-1&&plein[i+m.w]>=0))m.l[i]=couleur
  }
  return m
}
function vue(cap,dessin,rayon=0,axeX=0){
  const g=new Vue(L,H,OX+axeX,OY-rayon,cap)
  g.axeX=axeX/ECH
  g.acteur=true;g.sol=SEMELLE-rayon/ECH
  const os=dessin(g)
  if(g.x0<2*G||g.x1>=(L-2)*G||g.y0<2*G||g.y1>=(H-2)*G)throw Error('Clipped pose')
  const m=detache(g.reduit())
  if(apercu&&os)m.os=Object.fromEntries(Object.entries(os).filter(([,p])=>p?.x!==undefined)
    .map(([nom,p])=>[nom,g.projette(p).map(v=>v/G)]))
  return m
}
const tour=(cap,dessin)=>vue(cap,dessin,RAYON_TOUR)
const salto=(c,habit=costume)=>vue(c*Math.PI/12,g=>bram(g,'salto',c,true,habit),CEINTURE.y,CEINTURE.x)
const geants=require('./geants.js')
if(apercu){
  require('./apercu.js')({costumes,salto,geant,RVB,OX:OX+CEINTURE.x,OY:OY-CEINTURE.y})
  process.exit(0)
}
const poses=[],debut={},images=[]
function serie(nom,liste){debut[nom]=poses.length;poses.push(...liste)}
const huitieme=2*Math.PI/32
const n=(k,f)=>Array.from({length:k},(_,i)=>f(i))
serie('Glisse',n(4,k=>n(17,c=>vue((c-4)*huitieme/2,g=>bram(g,'glisse',k)))).flat())
serie('Vrille',n(24,c=>salto(c)))
serie('Chute',n(16,c=>tour(c*Math.PI/8,g=>bram(g,'chute',0))))
// Seize caps décalés de 15 degrés, l'inclinaison usuelle de la pente, puis la
// transition vue sous ce seul cap.
const PENTE=11*Math.PI/128
for(const f of ['saisie','trone','moulinet','plane','poirier','ecart'])
  serie('F'+f,[...n(16,c=>tour(PENTE+c*Math.PI/8,g=>bram(g,f,2))),tour(PENTE,g=>bram(g,f,1))])
serie('Belier',n(6,k=>n(5,c=>vue((c-1)*huitieme,g=>belier(g,k,true)))).flat())
serie('Corbeau',n(6,k=>n(3,c=>vue((c-1)*huitieme,g=>corbeau(g,k,true)))).flat())
serie('Yeti',n(4,k=>n(4,c=>vue(c*huitieme,g=>yeti(g,k,true)))).flat())
serie('Boule',n(16,c=>tour(c*Math.PI/8,g=>yeti(g,0,true,true))))
serie('Loup',n(6,k=>n(4,c=>vue(c*huitieme,g=>loup(g,k,true)))).flat())

// Les géants et le cavalier sont réunis avant le contour. Au passage,
// quatre foulées sur place et trois décalages de quatre pixels suffisent
// pour rejoindre Bram sans stocker huit phases de chaque foulée.
function geant(nom,k,angle,dx=0,monte=true){
  const a=angle*rad,ox=OX+dx,oy=48
  const m={w:112,h:72,oy,l:new Int8Array(112*72).fill(-1)}
  const pinceau=geants.peint(m,ox,oy,a),phase=k*2*Math.PI/6
  const cavalier=(x,y)=>{
    if(!monte)return
    const g=new Vue(m.w,m.h,ox,oy,a)
    g.acteur=true;g.sol=SEMELLE;g.dx=x/ECH;g.dy=(y+10)/ECH
    const s=bram(g,'selle',k,false)
    // L'écharpe part du col du cavalier, bien au-dessus du triangle Verlet.
    const u=(s.torso.x+g.dx)*ECH,v=(s.torso.y+g.dy-g.sol)*ECH
    const z=2*Math.sin(phase)
    pinceau.trait(13,1,u,v,u-6,v+z,u-13,v-z)
    pinceau.trait(10,.5,u-10,v,u-13,v-z)
    g.reduit(false).l.forEach((c,i)=>{if(c>=0)m.l[i]=c})
  }
  geants[nom](pinceau,phase,cavalier)
  return detache(detache(m,1))
}
for(const nom of ['Ours','Dragon','Lievre']){
  const angles=nom==='Dragon'?[-9,0,9]:[-8,14,30]
  serie(nom,n(6,k=>angles.map(a=>geant(nom,k,a))).flat())
  serie('Libre'+nom,[...n(4,k=>geant(nom,1.5*k,angles[1],0,false)),
    ...n(3,k=>geant(nom,1.5*(k+1),angles[1],4*(k+1),false))])
}

const groupe=(m,x,y)=>{
  const w=[0,0,0,0,0]
  for(let i=0;i<16;i++){
    const c=x+i>=0&&x+i<m.w?m.l[y*m.w+x+i]:-1,b=32768>>i
    if(c<0)w[0]|=b
    else for(let p=0;p<4;p++)if(c>>p&1)w[p+1]|=b
  }
  return w
}
const mots=l=>{const b=Buffer.alloc(l.length*2);l.forEach((w,i)=>b.writeUInt16BE(w&65535,i*2));return b}
// Une colonne ne conserve que l'intervalle de lignes qui contient le dessin.
// En-tête par colonne : début et hauteur doublés pour les tables du 68000,
// puis adresse relative depuis la fin de l'en-tête. Un mot de masque
// et quatre plans par ligne. Aucun déplacement absolu en RAM.
const MAX_POSE=56
function colonnes(m,x0,y0,w,h){
  if(h>MAX_POSE)throw Error('Pose taller than column renderer')
  const t=[],pixels=[]
  for(let x=0;x<w;x++){
    const c=n(h,y=>groupe(m,x0+16*x,y0+y))
    const haut=c.findIndex(g=>g[0]!==65535)
    if(haut<0){t.push(0,0,0);continue}
    let fin=h
    while(c[fin-1][0]===65535)fin--
    t.push(2*haut,2*(fin-haut),6*(w-x-1)+pixels.length*2)
    for(const g of c.slice(haut,fin))pixels.push(...g)
  }
  return t.concat(pixels)
}
{
  const flux=[],index=[]
  let taille=0
  for(const m of poses){
    const ys=n(m.h,y=>y).filter(y=>m.l.subarray(y*m.w,(y+1)*m.w).some(c=>c>=0))
    const gs=n(m.w/16,i=>i).filter(c=>ys.some(y=>m.l.subarray(y*m.w+c*16,y*m.w+c*16+16).some(e=>e>=0)))
    const y0=ys[0],h=ys.at(-1)-y0+1,g0=gs[0],w=gs.at(-1)-g0+1,l=[g0*16,(y0-(m.oy??OY))&65535,w,h]
    l.push(...colonnes(m,g0*16,y0,w,h))
    index.push(taille);const b=mots(l);flux.push(b);taille+=b.length
  }
  const tete=Buffer.alloc(index.length*4)
  index.forEach((a,i)=>tete.writeUInt32BE(a+tete.length,i*4))
  fs.writeFileSync('out/bram.bin',Buffer.concat([tete,...flux]))
  fs.writeFileSync('out/poses.i',`RayonTour equ ${RAYON_TOUR}\nMaxPose equ ${MAX_POSE}\n`+Object.entries(debut).map(([k,i])=>`Pose${k} equ ${i}\n`).join(''))
  console.log(`Bram: ${poses.length} poses, ${taille} bytes`)
}
// Décor : boîte de la cellule réduite à la taille voulue.
const motifs={}
function boite(c,D){
  let [x0,y0,x1,y1]=[9999,9999,0,0]
  for(let y=(c>>2)*512;y<(c>>2)*512+512;y++)for(let x=c%4*384;x<c%4*384+384;x++)
    if(D.plein(x,y)){x0=Math.min(x0,x);x1=Math.max(x1,x);y0=Math.min(y0,y);y1=Math.max(y1,y)}
  return [x0,y0,x1+1,y1+1]
}
// ay : ligne du cadre posée sur la surface de la neige. Hauteurs à l'écran.
function motif(nom,c,w,h,haut,ay,{ax=w/2,contour=false,D=E,teintes=RVB}={}){
  const [x0,y0,x1,y1]=boite(c,D),k=haut/(y1-y0)/ECH,g=new Vue(w,h,0,0)
  g.pose({p:D,x0,y0,x1,y1,a:[(x0+x1)/2,y1],b:[(x0+x1)/2,y0],k},v(w/2/ECH,(h-1)/ECH),v(w/2/ECH,0))
  motifs[nom]={...g.reduit(contour,[0],teintes),ax,ay}
}
motif('Rocher',2,32,14,13,11,{D,contour:true})
motif('Arbre',0,32,30,29,27,{D})
motif('Sapin',0,16,19,18,16,{D})
motif('Arbuste',1,32,17,15,14,{D,contour:true})
motif('Fanion',5,32,24,23,22,{ax:6,D})
motif('Coffre',1,32,14,13,11)
motif('Poteau',0,16,14,13,10)
motif('Glace',4,32,19,17,16,{teintes:GLACE,contour:true})
motif('Mort',5,32,28,27,25)
motif('Cairn',7,32,17,15,14,{contour:true})
// Balise commune aux quatre obstacles, incrustée avant les décalages.
// Le chevron blanc reste lisible de nuit et sur un écran peu saturé.
for(const nom of ['Rocher','Arbuste','Glace','Cairn']){
  const m=motifs[nom], signe=[
    '111111111','1RRRRRRR1','1WWRRRWW1','1RWWRWWR1',
    ' 1RWWWR1 ','  1RWR1  ','   1R1   ','    1    ']
  const l=new Int8Array(m.w*(m.h+6)).fill(-1)
  l.set(m.l,6*m.w)
  signe.forEach((s,y)=>[...s].forEach((c,x)=>{
    if(c!==' ')l[y*m.w+m.ax+x-4]=c==='R'?13:c==='W'?15:1
  }))
  m.l=l;m.h+=6;m.ay+=6
}
{
  // Avalanche : un seul dessin, couché sur la pente moyenne de la piste.
  const L=80,H=60,n0=G*L
  const rgb=execFileSync('magick',['art/avalanche.png','-background','#FF00FF','-virtual-pixel','background','-rotate','15','-trim','+repage',
    '-resize',`${L*G}x${H*G}!`,'-depth','8','rgb:-'],{maxBuffer:1e8})
  const g=new Vue(L,H,0,0)
  for(let i=0;i<L*G*H*G;i++){
    const [a,b,c]=[rgb[3*i],rgb[3*i+1],rgb[3*i+2]]
    if(Math.min(a,c)-b>90&&b<120&&a>150)continue
    g.on[i]=1;g.px[3*i]=a;g.px[3*i+1]=b;g.px[3*i+2]=c
  }
  g.x0=0;g.y0=0;g.x1=L*G-1;g.y1=H*G-1
  motifs.Vague={...g.reduit(false,[0,5,11],RVB),ax:L-2,ay:0}
}
{
  const bete=(nom,dessin,k)=>{const g=new Vue(48,40,24,36);g.acteur=true;g.sol=SEMELLE;dessin(g,k,false);motifs[nom]={...detache(g.reduit()),ax:24,ay:36}}
  bete('Belier',belier,1);bete('Corbeau',corbeau,1);bete('Yeti',yeti,1);bete('Loup',loup,1)
}
// Repères des deux lignes et du record. Profilés sur la même grille
// que les objets peints pour conserver les huit décalages du ST.
function insigne(nom,ax,ay,lignes){
  const w=16,h=lignes.length,l=new Int8Array(w*h).fill(-1)
  lignes.forEach((s,y)=>[...s].forEach((c,x)=>{
    if(c!==' ')l[y*w+x]=parseInt(c,16)
  }))
  motifs[nom]={w,h,l,ax,ay}
}
insigne('Rune',4,4,[
  '    9','   9A9','  9AFA9','  9FAA9','  9AA99','   999','    9'])
// Souffle, congère et glace. Conserver les volumes de contact et
// les effets des anciens objets sans cacher la montagne.
insigne('Rafale',8,9,[
  '         CFF','        FF  F','            F','  EFFFFFFFFE',
  '              F','     FFFFFFFFE','   EE     FF','   F  CFFFE','    FF'])
insigne('Poudre',8,9,[
  '      FFF','     FFFFE','    FFFFFEC','   FFFFFFFEC',' FFFFFFEFFFFF',
  'FFFFFEFFFFFFEC','EEEFFFFFFFEEEC','CCEEFFFFEECCC8','  CCEEEECCC88','    CCCC88'])
insigne('Givre',7,15,[
  '       F','      FF','      FE5','      FE5','     FFE5','     FFE5   E',
  ' F   FE55  EF',' FF  FE55 EFE',' EF5 FE55 F5','  EF5FE55EF5',
  '  EFFFE5EF5','   EFFEE55','   EFFF555','   CCEE555','  EEFFFEEEC'])
insigne('Couronne',7,6,[
  '       1','      1F1','  11 1FA71 11','  1F1FAA971F1',
  '  1A7AA9AA7A1','  19AAFAAA991','   1A9AA9AA1','   199999991',
  '   1FFAAAAA1','   111111111'])
insigne('Record',2,27,[
  '  1',' 1A1',' 11111111111111',' 1F13333333331',' 1F13A333A331',
  ' 1F13AAAAA31',' 1F133AAA331',' 1F1333A33331',' 1F133AAA33331',
  ' 1F111111111111',...Array(17).fill(' 1F1'),' 111'])
insigne('Mur',8,22,[
  '    111111111','    1DDDDDDD1','    1FFDDDFF1',
  '    1DFFDFFD1','     1DFFFD1','      1DFD1',
  '    1111111','  11FFEEEEF11',' 1FFEEEEEECEF1',' 1FEEFFEECCE81',
  ' 1FEFEFECCEE81',' 1FECEEFECEE81',' 1FCCCCCCCC881',' 1FEECEEEFEE81',
  ' 1FEECEEFEEE81',' 1FEECFFEEEE81',' 1FEECCEEEEE81',' 1FCCCCCCCC881',
  ' 1FEEEEEECEE81',' 1FEEEEEECEE81',' 1FEEEEECCEE81',' 1888888888881',' 1111111111111'])
const types=['Rune','Rocher','Arbre','Arbuste','Belier','Corbeau','Rafale','Fanion','Yeti','Loup','Coffre','Poudre','Poteau','Sapin','Glace','Mort','Givre','Cairn','Couronne','Record','Coffre','Mur']
let source=''
// Rogner au plus près : le décalage de quinze pixels reste dans le groupe de garde.
for(const m of Object.values(motifs)){
  const xs=[],ys=[];m.l.forEach((c,i)=>{if(c>=0){xs.push(i%m.w);ys.push(Math.floor(i/m.w))}})
  const x0=Math.min(...xs),y0=Math.min(...ys),h=Math.max(...ys)-y0+1,w=Math.ceil((Math.max(...xs)-x0+1)/16)*16
  const l=new Int8Array(w*h).fill(-1)
  for(let y=0;y<h;y++)for(let x=0;x<Math.min(w,m.w-x0);x++)l[y*w+x]=m.l[(y+y0)*m.w+x+x0]
  Object.assign(m,{w,h,l,ax:m.ax-x0,ay:m.ay-y0})
}
for(const [nom,m] of Object.entries(motifs)){
  const w=m.w/16+1,l=[]
  l.length=8
  for(let d=0;d<16;d+=2){
    l[d/2]=l.length*2
    l.push(...colonnes(m,-d,0,w,m.h))
  }
  if(l.length*2>32767)throw Error('Sprite phase offset overflow')
  fs.writeFileSync(`out/${nom.toLowerCase()}.bin`,mots(l))
  source+=`Spr${nom} dc.w ${w},${m.h}\n    incbin "out/${nom.toLowerCase()}.bin"\n`
}
fs.writeFileSync('out/types.i','Types\n'+types.map(t=>`    dc.l Spr${t}\n    dc.w ${motifs[t].ax},${motifs[t].ay}\n`).join(''))
fs.writeFileSync('out/motifs.i',source)
fs.appendFileSync('out/types.i',`VAGUE_X equ ${motifs.Vague.ax}\n`)
// Planche de contrôle.
{
  const W=16,choix=[...poses,...Object.values(motifs)],R=Math.ceil(choix.length/W)
  const largeur=Math.max(...choix.map(m=>m.w)),b=Buffer.alloc(W*largeur*R*80*3)
  for(let i=0;i<b.length;i+=3){b[i]=130;b[i+1]=165;b[i+2]=200}
  choix.forEach((m,i)=>{for(let y=0;y<m.h;y++)for(let x=0;x<m.w;x++){
    const c=m.l[y*m.w+x];if(c<0)continue
    const o=3*((Math.floor(i/W)*80+y)*W*largeur+i%W*largeur+x);RVB[c].forEach((q,j)=>{b[o+j]=q})
  }})
  fs.writeFileSync('out/planche.ppm',Buffer.concat([Buffer.from(`P6\n${W*largeur} ${R*80}\n255\n`),b]))
}
