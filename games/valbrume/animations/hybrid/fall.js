// Mort de face. Le raccourci est dessiné en trois profondeurs, jusqu'au
// gros plan des semelles. Les coordonnées restent dans le cadre 64 × 48.
// Demi-profils avec un pixel central. La barbe reste au premier plan
// même quand les semelles grossissent.
function miroir(rows){
  const half=rows.trim().split('\n')
  if(half.some(row=>row.length!==half[0].length))throw Error('Uneven face rows')
  return half.map(r=>r+[...r.slice(0,-1)].reverse().join('')).join('\n')
}
const front={
  face:miroir(`
........00000
......00554a9
....005aa5489
...0545433378
..05443232287
..04332212189
.003210000098
.0598898999a9
.038776666787
.020078998766
.020670000078
.02060aa00689
.03060aa0a079
..02005aa0789
..0067000679a
..06788987689
..06899887766
.067998876000
.06898860aaaa
.078876000000
.0678760000bb
.067867600bbb
..06768766000
..06788766787
...0676877666
....067667987
.....06678767
......0067768
.......009a99
.......006777
........06787
.........0786
.........0000`),
  paume:`
...00.00
.009809800
09898098980
09898989890
.078888870.00
.078997770890
.06788767880
..067777760
..005454300
...0432320
....00000`,
  semelle:`
..0000000
.054434430
04322222230
03233333320
03211111120
03233333320
03211111120
03222222220
.032333320
.032111120
..0000000`,
  proche:`
....000000000
..005aa55545400
.054433343334430
0432222222222230
0321333333332120
0322221111222220
0321333333332120
0322221111222220
0321333333332120
0322222222222220
.03210000000120
.03234444444320
.03222222222220
..000000000000`,
}
for(const name in front)front[name]=front[name].trim().split('\n')
// Bassin, tête, ouverture des bras, hauteur des mains, écart et hauteur des bottes.
const keys=[
  [33,20,19,24,9,40],[29,14,22,12,10,39],[28,13,22,7,12,35],
  [28,13,20,6,14,33],[27,14,21,6,15,32],[28,14,24,9,16,31],
  [28,15,25,15,15,34],[29,16,24,13,16,35],[30,17,22,10,17,36],[31,18,20,8,17,37]
]
function fall(g,p,k,cel,link){
  function stamp(name,x,y,flip=false){
    const rows=front[name],w=Math.max(...rows.map(s=>s.length))
    rows.forEach((s,j)=>[...s].forEach((c,i)=>{
      if(c!=='.')g.pixel(x+(flip?w-i-1:i)-Math.floor(w/2),y+j-Math.floor(rows.length/2),parseInt(c,16))
    }))
  }
  const [hip,head,spread,high,gap,low]=keys[k]
  const joint=(id,x,y)=>Object.assign(p[id],{x,y})
  joint('hips',32,hip);joint('head',32,head)
  g.layer(0)
  for(const side of [-1,1]){
    const a=joint(side<0?'shoulder':'backShoulder',32+side*9,hip-9)
    const e=joint(side<0?'elbow':'backElbow',32+side*18,Math.round((high+hip-5)/2))
    const hand=joint(side<0?'hand':'backHand',32+side*spread,high)
    const knee=joint(side<0?'knee':'backKnee',32+side*9,hip+2)
    const boot=joint(side<0?'foot':'backFoot',32+side*gap,low)
    link(a,e,4,2,4);link(e,hand,3,7,9)
    link(p.hips,knee,4,2,3);link(knee,boot,3,6,7)
    cel('epaule',a.x-6,a.y-3)
    stamp('paume',hand.x,hand.y,side>0)
  }
  joint('hammer',21,hip-12)
  cel('plastron',22,hip-11)
  stamp('face',32,head+4)
  for(const side of [-1,1]){
    const f=side<0?p.foot:p.backFoot
    if(k<2)cel('botte',f.x-5,f.y-3)
    else stamp(k<5?'semelle':'proche',f.x,f.y,side>0)
  }
}
module.exports=fall

// Le personnage passe devant le sol. Les positions intermédiaires
// réutilisent les mêmes dessins jusqu'à la sortie complète du cadre.
module.exports.ticks=[4,3,3,4,4,3,4,4,4,12]
module.exports.lift=[0,5,9,12,12,10,6,-5,-25,-54]
module.exports.descent={6:[6,4,2,-1],7:[-5,-9,-14,-19],8:[-25,-31,-38,-46]}
module.exports.front=front
