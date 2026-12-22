// Eira au moulin. Le squelette garde les longueurs dans l’espace, avant
// projection. Le bassin sert de pivot aux porteurs, les poignets au signal.
const {vec,solve}=require('../../../../sdk/tools/rig/engine')
const dessin=require('./eira-cels')
const modele={width:3,depth:2,spine:12,span:5.5,neck:11,arm:[10.5,11],leg:[12.5,12],weapon:0}
const rad=Math.PI/180
const repos={lean:-3,nod:-7,hand:[-2,4,7],backHand:[-3,3,3],elbow:155,backElbow:36,
  foot:[4,23,2],backFoot:[-4,23,-2],knee:42,backKnee:12,
  turn:22,roll:0,angle:0,pitch:0,hips:[0,0,0]}
// Poser, rebondir, lever puis redescendre. Les mains sont décalées en
// hauteur de façon à laisser visibles les deux manchettes au contact.
const frappe=[
  [-21,-11,-7,-13,1],[-21,-13,-6,-12,0],[-20,-17,-5,-9,-1],
  [-18,-21,-3,-5,-1],[-16,-24,-2,-4,-1],[-16,-24,-2,-4,-1],
  [-18,-22,-4,-7,-1],[-20,-17,-6,-11,0]
]
function pose(nom){
  const t={...repos},v={y:36,angle:0,tete:0,tresse:0,corde:0}
  if(nom==='cligne')v.expression='cligne'
  else if(nom==='inspire'){
    Object.assign(t,{lean:-4,nod:-9,foot:[4,24,2],backFoot:[-4,24,-2]})
    Object.assign(v,{y:35,tresse:1})
  }else if(nom==='invite'){
    Object.assign(t,{lean:-6,nod:-10,hand:[-5,-3,6],backHand:[-7,1,1]})
    Object.assign(v,{expression:'tendre',tresse:1})
  }else if(nom==='ecoute'||nom==='sourit'){
    Object.assign(t,{lean:-7,nod:-11,hand:[-6,-8,6],backHand:[-9,3,0],elbow:150,backElbow:51})
    Object.assign(v,{expression:nom==='ecoute'?'tendre':'sourit',tresse:1})
  }else if(nom==='bracelet'){
    Object.assign(t,{lean:-4,hand:[-5,-9,6],backHand:[-18,-7,0],turn:43,backElbow:189})
    v.paume=true
  }else if(nom.startsWith('coup')){
    const k=Number(nom.slice(4))
    const [x,y,a,b,h]=frappe[k]
    Object.assign(t,{lean:a,nod:b,hand:[x,y,4],backHand:[-21,-6-h,0],elbow:171,backElbow:185,turn:96})
    Object.assign(v,{tresse:Math.sign(a+5),y:36+h,paume:true,expression:k===0?'cligne':null})
    t.foot=[4,23-h,2];t.backFoot=[-4,23-h,-2]
  }else if(nom==='recule'){
    Object.assign(t,{lean:4,nod:3,hand:[-3,-9,6],backHand:[-16,-11,0],backElbow:175})
    Object.assign(v,{expression:'alerte',tresse:-1,droite:true})
  }else if(nom==='surprise'||nom==='alerte'||nom==='appel'){
    const a=nom==='alerte',b=nom==='appel'
    Object.assign(t,{lean:a?6:b?-8:1,nod:a?11:b?-11:1,hand:a?[23,-10,4]:[-3,-7,7],
      backHand:b?[-25,-14,0]:[-13,-7,-1],backElbow:156,elbow:a?10:158})
    Object.assign(v,{expression:b?'appel':'alerte',droite:a,tresse:b?2:-1,appel:b})
    if(b)t.backFoot=[-9,23,-2]
  }else if(nom!=='attente'){
    const etapes=['saisie','taille','noeud','pieds','bascule1','bascule2','bascule3',
      'portee0','portee1','portee2','portee3','navire']
    const k=etapes.indexOf(nom)
    if(k<0)throw Error('Unknown Eira pose '+nom)
    const portee=k>=7&&k<=10
    Object.assign(t,{lean:k===0?-8:-2,nod:k===0?-10:0,hand:[-3,1,7],backHand:[0,1,0],
      foot:[2,23,2],backFoot:[-2,23,-2]})
    Object.assign(v,{expression:k===5||k===9?'cligne':k===0?'appel':'alerte',corde:Math.min(k,3),
      angle:k===4?-23:k===5?-48:k===6?-73:portee?-90:0,
      tresse:portee?[2,1,-1,0][k-7]:1})
    if(k>=4 && k<=10){
      v.y=37
      t.nod=[4,12,24,28,30,31,29][k-4]
      v.tete=[-5,-13,-21,-28,-28,-28,-28][k-4]
      t.foot=[3,23,2];t.backFoot=[0,23,-2]
    }
  }
  return {t,v}
}

