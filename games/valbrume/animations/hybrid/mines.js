const fly=require('./bat')
const parts=require('./parts')
module.exports=function mines(g,k,source,clip){
  const i=k%8
  if(k>=16&&k<24)return fly(g,i)
  // Les appuis se croisent en profondeur. Le pied libre décolle
  // pendant le passage, le pied porteur reste sur la ligne de sol.
  const motion={
    leftFoot:[0,i===3?-1:0,i===3?3:0],
    rightFoot:[0,i===1?-1:0],
    head:[[0,0,-1,0,1,-1,1,0][i],[0,-1,0,0,0,1,0,1][i]]
  }
  switch(Math.floor(k/8)){
    case 0:{
      motion.tail=[0,[0,1,0,-1,2,-2,1,-1][i]]
      motion.hand=motion.blade=[0,[0,1,0,-1,-1,0,1,0][i]]
      break
    }
    case 1:
      motion.shield=[[0,1,0,-1,1,0,1,-2][i],[0,0,1,0,-1,0,0,-2][i]]
      break
    case 3:
      motion.tail=[0,[0,-2,0,2,2,-1,-2,1][i]]
      break
    case 4:
      // Les fentes restent solidaires de la cuirasse.
      delete motion.head
      motion.rightHand=[0,[0,-1,1,0,2,-2,0,1][i]]
      motion.leftHand=[0,[0,1,-1,0,-1,0,1,0][i]]
      break
    case 5:
      motion.tank=[0,[0,-1,1,0,1,-1,0,1][i]]
      motion.hand=motion.bomb=motion.fingers=[0,[0,1,0,-1,0,-1,1,0][i]]
      break
  }
  return parts(g,k,clip,motion)
}
