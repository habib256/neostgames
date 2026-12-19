// Extraction hors ligne de pistes squelettiques glTF 2.0. Sous-ensemble
// GLB à un tampon, TRS, données flottantes et interpolation linéaire.
function skeleton(bytes){
  const n=bytes.readUInt32LE(12),start=n+28
  if(bytes.toString('ascii',0,4)!=='glTF'||bytes.readUInt32LE(4)!==2||
     bytes.readUInt32LE(8)!==bytes.length||bytes.toString('ascii',16,20)!=='JSON'||
     bytes.toString('ascii',start-4,start-1)!=='BIN')throw Error('Invalid GLB')
  const g=JSON.parse(bytes.subarray(20,n+20))
  const parents=[]
  g.nodes.forEach((v,i)=>{
    if(v.matrix)throw Error('TRS nodes required')
    for(const child of v.children||[])parents[child]=i
  })
  function read(index){
    const a=g.accessors[index],v=g.bufferViews[a.bufferView]
    const dim={SCALAR:1,VEC3:3,VEC4:4}[a.type]
    if(!dim||a.sparse||v.buffer!==0||a.componentType!==5126)throw Error('Unsupported accessor')
    const offset=start+(v.byteOffset||0)+(a.byteOffset||0),stride=v.byteStride||dim*4
    if(offset+(a.count-1)*stride+4*dim>bytes.length)throw Error('Truncated track')
    return Array.from({length:a.count},(_,i)=>Array.from({length:dim},(_,j)=>bytes.readFloatLE(offset+i*stride+j*4)))
  }
  // Les rotations de glTF sont dans l'ordre x,y,z,w.
  function rotate([x,y,z,w],[a,b,c]){
    const i=2*(y*c-z*b),j=2*(z*a-x*c),k=2*(x*b-y*a)
    return [a+w*i+y*k-z*j,b+w*j+z*i-x*k,c+w*k+x*j-y*i]
  }
  function clip(name){
    const a=g.animations.find(v=>v.name===name)
    if(!a)throw Error('Missing motion '+name)
    let duration=0
    const tracks=a.channels.map(({target,sampler})=>{
      const s=a.samplers[sampler]
      if(s.interpolation&&s.interpolation!=='LINEAR')throw Error('Nonlinear sampler')
      const times=read(s.input).flat(),values=read(s.output)
      duration=Math.max(duration,times.at(-1))
      return {target,times,values}
    })
    function sample(time){
      const nodes=g.nodes.map(v=>({...v}))
      for(const {target,times,values} of tracks){
        let j=times.findIndex(t=>t>=time)
        if(j<0)j=times.length-1
        const i=Math.max(0,j-1),u=i===j?0:(time-times[i])/(times[j]-times[i])
        const p=values[i],q=values[j],rot=target.path==='rotation'
        const dot=p.reduce((d,x,k)=>d+x*q[k],0),sign=rot&&dot<0?-1:1
        const angle=rot?Math.acos(Math.min(1,Math.abs(dot))):0
        const weight=t=>angle<1e-5?t:Math.sin(angle*t)/Math.sin(angle)
        nodes[target.node][target.path]=p.map((x,k)=>x*weight(1-u)+q[k]*sign*weight(u))
      }
      return (id,point=[0,0,0])=>{
        let i=nodes.findIndex(v=>v.name===id)
        if(i<0)throw Error('Missing node '+id)
        for(let count=0;i!==undefined;i=parents[i]){
          if(++count>nodes.length)throw Error('Cyclic rig')
          const v=nodes[i]
          if(v.scale)point=point.map((x,j)=>x*v.scale[j])
          if(v.rotation)point=rotate(v.rotation,point)
          if(v.translation)point=point.map((x,j)=>x+v.translation[j])
        }
        return point
      }
    }
    return {duration,sample}
  }
  return {clip,names:g.animations.map(a=>a.name)}
}
module.exports=skeleton
