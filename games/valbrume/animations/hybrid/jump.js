// Saut de combat sur place. Les coordonnées sont locales à la cellule.
// Le déplacement vertical reste séparé pour le moteur de jeu.
const ticks=[5,3,4,2,3,3,3,3,3,3,3,2,3,3,4,5]
const lift=[0,0,0,0,6,12,16,18,17,13,7,0,0,0,0,0]
// Bassin, tête, épaule, poing armé, angle du manche, main libre,
// genou et cheville avant, genou et cheville arrière.
const keys=[
  [28,30,31,14,25,21,36,24,-39,40,22, 37,32,36,40,25,34,20,40],
  [27,32,31,17,24,23,31,29,25,40,24, 37,33,36,40,24,35,20,40],
  [26,35,32,21,23,26,24,32,158,41,27, 38,35,36,40,22,36,20,40],
  [28,28,30,12,24,19,14,25,-124,43,17, 36,31,36,40,24,33,20,40],
  [29,29,31,13,24,20,13,21,-118,44,15, 39,29,36,37,25,35,18,37],
  [29,31,32,15,24,21,15,19,-127,45,17, 40,28,37,36,24,37,16,35],
  [29,33,33,17,24,23,17,19,-147,46,19, 40,28,38,35,23,38,14,34],
  [29,34,34,19,24,24,18,20,-151,46,21, 40,28,39,35,23,38,14,34],
  [30,33,35,18,25,23,19,19,-148,46,22, 41,29,41,36,24,37,16,34],
  [30,31,35,16,26,21,21,18,-136,45,23, 40,30,41,37,25,36,18,35],
  [30,29,34,13,27,20,27,19,-107,43,23, 38,31,38,39,26,34,19,37],
  [30,29,34,14,28,20,39,22,-40,42,24, 38,32,36,40,26,34,20,40],
  [30,35,37,21,29,26,40,30,-15,43,30, 40,35,36,40,25,37,20,40],
  [29,34,36,20,28,25,40,30,-6,42,29, 39,35,36,40,25,36,20,40],
  [28,31,33,16,26,22,37,26,-24,41,25, 38,33,36,40,25,35,20,40],
  [28,30,31,14,25,21,36,24,-36,40,22, 37,32,36,40,25,34,20,40]
]
function pose(p,k){
  const [x,y,h,v,s,t,u,w,angle,a,b,n,m,f,g,i,j,r,q]=keys[k]
  const set=(name,x,y)=>Object.assign(p[name],{x,y})
  set('hips',x,y);set('head',h,v)
  set('knee',n,m);set('foot',f,g)
  set('backKnee',i,j);set('backFoot',r,q)
  set('shoulder',s,t);set('hand',u,w)
  set('backShoulder',x+5,t);set('backHand',a,b)
  set('backElbow',(x+5+a)/2,Math.max(t,b)+3)
  // Le coude suit le poids du fer, puis se replie au sommet.
  const bend=Math.sqrt(Math.max(0,36-((s-u)**2+(t-w)**2)/4))
  set('elbow',(s+u)/2-bend*.65,(t+w)/2+bend*.76)
  const rad=angle*Math.PI/180
  set('hammer',u+13*Math.cos(rad),w+13*Math.sin(rad))
}
module.exports={pose,ticks,lift}
