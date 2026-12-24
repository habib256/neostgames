// Bram à l'échelle, vu de dos. Le bassin porte le torse, qui porte la tête, le
// marteau et les épaules (squelette de valbrume/animations/hybrid). Les bras
// et les jambes rejoignent leurs prises par cinématique inverse : une main et
// la botte opposée restent immobiles sur leur barreau pendant que le corps
// monte de seize pixels, puis passent aux barreaux suivants.
// Huit poses, une tous les quatre pixels, pour un cycle de trente-deux. Sortie : une ligne
// de 64 x 48 encres par pose, point transparent, dans la palette du premier jeu.
const hybride='../valbrume/animations/hybrid/'
const Skeleton=require(hybride+'skeleton'),cels=require(hybride+'cels')
const Raster=require('../../sdk/tools/rig/raster')
const face=require(hybride+'fall').front.face
const POSES=8,APPUI=16
const ink=Object.fromEntries(Object.entries(cels).map(([k,v])=>[k,v.replace(/^\n/,'').split('\n')]))
// Demi-lignes, la dernière lettre est l'axe. Nuque d'acier puis tresse.
const nuque=[
  '.054433322221','.043322211110','..03221100000','...0000678987','.....06789870','.....06898706',
  '......0687068','......0670689','......0606898','......0068987','.......067870','.......09a99a',
  '........09989','........06787','.........0000']
const tete=[...face.slice(0,9),...nuque.map(r=>r+[...r.slice(0,-1)].reverse().join(''))]
const talon=['.000000.','09a99980','08776670','07666660','05443220','04332210','03221110','.000000.']
const repos={
  hips:{x:32,y:30,z:0},chest:{x:32,y:21,z:0},head:{x:32,y:11,z:4},hammer:{x:41,y:29,z:2.5},
  shoulderG:{x:22,y:20,z:1},shoulderD:{x:42,y:20,z:1},hipG:{x:27,y:32,z:0},hipD:{x:37,y:32,z:0}}
const parents={chest:'hips',head:'chest',hammer:'chest',shoulderG:'chest',shoulderD:'chest',hipG:'hips',hipD:'hips'}
const lisse=t=>t*t*(3-2*t)
// Écart au milieu de la prise : le barreau descend pendant l'appui, puis le
// membre file vers le haut en s'écartant un peu de l'échelle.
function prise(phase){
  const t=(phase%1+1)%1
  return t<.5?{y:-APPUI/2+2*t*APPUI,ecart:0,porte:1}:
    {y:APPUI/2-APPUI*lisse(2*t-1),ecart:Math.sin((2*t-1)*Math.PI),porte:0}
}
function plie(a,c,l1,l2,cote){
  const dx=c.x-a.x,dy=c.y-a.y,d=Math.min(Math.hypot(dx,dy)||1,l1+l2-.01)
  const k=(l1*l1-l2*l2+d*d)/(2*d),h=Math.sqrt(Math.max(0,l1*l1-k*k)),n=Math.hypot(dx,dy)||1
  return {x:a.x+dx/n*k-dy/n*h*cote,y:a.y+dy/n*k+dx/n*h*cote,z:(a.z+c.z)/2}
}
function dessine(g,k){
  const p=k/POSES,main={G:prise(p),D:prise(p+.5)},pied={G:prise(p+.5),D:prise(p)}
  // Le poids passe du côté de la botte qui porte, l'épaule opposée s'étire.
  const roule=Math.sin(2*Math.PI*(p+.12)),leve=Math.cos(4*Math.PI*p)*.6
  const os=new Skeleton(repos,parents,{
    hips:[1.4*roule,leve],chest:[-1.1*roule,0],head:[-.5*roule,-.3*leve],hammer:[.4*roule,.5*leve],
    shoulderG:[0,-1.6*roule],shoulderD:[0,1.6*roule],hipG:[0,1.1*roule],hipD:[0,-1.1*roule]}).points
  const pose=(rows,x,y,miroir=false)=>rows.forEach((r,j)=>[...r].forEach((c,i)=>{
    if(c!=='.')g.pixel(Math.round(x)+(miroir?r.length-1-i:i),Math.round(y)+j,parseInt(c,16))}))
  const membre=(a,b,r,bas,haut)=>{g.layer(a.z);g.limb(a,b,r,0);g.limb(a,b,r-1,bas);g.line(a.x-1,a.y-1,b.x-1,b.y-1,haut)}
  for(const c of ['G','D']){
    const s=c==='G'?-1:1,b=pied[c],m=main[c]
    const botte={x:32+s*(6+1.5*b.ecart),y:37.5+b.y*.55,z:-1+.5*b.porte}
    const genou=plie({...os['hip'+c],z:-1},botte,6.2,6.2,-s)
    membre({...os['hip'+c],z:-1},genou,4,2,4);membre(genou,{...botte,z:-1},3,6,8)
    g.layer(-.5);g.disc(genou.x,genou.y,3,0);g.disc(genou.x,genou.y,2,3);g.pixel(genou.x-1,genou.y-1,5)
    g.layer(botte.z+1);pose(talon,botte.x-4,botte.y-2,s>0)
    const poing={x:32+s*(13+1.5*m.ecart),y:12+m.y*.95,z:-3}
    const coude=plie(os['shoulder'+c],poing,7.5,7.5,s)
    membre(os['shoulder'+c],coude,4,2,4);membre({...coude,z:.5},{...poing,z:.5},3,7,9)
    g.layer(1.5);pose(ink.brassard,coude.x-4,coude.y-3,s>0)
    g.layer(3);pose(ink.poing,poing.x-4,poing.y-4,s>0)
    g.layer(2);pose(ink.epaule,os['shoulder'+c].x-6,os['shoulder'+c].y-4,s>0)
  }
  g.layer(1);pose(ink.plastron,os.chest.x-11,os.chest.y-3)
  // En bandoulière : le manche sort de l'épaule gauche, le fer pend à droite.
  const fer=os.hammer,bout={x:os.chest.x-10,y:os.chest.y-6}
  g.layer(2.2);g.limb(bout,fer,1.6,0);g.line(bout.x,bout.y,fer.x,fer.y,8);g.line(bout.x+1,bout.y,fer.x+1,fer.y,9)
  g.layer(2.6);pose([...ink.marteau].reverse().slice(3),fer.x-5,fer.y-4)
  g.layer(4);pose(tete,os.head.x-12,os.head.y-10)
}
const lignes=[]
for(let k=0;k<POSES;k++){
  const g=new Raster(64,48)
  dessine(g,k)
  if(g.clipped)throw Error(`Ladder pose ${k} exceeds 64 x 48`)
  lignes.push(g.indexed())
}
if(require.main===module)process.stdout.write(lignes.join('\n')+'\n')
module.exports={dessine,POSES}
