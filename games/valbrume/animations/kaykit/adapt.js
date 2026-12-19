// Adaptation de profil. Toutes les valeurs de KayKit sont en millièmes
// d'unité. Le bassin pilote les masses, les extrémités restent contraintes
// par les longueurs du nain et la vitesse du sol de Valbrume.
const Rig=require('../../../../sdk/tools/rig/engine')
const dwarf=require('../forge/dwarf')
const {clamp}=Rig
const deg=(x,y)=>Math.atan2(y,x)*180/Math.PI
const actions={Walking_A:'Walk',Running_B:'Run',Jump_Full_Short:'Battle jump',
  '2H_Melee_Attack_Chop':'Charged smash',Death_A:'Death tumble'}
function adapt(name,clip,k){
  const action=actions[name],cycle=clip.frames.length===32,run=action==='Run'
  const strike=action==='Charged smash',fall=action==='Death tumble'
  // La chaussure droite arrive au sol à mi-cycle dans ces deux prises.
  const source=clip.frames[cycle?(k+16)%32:k]
  const [hip,chest,head]=source
  const forward=(head[2]-hip[2])/1000
  let base=Rig.sample(dwarf.clips[cycle?action:'Guard'],cycle?k:0)
  const t=structuredClone(base)
  const angle=deg(head[1]-hip[1],head[2]-hip[2])
  let x=29,y=30
  if(cycle){
    y=clamp(28.6+((run?380:361)-hip[1])*.028,27.7,run?29:30)
    t.lean=(run?9:6)+angle
    t.nod=(run?42:32)-t.lean
    t.beard=clamp((hip[1]-chest[1]+560)/20,-2,2)
  }else if(fall){
    x=33+hip[2]*.013
    y=clamp(29+(390-hip[1])*.015,26,34)
    t.lean=angle;t.nod=angle+14;t.stowed=1;t.angle=-135-angle*.5
  }else if(strike){
    x=28+hip[2]*.025;y=31+Math.max(0,forward)*7
    t.lean=angle;t.nod=24+angle*.3
    t.angle=deg(source[18][2]-source[17][2],source[17][1]-source[18][1])
    t.impact=k===8?1:0
  }else{
    // La trajectoire verticale du saut appartient au moteur 68000.
    y=clamp(30+(390-hip[1])*.034,27,35)
    t.lean=angle;t.nod=22;t.stowed=1;t.angle=-128
  }
  t.hips=[x,y,0]
  for(const far of [false,true]){
    const [shoulder,elbow,hand,thigh,knee,foot,toe]=source.slice(far?10:3)
    const id=far?'backFoot':'foot',z=far?-2:2
    const a=far?'backHand':'hand'
    const dx=hand[2]-shoulder[2],dy=shoulder[1]-hand[1]
    if(cycle){
      const offset=(k+(far?16:0))%32,end=run?10:16
      if(offset>end+1){
        const lift=clamp((foot[1]-145)*.033,0,8)
        const weight=Math.min(1,(offset-end)/4,(32-offset)/4)
        const px=x+(run?z:0)+(foot[2]-hip[2])*(run?.035:.044)
        t[id][0]+=(px-t[id][0])*.65*weight
        t[id][1]+=(40-lift-t[id][1])*.55*weight
        const tilt=far?'backTilt':'tilt'
        t[tilt]=t[tilt]*.65+clamp(deg(toe[2]-foot[2],foot[1]-toe[1])-45,-23,60)*.35
      }
      t[a]=[x+(far?5:1)+dx*(run?.031:.032),y-6+(dy-160)*.032,far?-4:5]
    }else if(strike){
      const u=clamp((source[17][2]-hip[2])*.023,0,8)
      t[a]=[x+u,y-7-(source[17][1]-720)*.028,far?-3:5]
    }else{
      const px=x+(foot[2]-hip[2])*.041+(far?-4:4)
      t[id]=[px,Math.min(40,y+(hip[1]-foot[1])*.041),z]
      if(!fall&&foot[1]<170)t[id][1]=40
      t[a]=[x+(hand[2]-hip[2])*.022+(far?3:-2),y-(hand[1]-hip[1])*.018,far?-4:5]
    }
  }
  if(strike){
    // Positionner la main libre sur le manche après la projection.
    const p=Rig.solve(t,dwarf.model)
    t.backHand=[p.hand.x+(p.hammer.x-p.hand.x)*.32,p.hand.y+(p.hammer.y-p.hand.y)*.32,-3]
  }
  const p=Rig.solve(t,dwarf.model)
  if(fall)p.headAngle=angle
  return {source,p,t,action}
}
module.exports={actions,adapt}
