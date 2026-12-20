// Eira vue du côté de Bram. Le modèle garde la même longueur de bras
// du salut jusqu'au portage. Coordonnées locales en pixels depuis le bassin.
const Rig=require('../../../../sdk/tools/rig/engine')
const {vec,solve}=Rig
const modele={width:2,depth:2,spine:11,span:4,neck:10,arm:[10,10],leg:[10,10],weapon:0}
const rad=Math.PI/180
const tete=[
  '..........000000',
  '......0000bbbcba000',
  '....00bcddbaabbfcba00',
  '...0afbbccffa00aabcbba0',
  '..0bcaabbbcffbcdedccfaa0',
  '.0bbaedbaaaabbbabaaabfca0',
  '.0abcdceeeddbbaccfffbaab0',
  '.0ce8edcaabccbaaabcccdfba0',
  '0ad969edddcbaaccbaabbbcca0',
  '0ab88edddcbba00bacdecabbca0',
  '0accddcbba00abcabdabcbabf0',
  '0abedcbadcba00bbcdabcbaaba0',
  '0acdddb00000acccdcbdccabba0',
  '0bdeed0966edccccbbadcbfba0',
  '0bdeedb94dcdcdccbcdbbaaba0',
  '.0decdddddcdcddcdeaabfcca0',
  '0accbdddddddcdcbdecaabfba0',
  '.0bdddddcabdddcba0badaab0',
  '.0bcbba6bddddcba0.0abcba0',
  '..0bffedddddcba0...0bcba0',
  '...0cfcdddccba0.....0aa0',
  '....0cdddcbba0.......00',
  '.....0bcbba0',
  '......0000'
]
const base={lean:-4,nod:-9,hand:[-1,-3,6],backHand:[-8,-2,-3],
  elbow:135,backElbow:195,foot:[6,17,2],backFoot:[-5,17,-2],knee:5,backKnee:12,
  turn:26,roll:0,angle:0,pitch:0,hips:[0,0,0]}
// Lever la main bien au-dessus du poignet horizontal. Les deux bracelets
// se touchent au temps zéro. Le coude revient doucement après le rebond.
const frappe=[
  [-18,-9,-7,-13,1],[-18,-13,-6,-12,0],[-19,-17,-5,-9,-1],
  [-18,-20,-3,-5,-1],[-16,-23,-2,-4,-1],[-16,-23,-2,-4,-1],
  [-18,-21,-4,-7,-1],[-19,-16,-5,-9,0]
]
function pose(nom){
  const t={...base},v={x:48,y:42,angle:0,regard:0,tresse:0,corde:0}
  if(nom==='cligne')v.regard=1
  else if(nom==='ecoute')Object.assign(t,{lean:-7,nod:-13,hand:[-4,-9,5],backHand:[-12,-6,-3]})
  else if(nom==='bracelet')Object.assign(t,{hand:[-6,-6,5],backHand:[-20,-8,0]})
  else if(nom.startsWith('coup')){
    const k=Number(nom.slice(4))
    const [x,y,a,b,h]=frappe[k]
    Object.assign(t,{lean:a,nod:b,hand:[x,y,4],backHand:[-20,-8,0],elbow:181,turn:139})
    Object.assign(v,{tresse:Math.sign(a+5),y:42+h,regard:k===0 ? 1 : 0})
    t.foot=[6,17-h,2];t.backFoot=[-5,17-h,-2]
  }else if(nom==='sourit'){
    Object.assign(t,{lean:-9,nod:-13,hand:[-5,-8,6],backHand:[-15,-7,-3]})
    v.regard=1
  }else if(nom==='surprise'||nom==='alerte'){
    const a=nom==='alerte'
    Object.assign(t,{lean:a?6:1,nod:a?11:3,hand:a?[19,-10,4]:[6,-9,6],
      backHand:a?[-16,-12,-2]:[-13,-7,-1]})
    Object.assign(v,{regard:2,droite:a,tresse:-1})
  }else if(nom==='appel'){
    Object.assign(t,{lean:-6,nod:-11,hand:[16,-23,4],backHand:[-18,-18,-3],elbow:57})
    Object.assign(v,{regard:2,tresse:2})
  }else if(nom!=='attente'){
    const etapes=['saisie','taille','noeud','pieds','bascule1','bascule2','bascule3',
      'portee0','portee1','portee2','portee3','navire']
    const k=etapes.indexOf(nom)
    if(k<0)throw Error('Unknown Eira pose '+nom)
    const portee=k>=7&&k<=10
    Object.assign(t,{lean:k===0?-8:-2,nod:k===0?-10:0,hand:[0,3,7],backHand:[-3,3,0],
      foot:[2,17,2],backFoot:[-2,17,-2],elbow:185,backElbow:25})
    Object.assign(v,{regard:k===5||k===9?1:2,corde:Math.min(k,3),
      angle:k===4?-23:k===5?-48:k===6?-73:portee?-90:0,
      tresse:portee?[2,1,-1,0][k-7]:1})
    if(k>=4 && k<=10){
      v.y=37
      // La tête se redresse vers Bram, les genoux restent réunis.
      t.nod=[4,12,24,28,30,31,29][k-4]
      t.foot=[3,18,2];t.backFoot=[0,18,-2]
    }
  }
  return {t,v}
}

