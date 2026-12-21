const parts=require('./parts')
module.exports=function port(g,k,clip){
  if(k<clip.n-7){
    // La lame prend un pixel d'avance sur le poignet à la levée.
    return parts(g,k,clip,{blade:[0,k===5?-1:0]})
  }
  const i=k-(clip.n-7)
  const motion={claw:[0,i===6?-1:0]}
  // Deux tripodes alternés, une patte sur deux libérée à chaque pas.
  if(i<2)for(let j=0;j<3;j++)
    motion[(j%2===i?'left':'right')+'Foot'+j]=[0,-1,1]
  return parts(g,k,clip,motion)
}
