const Skeleton=require('./skeleton')
module.exports=function parts(g,k,clip,motion,project=(x,y)=>[x,y]){
  const layers=clip.meta.layers[k],bind={},parents={}
  for(const [name,x,y,z] of layers)bind[name]={x,y,z}
  const root=bind.shell?'shell':'chest'
  const links={hand:'elbow',blade:'hand',shield:'hand',bomb:'hand',fingers:'hand',claw:'shoulder'}
  for(const name in bind)if(name!==root)parents[name]=bind[links[name]]?links[name]:root
  const rig=new Skeleton(bind,parents,motion)
  for(const [name,,,,skin] of layers){
    g.layer(rig.points[name].z)
    rig.strokes(name,skin,(x,y,c)=>g.pixel(...project(x,y),c))
  }
  for(const p of Object.values(rig.points))[p.x,p.y]=project(p.x,p.y)
  return rig.points
}