module.exports=function eira(g,k,clip){
  const nom=clip.meta[k]
  const {t,v}=pose(nom)
  const c=Math.cos(v.angle*rad),s=Math.sin(v.angle*rad)
  function point(x,y,z=0){return vec(v.x+x*c-y*s,v.y+x*s+y*c,z)}
  const j={}
  for(const [key,p] of Object.entries(solve(t,modele))){
    if(typeof p==='object'&&'x' in p)j[key]=point(p.x,p.y,p.z)
  }
  function trait(a,b,ink){g.line(a.x,a.y,b.x,b.y,ink)}
  function ruban(x,y,u,r,ink){trait(point(x,y),point(u,r),ink)}
  function poly(ink,...a){
    const pts=[]
    for(let i=0;i<a.length;i+=2){
      const p=point(a[i],a[i+1])
      pts.push([p.x,p.y])
    }
    g.poly(pts,ink)
  }
  // Motifs dessinés dans le repère de l'os. Parcours inverse des pixels
  // pour garder des contours fermés quand le personnage bascule.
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
    for(const [r,ink] of [[4,0],[3,7],[2,8]])g.limb(epaule,coude,r,ink)
    trait(epaule,coude,9)
    g.disc(epaule.x,epaule.y,3,7)
    g.disc(epaule.x,epaule.y-1,2,8)
    g.line(epaule.x-2,epaule.y-2,epaule.x+1,epaule.y-3,13)
    g.pixel(epaule.x-1,epaule.y-3,14)
    for(const [r,ink] of [[3,0],[2,10],[1,12]])g.limb(coude,main,r,ink)
    const dx=(main.x-coude.x)/10,dy=(main.y-coude.y)/10
    g.line(coude.x+dy,coude.y-dx,main.x+dy,main.y-dx,13)
    const poignet=vec(main.x-4*dx,main.y-4*dy,main.z)
    j[devant?'poignet':'bracelet']=poignet
    for(const [i,ink] of [[-2,0],[-1,12],[0,14],[1,13],[2,10]]){
      const x=poignet.x+dx*i,y=poignet.y+dy*i
      g.line(x+3*dy,y-3*dx,x-3*dy,y+3*dx,ink)
    }
    g.disc(poignet.x,poignet.y,1,11);g.pixel(poignet.x,poignet.y-1,6);g.pixel(poignet.x,poignet.y,13)
    motif(main,3,2,['..000..','.0ded0.','0eedcd0','0cdccb0','.0bab0.','..000..'],v.angle)
  }
  // Bottes puis jupe évasée, galon double, plis et ceinture de cuivre.
  g.layer(-6)
  for(const [hanche,genou,pied] of [[j.backHip,j.backKnee,j.backFoot],[j.hip,j.knee,j.foot]]){
    g.limb(hanche,genou,3,0);g.limb(genou,pied,3,0);g.limb(genou,pied,2,10)
    motif(pied,5,4,['...00000','...0cdb0','...0bab0','..0bcba0','.0bcbaa0','0cdbabba0','0baaaaaa0','.0000000'],v.angle)
  }
  bras(j.backShoulder,j.backElbow,j.backHand,false)
  g.layer(-2)
  const w=v.corde?7:12
  poly(0,-6,-4,6,-3,w,13,4,15,-w,14,-w,11)
  poly(7,-5,-2,5,-2,w-1,12,4,14,1-w,13)
  poly(8,-5,0,-1,1,-4,12,1-w,12)
  poly(8,1,1,4,1,w-2,12,3,12)
  ruban(-4,3,3-w,11,9);ruban(3,3,w-3,10,9)
  ruban(0,2,-1,11,8)
  ruban(-2,3,-4,10,7);ruban(3,3,w-4,9,7)
  ruban(-3,4,-5,9,8);ruban(1,4,0,10,9)
  ruban(-2,7,-2,10,2)
  for(const x of [-1,1]){
    ruban(x*4,2,x*(w-1),10,10)
    ruban(x*4,3,x*(w-2),10,x>0?11:12)
    ruban(x*4,4,x*(w-3),10,13)
  }
  for(const [y,ink] of [[11,10],[12,13],[13,11]]){
    ruban(1-w,y,3,y+1,ink);ruban(3,y+1,w-1,y,ink)
  }
  for(let i=2-w;i<w-1;i+=3)ruban(i,12,i,12,10)
  const a=j.torso,b=j.hips
  g.layer(0)
  g.limb(a,j.head,3,0);g.limb(a,j.head,2,12)
  g.limb(a,b,6,0);g.limb(a,b,5,7)
  g.limb(a,b,4,8)
  ruban(3,-9,4,-2,7)
  ruban(-4,-9,-3,-4,9)
  ruban(1,-12,1,-4,7)
  poly(12,-5,-14,2,-14,-2,-9)
  ruban(-6,-11,-2,-6,12);ruban(-2,-6,4,-12,13)
  ruban(-2,-5,-2,-3,14)
  ruban(-6,-2,6,-2,10);ruban(-6,-1,6,-1,12);ruban(-6,0,6,0,10)
  motif(point(-2,-1),2,2,['.0aa0','0dedb0','0e98d0','0d8cb0','.0ba0'],v.angle)
  // Les maillons suivent le mouvement de tête et retombent vers le sol.
  const sens=v.droite?-1:1
  const nuque=vec(j.head.x+sens*(11*c-10*s),j.head.y+4,2)
  g.layer(2)
  for(let i=0;i<=5;i++){
    const p=vec(nuque.x+sens*(v.tresse*i/2+Math.cos(i)+1)-(v.angle<0?i*0.9:0),nuque.y+i*3,2)
    j['tresse'+i]=p
    motif(p,3,2,i===5?['.0edc0','0acba0','.0bc0','..00']:
      ['.0abba0','0bfdcca0','0cdbaab0','.abfcba0','..0aba0'],0,i%2===1)
  }
  g.layer(3)
  const face=tete.slice()
  if(v.regard===1){
    face[12]='.0bdeedddddddadbcabdcbaab0'
    face[13]='.0addddbaaa00ccdbbdcdbbba0'
    face[14]='.0cdeeddcbbdcdbdcadcbaaca0'
  }else if(v.regard===2){
    face[10]='0a0cddbbaaaaddccbaccbabf0'
    face[11]='0aadeccddddcd0abcdddcaaba0'
    face[17]='.0addbaabdddddcbaecaaabc0'
    face[18]='..0bc000abddccbabcbaabf0'
    face[19]='..0bfaaabddccbba0aaaccb0'
    face[20]='...0bffdcdcba0..0aabca0'
  }
  motif(j.head,11,12,face,v.angle===0?0:v.angle+t.nod+28,v.droite)
  bras(j.shoulder,j.elbow,j.hand,true)
  // Un vrai tour de corde passe devant les deux bras et la ceinture.
  // Une deuxième boucle emprisonne les bottes avant le lever à deux.
  g.layer(6)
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
    boucle(-7,-6,10,-4)
    if(v.corde>=2){
      boucle(-7,1,10,-1)
      boucle(-6,-4,7,3)
      motif(point(5,0),3,3,['.00000','0beda0','0dbedc0','0bcdba0','.0ca0','0cb0','0d0'],v.angle)
    }
    if(v.corde>=3){
      boucle(-5,12,6,13)
      boucle(-4,15,6,16)
    }
  }
  return j
}
