// Le bassin ouvre le mouvement, l'épaule passe devant la barbe puis
// le poignet finit l'arc. La main libre sert de contrepoids.
const Rig=require('../../../../sdk/tools/rig/engine')
const {model,clips}=require('../forge/dwarf')
const guard=clips.Guard.keys[0]
const keys={0:guard,15:guard}
function key(k,x,y,lean,nod,turn,wx,wy,angle,fx,fy,beard,roll=0,elbow=6){
  keys[k]={...guard,hips:[x,y,0],lean,nod,turn,roll,elbow,hand:[wx,wy,5],angle,
    backHand:[fx,fy,-3],beard}
}
// Charger la jambe arrière, fer au ras du sol. Le bassin repart avant la main.
key(2, 27,33,12,30,138,33,30,  4,40,25, 1)
key(4, 24,35,21,33,150,26,33, 14,41,26, 2,-12)
key(5, 24,36,22,34,155,25,34, 15,41,27, 2,-18)
key(6, 26,35,21,32,138,29,34, 14,40,27, 0,-12)
key(7, 28,33,19,29,115,36,32, 13,36,28,-2)
key(8, 30,31,15,22, 86,42,28, -5,29,30,-3)
// Le fer passe par les deux points de contact (52,16) puis (52,12).
key(9, 31,29,10,  8,65,41,23,  -32,24,28,-3,  0,12)
key(10,31,29, 4,-10,48,43,21,  -44,21,26,-3, 12,18)
// Le coude passe sous le poing. Le buste se dérobe et le bras finit
// de se déplier pendant que les jambes amortissent le retour du fer.
key(11,31,30, 0,-28,38,44,18,  -70,19,25,-2, 20,26)
key(12,31,32,-4,-42,30,42,17,  -90,18,25,-1, 34,31)
// Un temps de suspension du buste. Seuls le coude et le poignet cèdent.
key(13,31,32,-4,-42,30,41,18,  -88,18,25,-1, 34,29)
key(14,29,31, 5, -6,84,39,22,  -51,28,27, 2, 12,12)
const clip={n:16,ticks:2,keys}
module.exports={n:clip.n,pose:k=>Rig.solve(Rig.sample(clip,k),model)}
