// Couronne autour du noyau, puis douze rayons articulés à l'explosion.
module.exports=function orb(g,k){
  const flight=k<4
  const core={x:flight?18:16,y:8,z:1}
  const points={core}
  const radius=flight?(k<2?4:6):6-2*(k-4)
  const {x,y}=core
  if(flight){
    g.layer(0)
    for(let j=0;j<7;j++){
      const tail=points['tail'+j]={x:x-16+(k*5+j*3)%10,y:y-6+j*2,z:0,parent:'core'}
      g.line(tail.x,tail.y,x+1,y+Math.sign(j-3)*2,15)
      g.line(tail.x+4,tail.y,x+1,y+Math.sign(j-3),5)
    }
  }
  g.layer(core.z)
  if(radius){
    g.disc(x,y,radius,15)
    g.disc(x,y,radius-1,5)
    g.disc(x+1,y-1,radius-2,10)
  }
  const n=flight?6:12
  for(let j=0;j<n;j++){
    const angle=j*2*Math.PI/n+(flight?k*.28:0)
    const u=Math.cos(angle),v=Math.sin(angle)
    const spark=points['spark'+j]={
      x:x+Math.round((flight?radius+2:6+2*(k-4))*u),
      y:y+Math.round((flight?radius+1:k)*v),z:2,parent:'core'}
    g.layer(spark.z)
    g.line(spark.x,spark.y,spark.x+Math.round(2*u),spark.y,j%2?15:10)
  }
  return points
}
