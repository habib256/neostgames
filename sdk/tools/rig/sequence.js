// Un moteur peut dessiner des pièces, des membres ou un effet sans
// dépendre du modèle humanoïde. La cellule et la palette restent fixes.
const Raster=require('./raster')
function render({w,h,n,palette},draw){
  if(![w,h,n].every(x=>Number.isInteger(x)&&x>0)||palette.length>16||!palette.length)
    throw Error('Invalid sprite format')
  return Array.from({length:n},(_,k)=>{
    const g=new Raster(w,h)
    const points=draw(g,k)??{}
    if(g.clipped)throw Error('Clipped sprite at frame '+k)
    if(g.pixels.some(v=>v < -1||v>=palette.length))throw Error('Palette overflow at frame '+k)
    for(const [name,p] of Object.entries(points)){
      if(![p.x,p.y,p.z].every(Number.isFinite))throw Error('Invalid joint '+name)
    }
    return {pixels:g.indexed(),points}
  })
}
module.exports=render
