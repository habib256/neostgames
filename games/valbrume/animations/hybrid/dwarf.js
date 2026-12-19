// Les appuis et les volumes de collision restent fixés par les poses.
// Le bas de la barbe suit le déplacement du casque avec un temps de retard.
module.exports=function(g,k,source,{w,h,meta}){
  const layers=meta.layers[k], points={}
  const head=i=>meta.layers[i].find(a=>a[0]==='casque')?.[1]
  const dx=meta.starts[k]?0:Math.sign((head(k-1)-head(k))||0)
  let limb=0
  for(const [name,x,y,z,ink] of layers){
    g.layer(z)
    points[name==='limb'?'joint'+limb++:name]={x,y,z}
    for(const [i,c] of Object.entries(ink)){
      const a=i%w,b=Math.floor(i/w)
      const shift=name==='barbe' && b-y>=4?dx:0
      g.pixel(a+shift,b,c)
    }
  }
  if(!dx&&g.indexed()!==source)throw Error('Incomplete dwarf layers')
  return points
}
