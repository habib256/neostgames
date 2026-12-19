// Les pièces rigides sont des dessins indexés. Les membres souples sont
// construits entre leurs pivots avant de poser les embouts et les gants.
const joint=(x,y,z)=>({x:x-144,y:y-68,z})
function tube(g,points,r,palette){
  for(let i=1;i<points.length;i++){
    const a=points[i-1],b=points[i]
    const n=Math.max(Math.abs(a.x-b.x),Math.abs(a.y-b.y),1)
    g.segment(a,b)
    palette.forEach((c,j)=>{
      const dy=Math.floor(j*r/(2*palette.length))
      for(let u=0;u<=n;u++){
        const x=a.x+Math.floor((b.x-a.x)*u/n)
        const y=a.y+Math.floor((b.y-a.y)*u/n)-dy
        g.disc(x,y,r-Math.floor(j*r/(palette.length-1)),c)
      }
    })
  }
}
function arm(g,[x,y,u,v]){
  const shoulder=joint(219,137,0),hand=joint(x,y,1),head=joint(u,v,3)
  tube(g,[shoulder,hand],8,[0,8,8,9,9])
  const pommel=joint(x+Math.floor((x-u)/4),y+Math.floor((y-v)/4),2)
  tube(g,[pommel,head],4,[0,11,11])
  g.layer(4)
  g.line(hand.x,hand.y-2,head.x,head.y-2,13)
  hand.parent='shoulder'
  head.parent='hand'
  return {shoulder,hand,head}
}

function guardian(g,rig){
  if(rig==='piston'){
    const top=joint(176,89,0),wrist=joint(176,121,2)
    g.segment(top,wrist)
    const plate=(x,y,w,h,m)=>{
      for(let j=0;j<h;j++){
        const edge=Math.max(2-j,3+j-h,0)
        for(let i=edge;i<w-edge;i++){
          const d=Math.min(i,j,w-1-i,h-1-j)
          const tone=!d?0:j===1||i===1?5:j===h-2||i===w-2?1:[2,3,4,3,3,2,1,2][Math.floor(i*8/w)]
          g.pixel(top.x+x+i,top.y+y+j,m[tone])
        }
      }
    }
    plate(-7,0,14,50,[0,1,2,3,4,5])
    g.layer(3)
    for(let i=0;i<3;i++)plate(-9,12+i*6,18,6,[0,10,11,12,13,14])
    wrist.parent='top'
    return {top,wrist}
  }
  const core=joint(242,139,1)
  g.layer(core.z)
  for(let d=rig;d>=0;d--)g.disc(core.x,core.y,d,[15,7,8,13,14,6][Math.floor((rig-d)*6/(rig+1))])
  for(const [x,y] of [[0,1],[0,-1],[1,0],[-1,0]])
    g.line(core.x+x,core.y+y,core.x+x*rig,core.y+y*rig,14)
  g.layer(2)
  for(const s of [-1,1]){
    g.line(core.x,core.y-7,core.x+s*6,core.y,15)
    g.line(core.x+s*6,core.y,core.x,core.y+7,15)
  }
  g.disc(core.x,core.y,3,6)
  return {core}
}

// L'atlas réassemble les mêmes pièces que le 68000, y compris les deux
// instances du piston. Seule la fenêtre d'aperçu coupe les sorties de scène.
function compose(g,k,{parts,joints,layers}){
  const bind={},parents={},motion={},pieces=[]
  layers[k].forEach((item,i)=>{
    const [id,dx=0,dy=0]=Array.isArray(item)?item:[item]
    const root=i+'_'+Object.keys(joints[id])[0]
    for(const [name,p] of Object.entries(joints[id])){
      const key=i+'_'+name
      bind[key]={x:p.x,y:p.y,z:i+p.z/16}
      if(p.parent)parents[key]=i+'_'+p.parent
      else if(key!==root)parents[key]=root
    }
    motion[root]=[dx,dy]
    pieces.push([root,id])
  })
  const Skeleton=require('./skeleton')
  const rig=new Skeleton(bind,parents,motion)
  for(const [root,id] of pieces){
    const p=rig.points[root]
    g.layer(p.z)
    for(const [u,v,c] of parts[id]){
      const x=p.x+u,y=p.y+v
      if(x>=0&&x<g.w&&y>=0&&y<g.h)g.pixel(x,y,c)
    }
  }
  return rig.points
}

// Rotation inverse pour ne pas trouer le diadème lors de la défaite.
function tilt(g,skin,pivot,angle){
  const source=new Map(skin.map(([x,y,c])=>[(pivot.y+y)*g.w+pivot.x+x,c]))
  const co=Math.cos(angle),si=Math.sin(angle)
  g.layer(pivot.z)
  for(let y=0;y<g.h;y++)for(let x=0;x<g.w;x++){
    const u=pivot.x+Math.round((x-pivot.x)*co+(y-pivot.y)*si)
    const v=pivot.y+Math.round((y-pivot.y)*co-(x-pivot.x)*si)
    if(u<0||u>=g.w||v<0||v>=g.h)continue
    const c=source.get(v*g.w+u)
    if(c!==undefined)g.pixel(x,y,c)
  }
  return {pivot}
}

function wave(g,dx){
  const crest=[11,5,8,2,6,9,1,0,3,7,5,10,8,7,11,12]
  const points={}
  crest.forEach((y,i)=>{
    const node=points['crest'+i]={x:dx+i,y,z:0}
    if(i)node.parent='crest'+(i-1)
    const x=node.x
    const colors=[0,15,13,14,6]
    colors.forEach((c,i)=>{
      g.layer(i)
      if(y+i<15)g.rect(x,y+i,1,15-y-i,c)
    })
    if(y>2&&i%2)g.pixel(x,y-2,14)
  })
  return points
}

module.exports=function(g,k,{meta}){
  if(meta.actor==='wave')return wave(g,k*4)
  if(meta.layers)return compose(g,k,meta)
  const rig=meta.rigs[k],skin=meta.skins[k]
  const [name,x,y]=meta.sockets[k]
  if(rig==='vaincu')return tilt(g,skin,joint(x,y,1),-0.41)
  if(rig==='or')return tilt(g,skin,joint(x,y,2),0.38)
  let points={}
  if(meta.actor==='king'&&Array.isArray(rig))points=arm(g,rig)
  if(meta.actor==='kraken'&&rig){
    const chain=rig.map(([x,y],i)=>joint(x,y,i))
    tube(g,chain,chain.length===5?8:6,[0,7,8,9,5])
    for(let i=1;i<chain.length;i++){
      const a=chain[i-1],b=chain[i]
      b.parent='link'+(i-1)
      const dx=b.x-a.x,dy=b.y-a.y,d=Math.hypot(dx,dy)||1
      g.layer(i)
      for(const s of [-1,1]){
        const x=(a.x+b.x)/2+s*dy*3/d,y=(a.y+b.y)/2-s*dx*3/d
        g.disc(x,y,2,7);g.disc(x,y,1,13);g.pixel(x,y-1,6)
      }
    }
    points=Object.fromEntries(chain.map((p,i)=>['link'+i,p]))
  }
  if(meta.actor==='guardian'&&rig)points=guardian(g,rig)
  const socket=points[name]??=joint(x,y,8)
  if(name==='plate')points.hinge={x:socket.x,y:socket.y-4,z:8,parent:'plate'}
  g.layer(8)
  for(const [u,v,c] of skin)g.pixel(socket.x+u,socket.y+v,c)
  return points
}
