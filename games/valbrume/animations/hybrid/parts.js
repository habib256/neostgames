// Pivots et peinture suivent la même transformation, même en chute.
module.exports=function parts(g,k,clip,motion,project=(x,y)=>[x,y]){
  const points={}
  for(const [name,u,v,depth,ink] of clip.meta.layers[k]){
    const [dx=0,dy=0,dz=0]=motion[name]||[]
    const [x,y]=project(u+dx,v+dy)
    const z=depth+dz
    points[name]={x,y,z}
    g.layer(z)
    for(const [i,c] of Object.entries(ink)){
      const [a,b]=project(i%clip.w+dx,Math.floor(i/clip.w)+dy)
      g.pixel(a,b,c)
    }
  }
  return points
}
