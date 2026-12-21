// Le bassin ouvre le mouvement, l'épaule passe devant la barbe puis
// le poignet finit l'arc. La main libre sert de contrepoids.
const Rig=require('../../../../sdk/tools/rig/engine')
const {model,clips}=require('../forge/dwarf')
const guard=clips.Guard.keys[0]
const keys={0:guard,15:guard}
function key(k,x,y,lean,nod,turn,wx,wy,angle,fx,fy,beard){
  keys[k]={...guard,hips:[x,y,0],lean,nod,turn,hand:[wx,wy,5],angle,
    backHand:[fx,fy,-3],beard}
}
key(2, 27,33,12,30,138,33,30,  4,40,25, 1)
key(4, 25,35,18,34,146,28,33, 12,40,26, 2)
key(5, 25,36,21,34,148,27,33, 16,40,27, 2)
key(6, 26,35,20,33,134,30,33, 15,39,27, 0)
key(7, 28,33,18,30,112,36,32, 13,36,28,-2)
key(8, 30,31,16,24, 94,41,28, -3,30,29,-3)
key(9, 31,29,12,16, 79,41,23,-32,25,28,-3)
key(10,31,29, 8,14, 72,43,21,-44,22,25,-2)
key(11,31,29, 4,13, 69,42,17,-61,21,23,-1)
key(12,30,29, 3,14, 75,41,18,-65,22,23, 1)
key(13,29,30, 5,18, 93,40,20,-55,27,25, 2)
key(14,28,31, 8,23,116,38,25,-33,34,26, 1)
const clip={n:16,ticks:2,keys}
module.exports={n:clip.n,pose:k=>Rig.solve(Rig.sample(clip,k),model)}
