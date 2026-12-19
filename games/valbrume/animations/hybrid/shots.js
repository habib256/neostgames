// Boule de lave, bombe puis bombe renvoyée au marteau.
module.exports=function shots(g,k){
  const body={x:7,y:k?9:8,z:0}
  const {x,y}=body
  g.layer(body.z)
  const ramp=[[0,7,15,13,14,6],[0,1,2,3],[6,7,12,15]][k]
  ramp.forEach((c,i)=>g.disc(x-Math.floor(i/3),y-Math.floor(i/3),6-i,c))
  if(!k){
    const flame={x:x+2,y:y-8,z:1,parent:'body'}
    g.layer(flame.z)
    g.line(x-5,y-3,x-3,flame.y+1,15);g.line(x+3,y-4,flame.x,flame.y,8)
    return {body,flame}
  }
  const cap={x,y:y-7,z:1,parent:'body'}
  const fuse={x:cap.x+4,y:cap.y-1,z:2,parent:'cap'}
  g.layer(cap.z)
  g.rect(cap.x-2,cap.y,5,3,0);g.rect(cap.x-1,cap.y,3,2,12)
  g.layer(fuse.z)
  g.line(cap.x,cap.y,fuse.x,fuse.y-1,14);g.disc(fuse.x,fuse.y,1,15)
  g.rect(x-3,y-3,3,2,5);g.pixel(x-3,y-3,6)
  return {body,cap,fuse}
}
