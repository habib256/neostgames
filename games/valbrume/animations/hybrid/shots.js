// Boule de lave, bombe puis bombe renvoyée au marteau.
module.exports=function shots(g,k){
  const x=7,y=k?9:8
  const body={x,y,z:0}
  g.layer(0)
  const ramp=[[0,7,15,13,14,6],[0,1,2,3],[6,7,12,15]][k]
  ramp.forEach((c,i)=>g.disc(x,y,6-i,c))
  g.layer(1)
  if(!k){
    g.line(x-5,5,x-3,1,15);g.line(x+3,4,x+2,0,8)
    return {body,flame:{x:x+2,y:0,z:1}}
  }
  g.rect(x-2,2,5,3,0);g.rect(x-1,2,3,2,12)
  g.line(x,2,x+4,0,14);g.disc(x+4,1,1,15)
  g.rect(x-3,6,3,2,5);g.pixel(x-3,6,6)
  return {body,fuse:{x:x+4,y:1,z:1}}
}
