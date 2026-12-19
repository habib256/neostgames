const parts=require('./parts')
module.exports=function portfall(g,k,source,clip){
  if(k<5){
    const kick=[0,-1,0,1,0][k]
    return parts(g,k,clip,{
      leftHand:[-kick,kick],rightHand:[-kick,-kick],head:[kick,0]
    },(x,y)=>[clip.w-1-x,y])
  }
  // Rotation du crabe autour de la carapace. La pince suit avec retard.
  return parts(g,k,clip,{claw:[0,[0,1,0,-1][k-5]]},(x,y)=>{
    let a=32-x,b=y-35
    for(let i=5;i<k;i++) [a,b]=[-b,a]
    return [32+a,24+b]
  })
}
