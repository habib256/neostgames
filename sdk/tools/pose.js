// Les pixels conservent leur indice de palette, même pour deux encres de même teinte.
const Pose = (() => {
  const parent = [-1,0,1,1,3,4,0,6,0,8]
  // Le harnais suit le bassin lorsque les mains sont libres.
  const harness=parent.map((p,i)=>i===5?0:p)
  const parents=c=>c?.stowed?harness:parent
  const labels = ['Hips','Shoulder','Head','Elbow','Hand','Weapon','Near knee','Near foot','Far knee','Far foot']
  const curves = {
    Linear: t=>t, Smooth: t=>t*t*(3-2*t), Accelerate: t=>t*t,
    Brake: t=>1-(1-t)**2, Hold: t=>t===1?1:0
  }
  const zeros = ()=>parent.map(()=>[0,0])
  function decode(c,k){
    const raw=atob(c.runs[k])
    let line=''
    for(let i=0;i<raw.length;i+=2)
      line+='.0123456789abcdef'[raw.charCodeAt(i+1)].repeat(raw.charCodeAt(i))
    if(line.length!==c.w*c.h)throw Error('Bad indexed sprite')
    return line
  }
  function base(c,k){
    if(c.anchors?.[k])return c.anchors[k]
    return [[.47,.65],[.46,.42],[.5,.25],[.6,.51],[.72,.44],[.87,.29],
            [.58,.74],[.63,.88],[.36,.74],[.28,.88]].map(([x,y])=>[Math.round(x*c.w),Math.round(y*c.h)])
  }
  function empty(c){
    return Array.from({length:c.n},()=>({ticks:c.ticks,curve:'Smooth',paint:{},key:null,anchors:null}))
  }
  function delta(track,k){
    if(track[k].key)return track[k].key
    let a=k,b=k
    while(a>0&&!track[a].key)a--
    while(b<track.length-1&&!track[b].key)b++
    if(a===b)return zeros()
    const start=track[a].key||zeros(),end=track[b].key||zeros()
    const ticks=end=>track.slice(a,end).reduce((sum,r)=>sum+r.ticks,0)
    const t=curves[track[a].curve](ticks(k)/ticks(b))
    return start.map((p,i)=>p.map((v,j)=>v+(end[i][j]-v)*t))
  }
  const origin=(c,track,k)=>track[k].anchors||base(c,k)
  function points(c,track,k){
    const d=delta(track,k)
    return origin(c,track,k).map((p,i)=>p.map((v,j)=>v+d[i][j]))
  }
  // Déplacement inverse pondéré autour des articulations. Aucune interpolation
  // des couleurs. Le déplacement global du bassin reste une translation exacte.
  function pixels(c,track,k){
    const src=decode(c,k), out=src.split(''), row=track[k], d=delta(track,k)
    if(d.some(([u,v])=>u||v)){
      const target=points(c,track,k)
      for(let y=0;y<c.h;y++)for(let x=0;x<c.w;x++){
        let dx=0,dy=0,sum=0
        for(let i=0;i<target.length;i++){
          const [u,v]=target[i],weight=1/(1+(x-u)**2+(y-v)**2)**2
          sum+=weight;dx+=weight*d[i][0];dy+=weight*d[i][1]
        }
        const u=Math.round(x-dx/sum),v=Math.round(y-dy/sum)
        out[y*c.w+x]=u<0||u>=c.w||v<0||v>=c.h?'.':src[v*c.w+u]
      }
    }
    for(const [index,ink] of Object.entries(row.paint))out[index]=ink
    return out.join('')
  }
  function drag(key,i,dx,dy,chain,c){
    const links=parents(c)
    return key.map((p,j)=>{
      let a=j
      if(chain)while(a>=0&&a!==i)a=links[a]
      return a===i?[p[0]+dx,p[1]+dy]:p.slice()
    })
  }
  function move(track,a,b){
    for(const attr of ['key','curve']){
      const value=track[a][attr]
      track[a][attr]=track[b][attr];track[b][attr]=value
    }
  }
  function validate(c,t){
    const pairs=p=>p===null||(Array.isArray(p)&&p.length===parent.length&&p.every(q=>
      Array.isArray(q)&&q.length===2&&q.every(v=>Number.isFinite(v)&&Math.abs(v)<2048)))
    if(!Array.isArray(t)||t.length!==c.n||!t.every(r=>r&&Number.isInteger(r.ticks)&&r.ticks>=1&&r.ticks<=99&&
      Object.keys(curves).includes(r.curve)&&pairs(r.key)&&pairs(r.anchors)&&r.paint&&
      Object.entries(r.paint).every(([i,v])=>/^(0|[1-9]\d*)$/.test(i)&&+i<c.w*c.h&&typeof v==='string'&&
        /^[.0-9a-f]$/.test(v)&&(v==='.'||parseInt(v,16)<(c.palette?.length??16)))))
      throw Error('Invalid motion track')
  }
  return {empty,delta,points,pixels,origin,drag,move,validate,decode,labels,parent,parents,curves}
})()
if(typeof module!=='undefined')module.exports=Pose
