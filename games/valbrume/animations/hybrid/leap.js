// Saut libre de l'atlas. Le marteau est fixé au harnais. Les deux bras
// balancent en opposition avec les jambes, sans déplacer le décor.
const Rig=require('../../../../sdk/tools/rig/engine')
const {model}=require('../forge/dwarf')
// Bassin, inclinaison, nuque, poignets, chevilles, angle du harnais,
// flexion dans la profondeur et décalage de la pointe de barbe.
const keys={}
function key(k,y,lean,nod,x1,y1,x2,y2,f1,h1,f2,h2,angle,fold,beard){
  keys[k]={hips:[29,y,0],lean,nod,roll:0,turn:130,stowed:1,angle,pitch:0,
    hand:[x1,y1,5],backHand:[x2,y2,-4],elbow:14,backElbow:-20,
    foot:[f1,h1,2],backFoot:[f2,h2,-2],knee:176-fold,backKnee:184+fold,
    tilt:0,backTilt:0,beard,impact:0,ease:'flow'}
}
key(0,31, 8,25, 23,31,39,30, 37,40,21,40,-135,12,0)
key(2,35,27,42, 20,30,42,32, 37,40,21,40,-151,30,2)
key(3,32,17,26, 19,26,43,23, 37,40,21,40,-144,18,1)
key(4,29, 6,16, 16,22,42,16, 36,39,22,39,-132,10,0)
key(6,28,12,23, 18,22,43,11, 39,33,17,35,-131,28,-2)
key(7,28,17,31, 19,22,44,12, 40,31,16,32,-136,34,-3)
key(9,28,19,37, 20,24,46,16, 42,32,17,32,-138,32,-1)
key(11,29,10,30, 20,24,44,24, 39,37,19,37,-132,18,2)
key(12,31,13,28, 20,29,42,27, 37,40,21,40,-136,12,3)
key(13,35,25,43, 25,34,42,32, 37,40,21,40,-149,32,2)
key(15,32,12,30, 25,33,40,30, 37,40,21,40,-138,18,-1)
const clip={n:16,ticks:2,keys}
module.exports={n:clip.n,pose:k=>Rig.solve(Rig.sample(clip,k),model)}
