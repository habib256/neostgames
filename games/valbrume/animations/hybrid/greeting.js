// Le poids reste sur la jambe gauche. Le regard précède le casque,
// le coude précède la main et le poignet termine le grand arc du salut.
const cels=require('./cels')
const ink=Object.fromEntries(Object.entries(cels).map(([k,v])=>[k,v.trim().split('\n')]))
const front=require('./fall').front
const keys=[0,1,2,3,4,5,6,7,8,9,10,11,12,11,10,9,10,11,12,11,8,6,4,2]
const arm=[
  [38,27,39,33],[38,27,39,33],[39,27,40,33],[40,27,41,33],
  [41,27,42,33],[42,27,44,32],[44,26,49,29],[46,24,54,23],
  [47,20,56,16],[47,17,56,10],[45,16,49,8],[44,16,42,7],[43,15,35,9]]
// Les sourcils décollent de la visière. Un trait sombre sépare le nez
// de la moustache, dont les pointes se relèvent pendant le salut.
function visage(sourire){
  const demi=[
    sourire?'.020600789606':'.020600000066',
    sourire?'.020689660006':'.020689997606',
    '.030600000068',
    '.02060aaa0078',
    '..02005a007a9',
    '..06000007899',
    '..06789876067',
    sourire?'.06799aa98760':'..06799a98760',
    sourire?'.089987776000':'..07899876000',
    sourire?'.07887600aaaa':'.067898766000',
    sourire?'.0676600000aa':'.078876600000',
    sourire?'..06067866000':'0678760678889',
    '0687606789998',
    '06760679a9876',
    '0660679987667',
    '.060689876678',
    '.006788766789',
    '..06787607898',
    '...0676067987',
    '....066067876',
    '.....00067876',
    '.......009aa9',
    '.......006887',
    '........06798',
    '.........0687',
    '.........0066',
    '..........000']
  return demi.map(r=>r+[...r.slice(0,-1)].reverse().join(''))
}
const repos=visage(false), sourire=visage(true)
const palm=[
 '.....0.....',
 '..0.090.0..',
 '.090090090.',
 '.0900900900',
 '.08008008090',
 '..078888870',
 '07887887870',
 '07899988770',
 '00789987760',
 '0907887760.',
 '0788876660.',
 '.06777760..',
 '..0545430..',
 '...00000...']
// Inspiration du torse, puis du casque et des poignets. Appuis immobiles.
const souffle=[
  [0,0,0,0],[-1,0,0,0],[-1,-1,0,0],[-2,-1,-1,-1],
  [-2,-1,-1,0],[-1,-1,-1,0],[-1,0,0,1],[0,0,0,0]]
function draw(g,k,idle=false){
  const [chest,neck,wrist,chin]=souffle[idle?k:0]
  if(idle)k=0
  const n=keys[k],turn=Math.min(4,Math.max(0,n-1)),face=turn>=3
  const lift=n===5?1:n>=8?-1:chest
  const hx=33-turn,hy=13+(idle?neck:lift)
  const p={}
  function joint(name,x,y,z){return p[name]={x,y,z}}
  function stamp(rows,x,y,flip=false,shade=false){
    const w=Math.max(...rows.map(s=>s.length))
    rows.forEach((s,j)=>[...s].forEach((v,i)=>{
      if(v!=='.')g.pixel(x+(flip?w-i-1:i),y+j,parseInt(shade?'011223667854'[parseInt(v,16)]:v,16))
    }))
  }
  function piece(id,x,y,flip=false,shade=false){stamp(ink[id],x,y,flip,shade)}
  function link(a,b,r,lo,hi){
    g.layer(a.z);g.limb(a,b,r,0);g.limb(a,b,r-1,lo)
    g.line(a.x-1,a.y-1,b.x-1,b.y-1,hi)
  }
  const hip=joint('hips',29,31,0)
  const head=joint('head',hx,hy,5)
  const hammer=joint('hammer',13+turn,13+chest,-4)
  link(hammer,{x:30,y:31,z:-4},2,7,9)
  g.layer(-3);piece('marteau',hammer.x-6,hammer.y-5)
  for(const rear of [true,false]){
    const x=rear?21:37,z=rear?-2:0
    const knee=joint(rear?'backKnee':'knee',x,34,z)
    const foot=joint(rear?'backFoot':'foot',x,40,z)
    link(knee,{...hip,z},4,2,3);link(knee,foot,3,6,8)
    g.layer(z);piece('genou',x-3,32,rear,rear)
    piece('botte',x-5,37,rear&&face,rear)
  }
  g.layer(1);piece('plastron',19,17+lift)
  const [ex,ey,wx,wy]=arm[n]
  const shoulder=joint('shoulder',35+turn,21+lift,2)
  const elbow=joint('elbow',ex,ey+wrist,2),hand=joint('hand',wx,wy+wrist,2)
  link(shoulder,elbow,4,2,4);link(elbow,hand,3,7,9)
  g.layer(3);piece('epaule',shoulder.x-6,shoulder.y-4)
  if(n<7)piece('poing',wx-4,hand.y-3)
  else stamp(palm,wx-5,wy-7,false)
  const near=joint('backShoulder',23-turn,21+lift,4)
  // Du bout du gantelet, vérifier la fixation du fer avant le salut.
  const touche=n===2?[15,25,14,17]:n===1||n===3?[15,27,13,22]:null
  const [bx,by,fx,fy]=touche||[20-turn,28+wrist,22-turn,33+wrist]
  const bend=joint('backElbow',bx,by,4)
  const fist=joint('backHand',fx,fy,4)
  link(near,bend,4,2,4);link(bend,fist,3,7,9)
  function sleeve(){
    piece('epaule',near.x-6,near.y-4)
    piece('brassard',bend.x-4,bend.y-2)
    piece('poing',fist.x-4,fist.y-3)
  }
  g.layer(4);sleeve()
  g.layer(5)
  if(!face){
    piece('casque',hx-11,hy-11)
    ink.barbe.forEach((row,j)=>stamp([row],hx-10+(turn===2?1:0)+(j>=7?chin:0),hy+7+j))
    if(n>0){g.rect(hx+1,hy+1,4,2,0);g.rect(hx+1,hy+1,2,2,10)}
    g.layer(6);sleeve()
  }else{
    const x=hx-12,y=hy-11
    stamp(front.face.slice(0,9),x,y)
    stamp(n>=6&&n<11?sourire:repos,x,y+9)
    // Au passage devant la visière, le poignet passe au premier plan.
    if(n>=11){
      link({...elbow,z:6},hand,3,7,9)
      g.layer(7)
      stamp(palm,wx-5,wy-7)
    }
  }
  return p
}
module.exports={draw,keys,souffle}
