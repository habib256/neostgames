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
    return {top,wrist}
  }
  const core=joint(242,139,1)
  g.layer(core.z)
  for(let d=rig;d>=0;d--)g.disc(core.x,core.y,d,[15,7,8,13,14,6][Math.floor((rig-d)*6/(rig+1))])
  for(const [x,y] of [[0,1],[0,-1],[1,0],[-1,0]])
    g.line(core.x+x,core.y+y,core.x+x*rig,core.y+y*rig,14)
  return {core}
}

// L'atlas réassemble les mêmes pièces que le 68000, y compris les deux
// instances du piston. Seule la fenêtre d'aperçu coupe les sorties de scène.
function compose(g,k,{parts,joints,layers}){
  const anchors={}
  layers[k].forEach((item,i)=>{
    const [id,dx=0,dy=0]=Array.isArray(item)?item:[item]
    g.layer(i)
    for(const [x,y,c] of parts[id]){
      if(x+dx>=0&&x+dx<g.w&&y+dy>=0&&y+dy<g.h)g.pixel(x+dx,y+dy,c)
    }
    for(const [name,p] of Object.entries(joints[id]))
      anchors[i+'_'+name]={x:p.x+dx,y:p.y+dy,z:i+p.z/16}
  })
  return anchors
}

// Rotation inverse pour ne pas trouer le diadème lors de la défaite.
function tilt(g,source,pivot,angle){
  const co=Math.cos(angle),si=Math.sin(angle)
  g.layer(pivot.z)
  for(let y=0;y<g.h;y++)for(let x=0;x<g.w;x++){
    const u=pivot.x+Math.round((x-pivot.x)*co+(y-pivot.y)*si)
    const v=pivot.y+Math.round((y-pivot.y)*co-(x-pivot.x)*si)
    if(u<0||u>=g.w||v<0||v>=g.h)continue
    const c=source[v*g.w+u]
    if(c!=='.')g.pixel(x,y,parseInt(c,16))
  }
  return {pivot}
}

function wave(g,dx){
  const crest=[11,5,8,2,6,9,1,0,3,7,5,10,8,7,11,12]
  crest.forEach((y,x)=>{
    const colors=[0,15,13,14,6]
    colors.forEach((c,i)=>{
      g.layer(i)
      if(y+i<15)g.rect(x+dx,y+i,1,15-y-i,c)
    })
    if(y>2&&x%2)g.pixel(x+dx,y-2,14)
  })
  return {crest:{x:dx+7,y:0,z:0}}
}

module.exports=function(g,k,source,{meta}){
  if(meta.actor==='wave')return wave(g,k*4)
  if(meta.layers)return compose(g,k,meta)
  const rig=meta.rigs[k]
  if(rig==='vaincu')return tilt(g,source,joint(227,119,1),-0.41)
  if(rig==='or')return tilt(g,source,joint(227,101,2),0.38)
  let points={}
  if(meta.actor==='king'&&Array.isArray(rig))points=arm(g,rig)
  if(meta.actor==='kraken'&&rig){
    const chain=rig.map(([x,y],i)=>joint(x,y,i))
    tube(g,chain,chain.length===5?8:6,[0,7,8,9,5])
    points=Object.fromEntries(chain.map((p,i)=>['link'+i,p]))
  }
  if(meta.actor==='guardian'&&rig)points=guardian(g,rig)
  g.layer(8)
  for(let i=0;i<source.length;i++)if(source[i]!=='.')g.pixel(i%g.w,Math.floor(i/g.w),parseInt(source[i],16))
  return points
}