module.exports=function eira(g,k,clip){
  const nom=clip.meta[k]
  const attente=nom==='attente'||nom==='cligne'||nom==='inspire'
  const {t,v}=pose(nom)
  const c=Math.cos(v.angle*rad),s=Math.sin(v.angle*rad)
  function point(x,y,z=0){return vec(48+x*c-y*s,v.y+x*s+y*c,z)}
  const j={}
  for(const [key,p] of Object.entries(solve(t,modele))){
    if(typeof p==='object'&&'x' in p)j[key]=point(p.x,p.y,p.z)
  }
  function trait(a,b,ink){g.line(a.x,a.y,b.x,b.y,ink)}
  function ruban(x,y,u,r,ink){trait(point(x,y),point(u,r),ink)}
  // Parcours inverse des pixels pour garder les contours fermés
  // quand les porteurs soulèvent Eira. Les reflets restent ponctuels.
  function motif(p,x0,y0,rows,a=0,miroir=false){
    const ca=Math.cos(a*rad),sa=Math.sin(a*rad)
    const d=Math.max(...rows.map(l=>l.length),rows.length)+2
    for(let y=-d;y<=d;y++)for(let x=-d;x<=d;x++){
      const i=Math.round((x*ca+y*sa)*(miroir?-1:1))+x0
      const l=rows[Math.round(y*ca-x*sa)+y0]
      if(l&&l[i]&&l[i]!=='.')g.pixel(p.x+x,p.y+y,parseInt(l[i],16))
    }
  }
  function bras(epaule,coude,main,devant){
    g.layer(devant?4:-4)
    for(const [r,ink] of [[3,0],[2,7],[1,8]])g.limb(epaule,coude,r,ink)
    motif(epaule,4,2,dessin.manche,v.angle)
    if(!devant&&(attente||v.corde))g.layer(1)
    for(const [r,ink] of [[2,0],[1,12]])g.limb(coude,main,r,ink)
    const dx=(main.x-coude.x)/11,dy=(main.y-coude.y)/11
    g.line(coude.x+dy,coude.y-dx,main.x+dy,main.y-dx,13)
    trait(coude,main,13)
    const poignet=vec(main.x-4*dx,main.y-4*dy,main.z+(coude.z-main.z)*4/11)
    j[devant?'poignet':'bracelet']=poignet
    const paume=!devant&&v.paume,appel=devant?v.droite:v.appel
    const mainBasse=attente
    const doigts=appel?dessin.mainOuverte:paume?dessin.paume:mainBasse?dessin.repos:dessin.moufle
    motif(main,appel?6:paume?5:3,appel?4:paume?3:2,doigts,v.angle,appel&&devant||mainBasse&&!devant)
    // Cercler la manche en suivant l'avant-bras. La pierre reste
    // dirigée vers la caméra, même au sommet du geste.
    for(const [i,ink] of [[-2,0],[-1,12],[0,14],[1,13],[2,10]]){
      const x=poignet.x+dx*i,y=poignet.y+dy*i
      g.line(x+3*dy,y-3*dx,x-3*dy,y+3*dx,ink)
    }
    g.disc(poignet.x,poignet.y,1,7)
    g.pixel(poignet.x,poignet.y-1,6)
    g.pixel(poignet.x,poignet.y,9)
  }
  g.layer(-6)
  for(const [hanche,genou,pied] of [[j.backHip,j.backKnee,j.backFoot],[j.hip,j.knee,j.foot]]){
    g.limb(hanche,genou,3,0)
    g.limb(genou,pied,3,0)
    g.limb(genou,pied,2,10)
    motif(pied,5,7,dessin.botte,v.angle)
  }
  bras(j.backShoulder,j.backElbow,j.backHand,false)
  g.layer(-2)
  motif(j.hips,v.corde?8:13,0,v.corde?dessin.etroite:dessin.jupe,v.angle)
  g.layer(0)
  g.limb(j.torso,j.head,3,0)
  g.limb(j.torso,j.head,2,12)
  motif(j.hips,7,15,dessin.corsage,v.angle+t.lean)
  bras(j.shoulder,j.elbow,j.hand,true)
  if(attente){
    // Les doigts se croisent au centre des deux paumes.
    g.layer(5)
    motif(j.hand,3,2,['..cbcc','.ccddc','0ddeddc','.cddcc','.bccb','..ab'])
  }
  // Les maillons se balancent devant l'épaule. L'extrémité étire
  // la tresse vers le bas quand les porteurs relèvent les bottes.
  const sens=v.droite?-1:1
  const nuque=vec(j.head.x+sens*9,j.head.y+5,2)
  g.layer(v.droite||v.angle<0?5:3)
  for(let i=0;i<5;i++){
    const p=vec(nuque.x+sens*(v.tresse*i/2+Math.sin(i*0.6)*2.5)-(v.angle<0?i*1.6:0),nuque.y+i*3,2)
    j['tresse'+i]=p
    motif(p,4,2,i===4?dessin.ruban:dessin.natte,0,i%2===1)
  }
  g.layer(6)
  const face=dessin.visage.slice()
  if(v.expression){
    const lignes=dessin[v.expression]
    face.splice(11,lignes.length,...lignes)
  }
  const yeuxInclines=v.tete && v.expression==='alerte'
  if(yeuxInclines){
    for(const i of [12,13])face[i]=face[i].replace(/[78]/g,'6')
  }
  motif(j.head,11,10,face,v.tete,v.droite)
  // En basculant, une pupille d’un pixel peut disparaître entre deux
  // colonnes. Reposer les iris dans les blancs après la rotation.
  if(yeuxInclines){
    const a=v.tete*rad
    for(const x of [-6,1]){
      const u=j.head.x+Math.round(x*Math.cos(a)-2.5*Math.sin(a))
      const w=j.head.y+Math.round(x*Math.sin(a)+2.5*Math.cos(a))
      g.pixel(u-1,w,6)
      g.pixel(u,w,7)
      g.pixel(u,w+1,8)
      g.pixel(u+1,w,6)
    }
  }
  // Les boucles suivent les bras et les chevilles jusqu'au portage.
  g.layer(7)
  function boucle(x1,y1,x2,y2){
    for(const [d,ink] of [[-2,0],[-1,14],[0,12],[1,10],[2,0]]){
      ruban(x1,y1+d,x2,y2+d,ink)
    }
    for(let x=x1+1;x<x2;x+=4){
      const y=y1+(x-x1)*(y2-y1)/(x2-x1)
      ruban(x,y+1,x+1,y-1,11)
    }
  }
  if(v.corde){
    boucle(-9,-5,9,-3)
    if(v.corde>=2){
      boucle(-8,2,9,0)
      boucle(-6,-4,7,4)
      motif(point(5,1),3,3,['.00000','0beda0','0dbedc0','0bcdba0','.0ca0','0cb0','0d0'],v.angle)
    }
    if(v.corde>=3){
      boucle(-6,16,6,17)
      boucle(-5,20,6,21)
    }
  }
  return j
}
